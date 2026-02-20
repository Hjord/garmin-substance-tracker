package com.garmin.flutter_substance_tracker

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.wear.tiles.TileService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceUpdateRequester
import android.content.ComponentName
import com.garmin.flutter_substance_tracker.tile.SubstanceTileService
import com.garmin.flutter_substance_tracker.complication.SubstanceComplicationService

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.garmin.substancetracker/updates"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "updateData") {
                val label = call.argument<String>("label") ?: ""
                val substanceName = call.argument<String>("substanceName") ?: ""
                val decayMode = call.argument<String>("decayMode") ?: "EXPONENTIAL"
                val halfLife = call.argument<Double>("halfLife") ?: 5.0
                val eliminationRate = call.argument<Double>("eliminationRate") ?: 0.0
                val logsJson = call.argument<String>("logsJson") ?: "[]"

                NativeDataStore.saveData(this, label, substanceName, decayMode, halfLife, eliminationRate, logsJson)

                updateTiles()
                updateComplications()

                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun updateTiles() {
        TileService.getUpdater(this).requestUpdate(SubstanceTileService::class.java)
    }

    private fun updateComplications() {
        ComplicationDataSourceUpdateRequester.view(this, ComponentName(this, SubstanceComplicationService::class.java)).requestUpdateAll()
    }
}
