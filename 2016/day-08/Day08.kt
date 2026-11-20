import common.Reader

class Day08 : common.Day {
  override val name = "Day 8"

  class Display(val width: Int, val height: Int) {
    private val pixels = Array(height) { BooleanArray(width) }

    fun rect(a: Int, b: Int) {
      for (y in 0 until b) {
        for (x in 0 until a) {
          pixels[y][x] = true
        }
      }
    }

    fun rotateRow(y: Int, by: Int) {
      val newRow = BooleanArray(width)
      for (x in 0 until width) {
        newRow[(x + by) % width] = pixels[y][x]
      }
      pixels[y] = newRow
    }

    fun rotateColumn(x: Int, by: Int) {
      val newCol = BooleanArray(height)
      for (y in 0 until height) {
        newCol[(y + by) % height] = pixels[y][x]
      }
      for (y in 0 until height) {
        pixels[y][x] = newCol[y]
      }
    }

    override fun toString(): String {
      return pixels.joinToString("\n") { row ->
        row.joinToString("") { if (it) "#" else "." }
      }
    }

    fun countLitPixels(): Int {
      return pixels.sumOf { row -> row.count { it } }
    }
  }

  fun process(reader: Reader): Display {
    return reader.allLines().fold(Display(50, 6)) { display, line ->
      val parts = line.split(" ")
      when (parts[0]) {
        "rect" -> {
          val (a, b) = parts[1].split("x").map { it.toInt() }
          display.rect(a, b)
        }

        "rotate" -> {
          val index = parts[2].split("=")[1].toInt()
          val by = parts[4].toInt()
          if (parts[1] == "row") {
            display.rotateRow(index, by)
          } else {
            display.rotateColumn(index, by)
          }
        }
      }
      display
    }
  }

  override fun part1(reader: Reader): String {
    return process(reader).countLitPixels().toString()
  }

  override fun part2(reader: Reader): String {
    return "\n" + process(reader).toString()
  }
}
