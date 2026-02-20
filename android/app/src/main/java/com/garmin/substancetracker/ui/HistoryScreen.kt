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
import java.text.SimpleDateFormat
import java.util.*

@Composable
fun HistoryScreen(
    viewModel: SubstanceViewModel
) {
    val entries by viewModel.entries.collectAsState()
    val listState = rememberScalingLazyListState()
    val sdf = SimpleDateFormat("HH:mm (dd/MM)", Locale.getDefault())

    ScalingLazyColumn(
        modifier = Modifier.fillMaxSize(),
        state = listState,
        contentPadding = PaddingValues(horizontal = 8.dp, vertical = 32.dp)
    ) {
        item {
            ListHeader {
                Text(text = "History")
            }
        }

        if (entries.isEmpty()) {
            item {
                Text(text = "No logs found", style = MaterialTheme.typography.body2)
            }
        } else {
            items(entries) { entry ->
                Chip(
                    onClick = { /* Could add delete confirmation here */ },
                    label = { Text(entry.name ?: "Unknown") },
                    secondaryLabel = {
                        Text("${sdf.format(Date(entry.timestamp * 1000))} - ${"%.1f".format(entry.amount)}")
                    },
                    modifier = Modifier.fillMaxWidth()
                )
            }
        }
    }
}
