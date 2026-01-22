using Toybox.WatchUi;

//! Menu delegate for settings
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    //! Reference to the caffeine model
    private var _model;

    //! Constructor
    //! @param model The caffeine data model
    function initialize(model) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    //! Handle menu item selection
    function onSelect(item) {
        var id = item.getId();
        
        if (id == :metabolism) {
            cycleMetabolism(item);
        } else if (id == :sleep_threshold) {
            openSleepThresholdPicker(item);
        } else if (id == :optimal_threshold) {
            openOptimalThresholdPicker(item);
        } else if (id == :max_threshold) {
            cycleMaxThreshold(item);
        } else if (id == :units) {
            toggleUnits(item);
        } else if (id == :clear_data) {
            confirmClearData();
        } else if (id == :version) {
            // Do nothing for version
        }
    }

    //! Cycle metabolism speed (half-life) through preset values
    //! Fast (3h), Medium (5h), Slow (7h)
    private function cycleMetabolism(item) {
        var current = _model.getHalfLife();
        var newVal = Config.getNextMetabolism(current);
        var label = Config.getMetabolismLabel(newVal);
        
        _model.setHalfLife(newVal);
        item.setSubLabel(label);
    }

    //! Open picker for sleep threshold (0.0 - 3.0 mg/L)
    private function openSleepThresholdPicker(item) {
        var raw = _model.getRawSleepThreshold(); // Might be mg (e.g. 50) or conc (e.g. 0.5)
        var conc = raw;
        
        // Convert to concentration if stored as mg (legacy/default)
        if (raw > 10.0) {
            // Assume weight of 70kg for conversion
            conc = raw / (Config.DEFAULT_WEIGHT * Config.VOLUME_OF_DISTRIBUTION); 
        }
        
        var view = new DecimalPickerView(conc, "Sleep Thr (mg/L)");
        // Pass callback with item to update label
        var delegate = new CustomDecimalPickerDelegate(view, new SleepThresholdCallback(self, item));
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }
    
    // Callback to update model
    function setSleepThreshold(val, item) {
        _model.setSleepThreshold(val); // Save as concentration (e.g. 0.5)
        item.setSubLabel(val.format("%.1f") + " mg/L");
    }

    //! Open picker for optimal threshold (mg)
    private function openOptimalThresholdPicker(item) {
        var val = _model.getOptimalThreshold();
        // Use custom number picker (Black BG)
        var view = new CustomNumberPickerView(
            val, 
            Config.OPTIMAL_THRESHOLD_MIN, 
            Config.OPTIMAL_THRESHOLD_MAX, 
            Config.OPTIMAL_THRESHOLD_STEP, 
            "Opt Thr (mg)"
        );
        var delegate = new CustomNumberPickerDelegate(view, new OptimalThresholdCallback(self, item));
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }
    
    function setOptimalThreshold(val, item) {
        _model.setOptimalThreshold(val);
        item.setSubLabel(val.format("%.0f") + " mg");
    }

    //! Cycle max threshold through preset values
    private function cycleMaxThreshold(item) {
        var current = _model.getMaxThreshold();
        var values = Config.MAX_THRESHOLD_VALUES;
        var nextIdx = 0;
        
        for (var i = 0; i < values.size(); i++) {
            if (values[i] > current) {
                nextIdx = i;
                break;
            }
            if (i == values.size() - 1) {
                nextIdx = 0; // Wrap around
            }
        }
        
        _model.setMaxThreshold(values[nextIdx]);
        item.setSubLabel(values[nextIdx].format("%.0f") + " mg");
    }

    //! Toggle display units between mg and mg/l
    private function toggleUnits(item) {
        var currentValue = _model.getShowConcentration();
        _model.setShowConcentration(!currentValue);
        item.setSubLabel(_model.getShowConcentration() ? "mg/l" : "mg");
    }

    //! Show confirmation dialog for clearing data
    private function confirmClearData() {
        var dialog = new WatchUi.Confirmation("Clear all data?");
        WatchUi.pushView(dialog, new ClearDataConfirmationDelegate(_model), WatchUi.SLIDE_UP);
    }

    //! Handle back button
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

//! Callback helper for Sleep Threshold
class SleepThresholdCallback {
    var _parent;
    var _item;
    function initialize(parent, item) { _parent = parent; _item = item; }
    function invoke(val) { _parent.setSleepThreshold(val, _item); }
}

//! Callback helper for Optimal Threshold
class OptimalThresholdCallback {
    var _parent;
    var _item;
    function initialize(parent, item) { _parent = parent; _item = item; }
    function invoke(val) { _parent.setOptimalThreshold(val, _item); }
}

//! Delegate for clear data confirmation
class ClearDataConfirmationDelegate extends WatchUi.ConfirmationDelegate {
    private var _model;

    function initialize(model) {
        ConfirmationDelegate.initialize();
        _model = model;
    }

    function onResponse(response) {
        if (response == WatchUi.CONFIRM_YES) {
            _model.clearAllLogs();
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();
        return true;
    }
}
