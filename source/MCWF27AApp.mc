import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MCWF27AApp extends Application.AppBase {

    hidden var _editMode as Boolean = false;
    hidden var _view as MCWF27AView or Null = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        if (state != null) {
            var launchedFromEditor = state[:launchedFromWatchFaceSettingsEditor] as Boolean?;
            _editMode = launchedFromEditor == true;
        }
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        // Delegate gives touch-and-hold to launch native Garmin detail screens
        // (Complications.exitTo). Buttons are system-owned on watch faces.
        if (_view == null) {
            _view = new MCWF27AView(_editMode);
        }
        var view = _view as MCWF27AView;
        return [ view, view.getDelegate() ];
    }

    // New app settings have been received so trigger a UI update
    function onSettingsChanged() as Void {
        try {
            if (_view != null) {
                (_view as MCWF27AView).onSettingsChanged();
            } else {
                WatchUi.requestUpdate();
            }
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onSettingsChanged", e);
        }
    }

}

function getApp() as MCWF27AApp {
    return Application.getApp() as MCWF27AApp;
}
