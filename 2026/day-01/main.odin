package main

import "core:fmt"
import "../common"

solve :: proc(r: ^common.Reader, least: bool) -> string {
	c := common.Counter(int){}
	defer delete(c.items)

	for {
		id, ok := common.next_int(r)
		if !ok {
			break
		}
		common.counter_add(&c, id)
	}

	top := common.counter_top_k(&c, 3, least)
	defer delete(top)

	product := top[0].key * top[1].key * top[2].key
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
