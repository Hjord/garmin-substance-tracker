package com.garmin.substancetracker.ui

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material.*
import com.garmin.substancetracker.AppConfig

@Composable
fun SettingsScreen(
    viewModel: SubstanceViewModel
) {
    val settings by viewModel.settings.collectAsState()
    val listState = rememberScalingLazyListState()

    ScalingLazyColumn(
        modifier = Modifier.fillMaxSize(),
        state = listState,
        contentPadding = PaddingValues(horizontal = 8.dp, vertical = 32.dp)
    ) {
        item {
            ListHeader {
                Text(text = "Settings")
            }
        }

        settings?.let { s ->
            item {
                ToggleChip(
                    checked = s.showConcentration,
                    onCheckedChange = { viewModel.updateSettings(s.copy(showConcentration = it)) },
                    label = { Text("Show Concentration") },
                    toggleControl = {
                        Switch(checked = s.showConcentration)
                    },
                    modifier = Modifier.fillMaxWidth()
                )
            }

            item {
                Chip(
                    onClick = { /* Implement picker for metabolism */ },
                    label = { Text("Metabolism") },
                    secondaryLabel = {
                        Text(if (AppConfig.DECAY_MODE == com.garmin.substancetracker.DecayMode.EXPONENTIAL)
                            "Half-life: ${s.halfLife}h" else "Rate: ${s.eliminationRate}‰/h")
                    },
                    modifier = Modifier.fillMaxWidth()
                )
            }

            item {
                Chip(
                    onClick = { viewModel.clearAllData() },
                    label = { Text("Clear All Data") },
                    colors = ChipDefaults.secondaryChipColors(),
                    modifier = Modifier.fillMaxWidth()
                )
            }
        }
    }
}
