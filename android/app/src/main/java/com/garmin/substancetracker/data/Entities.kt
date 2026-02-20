package com.garmin.substancetracker.data

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "substance_entries")
data class SubstanceEntry(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val timestamp: Long, // Unix timestamp in seconds
    val amount: Double,
    val name: String? = null
)

@Entity(tableName = "substance_settings")
data class SubstanceSettings(
    @PrimaryKey val id: Int = 0, // Single row for settings
    val halfLife: Double,
    val eliminationRate: Double,
    val sleepThreshold: Double,
    val optimalThreshold: Double,
    val maxThreshold: Double,
    val showConcentration: Boolean
)
