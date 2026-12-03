package common

Counter :: struct($K: typeid) {
	items: map[K]int,
}

Counter_Entry :: struct($K: typeid) {
	key:   K,
	count: int,
}

counter_add :: proc(c: ^Counter($K), k: K, n := 1) {
	c.items[k] += n
}

counter_get :: proc(c: ^Counter($K), k: K) -> int {
	return c.items[k]
}

counter_len :: proc(c: ^Counter($K)) -> int {
	return len(c.items)
}

// Highest count first, ties by key ascending; both flipped for the least case.
// ponytail: insertion sort; core:sort rejects a typeid-generic comparator proc.
counter_top_k :: proc(c: ^Counter($K), k: int, least := false) -> [dynamic]Counter_Entry(K) {
	entries := make([dynamic]Counter_Entry(K), 0, len(c.items))
	for key, count in c.items {
		append(&entries, Counter_Entry(K){key, count})
	}

	better :: proc(a, b: Counter_Entry(K), least: bool) -> bool {
		if a.count != b.count {
			return (a.count < b.count) if least else (a.count > b.count)
		}
		return a.key < b.key
	}

	for i := 1; i < len(entries); i += 1 {
		e := entries[i]
		j := i - 1
		for j >= 0 && better(e, entries[j], least) {
			entries[j + 1] = entries[j]
			j -= 1
		}
		entries[j + 1] = e
	}

	if k < len(entries) {
		resize(&entries, k)
	}
	return entries
}

group_by :: proc(items: []$T, key: proc(_: T) -> $K) -> map[K][dynamic]T {
	// ponytail: indexed loop; for-in crossing $T/$K is a dev-2026-11 checker bug.
	groups: map[K][dynamic]T
	for i := 0; i < len(items); i += 1 {
		k := key(items[i])
		if g, ok := &groups[k]; ok {
			append(g, items[i])
		} else {
			fresh: [dynamic]T
			append(&fresh, items[i])
			groups[k] = fresh
		}
	}
	return groups
}
