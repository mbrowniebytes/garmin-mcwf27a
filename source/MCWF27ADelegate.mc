import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

//! Watch-face input delegate. Watch faces receive NO button events (no
//! onSelect on WatchFaceDelegate); the only gesture callbacks are touch:
//! onPress (touch and hold) and onTap (config mode only). We use onPress to
//! implement Garmin's "hold to launch" pattern: touching and holding on a
//! metric region exits to the corresponding native detail app/screen.
class MCWF27ADelegate extends WatchUi.WatchFaceDelegate {

    hidden var _view;

    function initialize(view) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    //! Touch and hold inside a metric's region -> exit to the native app
    //! that provides that data (steps, heart rate, ...).
    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        var xy = clickEvent.getCoordinates();
        if (xy == null || _view == null || _view.getLayout() == null) {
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
}
