using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Application.Storage;
using Toybox.Time;
using Toybox.Math;
using Toybox.UserProfile;

//! Glance view for the widget loop
//! Shows current caffeine level with a gauge bar
(:glance)
class TrackerGlanceView extends WatchUi.GlanceView {

    //! Constructor
    function initialize() {
        GlanceView.initialize();
    }

    //! Update the glance view
    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        // Clear background
        dc.setColor(Config.COLOR_BACKGROUND, Config.COLOR_BACKGROUND);
        dc.clear();
        
        var font = Graphics.FONT_GLANCE;
        var fontHeight = dc.getFontHeight(font);
        var gaugeHeight = 12;
        var gap = 4;
        
        var totalContentHeight = fontHeight + gap + gaugeHeight;
        var startY = (height - totalContentHeight) / 2;
        
        var textX = 5;
        var textY = startY;
        
        var gaugeX = textX;
        var gaugeWidth = width - gaugeX - 5;
        var gaugeY = startY + fontHeight + gap;
        
        // Get current level from storage directly
        var currentLevel = getCurrentLevelFromStorage();
        var levelText = formatLevel(currentLevel);
        
        // Draw level text
        dc.setColor(Config.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, textY, font, levelText, Graphics.TEXT_JUSTIFY_LEFT);
        
