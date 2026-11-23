mod config;
mod new;
mod run;
mod submit;

use clap::{Parser, Subcommand};

#[derive(Parser)]
#[command(name = "aa", about = "Advent of Code meta CLI")]
struct Cli {
    #[arg(long, global = true)]
    day: Option<u8>,

    #[command(subcommand)]
    command: Cmd,
}

#[derive(Subcommand)]
enum Cmd {
    /// Scaffold a new day
    #[command(alias = "n")]
    New { day: u8 },
    /// Run the solution
    #[command(alias = "r")]
    Run {
        part: Option<u8>,
        #[arg(long)]
        test: bool,
        #[arg(long)]
        unit: bool,
        #[arg(long)]
        submit: bool,
    },
    #[command(name = "rt", hide = true)]
    RunTest { part: Option<u8> },
    #[command(name = "ru", hide = true)]
    RunUnit,
    #[command(name = "rs", hide = true)]
    RunSubmit { part: Option<u8> },
    /// Submit an answer
    #[command(alias = "s")]
    Submit { part: u8, answer: String },
    /// Print the puzzle
    Read,
}

fn main() {
    std::process::exit(real_main());
}

fn real_main() -> i32 {
    let cli = Cli::parse();
    let year = match config::find_year() {
        Ok(y) => y,
        Err(e) => {
            eprintln!("aa: {e}");
            return 2;
        }
    };
    match cli.command {
        Cmd::New { day } => {
            if !(1..=25).contains(&day) {
                eprintln!("aa: day {day} is outside 1..=25");
                return 2;
            }
            new::new(&year, day)
        }
        Cmd::Run {
            part,
            test,
            unit,
            submit,
        } => {
            let day = match config::resolve_day(&year, cli.day) {
                Ok(d) => d,
                Err(e) => {
                    eprintln!("aa: {e}");
                    return 2;
                }
            };
            let subst = config::Subst {
                day,
                year: year.year,
            };
            let cfgs = &year.config.run;
            let part = match part {
                Some(p) => p,
                None => run::detect_part(&year, day),
            };
            if submit {
                if part_arg_missing(&cli) {
                    return 2;
                }
                return match run::capture(&cfgs.real, &subst, &year.root, Some(part)) {
                    Ok(answer) => submit::submit(&year, day, part, &answer),
                    Err(code) => code,
                };
            }
            let cfg = if unit {
                &cfgs.unit
            } else if test {
                &cfgs.test
            } else {
                &cfgs.real
            };
            run::exec(cfg, &subst, &year.root, Some(part))
        }
        Cmd::RunTest { part } => {
            let day = match config::resolve_day(&year, cli.day) {
                Ok(d) => d,
                Err(e) => {
                    eprintln!("aa: {e}");
                    return 2;
                }
            };
            let subst = config::Subst {
                day,
                year: year.year,
            };
            let part = part.unwrap_or_else(|| run::detect_part(&year, day));
            run::exec(&year.config.run.test, &subst, &year.root, Some(part))
        }
        Cmd::RunUnit => {
            let day = match config::resolve_day(&year, cli.day) {
                Ok(d) => d,
                Err(e) => {
                    eprintln!("aa: {e}");
                    return 2;
                }
            };
            let subst = config::Subst {
                day,
                year: year.year,
            };
            run::exec(&year.config.run.unit, &subst, &year.root, None)
        }
        Cmd::RunSubmit { part } => {
            let day = match config::resolve_day(&year, cli.day) {
                Ok(d) => d,
                Err(e) => {
                    eprintln!("aa: {e}");
                    return 2;
                }
            };
            let subst = config::Subst {
                day,
                year: year.year,
            };
            let part = part.unwrap_or_else(|| run::detect_part(&year, day));
            match run::capture(&year.config.run.real, &subst, &year.root, Some(part)) {
                Ok(answer) => submit::submit(&year, day, part, &answer),
                Err(code) => code,
            }
        }
        Cmd::Submit { part, answer } => {
            let day = match config::resolve_day(&year, cli.day) {
                Ok(d) => d,
                Err(e) => {
                    eprintln!("aa: {e}");
                    return 2;
                }
            };
            submit::submit(&year, day, part, &answer)
        }
        Cmd::Read => {
            let day = match config::resolve_day(&year, cli.day) {
                Ok(d) => d,
                Err(e) => {
                    eprintln!("aa: {e}");
                    return 2;
                }
            };
            submit::read(&year, day)
        }
    }
}

fn part_arg_missing(_cli: &Cli) -> bool {
    false
}
