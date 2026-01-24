using Toybox.WatchUi;
using Toybox.Time;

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
            var menu = new WatchUi.Menu2({:title => "Add " + Config.SUBSTANCE_NAME});
            
            // Add drinks dynamically from Config
            var drinks = Config.DRINK_MENU;
            for (var i = 0; i < drinks.size(); i++) {
                var d = drinks[i];
                menu.addItem(new WatchUi.MenuItem(Config.getDrinkLabel(d), null, d[:id], {}));
            }
            
            menu.addItem(new WatchUi.MenuItem("Custom Amount", null, :custom, {}));
            menu.addItem(new WatchUi.MenuItem("Undo Last", null, :undo, {}));
            
            WatchUi.pushView(menu, new AddMenuDelegate(_model), WatchUi.SLIDE_UP);
        } else if (id == :history) {
            var historyMenu = new WatchUi.Menu2({:title => "History"});
            var logs = _model.getLogs();
            
            if (logs.size() == 0) {
                historyMenu.addItem(new WatchUi.MenuItem("No entries", null, :none, {}));
            } else {
                for (var i = logs.size() - 1; i >= 0; i--) {
                    var entry = logs[i];
                    var ts = entry[0];
                    var amount = entry[1];
                    var name = (entry.size() > 2) ? entry[2] : "Drink";
                    if (name == null) { name = "Drink"; }
                    
                    var info = Time.Gregorian.info(new Time.Moment(ts), Time.FORMAT_SHORT);
                    var timeStr = info.hour.format("%02d") + ":" + info.min.format("%02d") + 
                                  " (" + info.day + "/" + info.month + ")";
                    
                    historyMenu.addItem(new WatchUi.MenuItem(
                        name + " " + _model.formatAmount(amount.toFloat()),
                        timeStr,
                        i, // ID is index
                        {}
                    ));
                }
            }
            WatchUi.pushView(historyMenu, new HistoryMenuDelegate(_model), WatchUi.SLIDE_UP);
        } else if (id == :settings) {
            // Open Settings menu
            var menu = new WatchUi.Menu2({:title => "Settings"});
            
            // Format metabolism string (Fast/Medium/Slow)
            var metabolismValue = _model.getMetabolismValue();
            var metaStr = Config.getMetabolismLabel(metabolismValue);

            var metabolismLabel = (Config.DECAY_MODE == :linear) ? "Elimination Rate" : "Half-Life";
            menu.addItem(new WatchUi.MenuItem(metabolismLabel, metaStr, :metabolism, {}));

            var thresholdLabel = Config.THRESHOLD_LABEL + " Threshold";
            menu.addItem(new WatchUi.MenuItem(thresholdLabel, _model.formatLevel(_model.getSleepThreshold()), :sleep_threshold, {}));

            if (!(Config.FLAVOR_NAME != null && Config.FLAVOR_NAME.equals("alcohol"))) {
                menu.addItem(new WatchUi.MenuItem("Optimal Threshold", _model.formatAmount(_model.getOptimalThreshold().toFloat()), :optimal_threshold, {}));
            }
            menu.addItem(new WatchUi.MenuItem("Max Threshold", _model.formatAmount(_model.getMaxThreshold().toFloat()), :max_threshold, {}));

            if (Config.SUPPORTS_CONCENTRATION) {
                menu.addItem(new WatchUi.MenuItem("Display Units", _model.getShowConcentration() ? Config.CONCENTRATION_UNIT_LABEL : Config.UNIT_LABEL, :units, {}));
            }
            menu.addItem(new WatchUi.MenuItem("Clear All Data", null, :clear_data, {}));
            menu.addItem(new WatchUi.MenuItem("Version", Config.APP_VERSION, :version, {})); // Version info
            
            WatchUi.pushView(menu, new SettingsMenuDelegate(_model), WatchUi.SLIDE_UP);
        }
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
