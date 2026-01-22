using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Attention;
using Toybox.Graphics;

//! Menu delegate for adding caffeine entries
class AddMenuDelegate extends WatchUi.Menu2InputDelegate {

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
        
        // Handle special menu items first
        if (id == :custom) {
            openCustomPicker();
            return;
        } else if (id == :undo) {
            handleUndo();
            return;
        }
        
        // Check dynamic drink list
        var drinks = Config.DRINK_MENU;
        for (var i = 0; i < drinks.size(); i++) {
            var d = drinks[i];
            if (id == d[:id]) {
                confirmAdd(d[:mg], d[:name]);
                return;
            }
        }
    }

    //! Show confirmation menu for adding drink
    private function confirmAdd(amount, title) {
        var menu = new WatchUi.Menu2({:title => title});
        menu.addItem(new WatchUi.MenuItem("Add Now", null, :confirm_add, {}));
        
        // Initial time label
        var now = Time.now();
        var info = Time.Gregorian.info(now, Time.FORMAT_SHORT);
        var timeLabel = info.hour.format("%02d") + ":" + info.min.format("%02d");
        
        menu.addItem(new WatchUi.MenuItem("Time", timeLabel, :set_time, {}));
        
        var delegate = new ConfirmAddDelegate(_model, amount, title, menu);
        WatchUi.pushView(menu, delegate, WatchUi.SLIDE_UP);
    }

    //! Open custom amount picker (Black background view)
    private function openCustomPicker() {
        var view = new CustomNumberPickerView(
            Config.CUSTOM_AMOUNT_DEFAULT, 
            Config.CUSTOM_AMOUNT_MIN, 
            Config.CUSTOM_AMOUNT_MAX, 
            Config.CUSTOM_AMOUNT_STEP, 
            "Amount (mg)"
        );
        var delegate = new CustomNumberPickerDelegate(view, method(:onCustomAmountPicked));
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }

    //! Callback for custom amount picked
    function onCustomAmountPicked(amount) {
        // Pop the picker view
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        
        if (amount > 0) {
            confirmAdd(amount.toFloat(), "Custom");
        }
    }

    //! Handle undo action
    private function handleUndo() {
        var success = _model.removeLastEntry();
        
        if (success) {
            if (Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(25, 50)]);
            }
        }
        
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();
    }

    //! Handle back button
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
