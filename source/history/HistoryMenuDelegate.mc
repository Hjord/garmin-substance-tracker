using Toybox.WatchUi;
using Toybox.Lang;

//! Delegate for history menu
class HistoryMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _model;

    function initialize(model) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item) {
        var index = item.getId(); // This is the index in the _logs array

        // Guard: Don't allow deleting the "No entries" placeholder
        if (index == :none || !(index instanceof Lang.Number)) {
            return;
        }

        // Show confirmation
        var dialog = new WatchUi.Confirmation("Delete entry?");
        WatchUi.pushView(dialog, new DeleteEntryConfirmationDelegate(_model, index), WatchUi.SLIDE_UP);
    }
    
    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

//! Confirmation delegate for deleting an entry
class DeleteEntryConfirmationDelegate extends WatchUi.ConfirmationDelegate {
    private var _model;
    private var _index;

    function initialize(model, index) {
        ConfirmationDelegate.initialize();
        _model = model;
        _index = index;
    }

    function onResponse(response) {
        if (response == WatchUi.CONFIRM_YES) {
            _model.deleteEntry(_index);
            
            // Pop confirmation AND history menu (to refresh/avoid stale state)
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // Pop dialog
            WatchUi.popView(WatchUi.SLIDE_DOWN);      // Pop history menu -> Back to Main Menu
        } else {
            WatchUi.popView(WatchUi.SLIDE_DOWN); // Pop dialog
        }
        return true;
    }
}
