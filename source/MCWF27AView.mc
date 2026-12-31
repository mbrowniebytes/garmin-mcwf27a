import Toybox.Application.WatchFaceConfig;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
//! Watch face entry point. Chooses a native style and caches fixed data widgets.
//! Layout classes and the shared data engine are reused for every update.
//!
//! Styles:
//!  1 = Two columns
//!  2 = Digital hybrid
class MCWF27AView extends WatchUi.WatchFace {

    private const SLOT_COUNT = 6;
    private const DEFAULT_STYLE = 2;
    private const DEFAULT_DATA_COLOR = 0xAAFFAA;

    hidden var _delegate as MCWF27ADelegate;
    hidden var _engine as MCWF27AEngine;
    hidden var _layout as MCWF27ALayoutBase or Null = null;
    hidden var _layoutId as Number = -1;
    hidden var _editMode as Boolean = false;
    hidden var _styleId as Number = DEFAULT_STYLE;
    hidden var _accentColor as Number or Null = null;
    hidden var _dataColor as Number or Null = null;
    hidden var _complicationIds as Array<Complications.Id> = [];
    hidden var _slotDrawables as Array<MCWF27AComplicationDrawable or Null> = [];
    hidden var _subscribedToComplications as Boolean = false;

    function initialize(editMode as Boolean) {
        WatchFace.initialize();
        _editMode = editMode;
        _engine = new MCWF27AEngine();
        resetComplications();
        _delegate = new MCWF27ADelegate(self);
    }

