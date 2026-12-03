package common

import "base:intrinsics"

Edge :: struct($K: typeid, $W: typeid) {
	from:   K,
	to:     K,
	weight: W,
}

Graph :: struct($K: typeid, $W: typeid) {
	directed: bool,
	edges:    [dynamic]Edge(K, W),
	nodes:    map[K]bool,
}

graph_new :: proc($K: typeid, $W: typeid, directed: bool) -> Graph(K, W) {
	return Graph(K, W){directed = directed}
}

graph_add_node :: proc(g: ^Graph($K, $W), n: K) {
	g.nodes[n] = true
}

graph_add_edge :: proc(g: ^Graph($K, $W), from: K, to: K, weight: W) {
	g.nodes[from] = true
	g.nodes[to] = true
	append(&g.edges, Edge(K, W){from, to, weight})
	if !g.directed {
		append(&g.edges, Edge(K, W){to, from, weight})
	}
}

graph_successors :: proc(g: ^Graph($K, $W), n: K) -> []K {
	out: [dynamic]K
	for e in g.edges {
		if e.from == n {
			append(&out, e.to)
		}
	}
	return out[:]
}

INF_DISTANCE :: 1_000_000_000_000

// O(V^2) scan for the closest unvisited node. ponytail: no heap; use core:container/priority_queue if graphs get big.
dijkstra :: proc(
	$K: typeid,
	$W: typeid,
	g: ^Graph(K, W),
	source: K,
) -> map[K]W where intrinsics.type_is_integer(W) ||
	intrinsics.type_is_float(W) {
	adj := make(map[K][dynamic]Edge(K, W))
	defer {
		for _, edges in adj {
			delete(edges)
		}
		delete(adj)
	}
	for e in g.edges {
		if edges, ok := &adj[e.from]; ok {
			append(edges, e)
		} else {
			l := [dynamic]Edge(K, W){}
			append(&l, e)
			adj[e.from] = l
		}
	}

	dist := make(map[K]W)
	for n, _ in g.nodes {
		dist[n] = INF_DISTANCE
	}
	dist[source] = 0

	visited := make(map[K]bool)
	defer delete(visited)
	for {
		found := false
		best_d: W
		best_n: K
		for n, d in dist {
			if visited[n] {
				continue
			}
			if !found || d < best_d {
				best_n = n
				best_d = d
				found = true
			}
		}
		if !found {
			break
		}
		visited[best_n] = true
		if edges, ok := &adj[best_n]; ok {
			for e in edges^ {
				nd := best_d + e.weight
				if nd < dist[e.to] {
					dist[e.to] = nd
				}
			}
		}
	}
	return dist
}

// Kahn's algorithm. Returns (topological order, nodes stuck on a cycle).
graph_kahn :: proc($K: typeid, g: ^Graph(K, bool)) -> ([]K, []K) {
	indeg := make(map[K]int)
	defer delete(indeg)
	for n, _ in g.nodes {
		indeg[n] = 0
	}
	for e in g.edges {
		indeg[e.to] += 1
	}

	queue: [dynamic]K
	defer delete(queue)
	for n, _ in g.nodes {
		if indeg[n] == 0 {
			append(&queue, n)
		}
	}

	order: [dynamic]K
	for head := 0; head < len(queue); head += 1 {
		n := queue[head]
		append(&order, n)
		for e in g.edges {
			if e.from == n {
				indeg[e.to] -= 1
				if indeg[e.to] == 0 {
					append(&queue, e.to)
				}
			}
		}
	}

	leftover: [dynamic]K
	for n, d in indeg {
		if d > 0 {
			append(&leftover, n)
		}
	}
	return order[:], leftover[:]
}

graph_has_cycle :: proc($K: typeid, g: ^Graph(K, bool)) -> bool {
	order, leftover := graph_kahn(K, g)
	defer delete(order)
	defer delete(leftover)
	return len(leftover) > 0
}

graph_topo_sort :: proc($K: typeid, g: ^Graph(K, bool)) -> ([]K, bool) {
	order, leftover := graph_kahn(K, g)
	defer delete(leftover)
	return order, len(leftover) == 0
}
