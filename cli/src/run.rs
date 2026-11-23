use std::path::Path;
use std::process::Command;

use crate::config::{CmdCfg, Subst, Year};

fn build_command(cfg: &CmdCfg, subst: &Subst, year_root: &Path) -> Command {
    let mut cmd = Command::new(&cfg.command);
    cmd.current_dir(year_root.join(subst.apply(&cfg.cwd)));
    cmd
}

fn set_part(args: &[String], part: u8) -> Option<Vec<String>> {
    let from = format!("p{}", part - 1);
    let to = format!("p{part}");
    let mut out = args.to_vec();
    for a in out.iter_mut() {
        if a.contains(&from) {
            *a = a.replace(&from, &to);
            return Some(out);
        }
    }
    None
}

pub fn next_unsolved_part(read_output: &str) -> u8 {
    match read_output.split_once("--- Part Two ---") {
        Some((_, second)) if second.contains("Your puzzle answer was") => 1,
        Some(_) => 2,
        None => 1,
    }
}

pub fn detect_part(year: &Year, day: u8) -> u8 {
    let output = year.aoc_cmd(day).arg("read").output();
    match output {
        Ok(o) if o.status.success() => next_unsolved_part(&String::from_utf8_lossy(&o.stdout)),
        _ => {
            eprintln!("aa: could not read puzzle to detect part, defaulting to part 1");
            1
        }
    }
}

pub fn exec(cfg: &CmdCfg, subst: &Subst, year_root: &Path, explicit_part: Option<u8>) -> i32 {
    let args = match explicit_part {
        Some(p) if p > 1 => match set_part(&cfg.args, p) {
            Some(a) => a,
            None => {
                eprintln!("aa: this year's runner does not support part selection");
                return 2;
            }
        },
        _ => cfg.args.clone(),
    };
    let mut cmd = build_command(cfg, subst, year_root);
    cmd.args(args.iter().map(|a| subst.apply(a)));
    match cmd.status() {
        Ok(status) => status.code().unwrap_or(1),
        Err(e) => {
            eprintln!("aa: cannot run command {:?}: {e}", cfg.command);
            127
        }
    }
}

fn last_answer(line: &str) -> String {
    match line.rfind(": ") {
        Some(i) => line[i + 2..].trim().to_string(),
        None => line.to_string(),
    }
}

pub fn capture(
    cfg: &CmdCfg,
    subst: &Subst,
    year_root: &Path,
    explicit_part: Option<u8>,
) -> Result<String, i32> {
    let args = match explicit_part {
        Some(p) if p > 1 => set_part(&cfg.args, p).ok_or_else(|| {
            eprintln!("aa: this year's runner does not support part selection");
            2
        })?,
        _ => cfg.args.clone(),
    };
    let mut cmd = build_command(cfg, subst, year_root);
    cmd.args(args.iter().map(|a| subst.apply(a)));
    match cmd.output() {
        Ok(o) => {
            print!("{}", String::from_utf8_lossy(&o.stdout));
            eprint!("{}", String::from_utf8_lossy(&o.stderr));
            if o.status.success() {
                Ok(last_answer(
                    String::from_utf8_lossy(&o.stdout)
                        .trim()
                        .lines()
                        .next_back()
                        .unwrap_or(""),
                ))
            } else {
                Err(o.status.code().unwrap_or(1))
            }
        }
        Err(e) => {
            eprintln!("aa: cannot run command {:?}: {e}", cfg.command);
            Err(127)
        }
    }
}
