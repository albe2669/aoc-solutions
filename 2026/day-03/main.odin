package main

import "core:fmt"
import "core:strings"
import "../common"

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
  for x in 0..<length {
    for y1 in 0..<length {
      if !grid[y1][x] {
        continue
      }

      for y2 in y1+1..<length {
        if !grid[y2][x] {
          continue
        }

        d := y2 - y1
        if x + d < length && grid[y2][x + d] && grid[y1][x + d] {
          total += 1
        }
      }
    }
  }

  return fmt.aprintf("%d", total)
}

Point :: struct {x, y: int}

is_tree :: proc(grid: [][]bool, p: Point) -> bool {
  if p.x < 0 || p.x >= len(grid[0]) || p.y < 0 || p.y >= len(grid) {
    return false
  }

  return grid[p.y][p.x]
}

part_2 :: proc(r: ^common.Reader) -> string {
  defer free_all()
  lines := strings.split(common.all_string(r), "\n")
  length := len(lines[0])

  grid := make([][]bool, len(lines))
  points := make([dynamic]Point)

  for line, i in lines {
    grid[i] = make([]bool, length)
    for c, j in line {
      if c == '#' {
        grid[i][j] = true
        append(&points, Point{j, i})
      }
    }
  }

  squares := 0
  for i in 0..<len(points) {
    for j in i+1..<len(points) {
      a, b := points[i], points[j]

      dx := b.x - a.x
      dy := b.y - a.y
      if (a.x + b.x + a.y + b.y) % 2 != 0 {
          continue
      }
      c := Point{(a.x + b.x + dy) / 2, (a.y + b.y - dx) / 2}
      d := Point{(a.x + b.x - dy) / 2, (a.y + b.y + dx) / 2}

      if is_tree(grid, c) && is_tree(grid, d) {
        squares += 1
      }
    }
  }

  return fmt.aprintf("%d", squares / 2)
}

main :: proc() {
	common.run_app("Day 3", part_1, part_2)
}
