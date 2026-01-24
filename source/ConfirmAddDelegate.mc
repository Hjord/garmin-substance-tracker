using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Attention;
using Toybox.System;
using Toybox.Graphics;

//! Delegate for confirming drink addition and setting time
class ConfirmAddDelegate extends WatchUi.Menu2InputDelegate {

    private var _model;
    private var _amount;
    private var _name;
    private var _timestamp; // Selected time (Moment)
    private var _menu; // Reference to menu to update items
    private var _showTimePickerOnStart;

    function initialize(model, amount, name, menu, showTimePickerOnStart) {
        Menu2InputDelegate.initialize();
        _model = model;
        _amount = amount;
        _name = name;
        _menu = menu;
        _timestamp = Time.now(); // Default to Now
        _showTimePickerOnStart = showTimePickerOnStart;
        
        // Initialize menu items
        updateMenuLabels();

        if (_showTimePickerOnStart) {
            openTimePicker(null);
        }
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
        
        var pickedMoment = Gregorian.moment({
            :year => info.year,
            :month => info.month,
            :day => info.day,
            :hour => hour,
            :minute => minute,
            :second => 0
        });
        
        // Adjust for yesterday if needed
        if (pickedMoment.compare(now) > 0) {
            pickedMoment = pickedMoment.subtract(new Time.Duration(24 * 3600));
        }
        
        _timestamp = pickedMoment;
        
        // Immediately add caffeine and exit
        addSubstance();
    }

    private function addSubstance() {
        _model.addEntry(_timestamp.value(), _amount, _name);
        
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 100)]);
        }
        
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // Close Confirm
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // Close Add Menu
        WatchUi.popView(WatchUi.SLIDE_DOWN);      // Close Main Menu
        
        WatchUi.requestUpdate();
    }
}
