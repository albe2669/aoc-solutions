import common.Reader
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test

class Day09Test {
  private val day = Day09()

  @Test
  fun `part1 example`() {
    assertEquals("6", day.part1(Reader.of("ADVENT")))
    assertEquals("7", day.part1(Reader.of("A(1x5)BC")))
    assertEquals("9", day.part1(Reader.of("(3x3)XYZ")))
    assertEquals("11", day.part1(Reader.of("A(2x2)BCD(2x2)EFG")))
    assertEquals("6", day.part1(Reader.of("(6x1)(1x3)A")))
    assertEquals("18", day.part1(Reader.of("X(8x2)(3x3)ABCY")))
  }

  @Test
  fun `part2 example`() {
    assertEquals("9", day.part2(Reader.of("(3x3)XYZ")))
    assertEquals("20", day.part2(Reader.of("X(8x2)(3x3)ABCY")))
    assertEquals("241920", day.part2(Reader.of("(27x12)(20x12)(13x14)(7x10)(1x12)A")))
    assertEquals("445", day.part2(Reader.of("(25x3)(3x3)ABC(2x3)XY(5x2)PQRSTX(18x9)(3x2)TWO(5x7)SEVEN")))
  }
}
