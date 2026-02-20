package com.garmin.flutter_substance_tracker

import org.json.JSONArray
import kotlin.math.pow

object NativeSubstanceMath {
    fun getLevelAtTime(timestamp: Long, logsJson: String, decayMode: String, halfLife: Float, eliminationRate: Float): Double {
        val logs = JSONArray(logsJson)
        var total = 0.0

        for (i in 0 until logs.length()) {
            val log = logs.getJSONObject(i)
            val entryTime = log.getLong("timestamp")
            val entryAmount = log.getDouble("amount")

            if (entryTime <= timestamp) {
                val elapsedHours = (timestamp - entryTime).toDouble() / 3600.0
                total += calculateRemaining(entryAmount, elapsedHours, decayMode, halfLife, eliminationRate)
            }
        }
        return total
    }

    private fun calculateRemaining(dosage: Double, elapsedHours: Double, decayMode: String, halfLife: Float, eliminationRate: Float): Double {
        if (elapsedHours < 0) return 0.0

        return if (decayMode == "LINEAR") {
            val remaining = dosage - (eliminationRate * elapsedHours)
            if (remaining < 0.0) 0.0 else remaining
        } else {
            if (halfLife <= 0) return 0.0
            val decayFactor = 0.5.pow(elapsedHours / halfLife)
            dosage * decayFactor
        }
    }
}
