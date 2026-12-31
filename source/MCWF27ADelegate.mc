import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.WatchFaceConfig;

//! Watch-face input delegate. Watch faces receive NO button events (no
//! onSelect on WatchFaceDelegate); the only gesture callbacks are touch:
//! onPress (touch and hold). We use onPress to implement Garmin's "hold to
//! launch" pattern: touching and holding on a data widget exits to its native
//! detail app/screen.
class MCWF27ADelegate extends WatchUi.WatchFaceDelegate {

    hidden var _view as MCWF27AView;

    function initialize(view as MCWF27AView) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    //! Touch and hold inside a metric's region -> exit to the native app
    //! that provides that data (steps, heart rate, ...).
    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        if (_view.isEditMode()) {
            return false;
        }
        var xy = clickEvent.getCoordinates();
        if (xy == null || _view.getLayout() == null) {
            return false;
        }
        var id = _view.metricAt(xy[0], xy[1]);
        if (id == null) {
            return false;
        }
        try {
            Complications.exitTo(id);
            return true;
        } catch (e instanceof Toybox.Lang.Exception) {
            // e.g. AppNotInstalledException, or the type isn't launchable on
            // this device; fall through to "not handled".
            MCWF27ALog.error("Delegate.onPress exitTo", e);
        }
        return false;
    }

    function onWatchFaceConfigEdited(options as {:configId as WatchFaceConfig.Id, :type as WatchFaceConfigType?, :committed as Boolean}) as Void {
        var configId = options[:configId] as WatchFaceConfig.Id?;
        if (configId != null) {
            var settings = WatchFaceConfig.getSettings(configId);
            if (settings != null) {
                _view.updateConfiguration(settings);
            }
        }
    }
}
