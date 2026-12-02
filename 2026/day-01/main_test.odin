package main

import "core:testing"
import "../common"

Case :: struct {
	input:    string,
	expected: string,
}

@(test)
part_1_examples :: proc(t: ^testing.T) {
	cases := []Case{
		{"57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n", "186276"},
	}
	for c in cases {
		r := common.reader_from_string(c.input)
		testing.expect_value(t, part_1(&r), c.expected)
	}
}

@(test)
part_2_examples :: proc(t: ^testing.T) {
	cases := []Case{
		{"10\n20\n20\n30\n30\n30\n", "6000"},
	}
	for c in cases {
		r := common.reader_from_string(c.input)
		testing.expect_value(t, part_2(&r), c.expected)
	}
}
