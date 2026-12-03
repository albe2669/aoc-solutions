package common

import "core:testing"

@(test)
counter_counts :: proc(t: ^testing.T) {
	c := Counter(string){}
	defer delete(c.items)
	counter_add(&c, "a")
	counter_add(&c, "a")
	counter_add(&c, "a")
	counter_add(&c, "b")
	counter_add(&c, "c", 5)
	testing.expect_value(t, counter_get(&c, "a"), 3)
	testing.expect_value(t, counter_get(&c, "b"), 1)
	testing.expect_value(t, counter_get(&c, "c"), 5)
	testing.expect_value(t, counter_get(&c, "missing"), 0)
	testing.expect_value(t, counter_len(&c), 3)
}

@(test)
counter_top_k_order :: proc(t: ^testing.T) {
	c := Counter(string){}
	defer delete(c.items)
	words := []string{"b", "b", "b", "a", "a", "c"}
	for i := 0; i < len(words); i += 1 {
		counter_add(&c, words[i])
	}
	top := counter_top_k(&c, 2)
	defer delete(top)
	testing.expect_value(t, len(top), 2)
	testing.expect_value(t, top[0].key, "b")
	testing.expect_value(t, top[0].count, 3)
	testing.expect_value(t, top[1].key, "a")
	testing.expect_value(t, top[1].count, 2)

	least := counter_top_k(&c, 10, least = true)
	defer delete(least)
	testing.expect_value(t, len(least), 3)
	testing.expect_value(t, least[0].key, "c")
	testing.expect_value(t, least[0].count, 1)
}

@(test)
counter_top_k_ties :: proc(t: ^testing.T) {
	// Equal counts break ties by key ascending: "a" before "b" before "c".
	c := Counter(int){}
	defer delete(c.items)
	nums := []int{3, 1, 2, 3, 1, 2}
	for n, _ in nums {
		counter_add(&c, n)
	}
	top := counter_top_k(&c, 3)
	defer delete(top)
	testing.expect_value(t, len(top), 3)
	testing.expect_value(t, top[0].key, 1)
	testing.expect_value(t, top[1].key, 2)
	testing.expect_value(t, top[2].key, 3)
	testing.expect_value(t, top[0].count, 2)
}

@(test)
group_by_word :: proc(t: ^testing.T) {
	words := []string{"ab", "cd", "abc", "de"}
	by_len := group_by(words, proc(w: string) -> int {
		return len(w)
	})
	defer {
		for _, group in by_len {
			delete(group)
		}
		delete(by_len)
	}
	testing.expect_value(t, len(by_len), 2)
	testing.expect_value(t, len(by_len[2]), 3)
	testing.expect_value(t, len(by_len[3]), 1)
	testing.expect_value(t, by_len[3][0], "abc")
}
