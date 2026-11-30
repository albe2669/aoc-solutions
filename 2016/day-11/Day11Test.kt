import common.Reader
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test

class Day11Test {
    private val day = Day11()

    private val example =
        """
    The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.
    The second floor contains a hydrogen generator.
    The third floor contains a lithium generator.
    The fourth floor contains nothing relevant.
    """.trimIndent()

    @Test
    fun `part1 example`() {
        assertEquals("11", day.part1(Reader.of(example)))
    }
}
