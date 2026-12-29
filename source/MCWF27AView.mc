import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
//! Watch face entry point. Chooses one of two layouts from the "Layout"
//! setting and delegates drawing. Layout classes and the shared data engine
//! are created once and reused for every update (no per-frame allocation).
//!
//! Layouts:
//!  0 = Classic two-column   (time/day left, metric bars right)
//!  1 = Circular gauges      (center time, metrics as orbiting ring arcs)
//!  2 = Digital hybrid       (split digital time, tick ring and orbital widgets)
class MCWF27AView extends WatchUi.WatchFace {

    hidden var _delegate;
    hidden var _engine;
    hidden var _layout;
    hidden var _layoutId = -1;
    hidden var _frames = 0;   // diagnostic: bumped each onUpdate
    hidden var _showDebug = false;

    function initialize() {
        WatchFace.initialize();
        _engine = new MCWF27AEngine();
        _delegate = new MCWF27ADelegate(self);
    }

    //! Complications.Id of the metric region containing (px, py), or null.
    //! Delegated to the active layout's hotspot map (hold-to-launch).
    function metricAt(px as Number, py as Number) {
        return (_layout != null) ? _layout.metricAt(px, py) : null;
    }

    //! The input delegate bound to this view (created in initialize()).
    function getDelegate() as MCWF27ADelegate {
        return _delegate;
    }

    //! Active layout object, or null before the first draw.
    function getLayout() {
        return _layout;
    }

    //! Build the layout matching the current setting; rebuilds only when the
    //! setting changes so awake/sleep toggles don't allocate.
    private function selectLayout() as Void {
        var prop = Application.Properties.getValue("Layout");
        var id = (prop instanceof Number) ? prop : 0;
        if (id == _layoutId && _layout != null) {
            return;
        }
        _layoutId = id;
        if (id == 1) {
            _layout = new MCWF27ALayoutRing(_engine);
        } else if (id == 2) {
            _layout = new MCWF27ALayoutHybrid(_engine);
        } else {
            _layout = new MCWF27ALayoutTwoColumn(_engine);
        }
    }

    function onLayout(dc as Dc) as Void {
        // Fully custom-drawn face; the template layout is emptied (see
        // resources/layouts/layout.xml). Call setLayout with null-safe guard.
        try {
            setLayout(Rez.Layouts.WatchFace(dc)); // emptied template, see layout.xml
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onLayout", e);
        }
    }

    function onShow() as Void {
    }

    //! Full redraw. Runs once per minute (plus on wake); every widget reads
    //! cached engine values so the whole face draws from one snapshot.
    function onUpdate(dc as Dc) as Void {
        selectLayout();
        _engine.refresh();
        // _frames += 1;
        // MCWF27ALog.debug("onUpdate f" + _frames + " layout=" + _layoutId
        //     + " res=" + dc.getWidth() + "x" + dc.getHeight());
        // Low power (always-on / asleep) renders a simplified dim face. The
        // AMOLED devices targeted here report the mode via getDisplayMode().
        var sleepMode = true;
        if (System has :DISPLAY_MODE_HIGH_POWER) {
            sleepMode = System.getDisplayMode() != System.DISPLAY_MODE_HIGH_POWER;
        }

        // Hard-coded safe default for the diagnostic phase.
        // NOTE: full-screen fillRectangle, not dc.clear(): in partial-update
        // (minute tick) rendering clear() only touches the dirty region,
        // leaving stale pixels (e.g. the previous minute's digits) on screen.
        // Painting the whole buffer forces a full repaint.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());

        // Draw the face; any exception is logged WITH full detail and then
        // rethrown so the VM surface (console + crash dialog) always shows it.
        try {
            _layout.draw(dc, sleepMode);
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onUpdate.draw layout=" + _layoutId, e);
            throw e;
        }

        // On-screen diagnostic overlay (toggle _showDebug to disable):
        // frame counter + display mode + layout id, drawn LAST so it wins.
        if (_showDebug) {
            var mode = System.getDisplayMode();
            var dbg = "f" + _frames + " " + mode + " L" + _layoutId
                + (sleepMode ? " zZ" : "");
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(10, 10, Graphics.FONT_XTINY, dbg, Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    function onHide() as Void {
    }

    //! Recreate the active layout and cached colors after watch settings change.
    function onSettingsChanged() as Void {
        _layoutId = -1;
        _layout = null;
        selectLayout();
        WatchUi.requestUpdate();
    }

    //! User raised the wrist: repaint at full fidelity.
    function onExitSleep() as Void {
        try {
            WatchUi.requestUpdate();
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onExitSleep", e);
        }
    }

    //! Entering low power: next minute tick draws the dimmed variant.
    function onEnterSleep() as Void {
        try {
            WatchUi.requestUpdate();
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onEnterSleep", e);
        }
    }
}
