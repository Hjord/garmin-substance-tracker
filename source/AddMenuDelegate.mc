using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Attention;
using Toybox.Graphics;

//! Menu delegate for adding entries
class AddMenuDelegate extends WatchUi.Menu2InputDelegate {

    //! Reference to the substance model
    private var _model;
    private var _customCl;

    //! Constructor
    //! @param model The substance data model
    function initialize(model) {
        Menu2InputDelegate.initialize();
        _model = model;
        _customCl = null;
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
                confirmAdd(_model.getDrinkAmount(d), d[:name], false);
                return;
            }
        }
    }

    //! Show confirmation menu for adding drink
    //! @param showTimePickerOnStart If true, opens the time picker immediately after pushing the menu
    private function confirmAdd(amount, title, showTimePickerOnStart) {
        var menu = new WatchUi.Menu2({:title => title});
        menu.addItem(new WatchUi.MenuItem("Add Now", null, :confirm_add, {}));
        
        // Initial time label
        var now = Time.now();
        var info = Time.Gregorian.info(now, Time.FORMAT_SHORT);
        var timeLabel = info.hour.format("%02d") + ":" + info.min.format("%02d");
        
        menu.addItem(new WatchUi.MenuItem("Time", timeLabel, :set_time, {}));
        
        var delegate = new ConfirmAddDelegate(_model, amount, title, menu, showTimePickerOnStart);
        WatchUi.pushView(menu, delegate, WatchUi.SLIDE_UP);
    }

    //! Open custom amount picker (Black background view)
    private function openCustomPicker() {
        var isAlcohol = false;
        if (Config.FLAVOR_NAME != null && Config.FLAVOR_NAME.equals("alcohol")) {
            isAlcohol = true;
        } else if (Config.UNIT_LABEL != null && Config.UNIT_LABEL.equals("‰")) {
            // Fallback in case flavor name changes or string equality behaves unexpectedly.
            isAlcohol = true;
        }

        if (isAlcohol) {
            openCustomVolumePicker();
            return;
        }

        var view = new CustomNumberPickerView(
            Config.CUSTOM_AMOUNT_DEFAULT, 
            Config.CUSTOM_AMOUNT_MIN, 
            Config.CUSTOM_AMOUNT_MAX, 
            Config.CUSTOM_AMOUNT_STEP, 
            "Amount (" + Config.UNIT_LABEL + ")"
        );
        var delegate = new CustomNumberPickerDelegate(view, method(:onCustomAmountPicked));
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }

    private function openCustomVolumePicker() {
        var view = new CustomNumberPickerView(33, 1, 200, 1, "Volume (cl)");
        var delegate = new CustomNumberPickerDelegate(view, new CustomVolumeCallback(self));
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }

    function onCustomVolumePicked(cl) {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);

        if (cl <= 0) {
            return;
        }

        _customCl = cl;
        openCustomAbvPicker();
    }

    private function openCustomAbvPicker() {
        var view = new DecimalPickerView(5.0, "ABV (%)", 60);
        var delegate = new CustomDecimalPickerDelegate(view, new CustomAbvDecimalCallback(self));
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
    }

    function onCustomAbvPicked(abv) {
        if (_customCl == null) {
            return;
        }

        var drink = { :cl => _customCl.toFloat(), :abv => abv.toFloat() };
        var amount = _model.getDrinkAmount(drink);

        if (amount > 0.0) {
            var name = "Custom " + _customCl + "cl/" + abv + "%";
            confirmAdd(amount, name, true);
        }

        _customCl = null;
    }

    //! Callback for custom amount picked
    function onCustomAmountPicked(amount) {
        // Pop the picker view
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        
        if (amount > 0) {
            confirmAdd(amount.toFloat(), "Custom", false);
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

class CustomVolumeCallback {
    var _parent;
    function initialize(parent) { _parent = parent; }
    function invoke(val) { _parent.onCustomVolumePicked(val); }
}

class CustomAbvDecimalCallback {
    var _parent;
    function initialize(parent) { _parent = parent; }
    function invoke(val) { _parent.onCustomAbvPicked(val); }
}
