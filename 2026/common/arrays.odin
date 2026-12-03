package common

permutations :: proc(items: []$T) -> [dynamic][]T {
	out: [dynamic][]T
	if len(items) == 0 {
		empty: [dynamic]T
		append(&out, empty[:])
		return out
	}
	for i, v in items {
		rest: [dynamic]T
		defer delete(rest)
		for j, w in items {
			if j != i {
				append(&rest, w)
			}
		}
		sub := permutations(rest[:])
		defer {
			for perm in sub {
				delete(perm)
			}
			delete(sub)
		}
		for perm in sub {
			p: [dynamic]T
			append(&p, v)
			for x in perm {
				append(&p, x)
			}
			append(&out, p[:])
		}
	}
	return out
}

combinations :: proc(items: []$T, r: int) -> [dynamic][]T {
	out: [dynamic][]T
	if r == 0 {
		empty: [dynamic]T
		append(&out, empty[:])
		return out
	}
	if len(items) < r {
		return out
	}
	for i := 0; i <= len(items) - r; i += 1 {
		v := items[i]
		sub := combinations(items[i + 1:], r - 1)
		defer {
			for comb in sub {
				delete(comb)
			}
			delete(sub)
		}
		for comb in sub {
			c: [dynamic]T
			append(&c, v)
			for x in comb {
				append(&c, x)
			}
			append(&out, c[:])
		}
	}
	return out
}

transpose :: proc(m: [][]$T) -> [][]T {
	if len(m) == 0 {
		return m
	}
	out := make([][]T, len(m[0]))
	for j := 0; j < len(m[0]); j += 1 {
		col := make([]T, len(m))
		for i := 0; i < len(m); i += 1 {
			col[i] = m[i][j]
		}
		out[j] = col
	}
	return out
}

subsets :: proc(items: []$T) -> [dynamic][]T {
	out: [dynamic][]T
	n := u64(len(items))
	for mask in u64(0) ..< 1 << n {
		sub: [dynamic]T
		for i in u64(0) ..< n {
			if mask & (u64(1) << i) != 0 {
				append(&sub, items[i])
			}
		}
		append(&out, sub[:])
	}
	return out
}

cartesian_product :: proc(options: [][]$T) -> [dynamic][]T {
	out: [dynamic][]T
	build :: proc(options: [][]T, out: ^[dynamic][]T, row: []T, i: int) {
		if i == len(options) {
			full: [dynamic]T
			append(&full, ..row)
			append(out, full[:])
			return
		}
		for v in options[i] {
			next: [dynamic]T
			defer delete(next)
			append(&next, ..row)
			append(&next, v)
			build(options, out, next[:], i + 1)
		}
	}
	build(options, &out, nil, 0)
	return out
}

k_cliques :: proc($K: typeid, adj: map[K]Set(K), k: int) -> [dynamic][]K {
	out: [dynamic][]K
	if k <= 0 {
		empty: [dynamic]K
		append(&out, empty[:])
		return out
	}
	nodes: [dynamic]K
	defer delete(nodes)
	for key, _ in adj {
		append(&nodes, key)
	}
	// Enumerate in node order: each clique is picked once, with later
	// candidates kept only when adjacent to the newest node.
	extend :: proc(adj: map[K]Set(K), k: int, out: ^[dynamic][]K, clique: []K, cand: []K) {
		if len(clique) == k {
			found: [dynamic]K
			append(&found, ..clique)
			append(out, found[:])
			return
		}
		if len(clique) + len(cand) < k {
			return
		}
		for i := 0; i < len(cand); i += 1 {
			// for i, v in misbinds types in nested procs; explicit index instead
			v := cand[i]
			next: [dynamic]K
			defer delete(next)
			for j := i + 1; j < len(cand); j += 1 {
				w := cand[j]
				if adj[v].items[w] {
					append(&next, w)
				}
			}
			cl: [dynamic]K
			defer delete(cl)
			append(&cl, ..clique)
			append(&cl, v)
			extend(adj, k, out, cl[:], next[:])
		}
	}
	extend(adj, k, &out, nil, nodes[:])
	return out
}

largest_clique :: proc($K: typeid, adj: map[K]Set(K)) -> []K {
	for k := len(adj); k >= 1; k -= 1 {
		found := k_cliques(K, adj, k)
		for i in 1 ..< len(found) {
			delete(found[i])
		}
		if len(found) > 0 {
			// ponytail: full Bron-Kerbosch only if graphs get big
			best := found[0]
			delete(found)
			return best
		}
		delete(found)
	}
	return nil
}
