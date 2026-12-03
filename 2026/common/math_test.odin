package common

import "core:testing"

@(test)
powmod_test :: proc(t: ^testing.T) {
	testing.expect_value(t, powmod(2, 100, 1_000_000_007), 976371285)
	testing.expect_value(t, powmod(3, 1000, 1_000_000_007), 56888193)
	testing.expect_value(t, powmod(5, 0, 7), 1)
	testing.expect_value(t, powmod(5, 3, 1), 0)
	testing.expect_value(t, powmod(2, 10, 1000), 24) // 1024 % 1000
}

@(test)
sieve_add_test :: proc(t: ^testing.T) {
	arr := make([]int, 7)
	defer delete(arr)
	sieve_add(arr, 2, 1) // 2, 4, 6
	sieve_add(arr, 3, 10) // 3, 6
	testing.expect_value(t, arr[1], 0)
	testing.expect_value(t, arr[2], 1)
	testing.expect_value(t, arr[3], 10)
	testing.expect_value(t, arr[4], 1)
	testing.expect_value(t, arr[5], 0)
	testing.expect_value(t, arr[6], 11)
}

@(test)
slice_min_max_test :: proc(t: ^testing.T) {
	testing.expect_value(t, slice_min([]int{4, -2, 7}), -2)
	testing.expect_value(t, slice_max([]int{4, -2, 7}), 7)
	testing.expect_value(t, slice_min([]string{"pear", "apple"}), "apple")
	testing.expect_value(t, slice_max([]string{"pear", "apple"}), "pear")
	one := [1]int{5}
	testing.expect_value(t, slice_min(one[:]), 5)
}

@(test)
det_and_cramer_test :: proc(t: ^testing.T) {
	testing.expect_value(t, det_2({{3, 8}, {4, 6}}), -14)
	testing.expect_value(t, det_2({{1, 2}, {3, 4}}), -2)

	m3 := [3][3]f64{{2, -3, 1}, {2, 0, -1}, {1, 4, 5}}
	testing.expect_value(t, det_3(m3), 49)
	m4 := [3][3]f64{{1, 2, 3}, {4, 5, 6}, {7, 8, 10}}
	testing.expect_value(t, det_3(m4), -3)

	// [2 1 | 1; 1 3 | 2] has solution x=0.2, y=0.6
	sol := cramer_2({{2, 1}, {1, 3}}, {1, 2})
	testing.expect(t, abs(sol[0] - 0.2) < 1e-9 && abs(sol[1] - 0.6) < 1e-9)
	// x+2y+3z=1, 4x+5y+6z=2, 7x+8y+10z=3 -> x=-1/3, y=2/3, z=0
	sol3 := cramer_3({{1, 2, 3}, {4, 5, 6}, {7, 8, 10}}, {1, 2, 3})
	testing.expect(t, abs(sol3[0] + 1.0/3.0) < 1e-9 && abs(sol3[1] - 2.0/3.0) < 1e-9 && abs(sol3[2]) < 1e-9)
}
