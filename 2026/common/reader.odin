package common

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
