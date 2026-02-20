package com.garmin.substancetracker.ui

import androidx.compose.foundation.layout.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material.*
import com.garmin.substancetracker.AppConfig

@Composable
fun AddEntryScreen(
    viewModel: SubstanceViewModel,
    onNavigateBack: () -> Unit
) {
    val listState = rememberScalingLazyListState()

    ScalingLazyColumn(
        modifier = Modifier.fillMaxSize(),
        state = listState,
        contentPadding = PaddingValues(horizontal = 8.dp, vertical = 32.dp)
    ) {
        item {
            ListHeader {
                Text(text = "Add ${AppConfig.SUBSTANCE_NAME}")
            }
        }

        // Alcohol flavor has different drink structure (cl, abv)
        // I'll handle it generically or with if/else

        // This is a simplified version. In a real app I'd use the drink definitions from AppConfig.
        // Since I'm remaking it, I'll hardcode or use a helper.

        items(AppConfig.DRINK_MENU) { drink ->
            Chip(
                onClick = {
                    val amount = if (AppConfig.DECAY_MODE == com.garmin.substancetracker.DecayMode.EXPONENTIAL) {
                        drink.amount
                    } else {
                        com.garmin.substancetracker.model.SubstanceMath.calculateAlcoholAmount(
                            drink.cl, drink.abv, AppConfig.DEFAULT_WEIGHT,
                            AppConfig.DEFAULT_WIDMARK_R, AppConfig.ETHANOL_DENSITY_G_PER_ML
                        )
                    }
                    viewModel.addEntry(amount, drink.name)
                    onNavigateBack()
                },
                label = { Text(drink.name) },
                secondaryLabel = {
                    if (AppConfig.DECAY_MODE == com.garmin.substancetracker.DecayMode.EXPONENTIAL) {
                        Text("${drink.amount.toInt()} mg")
                    } else {
                        Text("${drink.cl.toInt()}cl / ${drink.abv.toInt()}%")
                    }
                },
                modifier = Modifier.fillMaxWidth()
            )
        }

        item {
            Chip(
                onClick = {
                    viewModel.undoLastEntry()
                    onNavigateBack()
                },
                label = { Text("Undo Last") },
                colors = ChipDefaults.secondaryChipColors(),
                modifier = Modifier.fillMaxWidth()
            )
        }
    }
}
