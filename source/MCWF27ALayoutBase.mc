import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;

// Shared drawing logic for all layouts.
class MCWF27ALayoutBase {

    hidden var _engine as MCWF27AEngine;
    hidden var _nativeAccentColor as Number or Null = null;
    hidden var _nativeDataColor as Number or Null = null;

    //! Fixed hit regions for "hold to launch", rebuilt every draw.
    hidden var _hotspotCount as Number = 0;
    hidden var _hotspotX0 as Number = 0; hidden var _hotspotY0 as Number = 0;
    hidden var _hotspotW0 as Number = 0; hidden var _hotspotH0 as Number = 0;
    hidden var _hotspotCid0 as Complications.Id or Null = null;
    hidden var _hotspotX1 as Number = 0; hidden var _hotspotY1 as Number = 0;
    hidden var _hotspotW1 as Number = 0; hidden var _hotspotH1 as Number = 0;
    hidden var _hotspotCid1 as Complications.Id or Null = null;
    hidden var _hotspotX2 as Number = 0; hidden var _hotspotY2 as Number = 0;
    hidden var _hotspotW2 as Number = 0; hidden var _hotspotH2 as Number = 0;
    hidden var _hotspotCid2 as Complications.Id or Null = null;
    hidden var _hotspotX3 as Number = 0; hidden var _hotspotY3 as Number = 0;
    hidden var _hotspotW3 as Number = 0; hidden var _hotspotH3 as Number = 0;
    hidden var _hotspotCid3 as Complications.Id or Null = null;
    hidden var _hotspotX4 as Number = 0; hidden var _hotspotY4 as Number = 0;
    hidden var _hotspotW4 as Number = 0; hidden var _hotspotH4 as Number = 0;
    hidden var _hotspotCid4 as Complications.Id or Null = null;
    hidden var _hotspotX5 as Number = 0; hidden var _hotspotY5 as Number = 0;
    hidden var _hotspotW5 as Number = 0; hidden var _hotspotH5 as Number = 0;
    hidden var _hotspotCid5 as Complications.Id or Null = null;
    hidden var _hotspotX6 as Number = 0; hidden var _hotspotY6 as Number = 0;
    hidden var _hotspotW6 as Number = 0; hidden var _hotspotH6 as Number = 0;
    hidden var _hotspotCid6 as Complications.Id or Null = null;

    function initialize(engine as MCWF27AEngine) {
        _engine = engine;
    }

    function draw(dc as Dc, sleepMode as Boolean) as Void {
    }

    function positionComplicationSlots(dc as Dc,
            drawables as Array<MCWF27AComplicationDrawable or Null>) as Void {
    }

    function drawConfiguredComplications(dc as Dc,
            drawables as Array<MCWF27AComplicationDrawable or Null>,
            complicationIds as Array<Complications.Id>, dataColor as Number,
            sleepMode as Boolean) as Void {
    }


    function setNativeColors(accentColor as Number or Null, dataColor as Number or Null) as Void {
        _nativeAccentColor = accentColor;
        _nativeDataColor = dataColor;
    }

    function accent() as Number {
        return self.colorForRole(_nativeAccentColor, "AccentColor", Graphics.COLOR_WHITE);
    }

    function data() as Number {
        return self.colorForRole(_nativeDataColor, "DataColor", 0xAAFFAA);
    }

    function hourColor() as Number {
        return self.colorForRole(null, "HourColor", Graphics.COLOR_WHITE);
    }

    function minuteColor() as Number {
        return self.colorForRole(null, "MinuteColor", 0x55AAFF);
    }

    function dateColor() as Number {
        return self.colorForRole(null, "DateColor", 0xFFAA55);
    }

    function dayColor() as Number {
        return self.colorForRole(null, "DayColor", 0x55AAFF);
    }

    private function colorForRole(nativeColor as Number or Null, propertyId as String,
            fallback as Number) as Number {
        if (nativeColor != null) {
            return nativeColor as Number;
        }
        var color = Application.Properties.getValue(propertyId);
        return (color instanceof Lang.Number) ? color : fallback;
    }


