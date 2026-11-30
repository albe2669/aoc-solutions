import common.Reader

class Day11 : common.Day {
    override val name = "Day 11"

    private val genRe = Regex("(\\w+) generator")
    private val chipRe = Regex("(\\w+)-compatible")

    override fun part1(reader: Reader): String = solve(parse(reader)).toString()

    override fun part2(reader: Reader): String = solve(parse(reader) + List(2) { 0 }).toString()

    private fun parse(reader: Reader): List<Int> {
        val gens = mutableListOf<Pair<String, Int>>()
        val chips = mutableListOf<Pair<String, Int>>()
        reader.allLines().forEachIndexed { floor, line ->
            genRe.findAll(line).forEach { gens.add(it.groupValues[1] to floor) }
            chipRe.findAll(line).forEach { chips.add(it.groupValues[1] to floor) }
        }
        return gens.sortedBy { it.first }.map { g -> g.second * 4 + chips.first { it.first == g.first }.second }
    }

    private fun pack(
        elevator: Int,
        pairs: List<Int>,
    ): Long {
        val sorted = pairs.sorted()
        var state = elevator.toLong() shl 60
        for (i in sorted.indices) state = state or (sorted[i].toLong() shl (4 * i))
        return state
    }

    private fun solve(start: List<Int>): Int {
        val n = start.size
        val startState = pack(0, start)
        val goal = pack(3, List(n) { 15 })
        if (startState == goal) return 0
        val visited = mutableSetOf(startState)
        var frontier = mutableListOf(startState)
        var depth = 0
        while (frontier.isNotEmpty()) {
            depth++
            val next = mutableListOf<Long>()
            for (state in frontier) {
                for (neighbor in neighbors(state, n)) {
                    if (!visited.add(neighbor)) continue
                    if (neighbor == goal) return depth
                    next.add(neighbor)
                }
            }
            frontier = next
        }
        throw IllegalStateException("no solution")
    }

    private fun neighbors(
        state: Long,
        n: Int,
    ): List<Long> {
        val elevator = (state ushr 60).toInt()
        val pairs = IntArray(n) { ((state shr (4 * it)).toInt() and 15) }
        val gens = IntArray(4)
        val chips = IntArray(4)
        for (i in 0 until n) {
            gens[pairs[i] shr 2] = gens[pairs[i] shr 2] or (1 shl i)
            chips[pairs[i] and 3] = chips[pairs[i] and 3] or (1 shl i)
        }
        val items = mutableListOf<Pair<Int, Boolean>>()
        for (i in 0 until n) {
            if (pairs[i] shr 2 == elevator) items.add(i to true)
            if (pairs[i] and 3 == elevator) items.add(i to false)
        }
        val combos = mutableListOf<List<Pair<Int, Boolean>>>()
        for (a in items.indices) {
            combos.add(listOf(items[a]))
            for (b in a + 1 until items.size) combos.add(listOf(items[a], items[b]))
        }
        fun safeFloor(
            gens: Int,
            chips: Int,
        ): Boolean = gens == 0 || chips and gens.inv() == 0

        val out = mutableListOf<Long>()
        for (dir in intArrayOf(1, -1)) {
            val target = elevator + dir
            if (target !in 0..3) continue
            for (combo in combos) {
                val newGens = gens.copyOf()
                val newChips = chips.copyOf()
                val newPairs = pairs.copyOf()
                for ((i, isGen) in combo) {
                    if (isGen) {
                        newGens[elevator] = newGens[elevator] and (1 shl i).inv()
                        newGens[target] = newGens[target] or (1 shl i)
                    } else {
                        newChips[elevator] = newChips[elevator] and (1 shl i).inv()
                        newChips[target] = newChips[target] or (1 shl i)
                    }
                }
                for (i in 0 until n) {
                    val g = (0..3).first { floor -> newGens[floor] and (1 shl i) != 0 }
                    val c = (0..3).first { floor -> newChips[floor] and (1 shl i) != 0 }
                    newPairs[i] = g * 4 + c
                }
                if (!safeFloor(newGens[elevator], newChips[elevator])) continue
                if (!safeFloor(newGens[target], newChips[target])) continue
                out.add(pack(target, newPairs.toList()))
            }
        }
        return out
    }
}
