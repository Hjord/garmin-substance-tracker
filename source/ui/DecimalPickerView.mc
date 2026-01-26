using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;

//! Custom view to pick a decimal number (X.X) with Black background
class DecimalPickerView extends WatchUi.View {

    private var _intPart;
    private var _decPart;
    private var _editMode; // 0 = Integer, 1 = Decimal
    private var _title;
    private var _maxInt;
    private var _lastPressTime;
    private var _consecutiveFastPresses;

    function initialize(initialValue, title, maxInt) {
        View.initialize();
        _title = title;

        // Optional max integer part (default 999 => effectively unlimited for practical use)
        if (maxInt == null) {
            _maxInt = 999;
        } else {
            _maxInt = maxInt;
        }

        // Clamp to 0.0 - (_maxInt + 0.9), but never exceed _maxInt if _decPart would push past it
        var val = initialValue;
        var maxVal = _maxInt.toFloat() + 0.9;
        if (val > maxVal) {
            val = maxVal;
        }
        if (val < 0.0) {
            val = 0.0;
        }
        
        _intPart = val.toNumber();
        _decPart = ((val - _intPart + 0.05) * 10).toNumber();
        if (_decPart >= 10) {
            _decPart = 9;
        }

        if (_intPart > _maxInt) {
            _intPart = _maxInt;
            _decPart = 0;
        } else if (_intPart == _maxInt && _decPart > 0) {
            _decPart = 0;
        }

        _editMode = 0;
        _lastPressTime = 0;
        _consecutiveFastPresses = 0;
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        // Clear background
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        
        // Title
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width/2, height * 0.2, Graphics.FONT_SMALL, _title, Graphics.TEXT_JUSTIFY_CENTER);
        
        // Value: X . X
        var font = Graphics.FONT_NUMBER_HOT;
        var dotWidth = dc.getTextWidthInPixels(".", font);
        var numWidth = dc.getTextWidthInPixels("0", font);
        var centerY = height / 2;

        // Calculate positions for right-aligned integer
        var dotX = width / 2;
        var decX = dotX + dotWidth + 5 + numWidth/2;

        // Int Part - right aligned to dot position
        var intColor = (_editMode == 0) ? Graphics.COLOR_GREEN : Graphics.COLOR_WHITE;
        dc.setColor(intColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dotX - 5, centerY, font, _intPart.format("%d"), Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Dot
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dotX, centerY, font, ".", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Dec Part
        var decColor = (_editMode == 1) ? Graphics.COLOR_GREEN : Graphics.COLOR_WHITE;
        dc.setColor(decColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(decX, centerY, font, _decPart.format("%d"), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Arrows - position based on edit mode
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var arrowX = (_editMode == 0) ? (dotX - 5 - numWidth/2) : decX;
        
        dc.fillPolygon([[arrowX, centerY - 40], [arrowX - 5, centerY - 35], [arrowX + 5, centerY - 35]]);
        dc.fillPolygon([[arrowX, centerY + 40], [arrowX - 5, centerY + 35], [arrowX + 5, centerY + 35]]);
    }
    
    //! Check if this is a fast/held press and return step size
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

        // After 2 fast presses, jump by 5
        if (_consecutiveFastPresses >= 2) {
            return 5;
        }
        return 1;
    }

    function increment() {
        var step = getStepMultiplier();

        if (_editMode == 0) {
            // Integer part - apply step multiplier
            var newVal = _intPart + step;
            if (newVal > _maxInt) {
                _intPart = _maxInt;
            } else {
                _intPart = newVal;
            }
            if (_intPart == _maxInt) {
                _decPart = 0;
            }
        } else {
            if (_intPart == _maxInt) {
                _decPart = 0;
            } else {
                _decPart = (_decPart + 1) % 10;
            }
        }
        WatchUi.requestUpdate();
    }

    function decrement() {
        var step = getStepMultiplier();

        if (_editMode == 0) {
            // Integer part - apply step multiplier
            _intPart = _intPart - step;
            if (_intPart < 0) { _intPart = 0; }
            if (_intPart > _maxInt) { _intPart = _maxInt; }
            if (_intPart == _maxInt) { _decPart = 0; }
        } else {
            if (_intPart == _maxInt) {
                _decPart = 0;
            } else {
                _decPart = (_decPart - 1);
                if (_decPart < 0) { _decPart = 9; }
            }
        }
        WatchUi.requestUpdate();
    }
    
    function nextMode() {
        if (_editMode == 0) {
            _editMode = 1;
            WatchUi.requestUpdate();
            return false;
        }
        return true;
    }
    
    function prevMode() {
        if (_editMode == 1) {
            _editMode = 0;
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }
    
    function getValue() {
        if (_intPart >= _maxInt) {
            return _maxInt.toFloat();
        }
        return _intPart.toFloat() + (_decPart.toFloat() / 10.0);
    }
}

//! Delegate
class CustomDecimalPickerDelegate extends WatchUi.BehaviorDelegate {
    private var _view;
    private var _callback;

    function initialize(view, callback) {
        BehaviorDelegate.initialize();
        _view = view;
        _callback = callback;
    }

    function onNextPage() { _view.decrement(); return true; }
    function onPreviousPage() { _view.increment(); return true; }
    
    function onKey(keyEvent) {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP) { _view.increment(); return true; }
        else if (key == WatchUi.KEY_DOWN) { _view.decrement(); return true; }
        else if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) { return onSelect(); }
        else if (key == WatchUi.KEY_ESC) { return onBack(); }
        return false;
    }

    function onSelect() {
        var finished = _view.nextMode();
        if (finished) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _callback.invoke(_view.getValue());
        }
        return true;
    }

    function onBack() {
        if (_view.prevMode()) { return true; }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
