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
