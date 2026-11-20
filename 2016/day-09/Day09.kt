import common.Reader

class Day09 : common.Day {
  override val name = "Day 9"

  fun decompressedLength(s: String, recur: Boolean): Long {
    var length = 0L
    var i = 0
    while (i < s.length) {
      if (s[i] == '(') {
        val end = s.indexOf(')', i)
        val marker = s.substring(i + 1, end)
        val (numChars, repeat) = marker.split('x').map { it.toInt() }
        val segment = s.substring(end + 1, end + 1 + numChars)
        if (recur)
          length += repeat * decompressedLength(segment, true)
        else
          length += repeat * numChars
        i = end + 1 + numChars
      } else {
        length++
        i++
      }
    }
    return length
  }

  override fun part1(reader: Reader): String {
    val input = reader.allString().trim()
    return decompressedLength(input, false).toString()
  }

  override fun part2(reader: Reader): String {
    val input = reader.allString().trim()
    return decompressedLength(input, true).toString()
  }
}
