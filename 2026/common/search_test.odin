package common

import "core:testing"

// Grid for the search tests:
//
//	....
//	.S#.
//	..#G
//	....
//
// The wall column x=2 blocks the direct route; G is reached around it in 5 steps.

search_rows := [4]string{"....", ".S#.", "..#G", "...."}

// 4-way neighbors inside the grid; walls are not enterable.
search_neighbors :: proc(p: Point, out: ^[dynamic]Point) {
	for d in DIRS4 {
		n := point_add(p, d)
		if n.x < 0 || n.y < 0 || n.y >= len(search_rows) || n.x >= len(search_rows[n.y]) {
			continue
		}
		if search_rows[n.y][n.x] == `#`[0] {
			continue
		}
		append(out, n)
	}
}

search_cost_neighbors :: proc(p: Point, out: ^[dynamic]Nbr(Point)) {
	n: [dynamic]Point
	defer delete(n)
	search_neighbors(p, &n)
	for q in n {
		append(out, Nbr(Point){q, 1})
	}
}

search_h_zero :: proc(p: Point) -> int {
	return 0
}

search_h_manhattan :: proc(p: Point) -> int {
	return point_manhattan(p, search_goal_pt)
}

search_goal_pt :: Point{3, 2}

search_is_goal :: proc(p: Point) -> bool {
	return p == search_goal_pt
}

@(test)
search_bfs_matches_astar :: proc(t: ^testing.T) {
	steps, found := bfs(Point, (Point{1, 1}), search_is_goal, search_neighbors)
	testing.expect(t, found)
	testing.expect_value(t, steps, 5)
	dist, found2 := astar(Point, (Point{1, 1}), search_is_goal, search_cost_neighbors, search_h_zero)
	testing.expect(t, found2)
	testing.expect_value(t, dist, 5)
	testing.expect_value(t, steps, dist)
}

@(test)
search_bfs_all_distances :: proc(t: ^testing.T) {
	d := bfs_all(Point, (Point{1, 1}), search_neighbors)
	defer delete(d)
	testing.expect_value(t, len(d), 14) // 16 cells minus 2 walls
	testing.expect_value(t, d[Point{1, 1}], 0)
	testing.expect_value(t, d[Point{3, 2}], 5)
	_, reachable := d[Point{2, 2}]
	testing.expect(t, !reachable) // wall
}

search_start_is_goal :: proc(p: Point) -> bool {
	return p == (Point{1, 1})
}

@(test)
search_bfs_path_start_is_goal :: proc(t: ^testing.T) {
	path, ok := bfs_path(Point, (Point{1, 1}), search_start_is_goal, search_neighbors)
	defer delete(path)
	testing.expect(t, ok)
	testing.expect_value(t, len(path), 1)
	testing.expect_value(t, path[0], (Point{1, 1}))
}

@(test)
search_bfs_path_forward_order :: proc(t: ^testing.T) {
	path, ok := bfs_path(Point, (Point{1, 1}), search_is_goal, search_neighbors)
	defer delete(path)
	testing.expect(t, ok)
	testing.expect_value(t, len(path), 6)
	testing.expect_value(t, path[0], (Point{1, 1}))
	testing.expect_value(t, path[len(path) - 1], (Point{3, 2}))
	last := path[0]
	for i := 1; i < len(path); i += 1 {
		step := point_sub(path[i], last)
		ok_step := false
		for d in DIRS4 {
			if step == d {
				ok_step = true
			}
		}
		testing.expect(t, ok_step)
		last = path[i]
	}
}

@(test)
search_astar_manhattan_agrees :: proc(t: ^testing.T) {
	dist, found := astar(Point, (Point{1, 1}), search_is_goal, search_cost_neighbors, search_h_manhattan)
	testing.expect(t, found)
	testing.expect_value(t, dist, 5)
	path, ok := astar_path(Point, (Point{1, 1}), search_is_goal, search_cost_neighbors, search_h_manhattan)
	defer delete(path)
	testing.expect(t, ok)
	testing.expect_value(t, len(path), 6)
	testing.expect_value(t, path[0], (Point{1, 1}))
	testing.expect_value(t, path[len(path) - 1], (Point{3, 2}))
}

@(test)
search_astar_unreachable :: proc(t: ^testing.T) {
	_, found := astar(Point, Point{1, 1}, proc(p: Point) -> bool {
		return false
	}, search_cost_neighbors, search_h_zero)
	testing.expect(t, !found)
}

// Diamond with two equal routes: start -> (1,0) or (0,1) -> goal.
search_diamond_start :: Point{0, 0}
search_diamond_mid_a :: Point{1, 0}
search_diamond_mid_b :: Point{0, 1}
search_diamond_goal_pt :: Point{1, 1}

search_diamond_neighbors :: proc(p: Point, out: ^[dynamic]Point) {
	if p == search_diamond_start {
		append(out, search_diamond_mid_a)
		append(out, search_diamond_mid_b)
	} else if p == search_diamond_mid_a || p == search_diamond_mid_b {
		append(out, search_diamond_goal_pt)
	}
}

