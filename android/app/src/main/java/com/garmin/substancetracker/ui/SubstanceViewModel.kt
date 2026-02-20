package com.garmin.substancetracker.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.garmin.substancetracker.data.SubstanceEntry
import com.garmin.substancetracker.data.SubstanceRepository
import com.garmin.substancetracker.data.SubstanceSettings
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

class SubstanceViewModel(private val repository: SubstanceRepository) : ViewModel() {

    val entries: StateFlow<List<SubstanceEntry>> = repository.allEntries
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5000), emptyList())

    val settings: StateFlow<SubstanceSettings?> = repository.settings
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5000), null)

    fun addEntry(amount: Double, name: String? = null) {
        viewModelScope.launch {
            repository.addEntry(System.currentTimeMillis() / 1000, amount, name)
        }
    }

    fun undoLastEntry() {
        viewModelScope.launch {
            repository.deleteLastEntry()
        }
    }

    fun clearAllData() {
        viewModelScope.launch {
            repository.clearAllEntries()
        }
    }

    fun updateSettings(newSettings: SubstanceSettings) {
        viewModelScope.launch {
            repository.updateSettings(newSettings)
        }
    }
}

class SubstanceViewModelFactory(private val repository: SubstanceRepository) : ViewModelProvider.Factory {
    override fun <T : ViewModel> create(modelClass: Class<T>): T {
        if (modelClass.isAssignableFrom(SubstanceViewModel::class.java)) {
            @Suppress("UNCHECKED_CAST")
            return SubstanceViewModel(repository) as T
        }
        throw IllegalArgumentException("Unknown ViewModel class")
    }
}
