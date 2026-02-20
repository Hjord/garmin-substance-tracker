package com.garmin.substancetracker.complication

import androidx.wear.watchface.complications.data.*
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.SuspendingComplicationDataSourceService
import com.garmin.substancetracker.AppConfig
import com.garmin.substancetracker.data.SubstanceDatabase
import com.garmin.substancetracker.data.SubstanceRepository
import com.garmin.substancetracker.model.SubstanceMath
import kotlinx.coroutines.flow.first

class SubstanceComplicationService : SuspendingComplicationDataSourceService() {

    override fun getPreviewData(type: ComplicationType): ComplicationData? {
        return createComplicationData(12.3, type)
    }

    override suspend fun onComplicationRequest(request: ComplicationRequest): ComplicationData? {
        val database = SubstanceDatabase.getDatabase(this)
        val repository = SubstanceRepository(database.substanceDao())

        val entries = repository.allEntries.first()
        val settings = repository.settings.first()
        val currentTime = System.currentTimeMillis() / 1000
        val level = SubstanceMath.getLevelAtTime(
            currentTime, entries, settings.halfLife, settings.eliminationRate, AppConfig.DECAY_MODE
        )

        return createComplicationData(level, request.complicationType)
    }

    private fun createComplicationData(level: Double, type: ComplicationType): ComplicationData? {
        val text = "%.1f".format(level)
        val contentDescription = "${AppConfig.SUBSTANCE_NAME} Level"

        return when (type) {
            ComplicationType.SHORT_TEXT -> ShortTextComplicationData.Builder(
                text = PlainComplicationText.Builder(text).build(),
                contentDescription = PlainComplicationText.Builder(contentDescription).build()
            ).build()

            ComplicationType.RANGED_VALUE -> {
                val max = 400f // Default max
                RangedValueComplicationData.Builder(
                    value = level.toFloat(),
                    min = 0f,
                    max = max,
                    contentDescription = PlainComplicationText.Builder(contentDescription).build()
                ).setText(PlainComplicationText.Builder(text).build())
                .build()
            }
            else -> null
        }
    }
}
