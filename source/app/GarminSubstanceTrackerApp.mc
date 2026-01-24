using Toybox.Application;
using Toybox.WatchUi;
using Toybox.Lang;

using Toybox.Application;
using Toybox.WatchUi;
using Toybox.Lang;

//! Main application class for Garmin Substance Tracker
class GarminSubstanceTrackerApp extends Application.AppBase {

    //! The substance data model (singleton)
    private var _model;
    
    //! Page Manager
    private var _pageManager;

    //! Constructor
    function initialize() {
        AppBase.initialize();
    }

    //! Called on application start
    function onStart(state) {
        // Model initialization is deferred to when views request it
    }

    //! Called when application stops
    function onStop(state) {
        // Data is saved immediately on change, so no need to save here
        // This prevents race conditions with GlanceView reading storage
    }

    //! Return the initial view for the app
    function getInitialView() {
        if (_model == null) {
            _model = new SubstanceModel();
        }
        
        if (_pageManager == null) {
            _pageManager = new PageManager();
            
            // Register Graph Page
            _pageManager.registerPage(method(:createGraphPage));
            
            // Register Stats Page
            _pageManager.registerPage(method(:createStatsPage));
        }
        
        return _pageManager.getInitialPage();
    }
    
    //! Factory for Graph Page
    function createGraphPage() {
        return [new TrackerView(_model), new TrackerDelegate(_pageManager, _model)];
    }
    
    //! Factory for Stats Page
    function createStatsPage() {
        return [new StatsView(_model), new StatsDelegate(_pageManager, _model)];
    }

    //! Return the glance view
    (:glance)
    function getGlanceView() {
        return [new TrackerGlanceView()];
    }

    //! Get the model instance
    function getModel() {
        if (_model == null) {
            _model = new SubstanceModel();
        }
        return _model;
    }
}

//! Get the application instance
function getApp() {
    return Application.getApp();
}
