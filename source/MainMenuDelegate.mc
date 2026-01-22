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
            var menu = new WatchUi.Menu2({:title => "Add Caffeine"});
            menu.addItem(new WatchUi.MenuItem(Config.getDrinkLabel(Config.DRINK_ESPRESSO_NAME, Config.DRINK_ESPRESSO_MG), null, :espresso, {}));
            menu.addItem(new WatchUi.MenuItem(Config.getDrinkLabel(Config.DRINK_COFFEE_NAME, Config.DRINK_COFFEE_MG), null, :coffee, {}));
            menu.addItem(new WatchUi.MenuItem(Config.getDrinkLabel(Config.DRINK_TEA_NAME, Config.DRINK_TEA_MG), null, :tea, {}));
            menu.addItem(new WatchUi.MenuItem(Config.getDrinkLabel(Config.DRINK_SODA_NAME, Config.DRINK_SODA_MG), null, :soda, {}));
            menu.addItem(new WatchUi.MenuItem(Config.getDrinkLabel(Config.DRINK_ENERGY_NAME, Config.DRINK_ENERGY_MG), null, :energy, {}));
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
                    var mg = entry[1];
                    var name = (entry.size() > 2) ? entry[2] : "Drink";
                    if (name == null) { name = "Drink"; }
                    
                    var info = Time.Gregorian.info(new Time.Moment(ts), Time.FORMAT_SHORT);
                    var timeStr = info.hour.format("%02d") + ":" + info.min.format("%02d") + 
                                  " (" + info.day + "/" + info.month + ")";
                    
                    historyMenu.addItem(new WatchUi.MenuItem(
                        name + " " + mg.format("%.0f") + "mg",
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
            var halfLife = _model.getHalfLife();
            var metaStr = Config.getMetabolismLabel(halfLife);
            
            menu.addItem(new WatchUi.MenuItem("Caffeine Half-Life", metaStr, :metabolism, {}));
            menu.addItem(new WatchUi.MenuItem("Sleep Threshold", _model.getSleepThreshold().format("%.0f") + " mg", :sleep_threshold, {}));
            menu.addItem(new WatchUi.MenuItem("Optimal Threshold", _model.getOptimalThreshold().format("%.0f") + " mg", :optimal_threshold, {}));
            menu.addItem(new WatchUi.MenuItem("Max Threshold", _model.getMaxThreshold().format("%.0f") + " mg", :max_threshold, {}));
            menu.addItem(new WatchUi.MenuItem("Display Units", _model.getShowConcentration() ? "mg/l" : "mg", :units, {}));
            menu.addItem(new WatchUi.MenuItem("Clear All Data", null, :clear_data, {}));
            menu.addItem(new WatchUi.MenuItem("Version", Config.APP_VERSION, :version, {})); // Version info
            
            WatchUi.pushView(menu, new SettingsMenuDelegate(_model), WatchUi.SLIDE_UP);
        }
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
