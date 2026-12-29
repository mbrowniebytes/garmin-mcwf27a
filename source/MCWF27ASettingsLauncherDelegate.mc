import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Opens the settings menu from the touch-friendly launcher screen.
class MCWF27ASettingsLauncherDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        self.openSettingsMenu();
        return true;
    }

    function onMenu() as Boolean {
        self.openSettingsMenu();
        return true;
    }

    private function openSettingsMenu() as Void {
        var app = Application.getApp() as MCWF27AApp;
        WatchUi.pushView(app.createSettingsMenu(), new ColorSettingsDelegate(), WatchUi.SLIDE_IMMEDIATE);
    }
}