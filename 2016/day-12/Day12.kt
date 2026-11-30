import common.Reader

class Day12 : common.Day {
  override val name = "Day 12"

  fun isInt(s: String): Boolean {
    return s.matches(Regex("-?\\d+"))
  }

  fun solve(reader: Reader, registers: MutableMap<String, Int>): String {
    val lines = reader.allLines()
    var i = 0

    while (i < lines.size) {
      val line = lines[i]
      val parts = line.split(" ")
      val instruction = parts[0]
      val x = parts[1]
      val y = if (parts.size > 2) parts[2] else ""


      when (instruction) {
        "cpy" -> {
          val value = if (isInt(x)) x.toInt() else registers.getOrDefault(x, 0)
          registers[y] = value
          i++
        }

        "inc" -> {
          registers[x] = registers.getOrDefault(x, 0) + 1
          i++
        }

        "dec" -> {
          registers[x] = registers.getOrDefault(x, 0) - 1
          i++
        }

        "jnz" -> {
          val valueX = if (isInt(x)) x.toInt() else registers.getOrDefault(x, 0)
          val valueY = if (isInt(y)) y.toInt() else registers.getOrDefault(y, 0)
          if (valueX != 0) {
            i += valueY
          } else {
            i++
          }
        }

        else -> {
          throw IllegalArgumentException("Unknown instruction: $instruction")
        }
      }
    }


    return registers.getOrDefault("a", 0).toString()
  }


  override fun part1(reader: Reader): String = solve(reader, mutableMapOf())

  override fun part2(reader: Reader): String = solve(reader, mutableMapOf("c" to 1))
}
