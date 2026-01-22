using Toybox.WatchUi;

//! Delegate for the main menu
class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _model;

    function initialize(model) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item) {
        var id = item.getId();
        
        if (id == :add_drink) {
            // Open the Add Drink menu (previously the main select action)
            var menu = new WatchUi.Menu2({:title => "Add Caffeine"});
            menu.addItem(new WatchUi.MenuItem("Espresso (64mg)", null, :espresso, {}));
            menu.addItem(new WatchUi.MenuItem("Coffee (95mg)", null, :coffee, {}));
            menu.addItem(new WatchUi.MenuItem("Tea (47mg)", null, :tea, {}));
            menu.addItem(new WatchUi.MenuItem("Soda (40mg)", null, :soda, {}));
            menu.addItem(new WatchUi.MenuItem("Energy Drink (150mg)", null, :energy, {}));
            menu.addItem(new WatchUi.MenuItem("Custom Amount", null, :custom, {}));
            menu.addItem(new WatchUi.MenuItem("Undo Last", null, :undo, {}));
            
            WatchUi.pushView(menu, new AddMenuDelegate(_model), WatchUi.SLIDE_UP);
        } else if (id == :settings) {
            // Open Settings menu
            var menu = new WatchUi.Menu2({:title => "Settings"});
            
            // Format metabolism string (Fast/Medium/Slow)
            var halfLife = _model.getHalfLife();
            var metaStr = "Medium (5h)";
            if (halfLife <= 3.5) { metaStr = "Fast (3h)"; }
            else if (halfLife >= 6.5) { metaStr = "Slow (7h)"; }
            
            menu.addItem(new WatchUi.MenuItem("Caffeine Half-Life", metaStr, :metabolism, {}));
            menu.addItem(new WatchUi.MenuItem("Caffeine Threshold", _model.getSleepThreshold().format("%.0f") + " mg", :sleep_threshold, {}));
            menu.addItem(new WatchUi.MenuItem("Max Threshold", _model.getMaxThreshold().format("%.0f") + " mg", :max_threshold, {}));
            menu.addItem(new WatchUi.MenuItem("Display Units", _model.getShowConcentration() ? "mg/l" : "mg", :units, {}));
            menu.addItem(new WatchUi.MenuItem("Clear All Data", null, :clear_data, {}));
            menu.addItem(new WatchUi.MenuItem("Version", "1.0.0", :version, {})); // Version info
            
            WatchUi.pushView(menu, new SettingsMenuDelegate(_model), WatchUi.SLIDE_UP);
        }
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
