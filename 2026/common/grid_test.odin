package common

import "core:testing"

// Small ASCII grid used by most tests:
//
//	abc
//	def
//	ghi
demo_grid :: proc() -> [][]u8 {
	return lines_to_grid([]string{"abc", "def", "ghi"})
}

free_grid :: proc(g: [][]$T) {
	for y in 0 ..< len(g) {
		delete(g[y])
	}
	delete(g)
}

is_z :: proc(p: Point, v: u8) -> bool { return v == 'z' }
is_z_char :: proc(v: u8) -> bool { return v == 'z' }
is_i :: proc(p: Point, v: u8) -> bool { return v == 'i' }
is_a_or_d :: proc(p: Point, v: u8) -> bool { return v == 'a' || v == 'd' }
nothing_blocks :: proc(v: u8) -> bool { return false }
is_b :: proc(v: u8) -> bool { return v == 'b' }
is_c :: proc(v: u8) -> bool { return v == 'c' }

window_origins: [dynamic]Point
window_widths: [dynamic]int

collect_window :: proc(origin: Point, win: [][]u8) {
	append(&window_origins, origin)
	append(&window_widths, len(win[0]))
}

@(test)
point_ops :: proc(t: ^testing.T) {
	a := Point{1, 2}
	b := Point{3, -1}
	testing.expect_value(t, point_add(a, b), Point{4, 1})
	testing.expect_value(t, point_sub(a, b), Point{-2, 3})
	testing.expect_value(t, a == Point{1, 2}, true)
	testing.expect_value(t, a == b, false)
	testing.expect_value(t, point_manhattan(a, b), 5)

	// y grows down: facing right, a left turn faces up.
	right := Point{1, 0}
	testing.expect_value(t, dir_turn_left(right), Point{0, -1})
	testing.expect_value(t, dir_turn_right(right), Point{0, 1})
	testing.expect_value(t, dir_turn_left(Point{0, -1}), Point{-1, 0})

	// DIRS4 order: up, down, left, right.
	want := [4]Point{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}
	chars := [4]u8{'U', 'D', 'L', 'R'}
	for i in 0 ..< 4 {
		dirs4 := DIRS4
		testing.expect_value(t, dirs4[i], want[i])
		p, ok := dir_from_char(chars[i])
		testing.expect_value(t, ok, true)
		testing.expect_value(t, p, want[i])
	}
	// Lowercase is accepted too.
	p, ok := dir_from_char('d')
	testing.expect_value(t, ok, true)
	testing.expect_value(t, p, Point{0, 1})
	_, ok = dir_from_char('X')
	testing.expect_value(t, ok, false)
}

@(test)
grid_reading :: proc(t: ^testing.T) {
	r := reader_from_string("abc\r\ndef\nghi\n")
	g := read_grid(&r)
	defer free_grid(g)
	testing.expect_value(t, len(g), 3)
	testing.expect_value(t, len(g[0]), 3)
	testing.expect_value(t, string(g[1]), "def")

	g2 := lines_to_grid([]string{"123", "456"})
	defer free_grid(g2)
	testing.expect_value(t, string(g2[1]), "456")

	r2 := reader_from_string("12\n34\n")
	gm := read_grid_map(&r2, int, digit_of)
	defer free_grid(gm)
	testing.expect_value(t, gm[1][0], 3)
}

digit_of :: proc(c: u8) -> int { return int(c - '0') }

@(test)
grid_access :: proc(t: ^testing.T) {
	g := demo_grid()
	defer free_grid(g)

	testing.expect_value(t, grid_get(g, {1, 1}), 'e')
	testing.expect_value(t, grid_in_bounds(g, {0, 0}), true)
	testing.expect_value(t, grid_in_bounds(g, {3, 0}), false)
	testing.expect_value(t, grid_in_bounds(g, {0, -1}), false)
	testing.expect_value(t, grid_get_or(g, {9, 9}, '.'), '.')
	testing.expect_value(t, grid_get_or(g, {0, 0}, '.'), 'a')

	// Wrapping lookups stay inside the grid for any offset.
	testing.expect_value(t, grid_wrapping_get(g, {3, 0}), 'a')
	testing.expect_value(t, grid_wrapping_get(g, {-1, 0}), 'c')
	testing.expect_value(t, grid_wrapping_get(g, {0, -1}), 'g')

	grid_set(g, {1, 1}, 'E')
	testing.expect_value(t, grid_get(g, {1, 1}), 'E')
}

@(test)
grid_find :: proc(t: ^testing.T) {
	g := demo_grid()
	defer free_grid(g)

	found := grid_find_all(g, 'a')
	defer delete(found)
	testing.expect_value(t, len(found), 1)
	testing.expect_value(t, found[0], Point{0, 0})

	p, ok := grid_find_first(g, is_i)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, p, Point{2, 2})
	_, ok = grid_find_first(g, is_z)
	testing.expect_value(t, ok, false)

	n := grid_count_if(g, is_a_or_d)
	testing.expect_value(t, n, 2)
}

