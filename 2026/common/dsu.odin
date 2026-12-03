package common

DSU :: struct {
	parent: []int,
	size:   []int,
}

dsu_new :: proc(n: int) -> DSU {
	parent := make([]int, n)
	size := make([]int, n)
	for i in 0..<n {
		parent[i] = i
		size[i] = 1
	}
	return DSU{parent = parent, size = size}
}

dsu_find :: proc(d: ^DSU, x: int) -> int {
	root := x
	for d.parent[root] != root {
		root = d.parent[root]
	}
	cur := x
	for d.parent[cur] != root {
		next := d.parent[cur]
		d.parent[cur] = root
		cur = next
	}
	return root
}

dsu_union :: proc(d: ^DSU, a, b: int) -> bool {
	ra, rb := dsu_find(d, a), dsu_find(d, b)
	if ra == rb {
		return false
	}
	// union by size: hang the smaller root under the larger one
	if d.size[ra] < d.size[rb] {
		ra, rb = rb, ra
	}
	d.parent[rb] = ra
	d.size[ra] += d.size[rb]
	return true
}

dsu_same :: proc(d: ^DSU, a, b: int) -> bool {
	return dsu_find(d, a) == dsu_find(d, b)
}

dsu_count :: proc(d: ^DSU) -> int {
	count := 0
	for i in 0..<len(d.parent) {
		if dsu_find(d, i) == i {
			count += 1
		}
	}
	return count
}
