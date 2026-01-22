using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Application.Storage;
using Toybox.Time;
using Toybox.Math;
using Toybox.UserProfile;

//! Glance view for the widget loop
//! Shows current caffeine level with a gauge bar
(:glance)
class CaffeineGlanceView extends WatchUi.GlanceView {

    //! Colors
    private const COLOR_BACKGROUND = Graphics.COLOR_BLACK;
    private const COLOR_TEXT = Graphics.COLOR_WHITE;
    private const COLOR_GAUGE_GREEN = Graphics.COLOR_GREEN;
    private const COLOR_GAUGE_RED = Graphics.COLOR_RED;
    private const COLOR_GAUGE_BORDER = Graphics.COLOR_LT_GRAY;
    
    // Default values
    private const DEFAULT_HALF_LIFE = 5.0;
    private const DEFAULT_SLEEP_THRESHOLD = 50.0;
    private const DEFAULT_MAX_THRESHOLD = 400.0;
    private const DEFAULT_WEIGHT = 70.0;
    private const VOLUME_OF_DISTRIBUTION = 0.6;

    //! Constructor
    function initialize() {
        GlanceView.initialize();
    }

    //! Update the glance view
    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        // Clear background
        dc.setColor(COLOR_BACKGROUND, COLOR_BACKGROUND);
        dc.clear();
        
        var font = Graphics.FONT_XTINY;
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
        var levelText = "Caffeine - " + formatLevel(currentLevel);
        
        // Draw level text
        dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, textY, font, levelText, Graphics.TEXT_JUSTIFY_LEFT);
        
        // Draw gauge bar
        drawGaugeBar(dc, gaugeX, gaugeY, gaugeWidth, gaugeHeight, currentLevel);
    }
    
    //! Get current caffeine level by reading storage directly
    private function getCurrentLevelFromStorage() {
        var logs = Storage.getValue("caffeine_logs");
        if (logs == null || !(logs instanceof Array) || logs.size() == 0) {
            return 0.0;
        }
        
        var settings = Storage.getValue("user_settings");
        var halfLife = DEFAULT_HALF_LIFE;
        if (settings != null && settings instanceof Dictionary && settings.hasKey("half_life")) {
            halfLife = settings["half_life"];
        }
        
        var now = Time.now().value();
        var total = 0.0;
        
        for (var i = 0; i < logs.size(); i++) {
            var entry = logs[i];
            var entryTime = entry[0];
            var entryMg = entry[1];
            
            if (entryTime <= now) {
                var elapsedSeconds = now - entryTime;
                var elapsedHours = elapsedSeconds.toFloat() / 3600.0;
                var decayFactor = Math.pow(0.5, elapsedHours / halfLife);
                total += entryMg.toFloat() * decayFactor;
            }
        }
        
        return total;
    }
    
    //! Get settings value or default
    private function getSettingOrDefault(key, defaultValue) {
        var settings = Storage.getValue("user_settings");
        if (settings != null && settings instanceof Dictionary && settings.hasKey(key)) {
            return settings[key];
        }
        return defaultValue;
    }
    
    //! Format caffeine level for display
    private function formatLevel(mg) {
        var showConcentration = getSettingOrDefault("show_concentration", true);
        if (showConcentration) {
            var weight = DEFAULT_WEIGHT;
            var profile = UserProfile.getProfile();
            if (profile != null && profile.weight != null) {
                weight = profile.weight.toFloat() / 1000.0;
            }
            var conc = mg / (weight * VOLUME_OF_DISTRIBUTION);
            return conc.format("%.1f") + " mg/l";
        } else {
            return mg.format("%.0f") + " mg";
        }
    }

    //! Draw the horizontal gauge bar
    private function drawGaugeBar(dc, x, y, width, height, currentLevel) {
        var maxThreshold = getSettingOrDefault("max_threshold", DEFAULT_MAX_THRESHOLD);
        var sleepThreshold = getSettingOrDefault("sleep_threshold", DEFAULT_SLEEP_THRESHOLD);
        
        // Calculate fill percentage
        var fillPercent = currentLevel / maxThreshold;
        if (fillPercent > 1.0) {
            fillPercent = 1.0;
        }
        
        var sleepPercent = sleepThreshold / maxThreshold;
        var fillWidth = (width * fillPercent).toNumber();
        var sleepX = x + (width * sleepPercent).toNumber();
        
        // Draw gauge background/border
        dc.setColor(COLOR_GAUGE_BORDER, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(x, y, width, height);
        
        // Draw fill - green up to sleep threshold, red above
        if (fillWidth > 0) {
            if (currentLevel <= sleepThreshold) {
                dc.setColor(COLOR_GAUGE_GREEN, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + 1, y + 1, fillWidth - 2, height - 2);
            } else {
                var greenWidth = (width * sleepPercent).toNumber();
                dc.setColor(COLOR_GAUGE_GREEN, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x + 1, y + 1, greenWidth - 1, height - 2);
                
                var redWidth = fillWidth - greenWidth;
                if (redWidth > 0) {
                    dc.setColor(COLOR_GAUGE_RED, Graphics.COLOR_TRANSPARENT);
                    dc.fillRectangle(x + greenWidth, y + 1, redWidth - 1, height - 2);
                }
            }
        }
        
        // Draw threshold marker line
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(sleepX, y - 2, sleepX, y + height + 2);
    }
}
