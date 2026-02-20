package com.garmin.substancetracker

enum class DecayMode { EXPONENTIAL, LINEAR }

object AppConfig {
    const val SUBSTANCE_NAME = "Alcohol"
    val DECAY_MODE = DecayMode.LINEAR
    const val UNIT_LABEL = "‰"
    const val SUPPORTS_CONCENTRATION = false
    const val CONCENTRATION_UNIT_LABEL = ""

    const val DEFAULT_HALF_LIFE = 5.0
    const val DEFAULT_ELIMINATION_RATE = 0.15
    const val VOLUME_OF_DISTRIBUTION = 0.6
    const val DEFAULT_WEIGHT = 70.0

    const val DEFAULT_SLEEP_THRESHOLD = 0.5
    const val DEFAULT_OPTIMAL_THRESHOLD = 0.3
    const val DEFAULT_MAX_THRESHOLD = 1.0

    const val ETHANOL_DENSITY_G_PER_ML = 0.789
    const val DEFAULT_WIDMARK_R = 0.68
    const val STANDARD_DRINK_GRAMS = 14.0

    val DRINK_MENU = listOf(
        com.garmin.substancetracker.model.Drink("beer", "Beer", cl = 33.0, abv = 5.0),
        com.garmin.substancetracker.model.Drink("wine", "Wine", cl = 15.0, abv = 12.0),
        com.garmin.substancetracker.model.Drink("shot", "Shot", cl = 4.0, abv = 40.0)
    )
}
