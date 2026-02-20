package com.garmin.flutter_substance_tracker

import android.content.Context

object NativeDataStore {
    private const val PREFS_NAME = "substance_tracker_prefs"

    fun saveData(context: Context, label: String, substanceName: String, decayMode: String, halfLife: Double, eliminationRate: Double, logsJson: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().apply {
            putString("label", label)
            putString("substanceName", substanceName)
            putString("decayMode", decayMode)
            putFloat("halfLife", halfLife.toFloat())
            putFloat("eliminationRate", eliminationRate.toFloat())
            putString("logsJson", logsJson)
            apply()
        }
    }

    fun getDecayMode(context: Context): String =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getString("decayMode", "EXPONENTIAL") ?: "EXPONENTIAL"

    fun getHalfLife(context: Context): Float =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getFloat("halfLife", 5.0f)

    fun getEliminationRate(context: Context): Float =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getFloat("eliminationRate", 0.0f)

    fun getLogsJson(context: Context): String =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getString("logsJson", "[]") ?: "[]"

    fun getLabel(context: Context): String =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getString("label", "") ?: ""

    fun getSubstanceName(context: Context): String =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getString("substanceName", "") ?: ""
}
