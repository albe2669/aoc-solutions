package common

import "core:testing"
import container_queue "core:container/queue"

Sim_Insp :: struct {op: int, arg: int}

sim_inc :: proc(m: ^Interp(string, int), ins: Sim_Insp) {
	m.regs["x"] += ins.arg
}

sim_set :: proc(m: ^Interp(string, int), ins: Sim_Insp) {
	m.regs["y"] = ins.arg
}

sim_halt :: proc(m: ^Interp(string, int), ins: Sim_Insp) {
	m.halted = true
}

@(test)
sim_interp_test :: proc(t: ^testing.T) {
	ops := make(map[int]proc(^Interp(string, int), Sim_Insp))
	defer delete(ops)
	ops[1] = sim_inc
	ops[2] = sim_set
	ops[3] = sim_halt

	code := []Sim_Insp{{1, 5}, {2, 4}, {1, 7}, {3, 0}, {1, 100}}
	m := interp_new(string, int)
	defer delete(m.regs)

	testing.expect_value(t, interp_run(Sim_Insp, string, int, &m, code, ops), true)
	testing.expect_value(t, m.pc, 4)
	testing.expect_value(t, m.regs["x"], 12)
	testing.expect_value(t, m.regs["y"], 4)
	testing.expect_value(t, m.halted, true)

	// pc past the end of the code: same false, but halted stays false
	code2 := []Sim_Insp{{1, 1}}
	m2 := interp_new(string, int)
	defer delete(m2.regs)
	testing.expect_value(t, interp_run(Sim_Insp, string, int, &m2, code2, ops), false)
	testing.expect_value(t, m2.regs["x"], 1)
	testing.expect_value(t, m2.halted, false)

	// one dispatch per call
	m3 := interp_new(string, int)
	defer delete(m3.regs)
	testing.expect_value(t, interp_step(Sim_Insp, string, int, &m3, code, ops), true)
	testing.expect_value(t, m3.pc, 1)
	testing.expect_value(t, m3.regs["x"], 5)
}

sim_rq_total: int
sim_rq_stopped: bool

sim_rq_step :: proc(item: ^int, q: ^container_queue.Queue(int)) -> bool {
	sim_rq_total += item^
	if item^ >= 4 {
		sim_rq_stopped = true
		return false
	}
	container_queue.push_back(q, item^ * 2)
	return true
}

@(test)
sim_run_queue_test :: proc(t: ^testing.T) {
	q: container_queue.Queue(int)
	container_queue.init(&q)
	defer container_queue.destroy(&q)

	// 1, 2, 4 pop in order; the 4 stops the run before it can enqueue 8
	sim_rq_total = 0
	sim_rq_stopped = false
	container_queue.push_back(&q, 1)
	run_queue(int, &q, sim_rq_step)

	testing.expect_value(t, sim_rq_total, 7)
	testing.expect_value(t, sim_rq_stopped, true)
	testing.expect_value(t, container_queue.len(q), 0)
}

sim_double_mod :: proc(s: int) -> int {
	return (s * 2) % 100
}

sim_plus_one :: proc(s: int) -> int {
	return s + 1
}

@(test)
sim_cycle_test :: proc(t: ^testing.T) {
	// doubling mod 100: 1, 2, 4, 8, ...; 4 first repeats at index 22
	offset, period, ok := cycle_detect(int, 1, sim_double_mod)
	testing.expect_value(t, ok, true)
	testing.expect_value(t, offset, 2)
	testing.expect_value(t, period, 20)
	testing.expect_value(t, cycle_at(offset, period, 1_000_000_000), 20)
	testing.expect_value(t, cycle_at(offset, period, 23), 3)
	testing.expect_value(t, cycle_at(offset, period, 5), 5)

	// a state that never repeats gives ok=false
	offset2, period2, ok2 := cycle_detect(int, 0, sim_plus_one)
	testing.expect_value(t, ok2, false)
	testing.expect_value(t, offset2, 0)
	testing.expect_value(t, period2, 0)
}
