package com.garmin.substancetracker.model

data class Drink(
    val id: String,
    val name: String,
    val amount: Double = 0.0, // For caffeine
    val cl: Double = 0.0,     // For alcohol
    val abv: Double = 0.0     // For alcohol
)
