# stdlib.md — Common library for Advent of Code

What to build once, per language, before a new year starts.

Rule: make every helper as generic as the language allows. Generic over key, value, element, and state types. No helper may assume a puzzle-specific shape. If a helper cannot be generic, it belongs in the day, not in the library.

## 1. Input and day harness

- Fast reader, with these methods:
    - next integer or float token (sign aware)
    - next token
    - next line
    - whole file
    - all lines as a slice
    - as grid ([][]u8 or [][]T)
    - as grid with mapping function (if possible) ([][]T)
    - as map from coord to value (map[Point]T)
- Integration into the aa cli: `./cli/`, with a `.year.yml`

Do not add error handling here. AoC input is always well formed, panic on bad input.

## 2. Parsing helpers

Regex or split-and-parse is the most used tool of all.

- `split_parse(pattern) -> []T` and `split_parse_n::<N>()` — split a string and parse each part.
- `strip_brackets(left, right)` — remove one layer of matching brackets.
- Regex helper that returns capture groups as values, and a variant that returns match positions.
- `signed/unsigned digit parse`, `parse at position`.

## 3. Set and counter

The most used structure across all years.

- `Set(K)` over a hash map: add, has, remove, len, to-slice, from-slice.
- Counter: hash map from key to count; helpers for top-k by count.
- Group-by: map from key to list.
- Bitset over small integer keys, as a fast Set variant.

## 4. Point and grid

Grids with direction deltas appear in every year.

### Types

- `Point` type: `x`, `y`; add, subtract, scale; equality and hash.
- Direction deltas: 4-way `[(0,-1),(0,1),(-1,0),(1,0)]` and 8-way; direction chars `U/D/L/R` to delta map; turn left/right.
- `manhattan(a, b)` = `|dx| + |dy|`.
- Dense grid: get/set with bounds check; `wrapping_get` for torus-style repeat; find a cell value; iterate all cells in row-major or column-major order.
- Sparse grid: coord-to-value map for infinite or mostly empty space.
- Neighbor function per topology: bounded, wrapping, 4-way, 8-way, diagonals. One function, no copy-paste per day. These prevent the main mistakes: missed neighbors and missing bounds checks.

### Walking

- Ray cast: step from a point in a direction until the edge or a stop value; return all cells seen or the first match.
- Line of sight: check whether a straight path between two points is free.
- Walk with wraparound: as ray cast, but with modulo on the dense grid.

### Checking and scanning

- `in_bounds(point)`; `is(point, value)`; `count_if(predicate)`.
- Find all cells, or the first cell, with a value or predicate.
- Match a pattern (string, shape) at a position, in one or all directions; word search.
- Iterate all windows of size k×k.

### Transforms

- `transpose(grid)`.
- Rotate 90 degrees; flip horizontal and vertical.
- Crop to a subgrid; insert a row or column; extract a row or column.
- Print the grid, for debug output.

## 5. Search

The second most used category.

- BFS with visited set, generic over state. Mark visited when you enqueue, not when you pop.
- Dijkstra with min-heap, generic over state. Must accept composite states such as (point, heading) or (point, heading, streak). Use a tie-breaker counter in the heap; skip stale entries on pop.
- A\*: Dijkstra plus a heuristic. `h = 0` gives Dijkstra, so one function covers both. Manhattan distance is the standard grid heuristic.
- DFS and flood fill. Include a backtracking subset-sum variant with pruning.
- Constraint search, SMT-lite: enumerate assignments over domains that satisfy arithmetic or bitwise constraints, with backtracking and pruning.
- State encoding: helpers that pack composite states into hashable keys or bit-packed integers.
- Topological sort (Kahn). Doubles as cycle detection.
- Max flow (Dinic): BFS level graph plus DFS blocking flow.
- Floyd–Warshall: all-pairs shortest paths on a small weighted graph, when every pair's distance is needed.
- Path reconstruction: keep a `came_from` map during search; helper that walks parent links back and returns the path in forward order.
- All-tied-paths search: Dijkstra variant that keeps a parent list per state, so all optimal paths can be counted or traced.
- Binary search over the answer space: for monotone predicates, find the smallest value where the predicate holds.

## 6. Combinatorics


- `permutations(n)`.
- `combinations(n, k)` — includes the pair case `k = 2`.
- Subsets — by recursion or by bitmask.
- `cartesian_product` over option lists.
- Cliques: enumerate k-cliques via set intersection; find the largest clique.

## 7. Priority queue (min-heap)

Required for Dijkstra/A*, top-k, and event-driven simulation. Generic over (priority, value) with a tie-breaker.

## 8. Queue and deque

- Deque with push and pop at both ends. Covers LIFO (stack) and FIFO (queue) use: BFS frontier, DFS stack, work queues, two-pointer scans.

## 9. Math

- `gcd`, `lcm` — the LCM trick bounds exponential growth.
- `powmod` — fast modular exponentiation.
- Sieve of multiples: `sum over divisors` style, `add value to all multiples`.
- `clamp`, `min`, `max` over slices.
- Linear equations: determinant and Cramer's rule for 2x2 and 3x3 systems.
- Disjoint set (union-find): find with path compression, union by rank. Groups items into connected components.

## 10. Memoization

Provide a memoize wrapper keyed by the argument tuple, or a by-hand `map[state]result` inside recursive functions.

## 11. Simulation
- Interpreter skeleton: register map plus program counter; fetch, dispatch via an opcode table, halt condition. The instruction set stays in the day; the skeleton is generic.
- Work queue loop: process a deque until empty or until a stop condition holds.
- Cycle detection: record each state in a set; on repeat, return the period and the offset. Use the period to extrapolate to a large step count.
