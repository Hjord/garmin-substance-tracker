using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Attention;

//! Delegate for confirming drink addition and setting time
class ConfirmAddDelegate extends WatchUi.Menu2InputDelegate {

    private var _model;
    private var _amount;
    private var _timestamp; // Selected time (Moment)
    private var _menu; // Reference to menu to update items

    function initialize(model, amount, menu) {
        Menu2InputDelegate.initialize();
        _model = model;
        _amount = amount;
        _menu = menu;
        _timestamp = Time.now(); // Default to Now
        
        // Initialize menu items
        updateMenuLabels();
    }

    function onSelect(item) {
        var id = item.getId();
        
        if (id == :confirm_add) {
            addCaffeine();
        } else if (id == :set_time) {
            openTimePicker(item);
        }
    }
    
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    private function updateMenuLabels() {
        // Update "Add" label to show time? Or just "Add"
        // Update "Time" label
        var timeItem = _menu.getItem(1); // Assuming index 1 is Time
        // Better to find by ID if possible, but getItem(i) is standard for Menu2 if we know structure.
        // Wait, I can't easily find by ID in API 3.0?
        // Let's assume structure: 0=Add, 1=Time.
        
        if (timeItem != null) {
            var info = Gregorian.info(_timestamp, Time.FORMAT_SHORT);
            timeItem.setSubLabel(info.hour.format("%02d") + ":" + info.min.format("%02d"));
        }
    }

    private function openTimePicker(item) {
        if (WatchUi has :NumberPicker) {
            var info = Gregorian.info(_timestamp, Time.FORMAT_SHORT);
            var duration = new Time.Duration(info.hour * 3600 + info.min * 60);
            
            var picker = new WatchUi.NumberPicker(
                WatchUi.NUMBER_PICKER_TIME_OF_DAY, 
                duration
            );
            WatchUi.pushView(picker, new TimePickerDelegate(self), WatchUi.SLIDE_UP);
        }
    }
    
    // Called by TimePickerDelegate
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
        
        if (pickedMoment.compare(now) > 0) {
            pickedMoment = pickedMoment.subtract(new Time.Duration(24 * 3600));
        }
        
        _timestamp = pickedMoment;
        updateMenuLabels();
    }

    private function addCaffeine() {
        _model.addEntry(_timestamp.value(), _amount);
        
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 100)]);
        }
        
        // Pop Confirm Menu -> Add Menu -> Main Menu -> Graph
        // We are at Confirm Menu.
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // Close Confirm
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // Close Add Menu
        WatchUi.popView(WatchUi.SLIDE_DOWN);      // Close Main Menu
        
        WatchUi.requestUpdate();
    }
}

//! Helper delegate for time picker
class TimePickerDelegate extends WatchUi.NumberPickerDelegate {
    private var _parent;

    function initialize(parent) {
        NumberPickerDelegate.initialize();
        _parent = parent;
    }

    function onNumberPicked(value) {
        var duration = value.value();
        var hour = duration / 3600;
        var minute = (duration % 3600) / 60;
        
        _parent.setTime(hour, minute);
        
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