    private function resetComplications() as Void {
        _complicationIds = [
            new Complications.Id(Complications.COMPLICATION_TYPE_STEPS),
            new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE),
            new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY),
            new Complications.Id(Complications.COMPLICATION_TYPE_STRESS),
            new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY),
            new Complications.Id(Complications.COMPLICATION_TYPE_RESPIRATION_RATE)
        ];
    }

    //! Complications.Id of the data slot containing (px, py), or null.
    //! Delegated to the active layout's hotspot map (hold-to-launch).
    function metricAt(px as Number, py as Number) as Complications.Id or Null {
        return (_layout != null) ? _layout.metricAt(px, py) : null;
    }

    //! The input delegate bound to this view (created in initialize()).
    function getDelegate() as MCWF27ADelegate {
        return _delegate;
    }

    //! Active layout object, or null before the first draw.
    function getLayout() as MCWF27ALayoutBase or Null {
        return _layout;
    }

    function isEditMode() as Boolean {
        return _editMode;
    }

    //! Build the layout matching the current native style; rebuilds only when the
    //! setting changes so awake/sleep toggles don't allocate.
    private function selectLayout() as Void {
        var id = _styleId;
        if (id == _layoutId && _layout != null) {
            return;
        }
        _layoutId = id;
        if (id == 2) {
            _layout = new MCWF27ALayoutHybrid(_engine);
        } else {
            _layout = new MCWF27ALayoutTwoColumn(_engine);
        }
    }

    private function activeLayout() as MCWF27ALayoutBase {
        return _layout as MCWF27ALayoutBase;
    }

    function onLayout(dc as Dc) as Void {
        // Fully custom-drawn face; the template layout is emptied (see
        // resources/layouts/layout.xml). Call setLayout with null-safe guard.
        try {
            setLayout(Rez.Layouts.WatchFace(dc)); // emptied template, see layout.xml
            var settings = WatchFaceConfig.getSettings(null);
            if (settings != null) {
                updateConfiguration(settings);
            } else {
                selectLayout();
            }
            cacheComplicationDrawables();
            var layout = activeLayout();
            layout.setNativeColors(_accentColor, _dataColor);
            layout.positionComplicationSlots(dc, _slotDrawables);
            updateAllComplications();
            if (!_editMode && !_subscribedToComplications) {
                for (var slot = 0; slot < SLOT_COUNT; ++slot) {
                    Complications.subscribeToUpdates(_complicationIds[slot]);
                }
                Complications.registerComplicationChangeCallback(method(:onComplicationChange));
                _subscribedToComplications = true;
            }
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onLayout", e);
        }
    }

    function onShow() as Void {
    }

    //! Full redraw. Runs once per minute (plus on wake).
    function onUpdate(dc as Dc) as Void {
        selectLayout();
        var layout = activeLayout();
        _engine.refresh();
        // Low power (always-on / asleep) renders a simplified dim face. The
        // AMOLED devices targeted here report the mode via getDisplayMode().
        var sleepMode = true;
        if (System has :DISPLAY_MODE_HIGH_POWER) {
            sleepMode = System.getDisplayMode() != System.DISPLAY_MODE_HIGH_POWER;
        }

        // A full fill clears stale pixels during partial-update rendering.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());

        // Draw the face; a draw exception is logged to the console but NOT
        // rethrown, so one bad tick cannot produce a crash dialog every
        // minute. The next tick redraws from a clean state.
        try {
            layout.draw(dc, sleepMode);
            layout.drawConfiguredComplications(dc, _slotDrawables, _complicationIds,
                dataColorForDrawing(), sleepMode);
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("onUpdate.draw layout=" + _layoutId, e);
        }
    }

    function onHide() as Void {
    }

    //! Recreate the active layout and cached colors after watch settings change.
    function onSettingsChanged() as Void {
        var settings = WatchFaceConfig.getSettings(null);
        if (settings != null) {
            updateConfiguration(settings);
        }
        WatchUi.requestUpdate();
    }

    function updateConfiguration(config as WatchFaceConfig.Settings) as Void {
        var oldStyleId = _styleId;
        var styleId = config.styleId;
        _styleId = (styleId != null) ? styleId : DEFAULT_STYLE;

        var accentColor = config.accentColor;
        if (accentColor != null && accentColor.color != null) {
            _accentColor = accentColor.color as Number;
        } else {
            _accentColor = null;
        }

        var dataColor = config.complicationColor;
        if (dataColor != null && dataColor.color != null) {
            _dataColor = dataColor.color as Number;
        } else {
            _dataColor = null;
        }

        if (oldStyleId != _styleId) {
            _layoutId = -1;
            _layout = null;
        }
        selectLayout();
        activeLayout().setNativeColors(_accentColor, _dataColor);
        updateAllComplications();
        if (_subscribedToComplications) {
            Complications.unsubscribeFromAllUpdates();
            for (var slot = 0; slot < SLOT_COUNT; ++slot) {
                Complications.subscribeToUpdates(_complicationIds[slot]);
            }
        }
        WatchUi.requestUpdate();
    }

    function onComplicationChange(id as Complications.Id) as Void {
        var didUpdate = false;
        for (var slot = 0; slot < SLOT_COUNT; ++slot) {
            if (id.equals(_complicationIds[slot])) {
                updateComplication(slot);
                didUpdate = true;
            }
        }
        if (didUpdate) {
            WatchUi.requestUpdate();
        }
    }

    private function updateAllComplications() as Void {
        for (var slot = 0; slot < SLOT_COUNT; ++slot) {
            updateComplication(slot);
        }
    }

    private function updateComplication(index as Number) as Void {
        var drawable = slotDrawable(index + 1);
        if (drawable == null) {
            return;
        }
        drawable.setColor(dataColorForDrawing());
        var complication = Complications.getComplication(_complicationIds[index]);
        var label = complication.shortLabel;
        if (label == null) {
            label = complication.longLabel;
        }
        var value = complication.value;
        if (label == null) {
            label = "";
        }
        if (value == null) {
            value = "";
        }
        var text = label.toString();
        if (text.length() > 0 && value.toString().length() > 0) {
            text += " ";
        }
        text += value.toString();
        drawable.setText(text);
    }

    private function dataColorForDrawing() as Number {
        if (_dataColor != null) {
            return _dataColor as Number;
        }
        var color = Application.Properties.getValue("DataColor");
        return (color instanceof Lang.Number) ? color : DEFAULT_DATA_COLOR;
    }

    private function slotDrawable(slot as Number) as MCWF27AComplicationDrawable or Null {
        if (slot < 1 || slot > _slotDrawables.size()) {
            return null;
        }
        return _slotDrawables[slot - 1] as MCWF27AComplicationDrawable?;
    }

    private function cacheComplicationDrawables() as Void {
        _slotDrawables = [
            findDrawableById("Data1") as MCWF27AComplicationDrawable?,
            findDrawableById("Data2") as MCWF27AComplicationDrawable?,
            findDrawableById("Data3") as MCWF27AComplicationDrawable?,
            findDrawableById("Data4") as MCWF27AComplicationDrawable?,
            findDrawableById("Data5") as MCWF27AComplicationDrawable?,
            findDrawableById("Data6") as MCWF27AComplicationDrawable?
        ];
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
