package common

import "core:testing"

@(test)
dijkstra_shortest_path :: proc(t: ^testing.T) {
	g := graph_new(string, int, true)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	graph_add_edge(&g, "a", "b", 1)
	graph_add_edge(&g, "b", "c", 2)
	graph_add_edge(&g, "a", "c", 10)
	d := dijkstra(string, int, &g, "a")
	defer delete(d)
	testing.expect_value(t, d["c"], 3)
	testing.expect_value(t, d["a"], 0)
}

@(test)
dijkstra_undirected :: proc(t: ^testing.T) {
	g := graph_new(int, int, false)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	graph_add_edge(&g, 0, 1, 5)
	graph_add_edge(&g, 1, 2, 5)
	d := dijkstra(int, int, &g, 0)
	defer delete(d)
	testing.expect_value(t, d[2], 10)
	testing.expect_value(t, d[0], 0)
}

@(test)
topo_sort_acyclic :: proc(t: ^testing.T) {
	g := graph_new(string, bool, true)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	graph_add_edge(&g, "a", "b", true)
	graph_add_edge(&g, "b", "c", true)
	order, ok := graph_topo_sort(string, &g)
	defer delete(order)
	testing.expect(t, ok)
	testing.expect_value(t, len(order), 3)
}

@(test)
topo_sort_cycle :: proc(t: ^testing.T) {
	g := graph_new(string, bool, true)
	defer {
		delete(g.edges)
		delete(g.nodes)
	}
	graph_add_edge(&g, "a", "b", true)
	graph_add_edge(&g, "b", "a", true)
	testing.expect(t, graph_has_cycle(string, &g))
}
