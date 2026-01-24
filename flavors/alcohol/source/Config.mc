//! Centralized configuration for the Alcohol Tracker flavor
//! This flavor is a proof of concept for white-label builds.

using Toybox.Graphics;

module Config {

    // ==================== Flavor Info ====================
    const FLAVOR_NAME = "alcohol";
    const SUBSTANCE_NAME = "Alcohol";
    const DECAY_MODE = :linear;
    const UNIT_LABEL = "‰";
    const SUPPORTS_CONCENTRATION = false;
    const CONCENTRATION_UNIT_LABEL = "";
    const CONCENTRATION_MODE = :none;
    const UNIT_FORMAT = "%.1f";
    const THRESHOLD_LABEL = "Drive";

    // ==================== Storage Keys ====================
    const STORAGE_LOGS_KEY = "alcohol_logs";
    const STORAGE_SETTINGS_KEY = "alcohol_user_settings";

    // ==================== App Info ====================
    const APP_VERSION = "1.0.0";

    // ==================== Pharmacokinetic Constants ====================

    //! Typical alcohol elimination rate (BAC decrease): ~0.015% per hour ≈ 0.15‰/hour
    //! Units: ‰/hour
    const DEFAULT_ELIMINATION_RATE = 0.15;

    //! Metabolism presets for alcohol (elimination rate in ‰/hour)
    const METABOLISM_SLOW_VALUE = 0.10;
    const METABOLISM_MEDIUM_VALUE = 0.15;
    const METABOLISM_FAST_VALUE = 0.20;

    //! Included for compatibility with shared code paths.
    const DEFAULT_HALF_LIFE = 5.0;
    const VOLUME_OF_DISTRIBUTION = 0.6;
    const DEFAULT_WEIGHT = 70.0;
    const LOG_RETENTION_HOURS = 48;

    // ==================== Threshold Defaults ====================

    //! Drive threshold in promille (‰). 0.5‰ = 0.05% BAC.
    const DEFAULT_SLEEP_THRESHOLD = 0.5;
    const DEFAULT_OPTIMAL_THRESHOLD = 0.3;
    const DEFAULT_MAX_THRESHOLD = 1.0;

    // ==================== Threshold Picker Settings ====================

    const MAX_THRESHOLD_VALUES = [0.5, 0.8, 1.0, 1.2, 1.5];

    const OPTIMAL_THRESHOLD_MIN = 0;
    const OPTIMAL_THRESHOLD_MAX = 3;
    const OPTIMAL_THRESHOLD_STEP = 1;

    const CUSTOM_AMOUNT_DEFAULT = 0.5;
    const CUSTOM_AMOUNT_MIN = 0;
    const CUSTOM_AMOUNT_MAX = 3;
    const CUSTOM_AMOUNT_STEP = 1;

    // ==================== Drink Definitions ====================

    //! Alcohol density used to compute grams of ethanol from volume/ABV.
    const ETHANOL_DENSITY_G_PER_ML = 0.789;

    //! Included for compatibility with shared code paths.
    const STANDARD_DRINK_GRAMS = 14.0;

    //! Widmark distribution factor (approx). Used to convert drink grams -> promille (‰)
    //! based on body weight.
    const DEFAULT_WIDMARK_R = 0.68;

    const DRINK_MENU = [
        { :id => :beer, :name => "Beer", :cl => 33.0, :abv => 5.0 },
        { :id => :wine, :name => "Wine", :cl => 15.0, :abv => 12.0 },
        { :id => :shot, :name => "Shot", :cl => 4.0, :abv => 40.0 }
    ];

    // ==================== UI Colors ====================

    const COLOR_BACKGROUND = Graphics.COLOR_BLACK;
    const COLOR_TEXT = Graphics.COLOR_WHITE;
    const COLOR_GAUGE_OK = Graphics.COLOR_GREEN;
    const COLOR_GAUGE_WARNING = Graphics.COLOR_RED;
    const COLOR_GAUGE_BORDER = Graphics.COLOR_LT_GRAY;

    // ==================== Helper Functions ====================

    function getDrinkLabel(drink) {
        var name = drink[:name];
        var cl = drink[:cl];
        var abv = drink[:abv];

        // Required by request: labels are volume/ABV (e.g., "33cl/5%")
        var detail = cl.format("%.0f") + "cl/" + abv.format("%.0f") + "%";

        if (UNIT_LABEL == null || UNIT_LABEL == "") {
            return name + " (" + detail + ")";
        }
        return name + " (" + detail + ")";
    }

    function getMetabolismLabel(value) {
        return value.format("%.2f") + "‰/h";
    }

    function getNextMetabolism(current) {
        // Cycle through: slow (0.10) -> medium (0.15) -> fast (0.20) -> slow
        if (current <= 0.12) {
            return METABOLISM_MEDIUM_VALUE;
        } else if (current <= 0.17) {
            return METABOLISM_FAST_VALUE;
        }
        return METABOLISM_SLOW_VALUE;
    }
}
