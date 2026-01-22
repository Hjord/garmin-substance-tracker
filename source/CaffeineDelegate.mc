using Toybox.WatchUi;
using Toybox.Time;
using Toybox.System;

//! Input delegate for the main caffeine view
class CaffeineDelegate extends ViewLoopDelegate {

    //! Reference to the caffeine model
    private var _model;

    //! Constructor
    //! @param pageManager The page manager
    //! @param model The caffeine data model
    function initialize(pageManager, model) {
        ViewLoopDelegate.initialize(pageManager);
        _model = model;
    }

    //! Handle select button press - open main menu
    function onSelect() {
        var menu = new WatchUi.Menu2({:title => "Menu"});
        menu.addItem(new WatchUi.MenuItem("Add Drink", null, :add_drink, {}));
        menu.addItem(new WatchUi.MenuItem("History", null, :history, {}));
        menu.addItem(new WatchUi.MenuItem("Settings", null, :settings, {}));
        
        WatchUi.pushView(menu, new MainMenuDelegate(_model), WatchUi.SLIDE_UP);
        return true;
    }

    //! Handle menu button press - open settings directly as shortcut
    function onMenu() {
        // Open the same main menu for consistency, or settings directly
        // User asked for "first menu" to have Add Drink and Settings.
        // I will map Menu button to Settings for convenience.
        var menu = new WatchUi.Menu2({:title => "Settings"});
        // ... (Settings construction moved to SettingsMenuDelegate or helper)
        // Actually, let's just make onMenu also open the Main Menu for simplicity/consistency
        return onSelect();
    }

    //! Handle back button - exit to glance/widget loop
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}
