package common

import "core:container/priority_queue"

Nbr :: struct($S: typeid) {
	to:   S,
	cost: int,
}

bfs :: proc(
	$S: typeid,
	start: S,
	is_goal: proc(S) -> bool,
	neighbors: proc(S, ^[dynamic]S),
) -> (steps: int, found: bool) {
	queue: [dynamic]S
	defer delete(queue)
	dist := make(map[S]int)
	defer delete(dist)
	dist[start] = 0
	append(&queue, start)
	nbrs: [dynamic]S
	defer delete(nbrs)
	for head := 0; head < len(queue); head += 1 {
		s := queue[head]
		if is_goal(s) {
			return dist[s], true
		}
		clear(&nbrs)
		neighbors(s, &nbrs)
		for n in nbrs {
			// Mark visited on enqueue, not on pop.
			if _, seen := dist[n]; !seen {
				dist[n] = dist[s] + 1
				append(&queue, n)
			}
		}
	}
	return 0, false
}

bfs_all :: proc($S: typeid, start: S, neighbors: proc(S, ^[dynamic]S)) -> map[S]int {
	dist := make(map[S]int)
	dist[start] = 0
	queue: [dynamic]S
	defer delete(queue)
	append(&queue, start)
	nbrs: [dynamic]S
	defer delete(nbrs)
	for head := 0; head < len(queue); head += 1 {
		s := queue[head]
		clear(&nbrs)
		neighbors(s, &nbrs)
		for n in nbrs {
			// Mark visited on enqueue, not on pop.
			if _, seen := dist[n]; !seen {
				dist[n] = dist[s] + 1
				append(&queue, n)
			}
		}
	}
	return dist
}

bfs_path :: proc(
	$S: typeid,
	start: S,
	is_goal: proc(S) -> bool,
	neighbors: proc(S, ^[dynamic]S),
) -> ([]S, bool) {
	came := make(map[S]S)
	defer delete(came)
	came[start] = start
	queue: [dynamic]S
	defer delete(queue)
	append(&queue, start)
	goal: S
	found := is_goal(start)
	if found {
		goal = start
	}
	nbrs: [dynamic]S
	defer delete(nbrs)
	for head := 0; head < len(queue) && !found; head += 1 {
		s := queue[head]
		clear(&nbrs)
		neighbors(s, &nbrs)
		for n in nbrs {
			if _, seen := came[n]; seen {
				continue
			}
			came[n] = s
			append(&queue, n)
			if is_goal(n) {
				goal = n
				found = true
				break
			}
		}
	}
	if !found {
		return nil, false
	}
	path: [dynamic]S
	cur := goal
	for cur != came[cur] {
		append(&path, cur)
		cur = came[cur]
	}
	append(&path, start)
	for i := 0; i < len(path) / 2; i += 1 {
		path[i], path[len(path) - 1 - i] = path[len(path) - 1 - i], path[i]
	}
	return path[:], true
}

Search_Entry :: struct($S: typeid) {
	f:  int,
	id: int, // Tie-breaker: keeps heap order stable.
	s:  S,
	g:  int, // Cost from start.
}

search_pq_less :: proc(a, b: Search_Entry($S)) -> bool {
	if a.f != b.f {
		return a.f < b.f
	}
	return a.id < b.id
}

search_pq_swap :: proc(q: []Search_Entry($S), i, j: int) {
	q[i], q[j] = q[j], q[i]
}

astar :: proc(
	$S: typeid,
	start: S,
	is_goal: proc(S) -> bool,
	neighbors: proc(S, ^[dynamic]Nbr(S)),
	h: proc(S) -> int,
) -> (dist: int, found: bool) {
	pq := priority_queue.Priority_Queue(Search_Entry(S)){}
	defer priority_queue.destroy(&pq)
	err := priority_queue.init(&pq, search_pq_less, search_pq_swap)
	assert(err == .None)
	dist_to := make(map[S]int)
	defer delete(dist_to)
	dist_to[start] = 0
	priority_queue.push(&pq, Search_Entry(S){h(start), 0, start, 0})
	next_id := 1
	nbrs: [dynamic]Nbr(S)
	defer delete(nbrs)
	for {
		v, ok := priority_queue.pop_safe(&pq)
		if !ok {
			return 0, false
		}
		// Lazy deletion: skip stale heap entries.
		if v.g > dist_to[v.s] {
			continue
		}
		if is_goal(v.s) {
			return v.g, true
		}
		clear(&nbrs)
		neighbors(v.s, &nbrs)
		for n in nbrs {
			nd := v.g + n.cost
			if d, seen := dist_to[n.to]; seen && nd >= d {
				continue
			}
			dist_to[n.to] = nd
			priority_queue.push(&pq, Search_Entry(S){nd + h(n.to), next_id, n.to, nd})
			next_id += 1
		}
	}
}

