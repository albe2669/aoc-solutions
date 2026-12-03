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
  items := s.items
	out := make([]K, len(items))

  i := 0
  for k, _ in items {
    out[i] = k
    i += 1
  }
  return out
}

set_from_slice :: proc(items: []$K) -> Set(K) {
  s := Set(K){items = make(map[K]bool)}
  for _, k in items {
    set_add(&s, k)
  }
  return s
}
