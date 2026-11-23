use std::fs;
use std::path::Path;

use crate::config::{Subst, Year};
use crate::submit;

pub fn new(year: &Year, day: u8) -> i32 {
    let target = year.day_dir(day);
    if target.exists() {
        eprintln!("aa: {} already exists", target.display());
        return 1;
    }
    let subst = Subst {
        day,
        year: year.year,
    };
    let template_cfg = match &year.config.template {
        Some(t) => t,
        None => {
            eprintln!("aa: this year has no template configured");
            return 2;
        }
    };
    let template_dir = year.root.join(&template_cfg.dir);
    if let Err(e) = copy_template(&template_dir, &target, &subst) {
        eprintln!("aa: {e}");
        return 1;
    }
    if let Err(e) = register(year, &subst) {
        eprintln!("aa: {e}");
        return 1;
    }
    let mut download = year.aoc_cmd(day);
    download
        .arg("download")
        .arg("-I")
        .arg("-i")
        .arg(format!("day-{:02}/input.in", day));
    match download.current_dir(&year.root).status() {
        Ok(s) if s.success() => {}
        _ => eprintln!(
            "aa: input download failed, continuing (run `aoc -y {} -d {day} download -I -i day-{:02}/input.in` later)",
            year.year, day
        ),
    }
    submit::read(year, day)
}

fn copy_template(src: &Path, dst: &Path, subst: &Subst) -> Result<(), String> {
    if !src.is_dir() {
        return Err(format!("template directory {} not found", src.display()));
    }
    copy_dir(src, dst, subst)
}

fn copy_dir(src: &Path, dst: &Path, subst: &Subst) -> Result<(), String> {
    fs::create_dir_all(dst).map_err(|e| format!("cannot create {}: {e}", dst.display()))?;
    for entry in fs::read_dir(src).map_err(|e| format!("cannot read {}: {e}", src.display()))? {
        let entry = entry.map_err(|e| e.to_string())?;
        let name = subst.apply(&entry.file_name().to_string_lossy());
        let child_dst = dst.join(&name);
        let path = entry.path();
        if path.is_dir() {
            copy_dir(&path, &child_dst, subst)?;
        } else {
            let contents = fs::read_to_string(&path)
                .map_err(|e| format!("cannot read {}: {e}", path.display()))?;
            fs::write(&child_dst, subst.apply(&contents))
                .map_err(|e| format!("cannot write {}: {e}", child_dst.display()))?;
        }
    }
    Ok(())
}

fn register(year: &Year, subst: &Subst) -> Result<(), String> {
    let reg = match &year.config.register {
        Some(r) => r,
        None => return Ok(()),
    };
    let file = year.root.join(&reg.file);
    let text =
        fs::read_to_string(&file).map_err(|e| format!("cannot read {}: {e}", file.display()))?;
    let anchor = &reg.anchor;
    let pattern = subst.apply(&reg.pattern);
    let (pos, _) = text
        .match_indices(anchor)
        .next()
        .ok_or_else(|| format!("anchor not found in {}: {:?}", file.display(), anchor))?;
    let line_start = text[..pos]
        .rfind('\n')
        .map(|i| i + 1)
        .ok_or_else(|| format!("anchor is the first line of {}", file.display()))?;
    let mut out = String::with_capacity(text.len() + pattern.len());
    out.push_str(&text[..line_start]);
    out.push_str(&pattern);
    if !pattern.ends_with('\n') {
        out.push('\n');
    }
    out.push_str(&text[line_start..]);
    fs::write(&file, out).map_err(|e| format!("cannot write {}: {e}", file.display()))?;
    Ok(())
}
