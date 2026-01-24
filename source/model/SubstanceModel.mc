using Toybox.Application;
using Toybox.Application.Storage;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Math;
using Toybox.UserProfile;
using Toybox.Lang;

//! Core data model for substance tracking
//! Handles storage, decay calculations, and settings
class SubstanceModel {

    //! Log entries: Array of [timestamp, amount, (optional) name]
    private var _logs;
    
    //! User settings dictionary
    private var _settings;

    //! Constructor - loads data from storage
    function initialize() {
        loadLogs();
        loadSettings();
        pruneLogs();
    }

    // ==================== Storage Functions ====================

    //! Load logs from persistent storage
    function loadLogs() {
        var stored = Storage.getValue(Config.STORAGE_LOGS_KEY);
        if (stored != null && stored instanceof Lang.Array) {
            _logs = stored;
        } else {
            _logs = [];
        }
    }

    //! Save logs to persistent storage
    function saveLogs() {
        Storage.setValue(Config.STORAGE_LOGS_KEY, _logs);
    }

    //! Load user settings from persistent storage
    function loadSettings() {
        var stored = Storage.getValue(Config.STORAGE_SETTINGS_KEY);
        if (stored != null && stored instanceof Lang.Dictionary) {
            _settings = stored;
        } else {
            _settings = {
                "half_life" => Config.DEFAULT_HALF_LIFE,
                "elimination_rate" => Config.DEFAULT_ELIMINATION_RATE,
                "sleep_threshold" => Config.DEFAULT_SLEEP_THRESHOLD,
                "optimal_threshold" => Config.DEFAULT_OPTIMAL_THRESHOLD,
                "max_threshold" => Config.DEFAULT_MAX_THRESHOLD,
                "show_concentration" => Config.SUPPORTS_CONCENTRATION
            };
        }
    }

    //! Save user settings to persistent storage
    function saveSettings() {
        Storage.setValue(Config.STORAGE_SETTINGS_KEY, _settings);
    }

    //! Add a new entry
    //! @param timestamp Unix timestamp of consumption
    //! @param amount Amount (in Config.UNIT_LABEL units)
    //! @param name Optional name of the drink
    function addEntry(timestamp, amount, name) {
        if (_logs == null) {
            _logs = [];
        }
        var entry = [timestamp, amount];
        if (name != null) {
            entry.add(name);
        }
        _logs.add(entry);
        saveLogs();
    }

    //! Convert a drink definition to an amount in the model's base units.
    //! For caffeine: returns mg.
    //! For alcohol: converts cl/% to promille (‰) using user weight + Widmark factor.
    function getDrinkAmount(drink) {
        if (drink == null) {
            return 0.0;
        }

        if (Config.FLAVOR_NAME != null && Config.FLAVOR_NAME.equals("alcohol")) {
            if (!drink.hasKey(:cl) || !drink.hasKey(:abv)) {
                return 0.0;
            }

            // Type check before toFloat() to avoid crashes with corrupted data
            var clVal = drink[:cl];
            var abvVal = drink[:abv];
            if (!(clVal instanceof Lang.Number || clVal instanceof Lang.Float) ||
                !(abvVal instanceof Lang.Number || abvVal instanceof Lang.Float)) {
                return 0.0;
            }

            var cl = clVal.toFloat();
            var abv = abvVal.toFloat();

            var ml = cl * 10.0;
            var grams = ml * (abv / 100.0) * Config.ETHANOL_DENSITY_G_PER_ML;

            var weight = getUserWeight();
            var r = Config.DEFAULT_WIDMARK_R;
            if (weight <= 0) {
                weight = Config.DEFAULT_WEIGHT;
            }
            if (r <= 0 || weight <= 0) {
                return 0.0;
            }

            // promille (‰) ≈ grams ethanol / (r * weightKg)
            return grams / (r * weight);
        }

        if (drink.hasKey(:amount)) {
            var amountVal = drink[:amount];
            // Type check before toFloat() to avoid crashes with corrupted data
            if (!(amountVal instanceof Lang.Number || amountVal instanceof Lang.Float)) {
                return 0.0;
            }
            return amountVal.toFloat();
        }

        return 0.0;
    }

    //! Remove the last entry (undo)
    //! @return true if an entry was removed, false if empty
    function removeLastEntry() {
        if (_logs != null && _logs.size() > 0) {
            _logs = _logs.slice(0, _logs.size() - 1);
            saveLogs();
            return true;
        }
        return false;
    }

