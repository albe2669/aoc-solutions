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
		{"", "implement"},
	}
	for c in cases {
		r := common.reader_from_string(c.input)
		testing.expect_value(t, part_1(&r), c.expected)
	}
}

@(test)
part_2_examples :: proc(t: ^testing.T) {
	cases := []Case{
		{"", "implement"},
	}
	for c in cases {
		r := common.reader_from_string(c.input)
		testing.expect_value(t, part_2(&r), c.expected)
	}
}
