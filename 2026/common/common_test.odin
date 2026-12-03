package common

import "core:testing"

import "../common"

@(test)
set_ops :: proc(t: ^testing.T) {
	s := common.Set(int){}
	defer delete(s.items)
	common.set_add(&s, 1)
	common.set_add(&s, 1)
	common.set_add(&s, 2)
	testing.expect(t, common.set_has(&s, 1))
	testing.expect(t, common.set_has(&s, 2))
	testing.expect(t, !common.set_has(&s, 3))
	testing.expect_value(t, common.set_len(&s), 2)
	common.set_remove(&s, 1)
	testing.expect(t, !common.set_has(&s, 1))
}

@(test)
dijkstra_shortest_path :: proc(t: ^testing.T) {
	g := common.graph_new(string, int, true)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	common.graph_add_edge(&g, "a", "b", 1)
	common.graph_add_edge(&g, "b", "c", 2)
	common.graph_add_edge(&g, "a", "c", 10)
	d := common.dijkstra(string, int, &g, "a")
	defer delete(d)
	testing.expect_value(t, d["c"], 3)
	testing.expect_value(t, d["a"], 0)
}

@(test)
dijkstra_undirected :: proc(t: ^testing.T) {
	g := common.graph_new(int, int, false)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	common.graph_add_edge(&g, 0, 1, 5)
	common.graph_add_edge(&g, 1, 2, 5)
	d := common.dijkstra(int, int, &g, 0)
	defer delete(d)
	testing.expect_value(t, d[2], 10)
	testing.expect_value(t, d[0], 0)
}

@(test)
topo_sort_acyclic :: proc(t: ^testing.T) {
	g := common.graph_new(string, bool, true)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	common.graph_add_edge(&g, "a", "b", true)
	common.graph_add_edge(&g, "b", "c", true)
	order, ok := common.graph_topo_sort(string, &g)
	defer delete(order)
	testing.expect(t, ok)
	testing.expect_value(t, len(order), 3)
}

@(test)
topo_sort_cycle :: proc(t: ^testing.T) {
	g := common.graph_new(string, bool, true)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	common.graph_add_edge(&g, "a", "b", true)
	common.graph_add_edge(&g, "b", "a", true)
	testing.expect(t, common.graph_has_cycle(string, &g))
}

@(test)
max_flow_dinic :: proc(t: ^testing.T) {
	g := common.flow_new(4)
	defer {
		for &row in g.graph {
			delete(row)
		}
		delete(g.graph)
	}
	common.flow_add_edge(&g, 0, 1, 3)
	common.flow_add_edge(&g, 0, 2, 2)
	common.flow_add_edge(&g, 1, 2, 1)
	common.flow_add_edge(&g, 1, 3, 2)
	common.flow_add_edge(&g, 2, 3, 3)
	testing.expect_value(t, common.max_flow(&g, 0, 3), 5)
}

@(test)
permutations_count :: proc(t: ^testing.T) {
	p := common.permutations([]int{1, 2, 3})
	defer {
		for perm in p {
			delete(perm)
		}
		delete(p)
	}
	testing.expect_value(t, len(p), 6)
	p2 := common.permutations([]int{1})
	defer {
		for perm in p2 {
			delete(perm)
		}
		delete(p2)
	}
	testing.expect_value(t, len(p2), 1)
	p0 := common.permutations([]int{})
	defer {
		for perm in p0 {
			delete(perm)
		}
		delete(p0)
	}
	testing.expect_value(t, len(p0), 1)
}

@(test)
combinations_count :: proc(t: ^testing.T) {
	c := common.combinations([]int{1, 2, 3, 4}, 2)
	defer {
		for comb in c {
			delete(comb)
		}
		delete(c)
	}
	testing.expect_value(t, len(c), 6)
	all := common.combinations([]int{1, 2, 3}, 3)
	defer {
		for comb in all {
			delete(comb)
		}
		delete(all)
	}
	testing.expect_value(t, len(all), 1)
	none := common.combinations([]int{1}, 2)
	defer {
		for comb in none {
			delete(comb)
		}
		delete(none)
	}
	testing.expect_value(t, len(none), 0)
	zero := common.combinations([]int{1, 2}, 0)
	defer {
		for comb in zero {
			delete(comb)
		}
		delete(zero)
	}
	testing.expect_value(t, len(zero), 1)
}

@(test)
transpose_matrix :: proc(t: ^testing.T) {
	m := [][]int{{1, 2, 3}, {4, 5, 6}}
	tm := common.transpose(m)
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
