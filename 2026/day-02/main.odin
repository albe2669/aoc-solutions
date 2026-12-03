package main

import "core:fmt"
import "../common"

pattern := "roygbv"

get_next := proc(cur, instruction: u8) -> int {
  cur_index := 0
  instruction_index := 0

  for i in 0..<len(pattern) {
    if pattern[i] == cur {
      cur_index = i
    }
    if pattern[i] == instruction {
      instruction_index = i
    }
  }

  return (instruction_index - cur_index - 1 + len(pattern)) % len(pattern) + 1
}

part_1 :: proc(r: ^common.Reader) -> string {
  instruction, _ := common.next_line(r)

  cur_pos := 0
  cur_color := pattern[0]

  for i in 0..<len(instruction) {
    cur_pos += get_next(cur_color, instruction[i])
    cur_color = instruction[i]
  }

  return fmt.aprintf("%d", cur_pos)
}

part_2 :: proc(r: ^common.Reader) -> string {
  instruction, _ := common.next_line(r)

  instructs := common.Counter(u8){}
  for i in 0..<len(instruction) {
    common.counter_add(&instructs, instruction[i])
  }

  cur_color := pattern[0]
  length := 0

  for {
    best_dist := 0
    best_color := u8(0)
    for k, v in instructs.items {
      if v == 0 {
        continue
      }
      dist := get_next(cur_color, k)
      if dist > best_dist {
        best_dist = dist
        best_color = k
      }
    }

    if best_dist == 0 {
      break
    }

    length += best_dist
    cur_color = best_color
    common.counter_add(&instructs, best_color, -1)
  }

  return fmt.aprintf("%d", length)
}

main :: proc() {
	common.run_app("Day 2", part_1, part_2)
}
