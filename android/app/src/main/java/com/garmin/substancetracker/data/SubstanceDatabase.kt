package com.garmin.substancetracker.data

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase

@Database(entities = [SubstanceEntry::class, SubstanceSettings::class], version = 1, exportSchema = false)
abstract class SubstanceDatabase : RoomDatabase() {
    abstract fun substanceDao(): SubstanceDao

    companion object {
        @Volatile
        private var INSTANCE: SubstanceDatabase? = null

        fun getDatabase(context: Context): SubstanceDatabase {
            return INSTANCE ?: synchronized(this) {
                val instance = Room.databaseBuilder(
                    context.applicationContext,
                    SubstanceDatabase::class.java,
                    "substance_database"
                ).build()
                INSTANCE = instance
                instance
            }
        }
    }
}
