using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Attention;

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
        var amount = 0.0;
        
        if (id == :espresso) {
            amount = AMOUNT_ESPRESSO;
        } else if (id == :coffee) {
            amount = AMOUNT_COFFEE;
        } else if (id == :tea) {
            amount = AMOUNT_TEA;
        } else if (id == :soda) {
            amount = AMOUNT_SODA;
        } else if (id == :energy) {
            amount = AMOUNT_ENERGY;
        } else if (id == :undo) {
            handleUndo();
            return;
        }
        
        if (amount > 0) {
            addCaffeine(amount);
        }
    }

    //! Add caffeine entry and provide feedback
    private function addCaffeine(amount) {
        var now = Time.now().value();
        _model.addEntry(now, amount);
        
        // Haptic feedback if available
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 100)]);
        }
        
        // Go back to main view
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.requestUpdate();
    }

    //! Handle undo action
    private function handleUndo() {
        var success = _model.removeLastEntry();
        
        if (success) {
            // Haptic feedback if available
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
