package common

powmod :: proc(base, exp, mod: u64) -> u64 {
	if mod == 1 {
		return 0
	}
	result := u64(1)
	b := base % mod
	e := exp
	for e > 0 {
		if e & 1 == 1 {
			result = (result * b) % mod
		}
		b = (b * b) % mod
		e >>= 1
	}
	return result
}

sieve_add :: proc(arr: []int, idx: int, v: int) {
	assert(idx >= 1, "sieve_add needs idx >= 1")
	for j := idx; j < len(arr); j += idx {
		arr[j] += v
	}
}

slice_min :: proc(items: []$T) -> T {
	assert(len(items) > 0, "slice_min of an empty slice")
	best := items[0]
	for x in items[1:] {
		if x < best {
			best = x
		}
	}
	return best
}

slice_max :: proc(items: []$T) -> T {
	assert(len(items) > 0, "slice_max of an empty slice")
	best := items[0]
	for x in items[1:] {
		if x > best {
			best = x
		}
	}
	return best
}

det_2 :: proc(m: [2][2]f64) -> f64 {
	return m[0][0]*m[1][1] - m[0][1]*m[1][0]
}

det_3 :: proc(m: [3][3]f64) -> f64 {
	return m[0][0]*(m[1][1]*m[2][2] - m[1][2]*m[2][1]) -
	       m[0][1]*(m[1][0]*m[2][2] - m[1][2]*m[2][0]) +
	       m[0][2]*(m[1][0]*m[2][1] - m[1][1]*m[2][0])
}

cramer_2 :: proc(m: [2][2]f64, v: [2]f64) -> [2]f64 {
	d := det_2(m)
	assert(d != 0, "cramer_2: singular system")
	x := det_2({{v[0], m[0][1]}, {v[1], m[1][1]}}) / d
	y := det_2({{m[0][0], v[0]}, {m[1][0], v[1]}}) / d
	return {x, y}
}

cramer_3 :: proc(m: [3][3]f64, v: [3]f64) -> [3]f64 {
	d := det_3(m)
	assert(d != 0, "cramer_3: singular system")
	dx := det_3({
		{v[0],        m[0][1], m[0][2]},
		{v[1],        m[1][1], m[1][2]},
		{v[2],        m[2][1], m[2][2]},
	})
	dy := det_3({
		{m[0][0], v[0], m[0][2]},
		{m[1][0], v[1], m[1][2]},
		{m[2][0], v[2], m[2][2]},
	})
	dz := det_3({
		{m[0][0], m[0][1], v[0]},
		{m[1][0], m[1][1], v[1]},
		{m[2][0], m[2][1], v[2]},
	})
	return {dx/d, dy/d, dz/d}
}
