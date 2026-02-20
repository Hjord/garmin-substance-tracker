package com.garmin.substancetracker

enum class DecayMode { EXPONENTIAL, LINEAR }

object AppConfig {
    const val SUBSTANCE_NAME = "Caffeine"
    val DECAY_MODE = DecayMode.EXPONENTIAL
    const val UNIT_LABEL = "mg"
    const val SUPPORTS_CONCENTRATION = true
    const val CONCENTRATION_UNIT_LABEL = "mg/l"

    const val DEFAULT_HALF_LIFE = 5.0
    const val DEFAULT_ELIMINATION_RATE = 0.0
    const val VOLUME_OF_DISTRIBUTION = 0.6
    const val DEFAULT_WEIGHT = 70.0

    const val DEFAULT_SLEEP_THRESHOLD = 0.5
    const val DEFAULT_OPTIMAL_THRESHOLD = 200.0
    const val DEFAULT_MAX_THRESHOLD = 400.0

    val DRINK_MENU = listOf(
        com.garmin.substancetracker.model.Drink("espresso", "Espresso", amount = 64.0),
        com.garmin.substancetracker.model.Drink("coffee", "Coffee", amount = 95.0),
        com.garmin.substancetracker.model.Drink("tea", "Tea", amount = 47.0),
        com.garmin.substancetracker.model.Drink("soda", "Soda", amount = 40.0),
        com.garmin.substancetracker.model.Drink("energy", "Energy Drink", amount = 150.0)
    )
}
