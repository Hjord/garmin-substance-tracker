using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;

//! Custom view to pick a number (replacing native Picker to control colors)
class CustomNumberPickerView extends WatchUi.View {

    private var _currentValue;
    private var _min;
    private var _max;
    private var _step;
    private var _title;
    private var _lastPressTime;
    private var _consecutiveFastPresses;

    function initialize(initial, min, max, step, title) {
        View.initialize();
        _currentValue = initial;
        _min = min;
        _max = max;
        _step = step;
        _title = title;
        _lastPressTime = 0;
        _consecutiveFastPresses = 0;
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        // Clear background to BLACK
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        
        // Draw Title
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width/2, height * 0.2, Graphics.FONT_SMALL, _title, Graphics.TEXT_JUSTIFY_CENTER);
        
        // Draw Number
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width/2, height/2, Graphics.FONT_NUMBER_HOT, _currentValue.format("%d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        
        // Draw indicators (Up/Down arrows)
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        // Up arrow
        dc.fillPolygon([
            [width/2, 10],
            [width/2 - 5, 15],
            [width/2 + 5, 15]
        ]);
        // Down arrow
        dc.fillPolygon([
            [width/2, height - 10],
            [width/2 - 5, height - 15],
            [width/2 + 5, height - 15]
        ]);
    }
    
    //! Check if this is a fast/held press and return step multiplier
    private function getStepMultiplier() {
        var now = System.getTimer();
        var timeSinceLastPress = now - _lastPressTime;

        // If pressed within 500ms, it's a fast/held press
        if (timeSinceLastPress < 500 && _lastPressTime != 0) {
            _consecutiveFastPresses += 1;
        } else {
            _consecutiveFastPresses = 0;
        }

        _lastPressTime = now;

        // After 2 fast presses, multiply step by 5
        if (_consecutiveFastPresses >= 2) {
            return 5;
        }
        return 1;
    }

    function increment() {
        var multiplier = getStepMultiplier();
        var effectiveStep = _step * multiplier;

        if (_currentValue + effectiveStep <= _max) {
            _currentValue += effectiveStep;
        } else {
            _currentValue = _max; // Clamp to max
        }
        WatchUi.requestUpdate();
    }

    function decrement() {
        var multiplier = getStepMultiplier();
        var effectiveStep = _step * multiplier;

        if (_currentValue - effectiveStep >= _min) {
            _currentValue -= effectiveStep;
        } else {
            _currentValue = _min; // Clamp to min
        }
        WatchUi.requestUpdate();
    }
    
    function getValue() {
        return _currentValue;
    }
}

//! Delegate for the custom picker view
class CustomNumberPickerDelegate extends WatchUi.BehaviorDelegate {
    private var _view;
    private var _callback;

    function initialize(view, callback) {
        BehaviorDelegate.initialize();
        _view = view;
        _callback = callback;
    }

    function onNextPage() {
        _view.decrement(); // Down button usually means next item / decrease? Or list scroll down?
        // In number picker, Down usually decreases.
        return true;
    }

    function onPreviousPage() {
        _view.increment(); // Up button
        return true;
    }
    
    // Handle physical buttons if Next/Prev don't map well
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
        }
        return false;
    }

    function onSelect() {
        _callback.invoke(_view.getValue());
        return true;
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
