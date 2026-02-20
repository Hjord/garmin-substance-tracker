package com.garmin.substancetracker.tile

import android.content.Context
import androidx.wear.tiles.*
import androidx.wear.tiles.DimensionBuilders.dp
import androidx.wear.tiles.LayoutElementBuilders.*
import androidx.wear.tiles.ModifiersBuilders.Clickable
import androidx.wear.tiles.RequestBuilders.ResourcesRequest
import androidx.wear.tiles.RequestBuilders.TileRequest
import androidx.wear.tiles.ResourceBuilders.Resources
import com.garmin.substancetracker.AppConfig
import com.garmin.substancetracker.MainActivity
import com.garmin.substancetracker.data.SubstanceDatabase
import com.garmin.substancetracker.data.SubstanceRepository
import com.garmin.substancetracker.model.SubstanceMath
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.first
import androidx.concurrent.futures.ResolvableFuture
import com.google.common.util.concurrent.ListenableFuture

class SubstanceTileService : TileService() {
    private val serviceScope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    private fun <T> CoroutineScope.future(block: suspend () -> T): ListenableFuture<T> {
        val future = ResolvableFuture.create<T>()
        launch {
            try {
                future.set(block())
            } catch (e: Exception) {
                future.setException(e)
            }
        }
        return future
    }

    override fun onTileRequest(requestParams: TileRequest): ListenableFuture<TileBuilders.Tile> {
        val database = SubstanceDatabase.getDatabase(this)
        val repository = SubstanceRepository(database.substanceDao())

        return serviceScope.future {
            val entries = repository.allEntries.first()
            val settings = repository.settings.first()
            val currentTime = System.currentTimeMillis() / 1000
            val level = SubstanceMath.getLevelAtTime(
                currentTime, entries, settings.halfLife, settings.eliminationRate, AppConfig.DECAY_MODE
            )

            TileBuilders.Tile.Builder()
                .setResourcesVersion("1")
                .setLayout(
                    Layout.Builder().setRoot(
                        Box.Builder()
                            .addContent(
                                Column.Builder()
                                    .addContent(
                                        Text.Builder()
                                            .setText("${AppConfig.SUBSTANCE_NAME} Level")
                                            .build()
                                    )
                                    .addContent(
                                        Text.Builder()
                                            .setText("%.1f %s".format(level, AppConfig.UNIT_LABEL))
                                            .build()
                                    )
                                    .build()
                            )
                            .setModifiers(
                                Modifiers.Builder()
                                    .setClickable(
                                        Clickable.Builder()
                                            .setOnClick(ActionBuilders.LaunchAction.Builder()
                                                .setAndroidActivity(ActionBuilders.AndroidActivity.Builder()
                                                    .setPackageName(packageName)
                                                    .setClassName(MainActivity::class.java.name)
                                                    .build())
                                                .build())
                                            .build()
                                    )
                                    .build()
                            )
                            .build()
                    ).build()
                ).build()
        }
    }

    override fun onResourcesRequest(requestParams: ResourcesRequest): ListenableFuture<Resources> {
        return serviceScope.future {
            Resources.Builder().setVersion("1").build()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        serviceScope.cancel()
    }
}
