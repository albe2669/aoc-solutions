package common

import "core:fmt"

Point :: struct {
	x, y: int,
}

DIRS4 :: [4]Point{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}
DIRS8 :: [8]Point{{0, -1}, {0, 1}, {-1, 0}, {1, 0}, {-1, -1}, {-1, 1}, {1, -1}, {1, 1}}

// Odin has no operator overloading; == and != are native for structs.
point_add :: proc(a, b: Point) -> Point {return {a.x + b.x, a.y + b.y}}
point_sub :: proc(a, b: Point) -> Point {return {a.x - b.x, a.y - b.y}}

point_manhattan :: proc(a, b: Point) -> int {
	return abs(a.x - b.x) + abs(a.y - b.y)
}

// Screen coordinates: y grows down, so a left turn is counter-clockwise.
dir_turn_left :: proc(d: Point) -> Point {return {d.y, -d.x}}
dir_turn_right :: proc(d: Point) -> Point {return {-d.y, d.x}}

dir_from_char :: proc(c: u8) -> (Point, bool) {
	switch c {
	case 'U', 'u':
		return {0, -1}, true
	case 'D', 'd':
		return {0, 1}, true
	case 'L', 'l':
		return {-1, 0}, true
	case 'R', 'r':
		return {1, 0}, true
	}
	return {}, false
}

read_grid :: proc(r: ^Reader) -> [][]u8 {
	lines := all_lines(r)
	defer delete(lines)
	return lines_to_grid(lines)
}

read_grid_map :: proc(r: ^Reader, $T: typeid, f: proc(_: u8) -> T) -> [][]T {
	lines := all_lines(r)
	defer delete(lines)
	out := make([][]T, len(lines))
	for y in 0 ..< len(lines) {
		line := lines[y]
		row := make([]T, len(line))
		for x in 0 ..< len(line) {
			row[x] = f(line[x])
		}
		out[y] = row
	}
	return out
}

lines_to_grid :: proc(lines: []string) -> [][]u8 {
	out := make([][]u8, len(lines))
	for y in 0 ..< len(lines) {
		line := lines[y]
		row := make([]u8, len(line))
		copy(row, line)
		out[y] = row
	}
	return out
}

grid_in_bounds :: proc(g: [][]$T, p: Point) -> bool {
	if len(g) == 0 || p.y < 0 || p.y >= len(g) {
		return false
	}
	return p.x >= 0 && p.x < len(g[p.y])
}

grid_get :: proc(g: [][]$T, p: Point) -> T {
	return g[p.y][p.x]
}

grid_get_or :: proc(g: [][]$T, p: Point, def: T) -> T {
	if !grid_in_bounds(g, p) {
		return def
	}
	return g[p.y][p.x]
}

grid_wrapping_get :: proc(g: [][]$T, p: Point) -> T {
	// Odin % keeps the sign of the dividend, so adjust twice for negatives.
	y := (p.y % len(g) + len(g)) % len(g)
	w := len(g[0])
	x := (p.x % w + w) % w
	return g[y][x]
}

grid_set :: proc(g: [][]$T, p: Point, v: T) {
	g[p.y][p.x] = v
}

grid_find_all :: proc(g: [][]$T, value: T) -> [dynamic]Point {
	out: [dynamic]Point
	for y in 0 ..< len(g) {
		for x in 0 ..< len(g[y]) {
			if g[y][x] == value {
				append(&out, {x, y})
			}
		}
	}
	return out
}

grid_find_first :: proc(g: [][]$T, pred: proc(_: Point, _: T) -> bool) -> (Point, bool) {
	for y in 0 ..< len(g) {
		for x in 0 ..< len(g[y]) {
			if pred({x, y}, g[y][x]) {
				return {x, y}, true
			}
		}
	}
	return {}, false
}

grid_count_if :: proc(g: [][]$T, pred: proc(_: Point, _: T) -> bool) -> int {
	count := 0
	for y in 0 ..< len(g) {
		for x in 0 ..< len(g[y]) {
			if pred({x, y}, g[y][x]) {
				count += 1
			}
		}
	}
	return count
}

grid_neighbors :: proc(p: Point, w, h: int, diagonal := false, wrap := false) -> [dynamic]Point {
	out: [dynamic]Point
	dirs4 := DIRS4
	dirs8 := DIRS8
	ndirs := 4 if !diagonal else len(DIRS8)
	for i in 0 ..< ndirs {
		d := dirs8[i] if diagonal else dirs4[i]
		q := point_add(p, d)
		if wrap {
			q = {(q.x % w + w) % w, (q.y % h + h) % h}
			append(&out, q)
		} else if q.x >= 0 && q.x < w && q.y >= 0 && q.y < h {
			append(&out, q)
		}
	}
	return out
}

grid_ray_cells :: proc(g: [][]$T, from, dir: Point) -> [dynamic]Point {
	out: [dynamic]Point
	q := point_add(from, dir)
	for grid_in_bounds(g, q) {
		append(&out, q)
		q = point_add(q, dir)
	}
	return out
}

