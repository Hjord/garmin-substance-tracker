package com.garmin.substancetracker.model

import com.garmin.substancetracker.AppConfig
import com.garmin.substancetracker.DecayMode
import com.garmin.substancetracker.data.SubstanceEntry
import kotlin.math.pow

object SubstanceMath {

    fun calculateRemaining(
        dosage: Double,
        elapsedHours: Double,
        halfLife: Double,
        eliminationRate: Double,
        decayMode: DecayMode
    ): Double {
        if (elapsedHours < 0) return 0.0

        return when (decayMode) {
            DecayMode.LINEAR -> {
                val remaining = dosage - (eliminationRate * elapsedHours)
                if (remaining < 0.0) 0.0 else remaining
            }
            DecayMode.EXPONENTIAL -> {
                if (halfLife <= 0) return 0.0
                val decayFactor = 0.5.pow(elapsedHours / halfLife)
                dosage * decayFactor
            }
        }
    }

    fun getLevelAtTime(
        timestamp: Long,
        entries: List<SubstanceEntry>,
        halfLife: Double,
        eliminationRate: Double,
        decayMode: DecayMode
    ): Double {
        var total = 0.0
        for (entry in entries) {
            if (entry.timestamp <= timestamp) {
                val elapsedSeconds = timestamp - entry.timestamp
                val elapsedHours = elapsedSeconds.toDouble() / 3600.0
                total += calculateRemaining(entry.amount, elapsedHours, halfLife, eliminationRate, decayMode)
            }
        }
        return total
    }

    fun getConcentration(
        totalAmount: Double,
        weight: Double,
        supportsConcentration: Boolean,
        volumeOfDistribution: Double
    ): Double {
        if (!supportsConcentration) return 0.0
        val vd = weight * volumeOfDistribution
        if (vd <= 0) return 0.0
        return totalAmount / vd
    }

    fun calculateAlcoholAmount(
        cl: Double,
        abv: Double,
        weight: Double,
        r: Double,
        ethanolDensity: Double
    ): Double {
        val ml = cl * 10.0
        val grams = ml * (abv / 100.0) * ethanolDensity
        if (r <= 0 || weight <= 0) return 0.0
        return grams / (r * weight)
    }
}