search_diamond_cost :: proc(p: Point, out: ^[dynamic]Nbr(Point)) {
	n: [dynamic]Point
	defer delete(n)
	search_diamond_neighbors(p, &n)
	for q in n {
		append(out, Nbr(Point){q, 1})
	}
}

search_diamond_goal :: proc(p: Point) -> bool {
	return p == search_diamond_goal_pt
}

@(test)
search_count_paths_diamond :: proc(t: ^testing.T) {
	count, found := astar_count_paths(Point, (Point{0, 0}), search_diamond_goal, search_diamond_cost, search_h_zero)
	testing.expect(t, found)
	testing.expect_value(t, count, 2)
}

@(test)
search_count_paths_grid :: proc(t: ^testing.T) {
	// Two tied shortest routes around the wall: via the top and via the bottom.
	count, found := astar_count_paths(Point, (Point{1, 1}), search_is_goal, search_cost_neighbors, search_h_zero)
	testing.expect(t, found)
	testing.expect_value(t, count, 2)
}

search_dfs_seen: map[Point]bool

search_dfs_visit :: proc(p: Point) -> bool {
	search_dfs_seen[p] = true
	return len(search_dfs_seen) < 5
}

@(test)
search_flood_fill_and_dfs :: proc(t: ^testing.T) {
	cells := flood_fill(Point, (Point{1, 1}), search_neighbors)
	defer delete(cells)
	testing.expect_value(t, len(cells), 14)
	seen := make(map[Point]bool)
	defer delete(seen)
	for c in cells {
		seen[c] = true
	}
	testing.expect(t, seen[Point{3, 2}])
	testing.expect(t, !seen[Point{2, 2}])

	search_dfs_seen = make(map[Point]bool)
	dfs_visit(Point, (Point{1, 1}), search_neighbors, search_dfs_visit)
	defer delete(search_dfs_seen)
	testing.expect_value(t, len(search_dfs_seen), 5)
}

@(test)
search_subset_sum :: proc(t: ^testing.T) {
	sub, ok := subset_sum([]int{3, 34, 4, 12, 5, 2}, 9)
	defer delete(sub)
	testing.expect(t, ok)
	sum := 0
	for v in sub {
		sum += v
	}
	testing.expect_value(t, sum, 9)

	_, ok2 := subset_sum([]int{1, 2, 4}, 8)
	testing.expect(t, !ok2)

	sub3, ok3 := subset_sum([]int{5}, 5)
	defer delete(sub3)
	testing.expect(t, ok3)
	testing.expect_value(t, len(sub3), 1)
}

@(test)
search_constraint_search :: proc(t: ^testing.T) {
	// Two digits, second bigger than the first.
	domains := [][]int{{1, 3}, {2, 4}}
	assign, ok := constraint_search(int, domains, proc(partial: []int) -> bool {
		if len(partial) == 2 {
			return partial[1] > partial[0]
		}
		return true
	})
	defer delete(assign)
	testing.expect(t, ok)
	testing.expect_value(t, len(assign), 2)
	testing.expect(t, assign[1] > assign[0])

	// No assignment satisfies this one.
	_, ok2 := constraint_search(int, domains, proc(partial: []int) -> bool {
		return false
	})
	testing.expect(t, !ok2)
}

@(test)
search_binary_search_answer :: proc(t: ^testing.T) {
	// Smallest n with n * n >= 50 is 8.
	x := binary_search_answer(1, 100, proc(n: int) -> bool {
		return n * n >= 50
	})
	testing.expect_value(t, x, 8)
	x2 := binary_search_answer(8, 100, proc(n: int) -> bool {
		return n * n >= 50
	})
	testing.expect_value(t, x2, 8)
	x3 := binary_search_answer(1, 100, proc(n: int) -> bool {
		return n >= 99
	})
	testing.expect_value(t, x3, 99)
}

@(test)
search_floyd_warshall :: proc(t: ^testing.T) {
	edges := []Edge3{{0, 1, 3}, {0, 2, 10}, {1, 2, 1}, {2, 3, 2}}
	d := floyd_warshall(4, edges)
	defer {
		for row in d {
			delete(row)
		}
		delete(d)
	}
	testing.expect_value(t, d[0][0], 0)
	testing.expect_value(t, d[0][1], 3)
	testing.expect_value(t, d[0][2], 4) // 3 + 1, not the direct 10
	testing.expect_value(t, d[0][3], 6)
	testing.expect_value(t, d[1][3], 3)
	testing.expect_value(t, d[3][0], INF_DISTANCE)
}

@(test)
max_flow_moved_case :: proc(t: ^testing.T) {
	g := flow_new(4)
	defer {
		for i := 0; i < len(g.graph); i += 1 {
			delete(g.graph[i])
		}
		delete(g.graph)
	}
	flow_add_edge(&g, 0, 1, 3)
	flow_add_edge(&g, 0, 2, 2)
	flow_add_edge(&g, 1, 2, 1)
	flow_add_edge(&g, 1, 3, 2)
	flow_add_edge(&g, 2, 3, 3)
	testing.expect_value(t, max_flow(&g, 0, 3), 5)
}