grid_ray_find :: proc(g: [][]$T, from, dir: Point, match: proc(_: T) -> bool) -> (Point, bool) {
	q := point_add(from, dir)
	for grid_in_bounds(g, q) {
		if match(g[q.y][q.x]) {
			return q, true
		}
		q = point_add(q, dir)
	}
	return {}, false
}

grid_line_of_sight :: proc(g: [][]$T, a, b: Point, blocked: proc(_: T) -> bool) -> bool {
	d := point_sub(b, a)
	dx, dy := abs(d.x), abs(d.y)
	if (dx != 0 && dy != 0 && dx != dy) || (dx == 0 && dy == 0) {
		return false
	}
	steps := max(dx, dy)
	step := Point{1 if d.x > 0 else -1 if d.x < 0 else 0, 1 if d.y > 0 else -1 if d.y < 0 else 0}
	for i in 1 ..< steps {
		p := point_add(a, {step.x * i, step.y * i})
		if blocked(g[p.y][p.x]) {
			return false
		}
	}
	return true
}

grid_word_at :: proc(g: [][]$T, p: Point, word: string, d: Point) -> bool {
	q := p
	for c in word {
		if !grid_in_bounds(g, q) || g[q.y][q.x] != u8(c) {
			return false
		}
		q = point_add(q, d)
	}
	return true
}

grid_count_word :: proc(g: [][]$T, word: string, dirs: []Point) -> int {
	count := 0
	for y in 0 ..< len(g) {
		for x in 0 ..< len(g[y]) {
			for d in dirs {
				if grid_word_at(g, {x, y}, word, d) {
					count += 1
				}
			}
		}
	}
	return count
}

grid_windows :: proc(g: [][]$T, k: int, f: proc(origin: Point, win: [][]T)) {
	for y in 0 ..= len(g) - k {
		for x in 0 ..= len(g[0]) - k {
			win := make([][]T, k)
			for i in 0 ..< k {
				win[i] = g[y + i][x:x + k]
			}
			f({x, y}, win)
			delete(win)
		}
	}
}

grid_rotate_90 :: proc(g: [][]$T) -> [][]T {
	h := len(g)
	if h == 0 {
		return make([][]T, 0)
	}
	w := len(g[0])
	out := make([][]T, w)
	for x in 0 ..< w {
		row := make([]T, h)
		for y in 0 ..< h {
			row[h - 1 - y] = g[y][x]
		}
		out[x] = row
	}
	return out
}

grid_flip_h :: proc(g: [][]$T) -> [][]T {
	out := make([][]T, len(g))
	for y in 0 ..< len(g) {
		row := g[y]
		n := make([]T, len(row))
		for x in 0 ..< len(row) {
			n[len(row) - 1 - x] = row[x]
		}
		out[y] = n
	}
	return out
}

grid_flip_v :: proc(g: [][]$T) -> [][]T {
	out := make([][]T, len(g))
	for y in 0 ..< len(g) {
		n := make([]T, len(g[y]))
		copy(n, g[y])
		out[len(g) - 1 - y] = n
	}
	return out
}

grid_crop :: proc(g: [][]$T, x0, y0, x1, y1: int) -> [][]T {
	out := make([][]T, y1 - y0 + 1)
	for y in y0 ..= y1 {
		row := make([]T, x1 - x0 + 1)
		copy(row, g[y][x0:x1 + 1])
		out[y - y0] = row
	}
	return out
}

grid_insert_row :: proc(g: [][]$T, y: int, row: []T) -> [][]T {
	out := make([][]T, len(g) + 1)
	for i in 0 ..< len(g) {
		dest := i if i < y else i + 1
		n := make([]T, len(g[i]))
		copy(n, g[i])
		out[dest] = n
	}
	n := make([]T, len(row))
	copy(n, row)
	out[y] = n
	return out
}

grid_insert_col :: proc(g: [][]$T, x: int, col: []T) -> [][]T {
	out := make([][]T, len(g))
	for y in 0 ..< len(g) {
		row := g[y]
		n := make([]T, len(row) + 1)
		copy(n, row[:x])
		copy(n[x + 1:], row[x:])
		n[x] = col[y]
		out[y] = n
	}
	return out
}

grid_row :: proc(g: [][]$T, y: int) -> []T {
	out := make([]T, len(g[y]))
	copy(out, g[y])
	return out
}

grid_col :: proc(g: [][]$T, x: int) -> []T {
	out := make([]T, len(g))
	for y in 0 ..< len(g) {
		out[y] = g[y][x]
	}
	return out
}

grid_print :: proc(g: [][]u8) {
	for row in g {
		fmt.println(string(row))
	}
}

Sparse_Grid :: struct($T: typeid) {
	cells: map[Point]T,
}

sparse_get :: proc(sg: ^Sparse_Grid($T), p: Point, def: T) -> T {
	return sg.cells[p] if p in sg.cells else def
}

sparse_set :: proc(sg: ^Sparse_Grid($T), p: Point, v: T) {
	sg.cells[p] = v
}
