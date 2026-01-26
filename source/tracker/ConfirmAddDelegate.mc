using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Attention;
using Toybox.System;
using Toybox.Graphics;
using Toybox.Timer;

//! Delegate for confirming drink addition and setting time
class ConfirmAddDelegate extends WatchUi.Menu2InputDelegate {

    private var _model;
    private var _amount;
    private var _name;
    private var _timestamp; // Selected time (Moment)
    private var _menu; // Reference to menu to update items
    private var _showTimePickerOnStart;
    private var _deferredTimer;

    function initialize(model, amount, name, menu, showTimePickerOnStart) {
        Menu2InputDelegate.initialize();
        _model = model;
        _amount = amount;
        _name = name;
        _menu = menu;
        _timestamp = Time.now(); // Default to Now
        _showTimePickerOnStart = showTimePickerOnStart;
        _deferredTimer = null;

        // Initialize menu items
        updateMenuLabels();

        // Defer UI operation to allow view stack to be properly set up
        if (_showTimePickerOnStart) {
            _deferredTimer = new Timer.Timer();
            _deferredTimer.start(method(:onDeferredTimePicker), 100, false);
        }
    }

    //! Deferred callback to open time picker after view is attached
    function onDeferredTimePicker() as Void {
        _deferredTimer = null;
        openTimePicker(null);
    }

    function onSelect(item) {
        var id = item.getId();
        
        if (id == :confirm_add) {
            addSubstance();
        } else if (id == :set_time) {
            openTimePicker(item);
        }
    }
    
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    private function updateMenuLabels() {
        var timeItem = _menu.getItem(1);
        
        if (timeItem != null) {
            var info = Gregorian.info(_timestamp, Time.FORMAT_SHORT);
            timeItem.setSubLabel(info.hour.format("%02d") + ":" + info.min.format("%02d"));
        }
    }

    private function openTimePicker(item) {
        var info = Gregorian.info(_timestamp, Time.FORMAT_SHORT);
        
        // Use custom view for Black background
        var view = new CustomTimePickerView(info.hour, info.min);
        var delegate = new CustomTimePickerDelegate(view, method(:setTime));
        
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }
    
    // Called by CustomTimePickerDelegate
    function setTime(hour, minute) {
        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_SHORT);

        // Calculate seconds since midnight for both current and picked times
        var currentSecondsToday = info.hour * 3600 + info.min * 60 + info.sec;
        var pickedSecondsToday = hour * 3600 + minute * 60;

        // Calculate the time difference
        var diff = pickedSecondsToday - currentSecondsToday;

        // Create the picked moment by adjusting from now
        var pickedMoment = now.add(new Time.Duration(diff));

        // Adjust for yesterday if needed (if picked time is in future, assume yesterday)
        if (pickedMoment.compare(now) > 0) {
            pickedMoment = pickedMoment.subtract(new Time.Duration(24 * 3600));
        }

        _timestamp = pickedMoment;

        // Immediately add caffeine and exit
        addSubstance();
    }

    private var _popCount = 0;

    private function addSubstance() {
        _model.addEntry(_timestamp.value(), _amount, _name);

        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 100)]);
        }

        // Use sequenced popView calls to avoid view stack corruption
        _popCount = 3;
        popNextView();
    }

    //! Sequentially pop views to avoid undefined behavior from rapid consecutive pops
    function popNextView() as Void {
        if (_popCount <= 0) {
            WatchUi.requestUpdate();
            return;
        }

        _popCount -= 1;
        if (_popCount == 0) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }

        // Schedule next pop with small delay
        if (_popCount > 0) {
            var timer = new Timer.Timer();
            timer.start(method(:popNextView), 50, false);
        } else {
            WatchUi.requestUpdate();
        }
    }
}
