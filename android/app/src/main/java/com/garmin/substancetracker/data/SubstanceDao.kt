package com.garmin.substancetracker.data

import androidx.room.*
import kotlinx.coroutines.flow.Flow

@Dao
interface SubstanceDao {
    @Query("SELECT * FROM substance_entries ORDER BY timestamp DESC")
    fun getAllEntries(): Flow<List<SubstanceEntry>>

    @Insert
    suspend fun insertEntry(entry: SubstanceEntry)

    @Delete
    suspend fun deleteEntry(entry: SubstanceEntry)

    @Query("DELETE FROM substance_entries")
    suspend fun clearAllEntries()

    @Query("SELECT * FROM substance_entries ORDER BY timestamp DESC LIMIT 1")
    suspend fun getLastEntry(): SubstanceEntry?

    @Query("DELETE FROM substance_entries WHERE id = (SELECT id FROM substance_entries ORDER BY timestamp DESC LIMIT 1)")
    suspend fun deleteLastEntry()

    @Query("SELECT * FROM substance_settings WHERE id = 0")
    fun getSettings(): Flow<SubstanceSettings?>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun saveSettings(settings: SubstanceSettings)
}
