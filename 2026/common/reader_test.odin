package common

import "core:testing"

@(test)
next_line_cases :: proc(t: ^testing.T) {
	r := reader_from_string("alpha\nbeta\n\ngamma\n")
	expected := []string{"alpha", "beta", "", "gamma"}
	for e in expected {
		line, ok := next_line(&r)
		testing.expect_value(t, ok, true)
		testing.expect_value(t, line, e)
	}
	line, ok := next_line(&r)
	testing.expect_value(t, ok, false)

	// CR stripped, trailing newline gives no extra empty line.
	r2 := reader_from_string("one\r\ntwo\r\n")
	line, ok = next_line(&r2)
	testing.expect_value(t, line, "one")
	line, ok = next_line(&r2)
	testing.expect_value(t, line, "two")
	_, ok = next_line(&r2)
	testing.expect_value(t, ok, false)
}

@(test)
next_int_cases :: proc(t: ^testing.T) {
	r := reader_from_string("42 -7\nx99\n")
	v, ok := next_int(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, v, 42)
	v, ok = next_int(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, v, -7)
	// Skips non-digit junk up to the next digit.
	v, ok = next_int(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, v, 99)
	_, ok = next_int(&r)
	testing.expect_value(t, ok, false)
}

@(test)
all_string_case :: proc(t: ^testing.T) {
	r := reader_from_string("line1\nline2\nrest")
	next_line(&r)
	rest := all_string(&r)
	testing.expect_value(t, rest, "line2\nrest")
}

@(test)
next_token_cases :: proc(t: ^testing.T) {
	r := reader_from_string("  Hello\tworld\n 42 ")
	word, ok := next_token(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, word, "Hello")
	word, ok = next_token(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, word, "world")
	word, ok = next_token(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, word, "42")
	_, ok = next_token(&r)
	testing.expect_value(t, ok, false)
}

@(test)
next_float_cases :: proc(t: ^testing.T) {
	r := reader_from_string("3.5 -2.25\njunk 10\n")
	v, ok := next_float(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, v, 3.5)
	v, ok = next_float(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, v, -2.25)
	v, ok = next_float(&r)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, v, 10.0)
	_, ok = next_float(&r)
	testing.expect_value(t, ok, false)
}

@(test)
all_lines_case :: proc(t: ^testing.T) {
	r := reader_from_string("a\nb\r\nc\n\n")
	lines := all_lines(&r)
	defer delete(lines)
	testing.expect_value(t, len(lines), 4)
	testing.expect_value(t, lines[0], "a")
	testing.expect_value(t, lines[1], "b")
	testing.expect_value(t, lines[2], "c")
	testing.expect_value(t, lines[3], "")
}

@(test)
parse_int_cases :: proc(t: ^testing.T) {
	testing.expect_value(t, parse_int("42"), 42)
	testing.expect_value(t, parse_int("-7"), -7)
	testing.expect_value(t, parse_int("+15"), 15)
	testing.expect_value(t, parse_uint("0"), 0)
	testing.expect_value(t, parse_uint("999"), 999)
}

@(test)
parse_int_at_cases :: proc(t: ^testing.T) {
	v, next := parse_int_at("mul(12,34)", 4)
	testing.expect_value(t, v, 12)
	testing.expect_value(t, next, 6)
	v, next = parse_int_at("x=-100!", 2)
	testing.expect_value(t, v, -100)
	testing.expect_value(t, next, 6)
	v, next = parse_int_at("99", 0)
	testing.expect_value(t, v, 99)
	testing.expect_value(t, next, 2)
}

@(test)
split_parse_cases :: proc(t: ^testing.T) {
	nums := split_parse_int("16,1,2,30", ',')
	defer delete(nums)
	testing.expect_value(t, len(nums), 4)
	testing.expect_value(t, nums[0], 16)
	testing.expect_value(t, nums[3], 30)

	floats := split_parse_float("1.5,2.25,-3", ',')
	defer delete(floats)
	testing.expect_value(t, len(floats), 3)
	testing.expect_value(t, floats[0], 1.5)
	testing.expect_value(t, floats[1], 2.25)
	testing.expect_value(t, floats[2], -3.0)

	words := split_parse("a b c", ' ', string, proc(s: string) -> string { return s })
	defer delete(words)
	testing.expect_value(t, len(words), 3)
	testing.expect_value(t, words[1], "b")
}

@(test)
strip_brackets_cases :: proc(t: ^testing.T) {
	testing.expect_value(t, strip_brackets("[1,2]", '[', ']'), "1,2")
	testing.expect_value(t, strip_brackets("(a)", '(', ')'), "a")
	testing.expect_value(t, strip_brackets("no-brackets", '[', ']'), "no-brackets")
	testing.expect_value(t, strip_brackets("[x", '[', ']'), "[x")
	testing.expect_value(t, strip_brackets("", '(', ')'), "")
	testing.expect_value(t, strip_brackets("()", '(', ')'), "")
}

@(test)
regex_first_case :: proc(t: ^testing.T) {
	groups, ok := regex_first(`\d+`, "no digits here")
	testing.expect_value(t, ok, false)

	groups, ok = regex_first(`(a+)(b+)`, "xx aaabb yy")
	testing.expect_value(t, ok, true)
	testing.expect_value(t, len(groups), 3)
	testing.expect_value(t, groups[0], "aaabb")
	testing.expect_value(t, groups[1], "aaa")
	testing.expect_value(t, groups[2], "bb")
	delete(groups)

	groups, ok = regex_first(`x=(-?\d+)`, "x=42")
	testing.expect_value(t, ok, true)
	testing.expect_value(t, groups[1], "42")
	delete(groups)
}

@(test)
regex_no_groups_case :: proc(t: ^testing.T) {
	// No capture groups: group 0 is the whole match.
	groups, ok := regex_first(`\d+`, "x=42!")
	testing.expect_value(t, ok, true)
	testing.expect_value(t, len(groups), 1)
	testing.expect_value(t, groups[0], "42")
	delete(groups)
}

@(test)
regex_find_all_case :: proc(t: ^testing.T) {
	all := regex_find_all(`(\w+)\((\d+)\)`, "mul(37)don't(2)")
	defer {
		for g in all {
			delete(g)
		}
		delete(all)
	}
	testing.expect_value(t, len(all), 2)
	testing.expect_value(t, len(all[0]), 3)
	testing.expect_value(t, all[0][0], "mul(37)")
	testing.expect_value(t, all[0][1], "mul")
	testing.expect_value(t, all[0][2], "37")
	testing.expect_value(t, all[1][0], "t(2)")
	testing.expect_value(t, all[1][1], "t")
	testing.expect_value(t, all[1][2], "2")

	none := regex_find_all(`zzz`, "abc")
	defer delete(none)
	testing.expect_value(t, len(none), 0)
}