    //! Record a rectangular region that maps to a complication type; used by
    //! WatchFaceDelegate.onPress for hold-to-launch.
    function addHotspot(x as Number, y as Number, w as Number, h as Number,
            cid as Complications.Id or Null) as Void {
        if (_hotspotCount == 0) {
            _hotspotX0 = x; _hotspotY0 = y; _hotspotW0 = w; _hotspotH0 = h; _hotspotCid0 = cid;
        } else if (_hotspotCount == 1) {
            _hotspotX1 = x; _hotspotY1 = y; _hotspotW1 = w; _hotspotH1 = h; _hotspotCid1 = cid;
        } else if (_hotspotCount == 2) {
            _hotspotX2 = x; _hotspotY2 = y; _hotspotW2 = w; _hotspotH2 = h; _hotspotCid2 = cid;
        } else if (_hotspotCount == 3) {
            _hotspotX3 = x; _hotspotY3 = y; _hotspotW3 = w; _hotspotH3 = h; _hotspotCid3 = cid;
        } else if (_hotspotCount == 4) {
            _hotspotX4 = x; _hotspotY4 = y; _hotspotW4 = w; _hotspotH4 = h; _hotspotCid4 = cid;
        } else if (_hotspotCount == 5) {
            _hotspotX5 = x; _hotspotY5 = y; _hotspotW5 = w; _hotspotH5 = h; _hotspotCid5 = cid;
        } else if (_hotspotCount == 6) {
            _hotspotX6 = x; _hotspotY6 = y; _hotspotW6 = w; _hotspotH6 = h; _hotspotCid6 = cid;
        }
        if (_hotspotCount < 7) {
            _hotspotCount += 1;
        }
    }

    //! Complications.Id of the hotspot containing (px, py), or null.
    function metricAt(px as Number, py as Number) as Complications.Id or Null {
        if (_hotspotCount > 0 && px >= _hotspotX0 && px < _hotspotX0 + _hotspotW0
                && py >= _hotspotY0 && py < _hotspotY0 + _hotspotH0) { return _hotspotCid0; }
        if (_hotspotCount > 1 && px >= _hotspotX1 && px < _hotspotX1 + _hotspotW1
                && py >= _hotspotY1 && py < _hotspotY1 + _hotspotH1) { return _hotspotCid1; }
        if (_hotspotCount > 2 && px >= _hotspotX2 && px < _hotspotX2 + _hotspotW2
                && py >= _hotspotY2 && py < _hotspotY2 + _hotspotH2) { return _hotspotCid2; }
        if (_hotspotCount > 3 && px >= _hotspotX3 && px < _hotspotX3 + _hotspotW3
                && py >= _hotspotY3 && py < _hotspotY3 + _hotspotH3) { return _hotspotCid3; }
        if (_hotspotCount > 4 && px >= _hotspotX4 && px < _hotspotX4 + _hotspotW4
                && py >= _hotspotY4 && py < _hotspotY4 + _hotspotH4) { return _hotspotCid4; }
        if (_hotspotCount > 5 && px >= _hotspotX5 && px < _hotspotX5 + _hotspotW5
                && py >= _hotspotY5 && py < _hotspotY5 + _hotspotH5) { return _hotspotCid5; }
        if (_hotspotCount > 6 && px >= _hotspotX6 && px < _hotspotX6 + _hotspotW6
                && py >= _hotspotY6 && py < _hotspotY6 + _hotspotH6) { return _hotspotCid6; }
        return null;
    }

    //! Clear hotspots; each layout's draw() calls this first.
    function clearHotspots() as Void {
        _hotspotCount = 0;
    }

    function positionComplication(drawable as MCWF27AComplicationDrawable or Null,
            centerX as Number, centerY as Number, width as Number, height as Number) as Void {
        if (drawable != null) {
            drawable.setBounds(centerX, centerY, width, height);
        }
    }

    function drawComplication(dc as Dc, drawable as MCWF27AComplicationDrawable or Null,
            centerX as Number, centerY as Number, width as Number, height as Number,
            dataColor as Number, complicationId as Complications.Id or Null) as Void {
        if (drawable == null) {
            return;
        }
        drawable.setBounds(centerX, centerY, width, height);
        drawable.setColor(dataColor);
        drawable.setVisible(true);
        drawable.draw(dc);
        self.addHotspot(centerX - width / 2, centerY - height / 2, width, height, complicationId);
    }

}