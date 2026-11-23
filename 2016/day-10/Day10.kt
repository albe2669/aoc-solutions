import common.Reader

class Day10 : common.Day {
  override val name = "Day 10"

  class Bot(
    val id: Int,
  ) {
    var low: Int? = null
    var high: Int? = null

    fun receive(value: Int) {
      if (low == null || value < low!!) {
        high = low
        low = value
      } else if (high == null || value > high!!) {
        high = value
      }
    }

    fun hasTwoValues(): Boolean = low != null && high != null

    override fun toString(): String = "Bot(id=$id, low=$low, high=$high)"
  }

  fun parse(reader: Reader): Pair<List<Pair<Int, Int>>, MutableMap<Int, Pair<Pair<String, Int>, Pair<String, Int>>>> {
    val valueInstructions = mutableListOf<Pair<Int, Int>>()
    val botInstructions = mutableMapOf<Int, Pair<Pair<String, Int>, Pair<String, Int>>>()

    for (line in reader.allLines()) {
      val parts = line.split(" ")

      when {
        parts[0] == "value" -> {
          val value = parts[1].toInt()
          val botId = parts[5].toInt()
          valueInstructions.add(Pair(value, botId))
        }

        parts[0] == "bot" -> {
          val botId = parts[1].toInt()
          val lowType = parts[5]
          val lowId = parts[6].toInt()
          val highType = parts[10]
          val highId = parts[11].toInt()

          botInstructions[botId] = Pair(Pair(lowType, lowId), Pair(highType, highId))
        }
      }
    }

    return Pair(valueInstructions, botInstructions)
  }

  fun simulate(reader: Reader): Pair<Map<Int, Bot>, Map<Int, Int>> {
    val bots = mutableMapOf<Int, Bot>()
    val outputs = mutableMapOf<Int, Int>()

    val queue = ArrayDeque<Bot>()

    val (valueInstructions, botInstructions) = parse(reader)
    for ((value, botId) in valueInstructions) {
      val bot = bots.getOrPut(botId) { Bot(botId) }
      bot.receive(value)

      if (bot.hasTwoValues()) {
        queue.add(bot)
      }
    }

    while (queue.isNotEmpty()) {
      val bot = queue.removeFirst()
      val (lowType, lowId) = botInstructions[bot.id]!!.first
      val (highType, highId) = botInstructions[bot.id]!!.second

      if (lowType == "bot") {
        val lowBot = bots.getOrPut(lowId) { Bot(lowId) }
        lowBot.receive(bot.low!!)
        if (lowBot.hasTwoValues()) {
          queue.add(lowBot)
        }
      } else if (lowType == "output") {
        outputs[lowId] = bot.low!!
      }

      if (highType == "bot") {
        val highBot = bots.getOrPut(highId) { Bot(highId) }
        highBot.receive(bot.high!!)
        if (highBot.hasTwoValues()) {
          queue.add(highBot)
        }
      } else if (highType == "output") {
        outputs[highId] = bot.high!!
      }
    }

    return Pair(bots, outputs)
  }

  override fun part1(reader: Reader): String {
    val (bots, _) = simulate(reader)
    for ((id, bot) in bots) {
      if (bot.low == 17 && bot.high == 61) {
        return id.toString()
      }
    }

    return "Not found"
  }

  override fun part2(reader: Reader): String {
    val (_, outputs) = simulate(reader)
    val product = (outputs[0] ?: 1) * (outputs[1] ?: 1) * (outputs[2] ?: 1)
    return product.toString()
  }
}
