use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

use serde::Deserialize;

#[derive(Deserialize)]
pub struct YearConfig {
    pub year: Option<u16>,
    pub template: Option<TemplateCfg>,
    pub register: Option<RegisterCfg>,
    pub run: RunCfg,
    #[serde(default = "default_aoc_cli")]
    pub aoc_cli: String,
}

#[derive(Deserialize)]
pub struct TemplateCfg {
    pub dir: String,
}

#[derive(Deserialize)]
pub struct RegisterCfg {
    pub file: String,
    pub pattern: String,
    pub anchor: String,
}

#[derive(Deserialize)]
pub struct RunCfg {
    pub real: CmdCfg,
    pub test: CmdCfg,
    pub unit: CmdCfg,
}

#[derive(Deserialize, Clone)]
pub struct CmdCfg {
    pub command: String,
    pub args: Vec<String>,
    pub cwd: String,
}

fn default_aoc_cli() -> String {
    "aoc".to_string()
}

pub struct Year {
    pub root: PathBuf,
    pub config: YearConfig,
    pub year: u16,
    pub day: Option<u8>,
}

impl Year {
    pub fn day_dir(&self, day: u8) -> PathBuf {
        self.root.join(format!("day-{:02}", day))
    }

    pub fn aoc_cmd(&self, day: u8) -> Command {
        let mut cmd = Command::new(&self.config.aoc_cli);
        cmd.arg("-y").arg(self.year.to_string());
        cmd.arg("-d").arg(day.to_string());
        cmd
    }
}

pub struct Subst {
    pub day: u8,
    pub year: u16,
}

impl Subst {
    pub fn apply(&self, s: &str) -> String {
        let padded = format!("{:02}", self.day);
        let day_dir = format!("day-{padded}");
        s.replace("{{day_dir}}", &day_dir)
            .replace("{{day_padded}}", &padded)
            .replace("{{day}}", &self.day.to_string())
            .replace("{{year}}", &self.year.to_string())
    }
}

pub fn find_year() -> Result<Year, String> {
    let mut dir = std::env::current_dir().map_err(|e| e.to_string())?;
    loop {
        let cfg_path = dir.join(".year.yml");
        if cfg_path.is_file() {
            let text = fs::read_to_string(&cfg_path)
                .map_err(|e| format!("cannot read {}: {e}", cfg_path.display()))?;
            let config: YearConfig = serde_yaml::from_str(&text)
                .map_err(|e| format!("invalid {}: {e}", cfg_path.display()))?;
            let year = dir
                .file_name()
                .and_then(|n| n.to_str())
                .and_then(|n| n.parse::<u16>().ok())
                .ok_or_else(|| format!("{} is not a year directory", dir.display()))?;
            if let Some(cfg_year) = config.year {
                if cfg_year != year {
                    return Err(format!(
                        "{}: year field {cfg_year} does not match directory name {year}",
                        cfg_path.display()
                    ));
                }
            }
            let day = current_day(&dir);
            return Ok(Year {
                root: dir,
                config,
                year,
                day,
            });
        }
        if !dir.pop() {
            return Err("no .year.yml found in this directory or any parent".to_string());
        }
    }
}

fn current_day(year_root: &Path) -> Option<u8> {
    let cwd = std::env::current_dir().ok()?;
    let rel = cwd.strip_prefix(year_root).ok()?;
    let first = rel.components().next()?.as_os_str().to_str()?;
    let digits = first.strip_prefix("day-")?;
    if digits.len() == 2 && digits.chars().all(|c| c.is_ascii_digit()) {
        digits.parse::<u8>().ok()
    } else {
        None
    }
}

pub fn resolve_day(year: &Year, day_arg: Option<u8>) -> Result<u8, String> {
    day_arg
        .or(year.day)
        .map(|d| {
            if (1..=25).contains(&d) {
                Ok(d)
            } else {
                Err(format!("day {d} is outside 1..=25"))
            }
        })
        .unwrap_or_else(|| {
            Err("no day found: run inside a day-NN directory or pass --day".to_string())
        })
}
