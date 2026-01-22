using Toybox.Application;
using Toybox.WatchUi;
using Toybox.Lang;

using Toybox.Application;
using Toybox.WatchUi;
using Toybox.Lang;

//! Main application class for Open Caffeine Tracker
class OpenCaffeineTrackerApp extends Application.AppBase {

    //! The caffeine data model (singleton)
    private var _model;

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
            _model = new CaffeineModel();
        }
        return [new CaffeineView(_model), new CaffeineDelegate(_model)];
    }

    //! Return the glance view
    (:glance)
    function getGlanceView() {
        return [new CaffeineGlanceView()];
    }

    //! Get the model instance
    function getModel() {
        if (_model == null) {
            _model = new CaffeineModel();
        }
        return _model;
    }
}

//! Get the application instance
function getApp() {
    return Application.getApp();
}
