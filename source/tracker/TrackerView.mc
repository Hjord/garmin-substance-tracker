using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Timer;

//! Main graph view showing substance levels over time
class TrackerView extends WatchUi.View {

    //! Reference to the substance model
    private var _model;

    //! Timer for periodic updates
    private var _timer;
    private var _isViewActive = false;

    //! Cached time points for graph drawing (performance optimization)
    private var _cachedTimes = null;
    private var _cachedLogCount = -1;
    private var _cachedStartTime = 0;
    private var _cachedEndTime = 0;
    
    //! Graph drawing constants
    private const GRAPH_MARGIN_TOP = 75;
    private const GRAPH_MARGIN_BOTTOM = 60;
    private const GRAPH_MARGIN_LEFT = 35;
    private const GRAPH_MARGIN_RIGHT = 10;
    
    //! Colors
    private const COLOR_BACKGROUND = Graphics.COLOR_BLACK;
    private const COLOR_GRID = Graphics.COLOR_DK_GRAY;
    private const COLOR_CURVE = Graphics.COLOR_ORANGE;
    private const COLOR_CURVE_PROJECTION = Graphics.COLOR_YELLOW;
    private const COLOR_MAX_LINE = Graphics.COLOR_RED;
    private const COLOR_OPTIMAL_LINE = Graphics.COLOR_BLUE; // New optimal line
    private const COLOR_OPT_LINE = Graphics.COLOR_GREEN; // Renamed to Sleep line conceptually
    private const COLOR_NOW_LINE = Graphics.COLOR_BLUE;
    private const COLOR_TEXT = Graphics.COLOR_WHITE;

    //! Constructor
    //! @param model The caffeine data model
    function initialize(model) {
        View.initialize();
        _model = model;
        _timer = null;
    }

    //! Called when view becomes visible - start the update timer
    function onShow() {
        _isViewActive = true;
        // Invalidate cache when view shows (logs may have changed)
        _cachedTimes = null;
        if (_timer != null) {
            _timer.stop();
        }
        _timer = new Timer.Timer();
        // Update every 60 seconds (60000ms)
        _timer.start(method(:onTimerUpdate), 60000, true);
    }

    //! Called when view is hidden - stop the update timer
    function onHide() {
        _isViewActive = false;
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    //! Timer callback - request view update
    function onTimerUpdate() as Void {
        if (_isViewActive) {
            WatchUi.requestUpdate();
        }
    }

    //! Load resources
    function onLayout(dc) {
        // No XML layout - we draw everything programmatically
    }

    //! Update the view
    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        // Clear background
        dc.setColor(COLOR_BACKGROUND, COLOR_BACKGROUND);
        dc.clear();
        
        // Draw header info
        drawHeader(dc, width);
        
        // Draw the graph
        drawGraph(dc, width, height);
    }

    //! Draw header text with current level and projection
    private function drawHeader(dc, width) {
        var currentLevel = _model.getCurrentLevel();
        var levelText = Config.SUBSTANCE_NAME + " " + _model.formatLevel(currentLevel);
        
        // Current level
        dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, 25, Graphics.FONT_XTINY, levelText, Graphics.TEXT_JUSTIFY_CENTER);
        
        // Sleep safe projection
        var sleepSafeTime = _model.getSleepSafeTime();
        var projectionText;
        
        if (sleepSafeTime == null) {
            projectionText = "Below " + Config.THRESHOLD_LABEL + " threshold";
        } else {
            var info = Gregorian.info(new Time.Moment(sleepSafeTime), Time.FORMAT_SHORT);
            var threshold = _model.getSleepThreshold();
            var thresholdStr = _model.formatLevel(threshold);
            projectionText = "Below " + thresholdStr + " at " + 
                info.hour.format("%02d") + ":" + info.min.format("%02d");
        }
        
