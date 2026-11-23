use crate::config::Year;

pub fn read(year: &Year, day: u8) -> i32 {
    let status = year.aoc_cmd(day).arg("read").status();
    match status {
        Ok(s) => s.code().unwrap_or(if s.success() { 0 } else { 1 }),
        Err(e) => {
            eprintln!("aa: cannot run {:?}: {e}", year.config.aoc_cli);
            127
        }
    }
}

pub fn submit(year: &Year, day: u8, part: u8, answer: &str) -> i32 {
    let output = year
        .aoc_cmd(day)
        .arg("submit")
        .arg(part.to_string())
        .arg(answer)
        .output();
    match output {
        Ok(o) => {
            let stdout = String::from_utf8_lossy(&o.stdout);
            eprint!("{}", String::from_utf8_lossy(&o.stderr));
            print!("{stdout}");
            if stdout.contains("That's the right answer") && part == 1 {
                return read(year, day);
            }
            if o.status.success() {
                0
            } else {
                o.status.code().unwrap_or(1)
            }
        }
        Err(e) => {
            eprintln!("aa: cannot run {:?}: {e}", year.config.aoc_cli);
            127
        }
    }
}
