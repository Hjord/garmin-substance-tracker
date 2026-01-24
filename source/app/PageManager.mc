using Toybox.WatchUi;
using Toybox.Lang;

//! Manages multiple pages (views) and handles navigation between them
class PageManager {
    private var _pages; // Array of factory methods
    private var _currentIndex;

    function initialize() {
        _pages = [];
        _currentIndex = 0;
    }

    //! Register a page factory
    //! @param factory Method that returns [View, Delegate]
    function registerPage(factory) {
        _pages.add(factory);
    }

    //! Switch to the next page
    function nextPage() {
        if (_pages.size() < 2) { return; }
        
        _currentIndex++;
        if (_currentIndex >= _pages.size()) {
            _currentIndex = 0;
        }
        switchToCurrentPage(WatchUi.SLIDE_UP);
    }

    //! Switch to the previous page
    function previousPage() {
        if (_pages.size() < 2) { return; }
        
        _currentIndex--;
        if (_currentIndex < 0) {
            _currentIndex = _pages.size() - 1;
        }
        switchToCurrentPage(WatchUi.SLIDE_DOWN);
    }

    //! Launch the first page (initial view)
    //! @return [View, Delegate]
    function getInitialPage() {
        if (_pages.size() == 0) { return null; }
        _currentIndex = 0;
        return createCurrentPage();
    }

    private function createCurrentPage() {
        var factory = _pages[_currentIndex];
        return factory.invoke();
    }

    private function switchToCurrentPage(transition) {
        var page = createCurrentPage();
        WatchUi.switchToView(page[0], page[1], transition);
    }
}
