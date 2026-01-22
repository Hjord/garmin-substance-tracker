using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;

//! Custom view to pick time (HH:MM) with explicit Black background
class CustomTimePickerView extends WatchUi.View {

    private var _hour;
    private var _minute;
    private var _editMode; // 0 = Hour, 1 = Minute

    function initialize(hour, minute) {
        View.initialize();
        _hour = hour;
        _minute = minute;
        _editMode = 0; // Start editing Hour
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        // Clear background to BLACK
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        
        // Draw Title
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width/2, height * 0.2, Graphics.FONT_SMALL, "Set Time", Graphics.TEXT_JUSTIFY_CENTER);
        
        // Draw Time: HH : MM
        // Highlight the part being edited
        
        var timeFont = Graphics.FONT_NUMBER_HOT;
        var sepWidth = dc.getTextWidthInPixels(":", timeFont);
        var numWidth = dc.getTextWidthInPixels("00", timeFont);
        
        var totalWidth = (numWidth * 2) + sepWidth + 10;
        var startX = (width - totalWidth) / 2;
        var centerY = height / 2;
        
        // Draw Hour
        var hourColor = (_editMode == 0) ? Graphics.COLOR_GREEN : Graphics.COLOR_WHITE;
        dc.setColor(hourColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + numWidth/2, centerY, timeFont, _hour.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        
        // Draw Separator
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + numWidth + 5 + sepWidth/2, centerY, timeFont, ":", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        
        // Draw Minute
        var minColor = (_editMode == 1) ? Graphics.COLOR_GREEN : Graphics.COLOR_WHITE;
        dc.setColor(minColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(startX + numWidth + 5 + sepWidth + 5 + numWidth/2, centerY, timeFont, _minute.format("%02d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        
        // Draw indicators (Up/Down arrows) for active field
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var arrowX = (_editMode == 0) ? (startX + numWidth/2) : (startX + numWidth + 5 + sepWidth + 5 + numWidth/2);
        
        // Up arrow
        dc.fillPolygon([
            [arrowX, centerY - 40],
            [arrowX - 5, centerY - 35],
            [arrowX + 5, centerY - 35]
        ]);
        // Down arrow
        dc.fillPolygon([
            [arrowX, centerY + 40],
            [arrowX - 5, centerY + 35],
            [arrowX + 5, centerY + 35]
        ]);
        
        // Helper text
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var helpText = (_editMode == 0) ? "Set Hour" : "Set Minute";
        dc.drawText(width/2, height - 30, Graphics.FONT_XTINY, helpText, Graphics.TEXT_JUSTIFY_CENTER);
    }
    
    function increment() {
        if (_editMode == 0) {
            _hour = (_hour + 1) % 24;
        } else {
            _minute = (_minute + 5) % 60; // 5 minute steps for speed? Or 1? Let's do 1 for precision, maybe 5 for speed. 1 is safer.
            _minute = (_minute + 1) % 60;
        }
        WatchUi.requestUpdate();
    }
    
    function decrement() {
        if (_editMode == 0) {
            _hour = (_hour - 1);
            if (_hour < 0) { _hour = 23; }
        } else {
            _minute = (_minute - 1);
            if (_minute < 0) { _minute = 59; }
        }
        WatchUi.requestUpdate();
    }
    
    // Returns true if finished, false if just switched mode
    function nextMode() {
        if (_editMode == 0) {
            _editMode = 1;
            WatchUi.requestUpdate();
            return false;
        } else {
            return true; // Finished
        }
    }
    
    // Returns true if handled (switched back), false if already at start
    function prevMode() {
        if (_editMode == 1) {
            _editMode = 0;
            WatchUi.requestUpdate();
            return true;
        } else {
            return false;
        }
    }
    
    function getTime() {
        return [_hour, _minute];
    }
}

//! Delegate for the custom time picker view
class CustomTimePickerDelegate extends WatchUi.BehaviorDelegate {
    private var _view;
    private var _callback;

    function initialize(view, callback) {
        BehaviorDelegate.initialize();
        _view = view;
        _callback = callback;
    }

    function onNextPage() {
        _view.decrement(); 
        return true;
    }

    function onPreviousPage() {
        _view.increment();
        return true;
    }
    
    function onKey(keyEvent) {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP) {
            _view.increment();
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            _view.decrement();
            return true;
        } else if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            return onSelect();
        } else if (key == WatchUi.KEY_ESC) { // Sometimes physical Back maps to ESC
            return onBack();
        }
        return false;
    }

    function onSelect() {
        var finished = _view.nextMode();
        if (finished) {
            var time = _view.getTime();
            _callback.invoke(time[0], time[1]);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function onBack() {
        if (_view.prevMode()) {
            return true; // Handled
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
