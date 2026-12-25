import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MCWF27AApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        // Delegate gives touch-and-hold to launch native Garmin detail screens
        // (Complications.exitTo). Buttons are system-owned on watch faces.
        var view = new MCWF27AView();
        return [ view, view.getDelegate() ];
    }

    // New app settings have been received so trigger a UI update
    function onSettingsChanged() as Void {
        try {
            WatchUi.requestUpdate();
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onSettingsChanged", e);
        }
    }

}

function getApp() as MCWF27AApp {
    return Application.getApp() as MCWF27AApp;
}
