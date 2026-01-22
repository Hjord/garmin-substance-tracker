using Toybox.WatchUi;

class StatsDelegate extends ViewLoopDelegate {
    private var _model;

    function initialize(pageManager, model) {
        ViewLoopDelegate.initialize(pageManager);
        _model = model;
    }

    function onBack() {
        // Exit app
        return false; 
    }
}
