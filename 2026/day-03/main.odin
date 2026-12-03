package main

import "../common"
import "core:fmt"

part_1 :: proc(r: ^common.Reader) -> string {
	defer free_all()
	grid := common.read_grid_map(r, bool, proc(c: u8) -> bool {return c == '#'})
	h := len(grid)

	total := 0
	for x in 0 ..< len(grid[0]) {
		for y1 in 0 ..< h {
			if !grid[y1][x] {
				continue
			}

			for y2 in y1 + 1 ..< h {
				if !grid[y2][x] {
					continue
				}

				d := y2 - y1
				if common.grid_get_or(grid, {x + d, y2}, false) &&
				   common.grid_get_or(grid, {x + d, y1}, false) {
					total += 1
				}
			}
		}
	}

	return fmt.aprintf("%d", total)
}

part_2 :: proc(r: ^common.Reader) -> string {
	defer free_all()
	grid := common.read_grid_map(r, bool, proc(c: u8) -> bool {return c == '#'})
	points := common.grid_find_all(grid, true)

	squares := 0
	for i in 0 ..< len(points) {
		for j in i + 1 ..< len(points) {
			a, b := points[i], points[j]

			dx := b.x - a.x
			dy := b.y - a.y
			if (a.x + b.x + a.y + b.y) % 2 != 0 {
				continue
			}
			c := common.Point{(a.x + b.x + dy) / 2, (a.y + b.y - dx) / 2}
			d := common.Point{(a.x + b.x - dy) / 2, (a.y + b.y + dx) / 2}

			if common.grid_get_or(grid, c, false) && common.grid_get_or(grid, d, false) {
				squares += 1
			}
		}
	}

	return fmt.aprintf("%d", squares / 2)
}

main :: proc() {
	common.run_app("Day 3", part_1, part_2)
}
