package com.garmin.flutter_substance_tracker.tile

import androidx.wear.tiles.*
import androidx.wear.tiles.LayoutElementBuilders.*
import androidx.wear.tiles.ModifiersBuilders.Clickable
import androidx.wear.tiles.RequestBuilders.ResourcesRequest
import androidx.wear.tiles.RequestBuilders.TileRequest
import androidx.wear.tiles.ResourceBuilders.Resources
import com.garmin.flutter_substance_tracker.MainActivity
import com.garmin.flutter_substance_tracker.NativeDataStore
import androidx.concurrent.futures.ResolvableFuture
import com.google.common.util.concurrent.ListenableFuture

class SubstanceTileService : TileService() {
    override fun onTileRequest(requestParams: TileRequest): ListenableFuture<TileBuilders.Tile> {
        val future = ResolvableFuture.create<TileBuilders.Tile>()

        val label = NativeDataStore.getLabel(this)
        val substanceName = NativeDataStore.getSubstanceName(this)
        val decayMode = NativeDataStore.getDecayMode(this)
        val halfLife = NativeDataStore.getHalfLife(this)
        val eliminationRate = NativeDataStore.getEliminationRate(this)
        val logsJson = NativeDataStore.getLogsJson(this)

        val level = NativeSubstanceMath.getLevelAtTime(
            System.currentTimeMillis() / 1000,
            logsJson,
            decayMode,
            halfLife,
            eliminationRate
        )

        val tile = TileBuilders.Tile.Builder()
            .setResourcesVersion("1")
            .setLayout(
                Layout.Builder().setRoot(
                    Box.Builder()
                        .addContent(
                            Column.Builder()
                                .addContent(Text.Builder().setText("$substanceName Level").build())
                                .addContent(Text.Builder().setText("%.1f $label".format(level)).build())
                                .build()
                        )
                        .setModifiers(
                            ModifiersBuilders.Modifiers.Builder()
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

        future.set(tile)
        return future
    }

    override fun onResourcesRequest(requestParams: ResourcesRequest): ListenableFuture<Resources> {
        val future = ResolvableFuture.create<Resources>()
        future.set(Resources.Builder().setVersion("1").build())
        return future
    }
}
