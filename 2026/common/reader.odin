package common

import "core:strconv"
import "core:text/regex"

Reader :: struct {
	data: []u8,
	pos:  int,
}

reader_from_string :: proc(input: string) -> Reader {
	return Reader{data = transmute([]u8)input}
}

next_line :: proc(r: ^Reader) -> (string, bool) {
	if r.pos >= len(r.data) {
		return "", false
	}
	start := r.pos
	for r.pos < len(r.data) && r.data[r.pos] != '\n' {
		r.pos += 1
	}
	line := string(r.data[start:r.pos])
	if len(line) > 0 && line[len(line) - 1] == '\r' {
		line = line[:len(line) - 1]
	}
	r.pos += 1
	return line, true
}

all_string :: proc(r: ^Reader) -> string {
	rest := string(r.data[r.pos:])
	r.pos = len(r.data)
	return rest
}

next_int :: proc(r: ^Reader) -> (int, bool) {
	for r.pos < len(r.data) {
		c := r.data[r.pos]
		next_is_digit :=
			r.pos + 1 < len(r.data) && r.data[r.pos + 1] >= '0' && r.data[r.pos + 1] <= '9'
		if (c >= '0' && c <= '9') || (c == '-' && next_is_digit) {
			break
		}
		r.pos += 1
	}
	if r.pos >= len(r.data) {
		return 0, false
	}
	negative := r.data[r.pos] == '-'
	if negative {
		r.pos += 1
	}
	value := 0
	for r.pos < len(r.data) && r.data[r.pos] >= '0' && r.data[r.pos] <= '9' {
		value = value * 10 + int(r.data[r.pos] - '0')
		r.pos += 1
	}
	return -value if negative else value, true
}

reader_is_space :: proc(c: u8) -> bool {
	return c == ' ' || c == '\t' || c == '\r' || c == '\n'
}

next_token :: proc(r: ^Reader) -> (string, bool) {
	for r.pos < len(r.data) && reader_is_space(r.data[r.pos]) {
		r.pos += 1
	}
	if r.pos >= len(r.data) {
		return "", false
	}
	start := r.pos
	for r.pos < len(r.data) && !reader_is_space(r.data[r.pos]) {
		r.pos += 1
	}
	return string(r.data[start:r.pos]), true
}

next_float :: proc(r: ^Reader) -> (f64, bool) {
	for r.pos < len(r.data) {
		c := r.data[r.pos]
		next_is_digit :=
			r.pos + 1 < len(r.data) && r.data[r.pos + 1] >= '0' && r.data[r.pos + 1] <= '9'
		next_is_point :=
			r.pos + 1 < len(r.data) && r.data[r.pos + 1] == '.' &&
			r.pos + 2 < len(r.data) && r.data[r.pos + 2] >= '0' && r.data[r.pos + 2] <= '9'
		if (c >= '0' && c <= '9') || ((c == '-' || c == '+') && (next_is_digit || next_is_point)) {
			break
		}
		r.pos += 1
	}
	if r.pos >= len(r.data) {
		return 0, false
	}
	start := r.pos
	if r.data[r.pos] == '-' || r.data[r.pos] == '+' {
		r.pos += 1
	}
	for r.pos < len(r.data) && r.data[r.pos] >= '0' && r.data[r.pos] <= '9' {
		r.pos += 1
	}
	if r.pos < len(r.data) && r.data[r.pos] == '.' {
		r.pos += 1
		for r.pos < len(r.data) && r.data[r.pos] >= '0' && r.data[r.pos] <= '9' {
			r.pos += 1
		}
	}
	value, ok := strconv.parse_f64(string(r.data[start:r.pos]))
	if !ok {
		return 0, false
	}
	return value, true
}

all_lines :: proc(r: ^Reader) -> []string {
	out: [dynamic]string
	for {
		line, ok := next_line(r)
		if !ok {
			break
		}
		append(&out, line)
	}
	return out[:]
}

parse_int :: proc(s: string) -> int {
	value, ok := strconv.parse_i64(s)
	assert(ok, "parse_int: not a number")
	return int(value)
}

parse_uint :: proc(s: string) -> int {
	value, ok := strconv.parse_u64(s)
	assert(ok, "parse_uint: not a number")
	return int(value)
}

parse_int_at :: proc(s: string, pos: int) -> (value: int, next_pos: int) {
	assert(pos >= 0 && pos < len(s), "parse_int_at: position out of range")
	i := pos
	neg := s[i] == '-'
	if neg || s[i] == '+' {
		i += 1
	}
	assert(i < len(s) && s[i] >= '0' && s[i] <= '9', "parse_int_at: no digits at position")
	for i < len(s) && s[i] >= '0' && s[i] <= '9' {
		value = value * 10 + int(s[i] - '0')
		i += 1
	}
	if neg {
		value = -value
	}
	return value, i
}

split_parse :: proc(s: string, sep: u8, $T: typeid, parse: proc(string) -> T) -> []T {
	parts: [dynamic]string
	defer delete(parts)
	start := 0
	for i in 0..<len(s) {
		if s[i] == sep {
			append(&parts, s[start:i])
			start = i + 1
		}
	}
	append(&parts, s[start:])
	out := make([]T, len(parts))
	for i in 0..<len(parts) {
		out[i] = parse(parts[i])
	}
	return out
}

split_parse_int :: proc(s: string, sep: u8) -> []int {
	return split_parse(s, sep, int, parse_int)
}

split_parse_float :: proc(s: string, sep: u8) -> []f64 {
	return split_parse(s, sep, f64, parse_float_strict)
}

parse_float_strict :: proc(s: string) -> f64 {
	value, ok := strconv.parse_f64(s)
	assert(ok, "parse_float: not a number")
	return value
}

strip_brackets :: proc(s: string, left, right: u8) -> string {
	if len(s) >= 2 && s[0] == left && s[len(s) - 1] == right {
		return s[1:len(s) - 1]
	}
	return s
}

regex_first :: proc(pattern, s: string) -> (groups: []string, ok: bool) {
	re, err := regex.create(pattern)
	assert(err == nil, "regex_first: bad pattern")
	defer regex.destroy(re)
	capture, matched := regex.match_and_allocate_capture(re, s)
	if !matched {
		regex.destroy_capture(capture)
		return nil, false
	}
	// Capture strings are slices into s; only the arrays are owned by the capture.
	groups = make([]string, len(capture.groups))
	copy(groups, capture.groups)
	regex.destroy_capture(capture)
	return groups, true
}

regex_find_all :: proc(pattern, s: string) -> [dynamic][]string {
	out: [dynamic][]string
	it, err := regex.create_iterator(s, pattern)
	assert(err == nil, "regex_find_all: bad pattern")
	defer regex.destroy_iterator(it)
	for {
		capture, _, matched := regex.match_iterator(&it)
		if !matched {
			break
		}
		groups := make([]string, len(capture.groups))
		copy(groups, capture.groups)
		append(&out, groups)
	}
	return out
}
