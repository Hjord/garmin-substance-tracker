package com.garmin.substancetracker.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material.*
import com.garmin.substancetracker.AppConfig
import com.garmin.substancetracker.data.SubstanceEntry
import com.garmin.substancetracker.data.SubstanceSettings
import com.garmin.substancetracker.model.SubstanceMath
import java.util.*
import java.text.SimpleDateFormat

@Composable
fun MainTrackerScreen(
    viewModel: SubstanceViewModel,
    onNavigateToAdd: () -> Unit,
    onNavigateToSettings: () -> Unit,
    onNavigateToHistory: () -> Unit
) {
    val entries by viewModel.entries.collectAsState()
    val settings by viewModel.settings.collectAsState()
    val currentTime = System.currentTimeMillis() / 1000

    Scaffold(
        timeText = { TimeText() },
        vignette = { Vignette(vignettePosition = VignettePosition.TopAndBottom) },
        positionIndicator = { PositionIndicator() }
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(top = 24.dp, bottom = 24.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            settings?.let { s ->
                val currentLevel = remember(currentTime, entries, s) {
                    SubstanceMath.getLevelAtTime(
                        currentTime, entries, s.halfLife, s.eliminationRate, AppConfig.DECAY_MODE
                    )
                }

                Text(
                    text = "${AppConfig.SUBSTANCE_NAME} ${formatLevel(currentLevel, s)}",
                    style = MaterialTheme.typography.caption2,
                    textAlign = TextAlign.Center
                )

                ProjectionText(currentTime, entries, s)

                Spacer(modifier = Modifier.height(8.dp))

                SubstanceGraph(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp),
                    entries = entries,
                    settings = s,
                    currentTime = currentTime,
                    currentLevel = currentLevel
                )

                Spacer(modifier = Modifier.height(4.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceEvenly
                ) {
                    Button(onClick = onNavigateToAdd) {
                        Text("+")
                    }
                    Button(onClick = onNavigateToSettings) {
                        Text("⚙")
                    }
                }
            } ?: Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                CircularProgressIndicator()
            }
        }
    }
}

@Composable
fun ProjectionText(currentTime: Long, entries: List<SubstanceEntry>, settings: SubstanceSettings) {
    val projectionTime = remember(currentTime, entries, settings) {
        val currentLevel = SubstanceMath.getLevelAtTime(
            currentTime, entries, settings.halfLife, settings.eliminationRate, AppConfig.DECAY_MODE
        )

        if (currentLevel > settings.sleepThreshold) {
            var low = 0L
            var high = 24 * 3600L
            while (high - low > 60) {
                val mid = (low + high) / 2
                val futureLevel = SubstanceMath.getLevelAtTime(
                    currentTime + mid, entries, settings.halfLife, settings.eliminationRate, AppConfig.DECAY_MODE
                )
                if (futureLevel > settings.sleepThreshold) {
                    low = mid
                } else {
                    high = mid
                }
            }
            currentTime + high
        } else null
    }

    val text = if (projectionTime == null) {
        "Below threshold"
    } else {
        val sdf = SimpleDateFormat("HH:mm", Locale.getDefault())
        "Safe at ${sdf.format(Date(projectionTime * 1000))}"
    }

    Text(
        text = text,
        style = MaterialTheme.typography.caption3,
        textAlign = TextAlign.Center
    )
}

@Composable
fun SubstanceGraph(
    modifier: Modifier,
    entries: List<SubstanceEntry>,
    settings: SubstanceSettings,
    currentTime: Long,
    currentLevel: Double
) {
    val graphPoints = remember(entries, settings, currentTime) {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis / 1000
        val endTime = startTime + 24 * 3600

        val maxY = settings.maxThreshold.coerceAtLeast(currentLevel * 1.2).coerceAtLeast(1.0)

        val points = mutableListOf<Offset>()
        val numPoints = 50
        val step = (endTime - startTime) / numPoints

        for (i in 0..numPoints) {
            val t = startTime + i * step
            val level = SubstanceMath.getLevelAtTime(t, entries, settings.halfLife, settings.eliminationRate, AppConfig.DECAY_MODE)
            points.add(Offset(t.toFloat(), level.toFloat()))
        }
        Triple(points, startTime to endTime, maxY)
    }

    Canvas(modifier = modifier) {
        val (points, timeRange, maxY) = graphPoints
        val (startTime, endTime) = timeRange
        val width = size.width
        val height = size.height

        // Draw thresholds
        val sleepY = height - (settings.sleepThreshold / maxY * height).toFloat()
        drawLine(Color.Green, Offset(0f, sleepY), Offset(width, sleepY), strokeWidth = 1f)

        val maxThresholdY = height - (settings.maxThreshold / maxY * height).toFloat()
        drawLine(Color.Red, Offset(0f, maxThresholdY), Offset(width, maxThresholdY), strokeWidth = 1f)

        // Draw level curve
        val path = Path()
        points.forEachIndexed { i, pt ->
            val x = (pt.x - startTime).toFloat() / (endTime - startTime) * width
            val y = height - (pt.y / maxY * height).toFloat()
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }

        drawPath(path, Color.Yellow, style = Stroke(width = 2.dp.toPx()))

        // Current time line
        val nowX = (currentTime - startTime).toFloat() / (endTime - startTime) * width
        if (nowX in 0f..width) {
            drawLine(Color.Blue, Offset(nowX, 0f), Offset(nowX, height), strokeWidth = 2f)
        }
    }
}

fun formatLevel(level: Double, settings: SubstanceSettings): String {
    return if (AppConfig.SUPPORTS_CONCENTRATION && settings.showConcentration) {
        val conc = SubstanceMath.getConcentration(level, AppConfig.DEFAULT_WEIGHT, true, AppConfig.VOLUME_OF_DISTRIBUTION)
        "%.1f %s".format(conc, AppConfig.CONCENTRATION_UNIT_LABEL)
    } else {
        "%.0f %s".format(level, AppConfig.UNIT_LABEL)
    }
}
