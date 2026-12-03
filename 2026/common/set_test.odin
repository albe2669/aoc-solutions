package common

import "core:testing"

@(test)
set_ops :: proc(t: ^testing.T) {
	s := Set(int){}
	defer delete(s.items)
	set_add(&s, 1)
	set_add(&s, 1)
	set_add(&s, 2)
	testing.expect(t, set_has(&s, 1))
	testing.expect(t, set_has(&s, 2))
	testing.expect(t, !set_has(&s, 3))
	testing.expect_value(t, set_len(&s), 2)
	set_remove(&s, 1)
	testing.expect(t, !set_has(&s, 1))
}
