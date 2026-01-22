using Toybox.WatchUi;

//! Base delegate that handles page navigation events
class ViewLoopDelegate extends WatchUi.BehaviorDelegate {
    
    protected var _pageManager;

    function initialize(pageManager) {
        BehaviorDelegate.initialize();
        _pageManager = pageManager;
    }

    function onNextPage() {
        _pageManager.nextPage();
        return true;
    }

    function onPreviousPage() {
        _pageManager.previousPage();
        return true;
    }
}