    //! Remove entry at specific index
    function deleteEntry(index) {
        if (_logs != null && index >= 0 && index < _logs.size()) {
            // Use index-based removal to avoid issues with duplicate entries
            var newLogs = [];
            for (var i = 0; i < _logs.size(); i++) {
                if (i != index) {
                    newLogs.add(_logs[i]);
                }
            }
            _logs = newLogs;
            saveLogs();
            return true;
        }
        return false;
    }

    //! Remove entries older than LOG_RETENTION_HOURS
    function pruneLogs() {
        if (_logs == null || _logs.size() == 0) {
            return;
        }
        
        var now = Time.now().value();
        var cutoff = now - (Config.LOG_RETENTION_HOURS * 3600);
        var pruned = [];
        
        for (var i = 0; i < _logs.size(); i++) {
            var entry = _logs[i];
            // Validate entry structure before accessing
            if (entry == null || !(entry instanceof Lang.Array) || entry.size() < 2) {
                continue;
            }
            if (entry[0] >= cutoff) {
                pruned.add(entry);
            }
        }
        
        _logs = pruned;
        saveLogs();
    }

    //! Clear all logs
    function clearAllLogs() {
        _logs = [];
        saveLogs();
    }

    //! Get the number of log entries
    function getLogCount() {
        if (_logs == null) {
            return 0;
        }
        return _logs.size();
    }

    //! Get all logs
    function getLogs() {
        if (_logs == null) {
            return [];
        }
        return _logs;
    }

    //! Get the timestamp of the earliest log entry
    function getFirstActiveLogTime() {
        if (_logs == null || _logs.size() == 0) {
            return null;
        }
        
        var minTime = null;
        for (var i = 0; i < _logs.size(); i++) {
            var entry = _logs[i];
            // Validate entry structure before accessing
            if (entry == null || !(entry instanceof Lang.Array) || entry.size() < 1) {
                continue;
            }
            var time = entry[0];
            if (minTime == null || time < minTime) {
                minTime = time;
            }
        }
        return minTime;
    }

    // ==================== Settings Accessors ====================

    //! Get half-life setting
    function getHalfLife() {
        if (_settings != null && _settings.hasKey("half_life")) {
            return _settings["half_life"];
        }
        return Config.DEFAULT_HALF_LIFE;
    }

    //! Set half-life
    function setHalfLife(hours) {
        if (_settings == null) {
            loadSettings();
        }
        _settings["half_life"] = hours;
        saveSettings();
    }

    //! Get elimination rate setting (units/hour)
    function getEliminationRate() {
        if (_settings != null && _settings.hasKey("elimination_rate")) {
            return _settings["elimination_rate"];
        }
        return Config.DEFAULT_ELIMINATION_RATE;
    }

    //! Set elimination rate (units/hour)
    function setEliminationRate(rate) {
        if (_settings == null) {
            loadSettings();
        }
        _settings["elimination_rate"] = rate;
        saveSettings();
    }

    //! Get current metabolism value for the active decay mode
    function getMetabolismValue() {
        if (Config.DECAY_MODE == :linear) {
            return getEliminationRate();
        }
        return getHalfLife();
    }

    //! Set metabolism value for the active decay mode
    function setMetabolismValue(val) {
        if (Config.DECAY_MODE == :linear) {
            setEliminationRate(val);
            return;
        }
        setHalfLife(val);
    }

    //! Get sleep threshold setting (mg)
    function getSleepThreshold() {
        var val = Config.DEFAULT_SLEEP_THRESHOLD;
        if (_settings != null && _settings.hasKey("sleep_threshold")) {
            val = _settings["sleep_threshold"];
        }

        // If value is stored as concentration, convert to total units for graph/calc.
        if (Config.SUPPORTS_CONCENTRATION && val <= 10.0) {
            var weight = getUserWeight();

            if (Config.CONCENTRATION_MODE == :promille) {
                var r = Config.DEFAULT_WIDMARK_R;
                if (r <= 0 || weight <= 0) {
                    return 0.0;
                }
                // promille (‰) -> standard drinks
                var grams = val * r * weight;
                return grams / Config.STANDARD_DRINK_GRAMS;
            }

            // mg/L -> mg (using Vd)
            return val * weight * Config.VOLUME_OF_DISTRIBUTION;
        }
        return val;
    }
    
    //! Get raw sleep threshold setting (mg or mg/L)
    function getRawSleepThreshold() {
        if (_settings != null && _settings.hasKey("sleep_threshold")) {
            return _settings["sleep_threshold"];
        }
        return Config.DEFAULT_SLEEP_THRESHOLD;
    }