@(test)
grid_neighbor_sets :: proc(t: ^testing.T) {
	nb := grid_neighbors({0, 0}, 3, 3)
	defer delete(nb)
	testing.expect_value(t, len(nb), 2) // right and down only

	nb8 := grid_neighbors({1, 1}, 3, 3, diagonal = true)
	defer delete(nb8)
	testing.expect_value(t, len(nb8), 8)

	// Torus wrap: the corner still has all four neighbors.
	nbw := grid_neighbors({0, 0}, 3, 3, wrap = true)
	defer delete(nbw)
	testing.expect_value(t, len(nbw), 4)
}

@(test)
grid_walking :: proc(t: ^testing.T) {
	g := demo_grid()
	defer free_grid(g)

	ray := grid_ray_cells(g, {2, 0}, {0, 1})
	defer delete(ray)
	testing.expect_value(t, len(ray), 2)
	testing.expect_value(t, ray[1], Point{2, 2})

	p, ok := grid_ray_find(g, {0, 0}, {1, 0}, is_c)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, p, Point{2, 0})
	_, ok = grid_ray_find(g, {0, 0}, {0, 1}, is_z_char)
	testing.expect_value(t, ok, false)

	testing.expect_value(t, grid_line_of_sight(g, {0, 0}, {2, 2}, nothing_blocks), true)
	testing.expect_value(t, grid_line_of_sight(g, {0, 0}, {2, 0}, is_b), false)
	testing.expect_value(t, grid_line_of_sight(g, {0, 0}, {1, 2}, nothing_blocks), false) // not a straight line
}

@(test)
grid_word_search :: proc(t: ^testing.T) {
	g := lines_to_grid([]string{
		"XMAS",
		"M...",
		"A...",
		"S...",
	})
	defer free_grid(g)

	testing.expect_value(t, grid_word_at(g, {0, 0}, "XMAS", {1, 0}), true)
	testing.expect_value(t, grid_word_at(g, {1, 0}, "XMAS", {0, 1}), false)

	dirs := []Point{{1, 0}, {0, 1}}
	testing.expect_value(t, grid_count_word(g, "XMAS", dirs), 2)
}

@(test)
grid_window_scan :: proc(t: ^testing.T) {
	g := demo_grid()
	defer free_grid(g)

	// Odin proc literals cannot capture locals, so the callback writes to globals.
	clear(&window_origins)
	defer {
		clear(&window_origins)
		clear(&window_widths)
		delete(window_origins)
		delete(window_widths)
	}
	grid_windows(g, 2, collect_window)
	testing.expect_value(t, len(window_origins), 4)
	testing.expect_value(t, window_origins[0], Point{0, 0})
	testing.expect_value(t, window_origins[3], Point{1, 1})
	testing.expect_value(t, window_widths[0], 2)
}

@(test)
grid_transforms :: proc(t: ^testing.T) {
	g := lines_to_grid([]string{"12", "34"})
	defer free_grid(g)

	rot := grid_rotate_90(g)
	defer free_grid(rot)
	testing.expect_value(t, string(rot[0]), "31")
	testing.expect_value(t, string(rot[1]), "42")

	fh := grid_flip_h(g)
	defer free_grid(fh)
	testing.expect_value(t, string(fh[0]), "21")

	fv := grid_flip_v(g)
	defer free_grid(fv)
	testing.expect_value(t, string(fv[0]), "34")

	cropped := grid_crop(g, 0, 0, 0, 0)
	defer free_grid(cropped)
	testing.expect_value(t, len(cropped), 1)
	testing.expect_value(t, string(cropped[0]), "1")

	ins := grid_insert_row(g, 1, []u8{'x', 'x'})
	defer free_grid(ins)
	testing.expect_value(t, len(ins), 3)
	testing.expect_value(t, string(ins[1]), "xx")
	testing.expect_value(t, string(ins[2]), "34")

	insc := grid_insert_col(g, 1, []u8{'x', 'y'})
	defer free_grid(insc)
	testing.expect_value(t, string(insc[0]), "1x2")
	testing.expect_value(t, string(insc[1]), "3y4")

	row := grid_row(g, 1)
	defer delete(row)
	testing.expect_value(t, string(row), "34")

	col := grid_col(g, 0)
	defer delete(col)
	testing.expect_value(t, string(col), "13")
}

@(test)
sparse_grid_usage :: proc(t: ^testing.T) {
	sg := Sparse_Grid(int){}
	defer delete(sg.cells)

	sparse_set(&sg, {1, 1}, 5)
	sparse_set(&sg, {-3, 7}, 42)
	testing.expect_value(t, sparse_get(&sg, {1, 1}, 0), 5)
	testing.expect_value(t, sparse_get(&sg, {0, 0}, 0), 0)
	testing.expect_value(t, sparse_get(&sg, {-3, 7}, 0), 42)
	testing.expect_value(t, len(sg.cells), 2)
}