astar_path :: proc(
	$S: typeid,
	start: S,
	is_goal: proc(S) -> bool,
	neighbors: proc(S, ^[dynamic]Nbr(S)),
	h: proc(S) -> int,
) -> ([]S, bool) {
	pq := priority_queue.Priority_Queue(Search_Entry(S)){}
	defer priority_queue.destroy(&pq)
	err := priority_queue.init(&pq, search_pq_less, search_pq_swap)
	assert(err == .None)
	dist_to := make(map[S]int)
	defer delete(dist_to)
	dist_to[start] = 0
	came := make(map[S]S)
	defer delete(came)
	came[start] = start
	priority_queue.push(&pq, Search_Entry(S){h(start), 0, start, 0})
	next_id := 1
	nbrs: [dynamic]Nbr(S)
	defer delete(nbrs)
	for {
		v, ok := priority_queue.pop_safe(&pq)
		if !ok {
			return nil, false
		}
		if v.g > dist_to[v.s] {
			continue
		}
		if is_goal(v.s) {
			path: [dynamic]S
			cur := v.s
			for cur != came[cur] {
				append(&path, cur)
				cur = came[cur]
			}
			append(&path, start)
			for i := 0; i < len(path) / 2; i += 1 {
				path[i], path[len(path) - 1 - i] = path[len(path) - 1 - i], path[i]
			}
			return path[:], true
		}
		clear(&nbrs)
		neighbors(v.s, &nbrs)
		for n in nbrs {
			nd := v.g + n.cost
			if d, seen := dist_to[n.to]; seen && nd >= d {
				continue
			}
			dist_to[n.to] = nd
			came[n.to] = v.s
			priority_queue.push(&pq, Search_Entry(S){nd + h(n.to), next_id, n.to, nd})
			next_id += 1
		}
	}
}

astar_count_paths :: proc(
	$S: typeid,
	start: S,
	is_goal: proc(S) -> bool,
	neighbors: proc(S, ^[dynamic]Nbr(S)),
	h: proc(S) -> int,
) -> (count: int, found: bool) {
	pq := priority_queue.Priority_Queue(Search_Entry(S)){}
	defer priority_queue.destroy(&pq)
	err := priority_queue.init(&pq, search_pq_less, search_pq_swap)
	assert(err == .None)
	dist_to := make(map[S]int)
	defer delete(dist_to)
	ways := make(map[S]int)
	defer delete(ways)
	dist_to[start] = 0
	ways[start] = 1
	priority_queue.push(&pq, Search_Entry(S){h(start), 0, start, 0})
	next_id := 1
	
	// Every state on an optimal path has f <= f(first goal entry), so when the
	// first goal entry pops, all other optimal goal entries are in the heap.
	nbrs: [dynamic]Nbr(S)
	defer delete(nbrs)
	for {
		v, ok := priority_queue.pop_safe(&pq)
		if !ok {
			return 0, false
		}
		if v.g > dist_to[v.s] {
			continue
		}
		if is_goal(v.s) {
			bound := v.f
			total := ways[v.s]
			for {
				w, ok2 := priority_queue.pop_safe(&pq)
				if !ok2 || w.f > bound {
					break
				}
				if is_goal(w.s) && w.g == dist_to[w.s] {
					total += ways[w.s]
				}
			}
			return total, true
		}
		clear(&nbrs)
		neighbors(v.s, &nbrs)
		for n in nbrs {
			nd := v.g + n.cost
			if d, seen := dist_to[n.to]; seen && nd < d {
				dist_to[n.to] = nd
				ways[n.to] = ways[v.s]
				priority_queue.push(&pq, Search_Entry(S){nd + h(n.to), next_id, n.to, nd})
				next_id += 1
			} else if seen && nd == d {
				// Tied path: add the count but do not push a new heap entry.
				ways[n.to] += ways[v.s]
			} else if !seen {
				dist_to[n.to] = nd
				ways[n.to] = ways[v.s]
				priority_queue.push(&pq, Search_Entry(S){nd + h(n.to), next_id, n.to, nd})
				next_id += 1
			}
		}
	}
}

flood_fill :: proc($S: typeid, start: S, neighbors: proc(S, ^[dynamic]S)) -> [dynamic]S {
	dist := bfs_all(S, start, neighbors)
	defer delete(dist)
	cells := make([dynamic]S, 0, len(dist))
	for s in dist {
		append(&cells, s)
	}
	return cells
}

