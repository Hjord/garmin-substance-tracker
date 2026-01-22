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
            cycleSleepThreshold(item);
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
        var newVal = 5.0; // Default Medium
        var label = "Medium (5h)";
        
        // Cycle: Medium (5) -> Fast (3) -> Slow (7) -> Medium (5)
        if (current >= 4.5 && current <= 5.5) {
            newVal = 3.0; 
            label = "Fast (3h)";
        } else if (current <= 3.5) {
            newVal = 7.0; 
            label = "Slow (7h)";
        } else {
            newVal = 5.0; 
            label = "Medium (5h)";
        }
        
        _model.setHalfLife(newVal);
        item.setSubLabel(label);
    }

    //! Cycle sleep threshold through preset values
    private function cycleSleepThreshold(item) {
        var current = _model.getSleepThreshold();
        var values = [25.0, 50.0, 75.0, 100.0, 150.0];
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
        
        _model.setSleepThreshold(values[nextIdx]);
        item.setSubLabel(values[nextIdx].format("%.0f") + " mg");
    }

    //! Cycle max threshold through preset values
    private function cycleMaxThreshold(item) {
        var current = _model.getMaxThreshold();
        var values = [200.0, 300.0, 400.0, 500.0, 600.0];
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
        
        // Update menu item label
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
