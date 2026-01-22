using Toybox.Application;
using Toybox.Application.Storage;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Math;
using Toybox.UserProfile;
using Toybox.Lang;

//! Core data model for caffeine tracking
//! Handles storage, pharmacokinetic calculations, and settings
class CaffeineModel {

    // Storage keys
    private const STORAGE_LOGS_KEY = "caffeine_logs";
    private const STORAGE_SETTINGS_KEY = "user_settings";

    //! Caffeine log entries: Array of [timestamp, mg]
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

    //! Load caffeine logs from persistent storage
    function loadLogs() {
        var stored = Storage.getValue(STORAGE_LOGS_KEY);
        if (stored != null && stored instanceof Lang.Array) {
            _logs = stored;
        } else {
            _logs = [];
        }
    }

    //! Save caffeine logs to persistent storage
    function saveLogs() {
        Storage.setValue(STORAGE_LOGS_KEY, _logs);
    }

    //! Load user settings from persistent storage
    function loadSettings() {
        var stored = Storage.getValue(STORAGE_SETTINGS_KEY);
        if (stored != null && stored instanceof Lang.Dictionary) {
            _settings = stored;
        } else {
            _settings = {
                "half_life" => Config.DEFAULT_HALF_LIFE,
                "sleep_threshold" => Config.DEFAULT_SLEEP_THRESHOLD,
                "optimal_threshold" => Config.DEFAULT_OPTIMAL_THRESHOLD,
                "max_threshold" => Config.DEFAULT_MAX_THRESHOLD,
                "show_concentration" => true
            };
        }
    }

    //! Save user settings to persistent storage
    function saveSettings() {
        Storage.setValue(STORAGE_SETTINGS_KEY, _settings);
    }

    //! Add a new caffeine entry
    //! @param timestamp Unix timestamp of consumption
    //! @param mg Amount of caffeine in mg
    //! @param name Optional name of the drink
    function addEntry(timestamp, mg, name) {
        if (_logs == null) {
            _logs = [];
        }
        var entry = [timestamp, mg];
        if (name != null) {
            entry.add(name);
        }
        _logs.add(entry);
        saveLogs();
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
            var item = _logs[index];
            _logs.remove(item);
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
            var time = _logs[i][0];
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

    //! Get sleep threshold setting (mg)
    function getSleepThreshold() {
        var val = Config.DEFAULT_SLEEP_THRESHOLD;
        if (_settings != null && _settings.hasKey("sleep_threshold")) {
            val = _settings["sleep_threshold"];
        }
        
        // If value is small (<= 10.0), assume it's concentration (mg/L)
        // Convert to total mg for graph/calc
        if (val <= 10.0) {
            var weight = getUserWeight();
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
        return true;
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

    //! Calculate remaining caffeine from a single dose
    //! @param dosage Initial dose in mg
    //! @param elapsedHours Time since consumption
    //! @param halfLife Half-life in hours
    //! @return Remaining caffeine in mg
    function calculateRemaining(dosage, elapsedHours, halfLife) {
        if (elapsedHours < 0) {
            return 0.0;
        }
        // Formula: Remaining = Dosage * (0.5 ^ (ElapsedHours / HalfLife))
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
        var total = 0.0;
        
        for (var i = 0; i < _logs.size(); i++) {
            var entry = _logs[i];
            var entryTime = entry[0];
            var entryMg = entry[1];
            
            // Only count entries before the target time
            if (entryTime <= timestamp) {
                var elapsedSeconds = timestamp - entryTime;
                var elapsedHours = elapsedSeconds.toFloat() / 3600.0;
                total += calculateRemaining(entryMg.toFloat(), elapsedHours, halfLife);
            }
        }
        
        return total;
    }

    //! Convert mg to blood concentration (mg/l)
    //! @param totalMg Total caffeine in mg
    function getConcentration(totalMg) {
        var weight = getUserWeight();
        var volumeOfDistribution = weight * Config.VOLUME_OF_DISTRIBUTION;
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
            return profile.weight.toFloat() / 1000.0;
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

    //! Format a caffeine value for display
    //! @param mg Caffeine in mg
    function formatLevel(mg) {
        if (getShowConcentration()) {
            var conc = getConcentration(mg);
            return conc.format("%.1f") + " mg/l";
        } else {
            return mg.format("%.0f") + " mg";
        }
    }
}
