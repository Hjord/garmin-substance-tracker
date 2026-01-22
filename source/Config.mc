//! Centralized configuration for the Caffeine Tracker app
//! Edit this file to adjust default values, drinks, and thresholds

using Toybox.Graphics;

module Config {

    // ==================== App Info ====================
    const APP_VERSION = "1.0.0";

    // ==================== Pharmacokinetic Constants ====================
    
    //! Default caffeine half-life in hours
    const DEFAULT_HALF_LIFE = 5.0;
    
    //! Volume of distribution (L/kg) - pharmacokinetic constant
    const VOLUME_OF_DISTRIBUTION = 0.6;
    
    //! Default user weight in kg (fallback if profile unavailable)
    const DEFAULT_WEIGHT = 70.0;
    
    //! How long to keep caffeine logs in hours
    const LOG_RETENTION_HOURS = 48;

    // ==================== Threshold Defaults ====================
    
    //! Default sleep threshold in mg/L (blood concentration)
    const DEFAULT_SLEEP_THRESHOLD = 0.5;
    
    //! Default optimal caffeine threshold in mg (total body)
    const DEFAULT_OPTIMAL_THRESHOLD = 200.0;
    
    //! Default max caffeine threshold in mg (total body)
    const DEFAULT_MAX_THRESHOLD = 400.0;

    // ==================== Threshold Picker Settings ====================
    
    //! Max threshold cycle values (for settings menu)
    const MAX_THRESHOLD_VALUES = [200.0, 300.0, 400.0, 500.0, 600.0];
    
    //! Optimal threshold picker range
    const OPTIMAL_THRESHOLD_MIN = 0;
    const OPTIMAL_THRESHOLD_MAX = 600;
    const OPTIMAL_THRESHOLD_STEP = 10;
    
    //! Custom amount picker range
    const CUSTOM_AMOUNT_DEFAULT = 100;
    const CUSTOM_AMOUNT_MIN = 0;
    const CUSTOM_AMOUNT_MAX = 500;
    const CUSTOM_AMOUNT_STEP = 5;

    // ==================== Metabolism Settings ====================
    
    //! Half-life presets: [value, label, lowerBound, upperBound]
    //! lowerBound/upperBound used to determine which label to show
    const METABOLISM_FAST_VALUE = 3.0;
    const METABOLISM_FAST_LABEL = "Fast (3h)";
    const METABOLISM_FAST_UPPER = 3.5;
    
    const METABOLISM_MEDIUM_VALUE = 5.0;
    const METABOLISM_MEDIUM_LABEL = "Medium (5h)";
    const METABOLISM_MEDIUM_LOWER = 4.5;
    const METABOLISM_MEDIUM_UPPER = 5.5;
    
    const METABOLISM_SLOW_VALUE = 7.0;
    const METABOLISM_SLOW_LABEL = "Slow (7h)";
    const METABOLISM_SLOW_LOWER = 6.5;

    // ==================== Drink Definitions ====================
    //! Each drink: [id, name, caffeine_mg]
    //! id is used for menu item identification
    
    const DRINK_ESPRESSO_ID = :espresso;
    const DRINK_ESPRESSO_NAME = "Espresso";
    const DRINK_ESPRESSO_MG = 64.0;
    
    const DRINK_COFFEE_ID = :coffee;
    const DRINK_COFFEE_NAME = "Coffee";
    const DRINK_COFFEE_MG = 95.0;
    
    const DRINK_TEA_ID = :tea;
    const DRINK_TEA_NAME = "Tea";
    const DRINK_TEA_MG = 47.0;
    
    const DRINK_SODA_ID = :soda;
    const DRINK_SODA_NAME = "Soda";
    const DRINK_SODA_MG = 40.0;
    
    const DRINK_ENERGY_ID = :energy;
    const DRINK_ENERGY_NAME = "Energy Drink";
    const DRINK_ENERGY_MG = 150.0;

    // ==================== UI Colors ====================
    
    const COLOR_BACKGROUND = Graphics.COLOR_BLACK;
    const COLOR_TEXT = Graphics.COLOR_WHITE;
    const COLOR_GAUGE_OK = Graphics.COLOR_GREEN;
    const COLOR_GAUGE_WARNING = Graphics.COLOR_RED;
    const COLOR_GAUGE_BORDER = Graphics.COLOR_LT_GRAY;

    // ==================== Helper Functions ====================
    
    //! Get drink menu label with caffeine amount
    function getDrinkLabel(name, mg) {
        return name + " (" + mg.format("%.0f") + "mg)";
    }
    
    //! Get metabolism label for a given half-life value
    function getMetabolismLabel(halfLife) {
        if (halfLife <= METABOLISM_FAST_UPPER) {
            return METABOLISM_FAST_LABEL;
        } else if (halfLife >= METABOLISM_SLOW_LOWER) {
            return METABOLISM_SLOW_LABEL;
        }
        return METABOLISM_MEDIUM_LABEL;
    }
    
    //! Cycle to next metabolism value based on current
    function getNextMetabolism(current) {
        if (current >= METABOLISM_MEDIUM_LOWER && current <= METABOLISM_MEDIUM_UPPER) {
            return METABOLISM_FAST_VALUE;
        } else if (current <= METABOLISM_FAST_UPPER) {
            return METABOLISM_SLOW_VALUE;
        }
        return METABOLISM_MEDIUM_VALUE;
    }
}
