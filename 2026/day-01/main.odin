package main

import "core:fmt"
import "../common"

Entry :: struct {
	id:    int,
	count: int,
}

solve :: proc(r: ^common.Reader, least: bool) -> string {
	counts := make(map[int]int)
	defer delete(counts)

	for {
		id, ok := common.next_int(r)
		if !ok {
			break
		}
		counts[id] += 1
	}

	val := max(int) if least else 0
	top := [3]Entry{{count = val}, {count = val}, {count = val}}

	for id, count in counts {
		entry := Entry{id, count}
		better :: proc(a, b: int, least: bool) -> bool {
			return a < b if least else a > b
		}
		if better(count, top[0].count, least) {
			top = {entry, top[0], top[1]}
		} else if better(count, top[1].count, least) {
			top = {top[0], entry, top[1]}
		} else if better(count, top[2].count, least) {
			top = {top[0], top[1], entry}
		}
	}

	product := top[0].id * top[1].id * top[2].id
	return fmt.aprintf("%d", product)
}

part_1 :: proc(r: ^common.Reader) -> string {
	return solve(r, false)
}

part_2 :: proc(r: ^common.Reader) -> string {
	return solve(r, true)
}

main :: proc() {
	common.run_app("Day 1", part_1, part_2)
}
