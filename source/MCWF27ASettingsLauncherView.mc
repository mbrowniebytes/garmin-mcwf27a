import Toybox.Graphics;
import Toybox.WatchUi;

//! Touch-friendly entry screen for sideloaded watch-face settings.
class MCWF27ASettingsLauncherView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2,
            dc.getHeight() / 2 - dc.getFontHeight(Graphics.FONT_SMALL) / 2,
            Graphics.FONT_SMALL, WatchUi.loadResource(Rez.Strings.SettingsTapPrompt),
            Graphics.TEXT_JUSTIFY_CENTER);
    }
}