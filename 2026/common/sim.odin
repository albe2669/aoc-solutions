package common

import container_queue "core:container/queue"

Interp :: struct($K: typeid, $V: typeid) {
	pc:     int,
	regs:   map[K]V,
	halted: bool,
}

interp_new :: proc($K: typeid, $V: typeid) -> Interp(K, V) {
	return Interp(K, V){regs = make(map[K]V)}
}

// The instruction type must have an `op: int` field. Handlers own the program
// counter and the regs; the skeleton only fetches and dispatches.
interp_step :: proc($I: typeid, $K: typeid, $V: typeid, m: ^Interp(K, V), code: []I, ops: map[int]proc(^Interp(K, V), I)) -> bool {
	if m.halted || m.pc < 0 || m.pc >= len(code) {
		return false
	}
	ins := code[m.pc]
	m.pc += 1
	handler, ok := ops[ins.op]
	if !ok {
		panic("interp_step: unknown opcode")
	}
	handler(m, ins)
	return true
}

// Returns m.halted: true when a handler stopped the program, false when the
// program counter ran past the end of the code.
interp_run :: proc($I: typeid, $K: typeid, $V: typeid, m: ^Interp(K, V), code: []I, ops: map[int]proc(^Interp(K, V), I)) -> bool {
	for interp_step(I, K, V, m, code, ops) {
	}
	return m.halted
}

run_queue :: proc($T: typeid, q: ^container_queue.Queue(T), step: proc(^T, ^container_queue.Queue(T)) -> bool) {
	for container_queue.len(q^) > 0 {
		item := container_queue.pop_front(q)
		if !step(&item, q) {
			return
		}
	}
}

cycle_detect :: proc($S: typeid, start: S, step: proc(S) -> S) -> (offset: int, period: int, ok: bool) {
	seen := make(map[S]int)
	defer delete(seen)
	s := start
	for i := 0; i <= 1_000_000; i += 1 {
		if prev, was := seen[s]; was {
			return prev, i - prev, true
		}
		seen[s] = i
		s = step(s)
	}
	return 0, 0, false
}

// Index into the cycle for a huge step count. To get the state at step
// `target`, simulate to the step that this procedure returns.
cycle_at :: proc(offset, period, target: int) -> int {
	if target < offset || period == 0 {
		return target
	}
	return offset + (target - offset) % period
}
