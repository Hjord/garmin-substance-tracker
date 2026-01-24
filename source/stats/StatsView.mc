using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Time;
using Toybox.Time.Gregorian;

class StatsView extends WatchUi.View {
    private var _model;

    function initialize(model) {
        View.initialize();
        _model = model;
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var width = dc.getWidth();
        var height = dc.getHeight();
        var cx = width / 2;
        var cy = height / 2;
        
        // Fonts
        var titleFont = Graphics.FONT_MEDIUM;
        var statFont = Graphics.FONT_XTINY;
        var fhTitle = dc.getFontHeight(titleFont);
        var fhStat = dc.getFontHeight(statFont);
        
        // Spacing
        var titleGap = 10;
        var statGap = 5;
        
        // Calculate total content height to center it vertically
        // Content: Title + titleGap + 4 lines of stats (each fhStat) + 3 gaps between stats
        var totalHeight = fhTitle + titleGap + (4 * fhStat) + (3 * statGap);
        
        var currentY = cy - (totalHeight / 2);
        
        // Title
        dc.drawText(cx, currentY, titleFont, "Daily Stats", Graphics.TEXT_JUSTIFY_CENTER);
        currentY += fhTitle + titleGap;

        // Metric 1: Total Consumed
        var totalMg = _model.getDailyIntake();
        var totalStr = _model.formatAmount(totalMg.toFloat());
        drawMetric(dc, cx, currentY, "Total Intake", totalStr);
        currentY += fhStat + statGap;

        // Metric 2: Time above a stimulation threshold (caffeine-only)
        var timeLabel = "Time High";
        var timeStr = "N/A";
        if (Config.SUPPORTS_CONCENTRATION) {
            timeLabel = "Time > 1 " + Config.CONCENTRATION_UNIT_LABEL;
            var durationSeconds = _model.calculateDailyStimulationDuration(1.0);
            var hours = durationSeconds / 3600;
            var mins = (durationSeconds % 3600) / 60;
            timeStr = hours + "h " + mins + "m";
        }
        
        drawMetric(dc, cx, currentY, timeLabel, timeStr);
        currentY += fhStat + statGap;

        // Metric 3: Last Intake
        var lastTime = _model.getLastIntakeTime();
        var lastStr = "--:--";
        if (lastTime != null) {
            var info = Gregorian.info(new Time.Moment(lastTime), Time.FORMAT_SHORT);
            lastStr = info.hour.format("%02d") + ":" + info.min.format("%02d");
        }
        drawMetric(dc, cx, currentY, "Last Intake", lastStr);
        currentY += fhStat + statGap;

        // Metric 4: Sleep Safe
        var safeTime = _model.getSleepSafeTime();
        var safeStr = "Now";
        if (safeTime != null) {
            var info = Gregorian.info(new Time.Moment(safeTime), Time.FORMAT_SHORT);
            safeStr = info.hour.format("%02d") + ":" + info.min.format("%02d");
        }
        drawMetric(dc, cx, currentY, Config.THRESHOLD_LABEL + " Safe", safeStr);
    }

    private function drawMetric(dc, x, y, label, value) {
        var font = Graphics.FONT_XTINY;
        
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x - 5, y, font, label, Graphics.TEXT_JUSTIFY_RIGHT);
        
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + 5, y, font, value, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