dfs_visit :: proc($S: typeid, start: S, neighbors: proc(S, ^[dynamic]S), visit: proc(S) -> bool) {
	visited := make(map[S]bool)
	defer delete(visited)
	stack: [dynamic]S
	defer delete(stack)
	nbrs: [dynamic]S
	defer delete(nbrs)
	append(&stack, start)
	visited[start] = true
	for len(stack) > 0 {
		s := pop(&stack)
		if !visit(s) {
			return
		}
		clear(&nbrs)
		neighbors(s, &nbrs)
		for i := len(nbrs) - 1; i >= 0; i -= 1 {
			if !visited[nbrs[i]] {
				visited[nbrs[i]] = true
				append(&stack, nbrs[i])
			}
		}
	}
}

subset_sum :: proc(items: []int, target: int) -> ([]int, bool) {
	// Sort descending so the branch-and-bound prune is strongest.
	sorted := make([]int, len(items))
	defer delete(sorted)
copy(sorted, items)
search_sort_desc(sorted)
	sums := make([]int, len(sorted) + 1)
	defer delete(sums)
	for i := len(sorted) - 1; i >= 0; i -= 1 {
		sums[i] = sums[i + 1] + sorted[i]
	}
	picked: [dynamic]int
	defer delete(picked)

	if search_subset_pick(sorted, sums, &picked, 0, target) {
		res := make([]int, len(picked))
		copy(res, picked[:])
		return res, true
	}
	return nil, false
}

// Depth-first pick over items sorted descending; suffix sums prune early.
search_subset_pick :: proc (sorted: []int, sums: []int, picked: ^[dynamic]int, i: int, left: int) -> bool {
	if left == 0 {
		return true
	}
	if i >= len(sorted) || sums[i] < left {
		return false
	}
	for j := i; j < len(sorted); j += 1 {
		if sorted[j] > left {
			continue
		}
		append(picked, sorted[j])
		if search_subset_pick(sorted, sums, picked, j + 1, left - sorted[j]) {
			return true
		}
		pop(picked)
	}
	return false
}

search_sort_desc :: proc (a: []int) {
	for i := 1; i < len(a); i += 1 {
		key := a[i]
		j := i - 1
		for j >= 0 && a[j] < key {
			a[j + 1] = a[j]
			j -= 1
		}
		a[j + 1] = key
	}
}

constraint_search :: proc(
	$V: typeid,
	domains: [][]V,
	check: proc(partial: []V) -> bool,
) -> ([]V, bool) {
	assign := make([]V, len(domains))
	defer delete(assign)
	if search_constraint_try(V, domains, check, assign, 0) {
		res := make([]V, len(domains))
		copy(res, assign)
		return res, true
	}
	return nil, false
}

// Prefix check happens after each value is chosen; false prunes the branch.
search_constraint_try :: proc(
	$V: typeid,
	domains: [][]V,
	check: proc([]V) -> bool,
	assign: []V,
	i: int,
) -> bool {
	if i == len(domains) {
		return true
	}
	for v in domains[i] {
		assign[i] = v
		if check(assign[:i + 1]) && search_constraint_try(V, domains, check, assign, i + 1) {
			return true
		}
	}
	return false
}

binary_search_answer :: proc(lo, hi: int, pred: proc(int) -> bool) -> int {
	// pred(hi) is assumed true by contract. The loop narrows (lo, hi] with
	// pred invariant at hi.
	lo := lo - 1
	hi := hi
	for lo + 1 < hi {
		mid := lo + (hi - lo) / 2
		if pred(mid) {
			hi = mid
		} else {
			lo = mid
		}
	}
	return hi
}

Edge3 :: struct {
	from, to: int,
	w:        int,
}

floyd_warshall :: proc(n: int, edges: []Edge3) -> [][]int {
	d := make([][]int, n)
	for i := 0; i < n; i += 1 {
		d[i] = make([]int, n)
		for j := 0; j < n; j += 1 {
			d[i][j] = i == j ? 0 : INF_DISTANCE
		}
	}
	for e in edges {
		if e.w < d[e.from][e.to] {
			d[e.from][e.to] = e.w
		}
	}
	for k := 0; k < n; k += 1 {
		for i := 0; i < n; i += 1 {
			for j := 0; j < n; j += 1 {
				if d[i][k] + d[k][j] < d[i][j] {
					d[i][j] = d[i][k] + d[k][j]
				}
			}
		}
	}
	return d
}
