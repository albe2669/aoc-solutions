# Advent of Code solutions
This repository contains my solutions to the Advent of Code problems.
The problems will be ordered in folders labelled day-x

| Year | Language | Stars |
| ----- | -------- | ----- |
| 2015 | V | 50 |
| 2016 | Kotlin | 4 | 
| 2017 | ? | 0 | 
| 2018 | ? | 0 | 
| 2019 | ? | 0 | 
| 2020 | Rust | 8 | 
| 2021 | ? | 0 | 
| 2022 | Rust | 27 |
| 2023 | Cobol | 1 |
| 2024 | Clojure | 50 |
| 2025 | See below | 2 |
| 2026 | Odin | TBD |

## About 2025
This year i plan to use a different language for each day. As this year only has 12 days, part 1 and 2 will be in different languages.

Languages i am vaguely familiar with that i plan to use this year:

- [ ] Assembly
- [ ] Arduino
- [ ] Bash/Fish
- [ ] C
- [ ] C#
- [ ] C++
- [ ] Clojure
- [x] Cobol
- [ ] D
- [ ] Erlang
- [ ] F#
- [ ] Go
- [ ] Java
- [ ] JavaScript/TypeScript
- [ ] Kotlin
- [ ] Lua
- [ ] Nix (If possible)
- [ ] Powershell
- [ ] Python
- [ ] R
- [ ] Rust
- [ ] Scala
- [ ] SQL
- [ ] V

Languages i have never used, or completely forgotten, that i might try to use:

- [ ] Haskell
- [ ] linefeed?
- [ ] Maple
- [ ] Odin
- [ ] VBA
- [ ] Zig
- [ ] Swift
- [ ] Julia

The greatest challenge will be to get the development environments set up for each language and selecting problems that are feasible to solve in the languages i am less familiar with.

## Meta CLI (`aa`)

`aa` gives every year the same commands. It is a thin runner: all year-specific knowledge lives in `<year>/.year.yml`.

Install:

```
cargo install --path cli
```

Usage (run from anywhere inside a year, ideally a `day-NN` directory):

| Command | Effect |
| ------- | ------ |
| `aa new <day>` (`n`) | Scaffold the day from the template, register it, download the input, print the puzzle |
| `aa run [<part>]` (`r`) | Run the real input. Part defaults to the next unsolved part |
| `aa run --test` (`rt`) | Run `test.in` |
| `aa run --unit` (`ru`) | Run the unit tests |
| `aa run --submit <part>` (`rs <part>`) | Run, then submit the last output line. Part is required |
| `aa submit <part> <answer>` (`s`) | Submit an answer. On success, print the puzzle again |
| `aa read` | Print the puzzle |

`--day <n>` overrides the day when the working directory is the year root.

### `.year.yml`

Each year directory has a `.year.yml` file:

```yaml
year: 2016
template:
  dir: template/day-XX        # relative to the year root
register:                      # optional
  file: src/Main.kt
  pattern: "      \"{{day_padded}}\" -> { Day{{day_padded}}() }\n\n"
  anchor: "      else -> {"    # pattern lines go directly above the first anchor occurrence
run:
  real: { command: "./gradlew", args: ["--offline", "--quiet", "run", "--args={{day_padded}} p1"], cwd: "." }
  test: { command: "./gradlew", args: ["--offline", "--quiet", "run", "--args={{day_padded}} p1 --test"], cwd: "." }
  unit: { command: "./gradlew", args: ["--offline", "test", "--tests", "Day{{day_padded}}Test"], cwd: "." }
```

Placeholders, replaced by simple string substitution in every config value, template file name, and template file content:

- `{{day}}`: the day number, unpadded (`10`)
- `{{day_padded}}`: the day number, zero padded (`10` → `10`, `1` → `01`)
- `{{day_dir}}`: the day directory (`day-10`)
- `{{year}}`: the year

### Adding a new language year

1. Create `<year>/.year.yml` with `template`, `run` commands, and optionally `register`.
2. Create the template directory. Use `{{day}}`/`{{day_padded}}` tokens in file names and contents.
3. `aa new 1` from the year root.

### Adding a new day

1. `cd <year>/` and run `aa new <day>`.
2. `cd day-<NN>` and solve. `aa r` runs, `aa rs <part>` submits.