        // Draw gauge bar
        drawGaugeBar(dc, gaugeX, gaugeY, gaugeWidth, gaugeHeight, currentLevel);
    }
    
    //! Get current level by reading storage directly
    private function getCurrentLevelFromStorage() {
        var logs = Storage.getValue(Config.STORAGE_LOGS_KEY);
        if (logs == null || !(logs instanceof Array) || logs.size() == 0) {
            return 0.0;
        }
        
        var settings = Storage.getValue(Config.STORAGE_SETTINGS_KEY);
        var halfLife = Config.DEFAULT_HALF_LIFE;
        var eliminationRate = Config.DEFAULT_ELIMINATION_RATE;
        if (settings != null && settings instanceof Dictionary && settings.hasKey("half_life")) {
            halfLife = settings["half_life"];
        }
        if (settings != null && settings instanceof Dictionary && settings.hasKey("elimination_rate")) {
            eliminationRate = settings["elimination_rate"];
        }
        
        var now = Time.now().value();
        var total = 0.0;
        
        for (var i = 0; i < logs.size(); i++) {
            var entry = logs[i];
            // Validate entry structure before accessing
            if (entry == null || !(entry instanceof Array) || entry.size() < 2) {
                continue;
            }
            var entryTime = entry[0];
            var entryAmount = entry[1];

            if (entryTime <= now) {
                var elapsedSeconds = now - entryTime;
                var elapsedHours = elapsedSeconds.toFloat() / 3600.0;
                if (Config.DECAY_MODE == :linear) {
                    var remaining = entryAmount.toFloat() - (eliminationRate * elapsedHours);
                    if (remaining > 0.0) {
                        total += remaining;
                    }
                } else {
                    // Guard against division by zero
                    if (halfLife <= 0) {
                        halfLife = Config.DEFAULT_HALF_LIFE;
                        if (halfLife <= 0) { halfLife = 5.0; }
                    }
                    var decayFactor = Math.pow(0.5, elapsedHours / halfLife);
                    total += entryAmount.toFloat() * decayFactor;
                }
            }
        }
        
        return total;
    }
    
    //! Get settings value or default
    private function getSettingOrDefault(key, defaultValue) {
        var settings = Storage.getValue(Config.STORAGE_SETTINGS_KEY);
        if (settings != null && settings instanceof Dictionary && settings.hasKey(key)) {
            return settings[key];
        }
        return defaultValue;
    }
    
    //! Format level for display
    private function formatLevel(amount) {
        var showConcentration = getSettingOrDefault("show_concentration", Config.SUPPORTS_CONCENTRATION);
        if (Config.SUPPORTS_CONCENTRATION && showConcentration) {
            var weight = Config.DEFAULT_WEIGHT;
            var profile = UserProfile.getProfile();
            if (profile != null && profile.weight != null) {
                weight = profile.weight.toFloat() / 1000.0;
            }

            if (Config.CONCENTRATION_MODE == :promille) {
                var r = Config.DEFAULT_WIDMARK_R;
                if (r <= 0 || weight <= 0) {
                    return "0.0 " + Config.CONCENTRATION_UNIT_LABEL;
                }
                var grams = amount * Config.STANDARD_DRINK_GRAMS;
                var conc = grams / (r * weight);
                return conc.format("%.1f") + " " + Config.CONCENTRATION_UNIT_LABEL;
            }

            var volumeOfDist = weight * Config.VOLUME_OF_DISTRIBUTION;
            if (volumeOfDist <= 0) {
                return "0.0 " + Config.CONCENTRATION_UNIT_LABEL;
            }
            var conc = amount / volumeOfDist;
            return conc.format("%.1f") + " " + Config.CONCENTRATION_UNIT_LABEL;
        }

        if (Config.UNIT_LABEL == null || Config.UNIT_LABEL == "") {
            return amount.format(Config.UNIT_FORMAT);
        }
        return amount.format(Config.UNIT_FORMAT) + " " + Config.UNIT_LABEL;
    }

    //! Draw the horizontal gauge bar
    private function drawGaugeBar(dc, x, y, width, height, currentLevel) {
        var maxThreshold = getSettingOrDefault("max_threshold", Config.DEFAULT_MAX_THRESHOLD);
        var sleepThreshold = getSettingOrDefault("sleep_threshold", Config.DEFAULT_SLEEP_THRESHOLD);

        // If threshold is stored as concentration (e.g., mg/L or ‰), convert to total units
        if (Config.SUPPORTS_CONCENTRATION && sleepThreshold <= 10.0) {
            var weight = Config.DEFAULT_WEIGHT;
            var profile = UserProfile.getProfile();
            if (profile != null && profile.weight != null) {
                weight = profile.weight.toFloat() / 1000.0;
            }

            if (Config.CONCENTRATION_MODE == :promille) {
                var r = Config.DEFAULT_WIDMARK_R;
                if (r > 0 && weight > 0) {
                    var grams = sleepThreshold * r * weight;
                    sleepThreshold = grams / Config.STANDARD_DRINK_GRAMS;
                } else {
                    sleepThreshold = 0.0;
                }
            } else {
                sleepThreshold = sleepThreshold * weight * Config.VOLUME_OF_DISTRIBUTION;
            }
        }
        
        // Guard against division by zero
        if (maxThreshold <= 0) {
            maxThreshold = 1.0;
        }

        // Calculate fill percentage
        var fillPercent = currentLevel / maxThreshold;
        if (fillPercent > 1.0) {
            fillPercent = 1.0;
        }

        var sleepPercent = sleepThreshold / maxThreshold;
        var fillWidth = (width * fillPercent).toNumber();
        var sleepX = x + (width * sleepPercent).toNumber();
        
        // Draw gauge background/border
        dc.setColor(Config.COLOR_GAUGE_BORDER, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(x, y, width, height);
        
        // Draw fill - green up to sleep threshold, red above
        if (fillWidth > 0) {
            if (currentLevel <= sleepThreshold) {
                dc.setColor(Config.COLOR_GAUGE_OK, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + 1, y + 1, fillWidth - 2, height - 2);
            } else {
                var greenWidth = (width * sleepPercent).toNumber();
                dc.setColor(Config.COLOR_GAUGE_OK, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + 1, y + 1, greenWidth - 1, height - 2);
                
                var redWidth = fillWidth - greenWidth;
                if (redWidth > 0) {
                    dc.setColor(Config.COLOR_GAUGE_WARNING, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(x + greenWidth, y + 1, redWidth - 1, height - 2);
                }
            }
        }
        
        // Draw threshold marker line
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(sleepX, y - 2, sleepX, y + height + 2);
    }
}
