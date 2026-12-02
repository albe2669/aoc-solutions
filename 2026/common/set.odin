package common

Set :: struct($K: typeid) {
	items: map[K]bool,
}

set_add :: proc(s: ^Set($K), k: K) {
	s.items[k] = true
}

set_has :: proc(s: ^Set($K), k: K) -> bool {
	return s.items[k]
}

set_remove :: proc(s: ^Set($K), k: K) {
	delete_key(&s.items, k)
}

set_len :: proc(s: ^Set($K)) -> int {
	return len(s.items)
}

set_to_slice :: proc(s: ^Set($K)) -> []K {
	out := make([]K, 0, len(s.items))
	for k, _ in s.items {
		append(&out, k)
	}
	return out
}
