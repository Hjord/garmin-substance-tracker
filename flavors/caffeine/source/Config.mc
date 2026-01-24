//! Centralized configuration for the Caffeine Tracker app
//! Edit this file to adjust default values, drinks, and thresholds

using Toybox.Graphics;

module Config {

    // ==================== Flavor Info ====================
    const FLAVOR_NAME = "caffeine";
    const SUBSTANCE_NAME = "Caffeine";
    const DECAY_MODE = :exponential;
    const UNIT_LABEL = "mg";
    const SUPPORTS_CONCENTRATION = true;
    const CONCENTRATION_UNIT_LABEL = "mg/l";
    const CONCENTRATION_MODE = :mg_per_l;
    const UNIT_FORMAT = "%.0f";
    const THRESHOLD_LABEL = "Sleep";

    // ==================== Storage Keys ====================
    const STORAGE_LOGS_KEY = "caffeine_logs";
    const STORAGE_SETTINGS_KEY = "user_settings";

    // ==================== App Info ====================
    const APP_VERSION = "1.0.0";

    // ==================== Pharmacokinetic Constants ====================
    
    //! Default caffeine half-life in hours
    const DEFAULT_HALF_LIFE = 5.0;

    //! Default elimination rate for linear-decay substances (units/hour)
    //! Not used for caffeine, but included for cross-flavor compatibility.
    const DEFAULT_ELIMINATION_RATE = 0.0;

    //! Constants required by shared code paths (used by alcohol flavor).
    const ETHANOL_DENSITY_G_PER_ML = 0.789;
    const STANDARD_DRINK_GRAMS = 14.0;
    const DEFAULT_WIDMARK_R = 0.68;
    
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
    
    //! Drink Menu Definitions
    //! To add a new drink, simply append to this array
    const DRINK_MENU = [
        { :id => :espresso, :name => "Espresso",     :amount => 64.0 },
        { :id => :coffee,   :name => "Coffee",       :amount => 95.0 },
        { :id => :tea,      :name => "Tea",          :amount => 47.0 },
        { :id => :soda,     :name => "Soda",         :amount => 40.0 },
        { :id => :energy,   :name => "Energy Drink", :amount => 150.0 }
    ];

    // ==================== UI Colors ====================
    
    const COLOR_BACKGROUND = Graphics.COLOR_BLACK;
    const COLOR_TEXT = Graphics.COLOR_WHITE;
    const COLOR_GAUGE_OK = Graphics.COLOR_GREEN;
    const COLOR_GAUGE_WARNING = Graphics.COLOR_RED;
    const COLOR_GAUGE_BORDER = Graphics.COLOR_LT_GRAY;

    // ==================== Helper Functions ====================
    
    //! Get drink menu label with caffeine amount
    function getDrinkLabel(drink) {
        var name = drink[:name];
        var amount = drink[:amount];
        if (UNIT_LABEL == null || UNIT_LABEL == "") {
            return name + " (" + amount.format("%.0f") + ")";
        }
        return name + " (" + amount.format("%.0f") + " " + UNIT_LABEL + ")";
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