        dc.drawText(width / 2, 50, Graphics.FONT_XTINY, projectionText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    //! Draw the main caffeine graph
    private function drawGraph(dc, width, height) {
        // Calculate graph bounds
        var graphLeft = GRAPH_MARGIN_LEFT;
        var graphRight = width - GRAPH_MARGIN_RIGHT;
        var graphTop = GRAPH_MARGIN_TOP;
        var graphBottom = height - GRAPH_MARGIN_BOTTOM;
        var graphWidth = graphRight - graphLeft;
        var graphHeight = graphBottom - graphTop;
        
        // Time range: Dynamic based on first log but never before midnight today
        var now = Time.now();
        var nowTime = now.value();
        var startTime;
        var firstLogTime = _model.getFirstActiveLogTime();

        var nowInfo = Gregorian.info(now, Time.FORMAT_SHORT);
        var midnightToday = nowTime - (nowInfo.sec + (nowInfo.min * 60) + (nowInfo.hour * 3600));

        if (firstLogTime != null) {
            // Start from first log rounded down to nearest 4h (Local Time aligned)
            var info = Gregorian.info(new Time.Moment(firstLogTime), Time.FORMAT_SHORT);

            // Calculate how much time to subtract to get to the previous 4h boundary
            var excessSeconds = info.sec + (info.min * 60) + ((info.hour % 4) * 3600);

            startTime = firstLogTime - excessSeconds;
            if (startTime < midnightToday) {
                startTime = midnightToday;
            }
        } else {
            // Default: Midnight today (Local)
            startTime = midnightToday;
        }
        
        var endTime = startTime + (24 * 3600); // 24 hours later
        
        // Y-axis scale based on max threshold
        var maxY = _model.getMaxThreshold();
        var currentLevel = _model.getCurrentLevel();
        if (currentLevel > maxY) {
            maxY = currentLevel * 1.2; // Add 20% headroom
        }
        
        // Draw grid lines
        drawGrid(dc, graphLeft, graphTop, graphRight, graphBottom);
        
        // Draw threshold lines
        drawThresholdLines(dc, graphLeft, graphRight, graphTop, graphBottom, maxY);
        
        // Draw X-axis labels
        drawXAxisLabels(dc, graphLeft, graphRight, graphBottom, startTime);
        
        // Draw the caffeine curve
        drawLevelCurve(dc, graphLeft, graphTop, graphWidth, graphHeight, startTime, endTime, nowTime, maxY);
        
        // Draw the "now" line
        var nowX = graphLeft + ((nowTime - startTime).toFloat() / (endTime - startTime).toFloat() * graphWidth).toNumber();
        if (nowX >= graphLeft && nowX <= graphRight) {
            dc.setColor(COLOR_NOW_LINE, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(nowX, graphTop, nowX, graphBottom);
        }
    }

    //! Draw grid lines
    private function drawGrid(dc, left, top, right, bottom) {
        dc.setColor(COLOR_GRID, Graphics.COLOR_TRANSPARENT);
        
        var graphWidth = right - left;
        
        // Vertical grid lines every 4 hours (6 lines for 0h, 4h, 8h, 12h, 16h, 20h)
        for (var i = 0; i <= 6; i++) {
            var x = left + (graphWidth * i / 6);
            dc.drawLine(x, top, x, bottom);
        }
    }

    //! Draw threshold reference lines
    private function drawThresholdLines(dc, left, right, top, bottom, maxY) {
        var graphHeight = bottom - top;
        
        // Max threshold line (red)
        var maxThreshold = _model.getMaxThreshold();
        var maxY_pos = bottom - (maxThreshold / maxY * graphHeight).toNumber();
        if (maxY_pos >= top && maxY_pos <= bottom) {
            dc.setColor(COLOR_MAX_LINE, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(left, maxY_pos, right, maxY_pos);
            dc.drawText(left - 2, maxY_pos, Graphics.FONT_XTINY, "Max", Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        
        // Optimal threshold line (blue) - skip for alcohol flavor
        if (!(Config.FLAVOR_NAME != null && Config.FLAVOR_NAME.equals("alcohol"))) {
            var optimalThreshold = _model.getOptimalThreshold();
            var optY_pos = bottom - (optimalThreshold / maxY * graphHeight).toNumber();
            if (optY_pos >= top && optY_pos <= bottom) {
                dc.setColor(COLOR_OPTIMAL_LINE, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(left, optY_pos, right, optY_pos);
                dc.drawText(left - 2, optY_pos, Graphics.FONT_XTINY, "Opt", Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
        
        // Sleep threshold line (green)
        var sleepThreshold = _model.getSleepThreshold();
        var sleepY_pos = bottom - (sleepThreshold / maxY * graphHeight).toNumber();
        if (sleepY_pos >= top && sleepY_pos <= bottom) {
            dc.setColor(COLOR_OPT_LINE, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(left, sleepY_pos, right, sleepY_pos);
            var label = Config.THRESHOLD_LABEL;
            dc.drawText(left - 2, sleepY_pos, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    //! Draw X-axis time labels
    private function drawXAxisLabels(dc, left, right, bottom, startTime) {
        dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        
        var graphWidth = right - left;
        var info = Gregorian.info(new Time.Moment(startTime), Time.FORMAT_SHORT);
        var startHour = info.hour;
        
        for (var i = 0; i <= 6; i++) {
            var x = left + (graphWidth * i / 6);
            var h = (startHour + i * 4) % 24;
            dc.drawText(x, bottom + 5, Graphics.FONT_XTINY, h.toString(), Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    //! Draw the substance level curve
    private function drawLevelCurve(dc, graphLeft, graphTop, graphWidth, graphHeight, startTime, endTime, nowTime, maxY) {
        var timeRange = endTime - startTime;
        var numPoints = 48; // One point every 30 minutes
        var lastX = -1;
        var lastY = -1;

        // Check if we need to rebuild the cached times array
        var logCount = _model.getLogCount();
        var needsRebuild = (_cachedTimes == null ||
                           _cachedLogCount != logCount ||
                           _cachedStartTime != startTime ||
                           _cachedEndTime != endTime);

        if (needsRebuild) {
            _cachedTimes = buildSortedTimePoints(startTime, endTime, numPoints);
            _cachedLogCount = logCount;
            _cachedStartTime = startTime;
            _cachedEndTime = endTime;
        }

        // Guard against division by zero
        if (maxY <= 0) {
            maxY = 1.0;
        }

        for (var k = 0; k < _cachedTimes.size(); k++) {
            var pointTime = _cachedTimes[k];
            var level = _model.getLevelAtTime(pointTime);

            var x = graphLeft + ((pointTime - startTime).toFloat() / timeRange.toFloat() * graphWidth).toNumber();
            var y = graphTop + graphHeight - (level / maxY * graphHeight).toNumber();

            // Clamp Y to graph bounds
            if (y < graphTop) { y = graphTop; }
            if (y > graphTop + graphHeight) { y = graphTop + graphHeight; }

            if (lastX >= 0) {
                // Use different color for projection (future)
                if (pointTime > nowTime) {
                    dc.setColor(COLOR_CURVE_PROJECTION, Graphics.COLOR_TRANSPARENT);
                } else {
                    dc.setColor(COLOR_CURVE, Graphics.COLOR_TRANSPARENT);
                }
                dc.drawLine(lastX, lastY, x, y);
            }

            lastX = x;
            lastY = y;
        }
    }

    //! Build sorted array of time points for graph (called only when cache is invalidated)
    private function buildSortedTimePoints(startTime, endTime, numPoints) {
        var timeRange = endTime - startTime;
        var times = [];

        for (var i = 0; i <= numPoints; i++) {
            times.add(startTime + (timeRange * i / numPoints));
        }

        var logs = _model.getLogs();
        for (var j = 0; j < logs.size(); j++) {
            var entry = logs[j];
            // Validate entry structure before accessing
            if (entry == null || !(entry instanceof Array) || entry.size() < 1) {
                continue;
            }
            var logTime = entry[0];
            if (logTime >= startTime && logTime <= endTime) {
                times.add(logTime);
            }
        }

        // Insertion sort (O(n²) but only runs when cache is invalidated, not every frame)
        for (var a = 1; a < times.size(); a++) {
            var key = times[a];
            var b = a - 1;
            while (b >= 0 && times[b] > key) {
                times[b + 1] = times[b];
                b = b - 1;
            }
            times[b + 1] = key;
        }

        return times;
    }
}
