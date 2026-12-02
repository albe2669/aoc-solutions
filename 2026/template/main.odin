package main

import "../common"

part_1 :: proc(r: ^common.Reader) -> string {
	return "implement"
}

part_2 :: proc(r: ^common.Reader) -> string {
	return "implement"
}

main :: proc() {
	common.run_app("Day {{day}}", part_1, part_2)
}
