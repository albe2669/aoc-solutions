package common

import "core:testing"

arrays_edge :: proc(adj: ^map[string]Set(string), a, b: string) {
	if _, ok := adj[a]; !ok {
		adj[a] = Set(string){items = make(map[string]bool)}
	}
	if _, ok := adj[b]; !ok {
		adj[b] = Set(string){items = make(map[string]bool)}
	}
	sa := &adj[a]
	sa.items[b] = true
	sb := &adj[b]
	sb.items[a] = true
}

arrays_int_edge :: proc(adj: ^map[int]Set(int), a, b: int) {
	if _, ok := adj[a]; !ok {
		adj[a] = Set(int){items = make(map[int]bool)}
	}
	if _, ok := adj[b]; !ok {
		adj[b] = Set(int){items = make(map[int]bool)}
	}
	sa := &adj[a]
	sa.items[b] = true
	sb := &adj[b]
	sb.items[a] = true
}

@(test)
permutations_test :: proc(t: ^testing.T) {
	p3 := permutations([]int{1, 2, 3})
	defer {
		for perm in p3 {
			delete(perm)
		}
		delete(p3)
	}
	testing.expect_value(t, len(p3), 6)

	p1 := permutations([]int{1})
	defer {
		for perm in p1 {
			delete(perm)
		}
		delete(p1)
	}
	testing.expect_value(t, len(p1), 1)

	p0 := permutations([]int{})
	defer {
		for perm in p0 {
			delete(perm)
		}
		delete(p0)
	}
	testing.expect_value(t, len(p0), 1)
}

@(test)
combinations_test :: proc(t: ^testing.T) {
	c42 := combinations([]int{1, 2, 3, 4}, 2)
	defer {
		for comb in c42 {
			delete(comb)
		}
		delete(c42)
	}
	testing.expect_value(t, len(c42), 6)

	c33 := combinations([]int{1, 2, 3}, 3)
	defer {
		for comb in c33 {
			delete(comb)
		}
		delete(c33)
	}
	testing.expect_value(t, len(c33), 1)
	testing.expect_value(t, c33[0][0], 1)
	testing.expect_value(t, c33[0][2], 3)

	c12 := combinations([]int{1}, 2)
	defer {
		for comb in c12 {
			delete(comb)
		}
		delete(c12)
	}
	testing.expect_value(t, len(c12), 0)

	c20 := combinations([]int{1, 2}, 0)
	defer {
		for comb in c20 {
			delete(comb)
		}
		delete(c20)
	}
	testing.expect_value(t, len(c20), 1)
}

@(test)
transpose_test :: proc(t: ^testing.T) {
	m := [][]int{
		{1, 2, 3},
		{4, 5, 6},
	}
	tm := transpose(m)
	defer {
		for row in tm {
			delete(row)
		}
		delete(tm)
	}
	testing.expect_value(t, len(tm), 3)
	testing.expect_value(t, len(tm[0]), 2)
	testing.expect_value(t, tm[0][0], 1)
	testing.expect_value(t, tm[2][1], 6)
}

@(test)
subsets_test :: proc(t: ^testing.T) {
	s := subsets([]int{1, 2, 3})
	defer {
		for sub in s {
			delete(sub)
		}
		delete(s)
	}
	testing.expect_value(t, len(s), 8)
	testing.expect_value(t, len(s[0]), 0)
	testing.expect_value(t, len(s[7]), 3)
	total := 0
	for sub in s {
		total += len(sub)
	}
	testing.expect_value(t, total, 12)

	s0 := subsets([]int{})
	defer {
		for sub in s0 {
			delete(sub)
		}
		delete(s0)
	}
	testing.expect_value(t, len(s0), 1)
	testing.expect_value(t, len(s0[0]), 0)
}

@(test)
cartesian_product_test :: proc(t: ^testing.T) {
	cp := cartesian_product([][]int{{1, 2}, {10, 20}, {100, 200}})
	defer {
		for row in cp {
			delete(row)
		}
		delete(cp)
	}
	testing.expect_value(t, len(cp), 8)
	testing.expect_value(t, len(cp[0]), 3)
	testing.expect_value(t, cp[0][0], 1)
	testing.expect_value(t, cp[0][1], 10)
	testing.expect_value(t, cp[0][2], 100)
	testing.expect_value(t, cp[7][0], 2)
	testing.expect_value(t, cp[7][2], 200)

	cp1 := cartesian_product([][]int{{1, 2, 3}})
	defer {
		for row in cp1 {
			delete(row)
		}
		delete(cp1)
	}
	testing.expect_value(t, len(cp1), 3)

	cp0 := cartesian_product([][]int{})
	defer {
		for row in cp0 {
			delete(row)
		}
		delete(cp0)
	}
	testing.expect_value(t, len(cp0), 1)
	testing.expect_value(t, len(cp0[0]), 0)
}

@(test)
k_cliques_test :: proc(t: ^testing.T) {
	// Triangle a-b-c plus a dangling node d adjacent to a.
	adj := make(map[string]Set(string))
	defer {
		for _, s in adj {
			delete(s.items)
		}
		delete(adj)
	}
	arrays_edge(&adj, "a", "b")
	arrays_edge(&adj, "a", "c")
	arrays_edge(&adj, "b", "c")
	arrays_edge(&adj, "a", "d")

	c3 := k_cliques(string, adj, 3)
	defer {
		for cl in c3 {
			delete(cl)
		}
		delete(c3)
	}
	testing.expect_value(t, len(c3), 1)
	testing.expect_value(t, len(c3[0]), 3)

	c2 := k_cliques(string, adj, 2)
	defer {
		for cl in c2 {
			delete(cl)
		}
		delete(c2)
	}
	// Edges: a-b, a-c, a-d, b-c.
	testing.expect_value(t, len(c2), 4)

	c1 := k_cliques(string, adj, 1)
	defer {
		for cl in c1 {
			delete(cl)
		}
		delete(c1)
	}
	testing.expect_value(t, len(c1), 4)

	c5 := k_cliques(string, adj, 5)
	defer {
		for cl in c5 {
			delete(cl)
		}
		delete(c5)
	}
	testing.expect_value(t, len(c5), 0)

	int_adj := make(map[int]Set(int))
	defer {
		for _, s in int_adj {
			delete(s.items)
		}
		delete(int_adj)
	}
	arrays_int_edge(&int_adj, 0, 1)
	arrays_int_edge(&int_adj, 0, 2)
	arrays_int_edge(&int_adj, 1, 2)
	ic := k_cliques(int, int_adj, 3)
	defer {
		for cl in ic {
			delete(cl)
		}
		delete(ic)
	}
	testing.expect_value(t, len(ic), 1)
}

@(test)
largest_clique_test :: proc(t: ^testing.T) {
	adj := make(map[string]Set(string))
	defer {
		for _, s in adj {
			delete(s.items)
		}
		delete(adj)
	}
	arrays_edge(&adj, "a", "b")
	arrays_edge(&adj, "a", "c")
	arrays_edge(&adj, "a", "d")
	arrays_edge(&adj, "b", "c")
	arrays_edge(&adj, "b", "d")
	arrays_edge(&adj, "c", "d")
	arrays_edge(&adj, "d", "e")

	best := largest_clique(string, adj)
	defer delete(best)
	// a-b-c-d is a 4-clique; e has only one neighbor.
	testing.expect_value(t, len(best), 4)

	empty_adj := make(map[string]Set(string))
	defer delete(empty_adj)
	none := largest_clique(string, empty_adj)
	testing.expect_value(t, len(none), 0)
}
