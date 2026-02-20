package com.garmin.substancetracker.data

import com.garmin.substancetracker.AppConfig
import com.garmin.substancetracker.DecayMode
import com.garmin.substancetracker.model.SubstanceMath
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.firstOrNull
import kotlinx.coroutines.flow.map

class SubstanceRepository(private val substanceDao: SubstanceDao) {

    val allEntries: Flow<List<SubstanceEntry>> = substanceDao.getAllEntries()
    val settings: Flow<SubstanceSettings> = substanceDao.getSettings().map {
        it ?: SubstanceSettings(
            halfLife = AppConfig.DEFAULT_HALF_LIFE,
            eliminationRate = AppConfig.DEFAULT_ELIMINATION_RATE,
            sleepThreshold = AppConfig.DEFAULT_SLEEP_THRESHOLD,
            optimalThreshold = AppConfig.DEFAULT_OPTIMAL_THRESHOLD,
            maxThreshold = AppConfig.DEFAULT_MAX_THRESHOLD,
            showConcentration = AppConfig.SUPPORTS_CONCENTRATION
        )
    }

    suspend fun addEntry(timestamp: Long, amount: Double, name: String? = null) {
        substanceDao.insertEntry(SubstanceEntry(timestamp = timestamp, amount = amount, name = name))
    }

    suspend fun deleteEntry(entry: SubstanceEntry) {
        substanceDao.deleteEntry(entry)
    }

    suspend fun deleteLastEntry() {
        substanceDao.deleteLastEntry()
    }

    suspend fun clearAllEntries() {
        substanceDao.clearAllEntries()
    }

    suspend fun updateSettings(settings: SubstanceSettings) {
        substanceDao.saveSettings(settings)
    }

    // Logic for calculating current level
    suspend fun getCurrentLevel(): Double {
        val entries = allEntries.firstOrNull() ?: return 0.0
        val currentSettings = settings.firstOrNull() ?: return 0.0
        return SubstanceMath.getLevelAtTime(
            System.currentTimeMillis() / 1000,
            entries,
            currentSettings.halfLife,
            currentSettings.eliminationRate,
            AppConfig.DECAY_MODE
        )
    }
}