    //! Set sleep threshold
    function setSleepThreshold(val) {
        if (_settings == null) {
            loadSettings();
        }
        _settings["sleep_threshold"] = val;
        saveSettings();
    }

    //! Get optimal threshold setting (mg)
    function getOptimalThreshold() {
        if (_settings != null && _settings.hasKey("optimal_threshold")) {
            return _settings["optimal_threshold"];
        }
        return Config.DEFAULT_OPTIMAL_THRESHOLD;
    }

    //! Set optimal threshold
    function setOptimalThreshold(mg) {
        if (_settings == null) {
            loadSettings();
        }
        _settings["optimal_threshold"] = mg;
        saveSettings();
    }

    //! Get max threshold setting (mg)
    function getMaxThreshold() {
        if (_settings != null && _settings.hasKey("max_threshold")) {
            return _settings["max_threshold"];
        }
        return Config.DEFAULT_MAX_THRESHOLD;
    }

    //! Set max threshold
    function setMaxThreshold(mg) {
        if (_settings == null) {
            loadSettings();
        }
        _settings["max_threshold"] = mg;
        saveSettings();
    }

    //! Get whether to show concentration (mg/l) or total (mg)
    function getShowConcentration() {
        if (_settings != null && _settings.hasKey("show_concentration")) {
            return _settings["show_concentration"];
        }
        return Config.SUPPORTS_CONCENTRATION;
    }

    //! Set show concentration preference
    function setShowConcentration(show) {
        if (_settings == null) {
            loadSettings();
        }
        _settings["show_concentration"] = show;
        saveSettings();
    }

    // ==================== Pharmacokinetic Calculations ====================

    //! Calculate remaining amount from a single dose
    //! @param dosage Initial dose (in Config.UNIT_LABEL units)
    //! @param elapsedHours Time since consumption
    //! @param halfLife Half-life in hours (for exponential mode)
    //! @param eliminationRate Units/hour (for linear mode)
    //! @return Remaining amount in units
    function calculateRemaining(dosage, elapsedHours, halfLife, eliminationRate) {
        if (elapsedHours < 0) {
            return 0.0;
        }

        if (Config.DECAY_MODE == :linear) {
            var remaining = dosage - (eliminationRate * elapsedHours);
            if (remaining < 0.0) {
                return 0.0;
            }
            return remaining;
        }

        if (halfLife <= 0) {
            return 0.0;
        }

        // Exponential: Remaining = Dosage * (0.5 ^ (ElapsedHours / HalfLife))
        var decayFactor = Math.pow(0.5, elapsedHours / halfLife);
        return dosage * decayFactor;
    }

    //! Get current total caffeine level in mg
    function getCurrentLevel() {
        return getLevelAtTime(Time.now().value());
    }

    //! Get caffeine level at a specific time
    //! @param timestamp Unix timestamp to calculate for
    function getLevelAtTime(timestamp) {
        if (_logs == null || _logs.size() == 0) {
            return 0.0;
        }
        
        var halfLife = getHalfLife();
        var eliminationRate = getEliminationRate();
        var total = 0.0;
        
        for (var i = 0; i < _logs.size(); i++) {
            var entry = _logs[i];
            // Validate entry structure before accessing
            if (entry == null || !(entry instanceof Lang.Array) || entry.size() < 2) {
                continue;
            }
            var entryTime = entry[0];
            var entryAmount = entry[1];

            // Only count entries before the target time
            if (entryTime <= timestamp) {
                var elapsedSeconds = timestamp - entryTime;
                var elapsedHours = elapsedSeconds.toFloat() / 3600.0;
                total += calculateRemaining(entryAmount.toFloat(), elapsedHours, halfLife, eliminationRate);
            }
        }
        
        return total;
    }

    //! Convert mg to blood concentration (mg/l)
    //! @param totalMg Total caffeine in mg
    function getConcentration(totalMg) {
        if (!Config.SUPPORTS_CONCENTRATION) {
            return 0.0;
        }
        var weight = getUserWeight();

        if (Config.CONCENTRATION_MODE == :promille) {
            var r = Config.DEFAULT_WIDMARK_R;
            if (r <= 0 || weight <= 0) {
                return 0.0;
            }
            var grams = totalMg * Config.STANDARD_DRINK_GRAMS;
            return grams / (r * weight);
        }

        // Default: mg/L
        var volumeOfDistribution = weight * Config.VOLUME_OF_DISTRIBUTION;
        // Guard against division by zero
        if (volumeOfDistribution <= 0) {
            return 0.0;
        }
        return totalMg / volumeOfDistribution;
    }

