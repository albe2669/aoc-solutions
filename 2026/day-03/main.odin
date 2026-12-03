package main

import "core:fmt"
import "core:strings"
import "../common"

find_squares :: proc(grid: [][]bool, x: int, y: int) -> int {
  count := 0
  // x,y contains a tree. So searh out left and right to check for every square that exists with this tree as the top left corner.
  for s in 1..<min(len(grid) - y, len(grid[0]) - x) {
    if grid[y + s][x] && grid[y][x + s] && grid[y + s][x + s] {
      count += 1
    }
  }

  return count
}

part_1 :: proc(r: ^common.Reader) -> string {
  defer free_all()
  lines := strings.split(common.all_string(r), "\n")
  length := len(lines[0])
  grid := make([][]bool, len(lines))

  for line, i in lines {
    grid[i] = make([]bool, length)
    for c, j in line {
      grid[i][j] = c == '#'
    }
  }

  total := 0
  for row, y in grid {
    for cell, x in row {
      if cell {
        total += find_squares(grid, x, y)
      }
    }
  }

  return fmt.aprintf("%d", total)
}

Point :: struct {x, y: int}
Square :: struct {a, b, c, d: Point}

part_2 :: proc(r: ^common.Reader) -> string {
  defer free_all()
  lines := strings.split(common.all_string(r), "\n")
  length := len(lines[0])
  points := common.Set(Point){items = make(map[Point]bool)}

  for line, y in lines {
    for c, x in line {
      if c == '#' {
        common.set_add(&points, Point{x, y})
      }
    }
  }

  squares := 0
  diagonals := common.combinations(common.set_to_slice(&points), 2)
  for comb in diagonals {
    a := comb[0]
    b := comb[1]

    dx := b.x - a.x
    dy := b.y - a.y
    if (a.x + b.x + a.y + b.y) % 2 != 0 {
        continue
    }
    c := Point{(a.x + b.x + dy) / 2, (a.y + b.y - dx) / 2}
    d := Point{(a.x + b.x - dy) / 2, (a.y + b.y + dx) / 2}

    if common.set_has(&points, c) && common.set_has(&points, d) {
      square := Square{a, b, c, d}
      squares += 1
    }
  }

  return fmt.aprintf("%d", squares / 2)
}

main :: proc() {
	common.run_app("Day 3", part_1, part_2)
}
