using Toybox.WatchUi;
using Toybox.Time;

//! Input delegate for the main caffeine view
class CaffeineDelegate extends WatchUi.BehaviorDelegate {

    //! Reference to the caffeine model
    private var _model;

    //! Constructor
    //! @param model The caffeine data model
    function initialize(model) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    //! Handle select button press - open add menu
    function onSelect() {
        // Build the menu
        var menu = new WatchUi.Menu2({:title => "Add Caffeine"});
        menu.addItem(new WatchUi.MenuItem("Espresso (64mg)", null, :espresso, {}));
        menu.addItem(new WatchUi.MenuItem("Coffee (95mg)", null, :coffee, {}));
        menu.addItem(new WatchUi.MenuItem("Tea (47mg)", null, :tea, {}));
        menu.addItem(new WatchUi.MenuItem("Soda (40mg)", null, :soda, {}));
        menu.addItem(new WatchUi.MenuItem("Energy Drink (150mg)", null, :energy, {}));
        menu.addItem(new WatchUi.MenuItem("Undo Last", null, :undo, {}));
        
        WatchUi.pushView(menu, new AddMenuDelegate(_model), WatchUi.SLIDE_UP);
        return true;
    }

    //! Handle menu button press - open settings
    function onMenu() {
        var menu = new WatchUi.Menu2({:title => "Settings"});
        menu.addItem(new WatchUi.MenuItem("Metabolism Speed", _model.getHalfLife().format("%.1f") + "h", :metabolism, {}));
        menu.addItem(new WatchUi.MenuItem("Sleep Threshold", _model.getSleepThreshold().format("%.0f") + " mg", :sleep_threshold, {}));
        menu.addItem(new WatchUi.MenuItem("Max Threshold", _model.getMaxThreshold().format("%.0f") + " mg", :max_threshold, {}));
        menu.addItem(new WatchUi.MenuItem("Display Units", _model.getShowConcentration() ? "mg/l" : "mg", :units, {}));
        menu.addItem(new WatchUi.MenuItem("Clear All Data", null, :clear_data, {}));
        
        WatchUi.pushView(menu, new SettingsMenuDelegate(_model), WatchUi.SLIDE_UP);
        return true;
    }

    //! Handle back button - exit to glance/widget loop
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
