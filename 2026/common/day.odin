package common

import "core:fmt"
import "core:os"

run_app :: proc(
	name: string,
	part_1: proc(_: ^Reader) -> string,
	part_2: proc(_: ^Reader) -> string,
) {
	is_test := false
	run_part_2 := false
	for a in os.args[1:] {
		switch a {
		case "-t":
			is_test = true
		case "p2":
			run_part_2 = true
		}
	}

	input_file := "input.in" if !is_test else "test.in"
	if !os.exists(input_file) {
		fmt.eprintfln("Input file not found: %s", input_file)
		return
	}
	data, err := os.read_entire_file_from_path(input_file, context.allocator)
	if err != nil {
		fmt.eprintfln("Failed to read input file: %s", input_file)
		return
	}

	r := Reader {
		data = data,
	}
	result := part_2(&r) if run_part_2 else part_1(&r)
	fmt.printfln("Result: %s", result)
}
