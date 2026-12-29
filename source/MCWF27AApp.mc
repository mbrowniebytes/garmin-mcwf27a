import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Cycles each supported on-wrist setting through its configured values.
class ColorSettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        WatchUi.Menu2InputDelegate.initialize();
    }

    function onSelect(menuItem as WatchUi.MenuItem) as Void {
        var key = menuItem.getId().toString();
        var choices = choicesFor(key);
        if (choices.size() == 0) {
            return;
        }
        var current = Application.Properties.getValue(key);
        if (current instanceof Lang.Number) {
            var idx = -1;
            for (var i = 0; i < choices.size(); i++) {
                if (choices[i].equals(current)) {
                    idx = i;
                    break;
                }
            }
            var next = choices[(idx + 1) % choices.size()];
            Application.Properties.setValue(key, next);
            WatchUi.requestUpdate();
        }
    }

    private function choicesFor(key as String) as Array<Number> {
        if (key.equals("AccentColor")) {
            return [0x000000, 0x555555, 0xAAAAAA, 0xFFFFFF, 0x0000FF, 0xFF0000, 0x55AAFF, 0xFFFF55,
                0xAAFFAA, 0xFFCCAA, 0xCCAAFF] as Array<Number>;
        } else if (key.equals("DataColor")) {
            return [0x555555, 0xAAAAAA, 0xCCCCCC, 0x0000FF, 0xFF0000, 0xFFFFFF, 0x55AAFF,
                0xAAFFAA, 0xFFCCAA, 0xCCAAFF] as Array<Number>;
        } else if (key.equals("Layout")) {
            return [0, 1, 2] as Array<Number>;
        } else if (key.equals("Data")) {
            return [0, 1, 2, 3, 4] as Array<Number>;
        }
        return [] as Array<Number>;
    }
}

class MCWF27AApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        var colorMigrationVersion = Application.Properties.getValue("ColorMigrationVersion");
        if (!(colorMigrationVersion instanceof Lang.Number) || colorMigrationVersion < 1) {
            Application.Properties.setValue("AccentColor", 0xFFFFFF);
            Application.Properties.setValue("DataColor", 0xAAFFAA);
            Application.Properties.setValue("ColorMigrationVersion", 1);
        }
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

    //! Returns the launcher view for cycling colors, layout, and metrics.
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return [new MCWF27ASettingsLauncherView(), new MCWF27ASettingsLauncherDelegate()];
    }

    //! Creates the on-wrist menu for colors, layout, and metrics.
    function createSettingsMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => WatchUi.loadResource(Rez.Strings.OnWristSettingsTitle)});
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.AccentColorTitle), null, :AccentColor, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.DataColorTitle), null, :DataColor, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.LayoutTitle), null, :Layout, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.DataTitle), null, :Data, {}));
        return menu;
    }

}

function getApp() as MCWF27AApp {
    return Application.getApp() as MCWF27AApp;
}
