package com.garmin.substancetracker

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.Composable
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.wear.compose.navigation.SwipeDismissableNavHost
import androidx.wear.compose.navigation.composable
import androidx.wear.compose.navigation.rememberSwipeDismissableNavController
import com.garmin.substancetracker.data.SubstanceDatabase
import com.garmin.substancetracker.data.SubstanceRepository
import com.garmin.substancetracker.ui.AddEntryScreen
import com.garmin.substancetracker.ui.HistoryScreen
import com.garmin.substancetracker.ui.MainTrackerScreen
import com.garmin.substancetracker.ui.SettingsScreen
import com.garmin.substancetracker.ui.SubstanceViewModel
import com.garmin.substancetracker.ui.SubstanceViewModelFactory
import com.garmin.substancetracker.ui.theme.SubstanceTrackerTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val database = SubstanceDatabase.getDatabase(this)
        val repository = SubstanceRepository(database.substanceDao())
        val viewModelFactory = SubstanceViewModelFactory(repository)

        setContent {
            val viewModel: SubstanceViewModel = viewModel(factory = viewModelFactory)
            SubstanceTrackerApp(viewModel)
        }
    }
}

@Composable
fun SubstanceTrackerApp(viewModel: SubstanceViewModel) {
    val navController = rememberSwipeDismissableNavController()

    SubstanceTrackerTheme {
        SwipeDismissableNavHost(
            navController = navController,
            startDestination = "main"
        ) {
            composable("main") {
                MainTrackerScreen(
                    viewModel = viewModel,
                    onNavigateToAdd = { navController.navigate("add") },
                    onNavigateToSettings = { navController.navigate("settings") },
                    onNavigateToHistory = { navController.navigate("history") }
                )
            }
            composable("add") {
                AddEntryScreen(
                    viewModel = viewModel,
                    onNavigateBack = { navController.popBackStack() }
                )
            }
            composable("settings") {
                SettingsScreen(viewModel = viewModel)
            }
            composable("history") {
                HistoryScreen(viewModel = viewModel)
            }
        }
    }
}
