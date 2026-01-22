using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Attention;
using Toybox.Graphics;

//! Menu delegate for adding caffeine entries
class AddMenuDelegate extends WatchUi.Menu2InputDelegate {

    //! Reference to the caffeine model
    private var _model;
    
    //! Preset amounts in mg
    private const AMOUNT_ESPRESSO = 64.0;
    private const AMOUNT_COFFEE = 95.0;
    private const AMOUNT_TEA = 47.0;
    private const AMOUNT_SODA = 40.0;
    private const AMOUNT_ENERGY = 150.0;

    //! Constructor
    //! @param model The caffeine data model
    function initialize(model) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    //! Handle menu item selection
    function onSelect(item) {
        var id = item.getId();
        
        if (id == :espresso) {
            confirmAdd(AMOUNT_ESPRESSO, "Espresso");
        } else if (id == :coffee) {
            confirmAdd(AMOUNT_COFFEE, "Coffee");
        } else if (id == :tea) {
            confirmAdd(AMOUNT_TEA, "Tea");
        } else if (id == :soda) {
            confirmAdd(AMOUNT_SODA, "Soda");
        } else if (id == :energy) {
            confirmAdd(AMOUNT_ENERGY, "Energy Drink");
        } else if (id == :custom) {
            openCustomPicker();
        } else if (id == :undo) {
            handleUndo();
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
        var view = new CustomNumberPickerView(100, 0, 500, 5, "Amount (mg)");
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
