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
            // For now, cycle through preset values
            cycleMetabolism();
        } else if (id == :sleep_threshold) {
            cycleSleepThreshold();
        } else if (id == :max_threshold) {
            cycleMaxThreshold();
        } else if (id == :units) {
            toggleUnits(item);
        } else if (id == :clear_data) {
            confirmClearData();
        }
    }

    //! Cycle metabolism speed (half-life) through preset values
    private function cycleMetabolism() {
        var current = _model.getHalfLife();
        var values = [3.0, 4.0, 5.0, 6.0, 7.0];
        var nextIdx = 0;
        
        for (var i = 0; i < values.size(); i++) {
            if (values[i] >= current + 0.5) {
                nextIdx = i;
                break;
            }
            if (i == values.size() - 1) {
                nextIdx = 0; // Wrap around
            }
        }
        
        _model.setHalfLife(values[nextIdx]);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();
    }

    //! Cycle sleep threshold through preset values
    private function cycleSleepThreshold() {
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
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();
    }

    //! Cycle max threshold through preset values
    private function cycleMaxThreshold() {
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
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();
    }

    //! Toggle display units between mg and mg/l
    private function toggleUnits(item) {
        var currentValue = _model.getShowConcentration();
        _model.setShowConcentration(!currentValue);
        
        // Update menu item label
        item.setSubLabel(_model.getShowConcentration() ? "mg/l" : "mg");
        
        WatchUi.requestUpdate();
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