    //! Get current caffeine as concentration
    function getCurrentConcentration() {
        return getConcentration(getCurrentLevel());
    }

    //! Get user weight from profile or use default
    function getUserWeight() {
        var profile = UserProfile.getProfile();
        if (profile != null && profile.weight != null) {
            // Garmin stores weight in grams
            var kg = profile.weight.toFloat() / 1000.0;
            if (kg > 0) {
                return kg;
            }
        }
        return Config.DEFAULT_WEIGHT;
    }

    //! Calculate when caffeine will drop below sleep threshold
    //! @return Unix timestamp when level drops below threshold, or null if already below
    function getSleepSafeTime() {
        var now = Time.now().value();
        var currentLevel = getCurrentLevel();
        var threshold = getSleepThreshold();
        
        // Already below threshold
        if (currentLevel <= threshold) {
            return null;
        }
        
        // Binary search for the time when level drops below threshold
        // Search up to 24 hours in the future
        var low = 0;
        var high = 24 * 3600; // 24 hours in seconds
        
        while (high - low > 60) { // Accuracy to 1 minute
            var mid = (low + high) / 2;
            var futureTime = now + mid;
            var futureLevel = getLevelAtTime(futureTime);
            
            if (futureLevel > threshold) {
                low = mid;
            } else {
                high = mid;
            }
        }
        
        return now + high;
    }

    //! Get the timestamp of the last caffeine intake
    //! @return Unix timestamp or null if no logs
    function getLastIntakeTime() {
        if (_logs == null || _logs.size() == 0) {
            return null;
        }
        var lastEntry = _logs[_logs.size() - 1];
        // Validate entry structure before accessing
        if (lastEntry == null || !(lastEntry instanceof Lang.Array) || lastEntry.size() < 1) {
            return null;
        }
        return lastEntry[0];
    }

    //! Get total caffeine consumed today (since midnight)
    //! @return Total mg consumed
    function getDailyIntake() {
        if (_logs == null || _logs.size() == 0) {
            return 0;
        }

        var today = Time.today().value();
        var total = 0;
        
        for (var i = 0; i < _logs.size(); i++) {
            var entry = _logs[i];
            // Validate entry structure before accessing
            if (entry == null || !(entry instanceof Lang.Array) || entry.size() < 2) {
                continue;
            }
            if (entry[0] >= today) {
                total += entry[1];
            }
        }
        
        return total;
    }

    //! Calculate total duration spent above a specific concentration threshold today
    //! @param thresholdConcentration Threshold in mg/L (default 1.0)
    //! @return Duration in seconds
    function calculateDailyStimulationDuration(thresholdConcentration) {
        if (!Config.SUPPORTS_CONCENTRATION) {
            return 0;
        }
        if (_logs == null || _logs.size() == 0) {
            return 0;
        }

        var now = Time.now().value();
        var today = Time.today().value();
        
        // Convert concentration threshold to total mg threshold
        // Total = Conc * Weight * VolumeDist
        var weight = getUserWeight();
        var thresholdMg = thresholdConcentration * weight * Config.VOLUME_OF_DISTRIBUTION;
        
        var totalSeconds = 0;
        var stepSeconds = 300; // Check every 5 minutes
        
        // Iterate from midnight to now
        for (var t = today; t <= now; t += stepSeconds) {
            var level = getLevelAtTime(t);
            if (level >= thresholdMg) {
                totalSeconds += stepSeconds;
            }
        }
        
        return totalSeconds;
    }

    //! Format a value for display (optionally as concentration)
    //! @param mg Amount in Config.UNIT_LABEL units
    function formatLevel(mg) {
        if (Config.SUPPORTS_CONCENTRATION && getShowConcentration()) {
            var conc = getConcentration(mg);
            return conc.format("%.1f") + " " + Config.CONCENTRATION_UNIT_LABEL;
        }

        if (Config.UNIT_LABEL == null || Config.UNIT_LABEL == "") {
            return mg.format(Config.UNIT_FORMAT);
        }
        return mg.format(Config.UNIT_FORMAT) + " " + Config.UNIT_LABEL;
    }

    //! Format an amount for display (always in Config.UNIT_LABEL units)
    function formatAmount(amount) {
        if (Config.UNIT_LABEL == null || Config.UNIT_LABEL == "") {
            return amount.format(Config.UNIT_FORMAT);
        }
        return amount.format(Config.UNIT_FORMAT) + " " + Config.UNIT_LABEL;
    }
}
