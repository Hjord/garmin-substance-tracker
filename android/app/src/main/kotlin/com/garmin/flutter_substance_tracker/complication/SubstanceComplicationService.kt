package com.garmin.flutter_substance_tracker.complication

import androidx.wear.watchface.complications.data.*
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceService
import com.garmin.flutter_substance_tracker.NativeDataStore

class SubstanceComplicationService : ComplicationDataSourceService() {

    override fun getPreviewData(type: ComplicationType): ComplicationData? {
        return createComplicationData(12.3, "mg", "Caffeine", type)
    }

    override fun onComplicationRequest(request: ComplicationRequest, listener: ComplicationRequestHandler) {
        val label = NativeDataStore.getLabel(this)
        val substanceName = NativeDataStore.getSubstanceName(this)
        val decayMode = NativeDataStore.getDecayMode(this)
        val halfLife = NativeDataStore.getHalfLife(this)
        val eliminationRate = NativeDataStore.getEliminationRate(this)
        val logsJson = NativeDataStore.getLogsJson(this)

        val level = com.garmin.flutter_substance_tracker.NativeSubstanceMath.getLevelAtTime(
            System.currentTimeMillis() / 1000,
            logsJson,
            decayMode,
            halfLife,
            eliminationRate
        )

        listener.onComplicationData(createComplicationData(level, label, substanceName, request.complicationType))
    }

    private fun createComplicationData(level: Double, label: String, substanceName: String, type: ComplicationType): ComplicationData? {
        val text = "%.1f".format(level)
        val contentDescription = "$substanceName Level"

        return when (type) {
            ComplicationType.SHORT_TEXT -> ShortTextComplicationData.Builder(
                text = PlainComplicationText.Builder(text).build(),
                contentDescription = PlainComplicationText.Builder(contentDescription).build()
            ).build()

            ComplicationType.RANGED_VALUE -> {
                RangedValueComplicationData.Builder(
                    value = level.toFloat(),
                    min = 0f,
                    max = 400f,
                    contentDescription = PlainComplicationText.Builder(contentDescription).build()
                ).setText(PlainComplicationText.Builder(text).build())
                .build()
            }
            else -> null
        }
    }
}
