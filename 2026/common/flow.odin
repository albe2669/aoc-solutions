package common

// Dinic's algorithm. Nodes are 0..n-1; parallel edges allowed.
Flow_Edge :: struct {
	to:  int,
	cap: int,
	rev: int,
}

Flow_Graph :: struct {
	graph: [dynamic][dynamic]Flow_Edge,
}

flow_new :: proc(n: int) -> Flow_Graph {
	g := Flow_Graph{}
	for _ in 0 ..< n {
		inner := [dynamic]Flow_Edge{}
		append(&g.graph, inner)
	}
	return g
}

flow_add_edge :: proc(g: ^Flow_Graph, from, to, cap: int) {
	rev_to := len(g.graph[to])
	rev_from := len(g.graph[from])
	append(&g.graph[from], Flow_Edge{to, cap, rev_to})
	append(&g.graph[to], Flow_Edge{from, 0, rev_from})
}

flow_bfs_levels :: proc(g: ^Flow_Graph, s, t: int, level: []int) -> bool {
	for i in 0 ..< len(level) {
		level[i] = -1
	}
	level[s] = 0
	queue: [dynamic]int
	defer delete(queue)
	append(&queue, s)
	for head := 0; head < len(queue); head += 1 {
		u := queue[head]
		for e in g.graph[u] {
			if e.cap > 0 && level[e.to] < 0 {
				level[e.to] = level[u] + 1
				append(&queue, e.to)
			}
		}
	}
	return level[t] >= 0
}

flow_send :: proc(g: ^Flow_Graph, u, t: int, f: int, level: []int, iter: []int) -> int {
	if u == t {
		return f
	}
	for &e, i in g.graph[u] {
		if e.cap > 0 && level[e.to] == level[u] + 1 {
			pushed := flow_send(g, e.to, t, min(f, e.cap), level, iter)
			if pushed > 0 {
				e.cap -= pushed
				g.graph[e.to][e.rev].cap += pushed
				return pushed
			}
		}
	}
	level[u] = -1
	return 0
}

max_flow :: proc(g: ^Flow_Graph, s, t: int) -> int {
	n := len(g.graph)
	level := make([]int, n)
	defer delete(level)
	total := 0
	for flow_bfs_levels(g, s, t, level) {
		iter := make([]int, n)
		defer delete(iter)
		for {
			f := flow_send(g, s, t, 1_000_000_000_000, level, iter)
			if f == 0 {
				break
			}
			total += f
		}
	}
	return total
}
