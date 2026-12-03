package common

import "core:testing"

@(test)
dsu_basic_test :: proc(t: ^testing.T) {
	d := dsu_new(6)
	defer {
		delete(d.parent)
		delete(d.size)
	}
	testing.expect_value(t, dsu_count(&d), 6)
	testing.expect_value(t, dsu_union(&d, 0, 1), true)
	testing.expect_value(t, dsu_union(&d, 1, 2), true)
	testing.expect_value(t, dsu_count(&d), 4)
	testing.expect(t, dsu_same(&d, 0, 2))
	testing.expect(t, !dsu_same(&d, 0, 3))
	// already same set
	testing.expect_value(t, dsu_union(&d, 0, 2), false)
	testing.expect_value(t, dsu_union(&d, 1, 0), false)
	// union by size hangs 2 under 0, so 0 stays the root
	testing.expect_value(t, d.parent[2], 0)
	testing.expect_value(t, d.size[0], 3)
}

@(test)
dsu_components_test :: proc(t: ^testing.T) {
	// classic connected-components count over edges
	d := dsu_new(10)
	defer {
		delete(d.parent)
		delete(d.size)
	}
	edges := [][2]int{{0, 1}, {1, 2}, {3, 4}, {5, 6}, {6, 7}, {7, 8}}
	for e in edges {
		dsu_union(&d, e[0], e[1])
	}
	testing.expect_value(t, dsu_count(&d), 4) // {0,1,2} {3,4} {5,6,7,8} {9}
	testing.expect_value(t, dsu_union(&d, 2, 3), true)
	testing.expect_value(t, dsu_count(&d), 3)
}

@(test)
dsu_find_compresses_test :: proc(t: ^testing.T) {
	d := dsu_new(5)
	defer {
		delete(d.parent)
		delete(d.size)
	}
	// chain: 0 <- 1 <- 2 <- 3 <- 4 (root 0)
	dsu_union(&d, 0, 1)
	dsu_union(&d, 1, 2)
	dsu_union(&d, 2, 3)
	dsu_union(&d, 3, 4)
	testing.expect_value(t, dsu_find(&d, 4), 0)
	testing.expect_value(t, d.parent[4], 0) // path compression flattened it
}
