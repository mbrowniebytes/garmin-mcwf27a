import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Layout A — "Curved two-column": left and right halves of the round display
//! each hold a stack of metric rows that follow the screen curvature. Rows are
//! positioned on the circle (x computed from the row's vertical position via
//! chord math) so labels, values and bars stay inside the bezel on the round
//! vivoactive6 display. The time block sits centered at the top; the bottom
//! arc carries the date and lower-priority metrics.
class MCWF27ALayoutTwoColumn extends MCWF27ALayoutBase {

    function initialize(engine) {
        MCWF27ALayoutBase.initialize(engine);
    }

    function draw(dc as Dc, sleepMode as Boolean) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = ((w < h ? w : h) / 2).toNumber() - 8; // safe radius inside bezel

        // Fresh hit regions each frame (hold-to-launch).
        self.clearHotspots();

        // --- Top arc: big time centered, pushed toward the top of the dial ---
        var bigFont = w > 200 ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_NUMBER_MILD;
        var bigH = dc.getFontHeight(bigFont);
        var timeY = cy - r + bigH / 16;
        var timeStr = _engine.hourStr() + ":" + _engine.minuteStr();
        dc.setColor(sleepMode ? Graphics.COLOR_LT_GRAY : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, timeY, bigFont, timeStr, Graphics.TEXT_JUSTIFY_CENTER);

        var dayFont = sleepMode ? Graphics.FONT_XTINY : Graphics.FONT_SMALL;
        var dayText = _engine.dayName() + " " + _engine.dayNum();
        if (sleepMode) {
            // Still draw a dim time/date; never leave the face blank.
            dc.setColor(self.accent(), Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, timeY + bigH, dayFont, dayText, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        // --- Two curved side columns ---
        // Row i sits at vertical offset from center; at that y the usable
        // half-width is halfChord = r*sqrt(1-(dy/r)^2). Each row indents to
        // follow the curve and shrinks slightly toward top and bottom.
        // Respiration (breaths/min), bottom of the left column.
        var items = [
            { :label => "STEPS", :value => null, :fraction => 0.0, :icon => "steps" },   // 0
            { :label => "HR", :value => null, :fraction => 0.0, :icon => "heart" },      // 1
            { :label => "RESP", :value => null, :fraction => 0.0, :icon => "resp" },     // 2
            { :label => "BATT", :value => null, :fraction => 0.0, :icon => "battery" }   // 3
        ];
        var extra = [
            { :label => "STRS", :value => null, :fraction => 0.0, :icon => "stress" },   // 0
            { :label => "BODY", :value => null, :fraction => 0.0, :icon => "body" }      // 1
        ];

        var shown = _engine.steps();
        if (shown != null) {
            items[0].put(:value, self.shortNum(shown));
        } else {
            items[0].put(:value, "-");
        }
        var g = _engine.stepGoal();
        if (g != null && g > 0 && shown != null) {
            items[0].put(:fraction, shown * 1.0 / g);
        }
        var hr = _engine.heartRate();
        if (hr != null) {
            items[1].put(:value, hr + " bpm");
        } else {
            items[1].put(:value, "-");
        }
        if (hr != null) {
            items[1].put(:fraction, (hr - 40) * 1.0 / 140);
        }
        var batt = _engine.batteryPct();
        items[3].put(:value, batt + "%");
        items[3].put(:fraction, batt / 100.0);
        var rr = _engine.respiration();
        if (rr != null) {
            items[2].put(:value, rr.toString());
        } else {
            items[2].put(:value, "-");
        }
        if (rr != null) {
            items[2].put(:fraction, rr / 30.0);
        }

        var st = _engine.stress();
        if (st != null) {
            extra[0].put(:value, st.toString());
        } else {
            extra[0].put(:value, "-");
        }
        if (st != null) {
            extra[0].put(:fraction, st / 100.0);
        }
        var bb = _engine.bodyBattery();
        if (bb != null) {
            extra[1].put(:value, bb.toString());
        } else {
            extra[1].put(:value, "-");
        }
        if (bb != null) {
            extra[1].put(:fraction, bb / 100.0);
        }

        // Day name (label) and day number (value) sit beside STEPS: same row,
        // next column. Its bar fills as the fraction of the month elapsed,
        // so the bar length reads as "days into the month".
        var dateItem = { :label => _engine.dayName(), :value => _engine.dayNumPadded(),
            :fraction => _engine.monthProgress() };

        // Left column: STEPS, HR, STRESS, RESP. Right column: DATE, BODY, BATT.
        var leftCol = [ items[0], items[1], extra[0], items[2] ];
        var rightCol = [ dateItem, extra[1], items[3] ];
        leftCol[3].put(:icon, "resp");
        rightCol[2].put(:icon, "battery");

        var leftCids = [
            new Complications.Id(Complications.COMPLICATION_TYPE_STEPS),
            new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE),
            new Complications.Id(Complications.COMPLICATION_TYPE_STRESS),
            null
        ];
        var rightCids = [
            null,
            new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY),
            new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY)
        ];

        // Rows per side are spread evenly over the band below the time block.
        // Bigger rows for the phone display: label font and bars are larger,
        // and the whole band is used (left column has the most rows).
        var labelH = dc.getFontHeight(Graphics.FONT_TINY);
        var rowH = labelH + 4 + 10;   // label/value line + gap + bar height
        var bottomReserve = labelH + 4; // keep the last row off the bezel

        var bandTop = timeY + bigH + 6;
        var bandBottom = cy + r - bottomReserve;
        var maxRows = 4;   // left column drives the pitch
        var spacing = (bandBottom - bandTop - rowH) / (maxRows - 1.0);
        if (spacing < rowH * 1.45) {
            spacing = rowH * 1.45;
        }

        for (var side = 0; side < 2; ++side) {
            var col = side == 0 ? leftCol : rightCol;
            var cids = side == 0 ? leftCids : rightCids;
            var nRows = col.size();
            for (var k = 0; k < nRows; ++k) {
                var item = col[k];
                var itemLabel = item.get(:label) as String;
                if (item.get(:value) == null && itemLabel.length() == 0) {
                    continue;
                }
                var rowTop = bandTop + k * spacing;
                var dyF = (rowTop + rowH / 2.0 - cy) / r;
                if (dyF > 1.0) {
                    dyF = 1.0;
                } else if (dyF < -1.0) {
                    dyF = -1.0;
                }
                // half chord width at this row's mid height; inset follows curve
                var halfChord = Math.sqrt((1.0 - dyF * dyF) * r * r).toNumber();
                var inset = (halfChord * 0.18).toNumber() + 4;
                var x = side == 0 ? cx - halfChord + inset : cx + 8;
                var rowTopN = rowTop.toNumber();
                var xN = x.toNumber();
                var rowW = (halfChord - inset - 8).toNumber();
                if (rowW < 30) {
                    continue;
                }
                // Left column metrics are white (battery turns red when low);
                // right column: date in accent, the extra metrics in orange.
                var color = Graphics.COLOR_WHITE;
                if (side == 1) {
                    color = (k == 0) ? self.accent() : Graphics.COLOR_ORANGE;
                }
                // Battery (bottom of the right column) turns red when low.
                if (side == 1 && k == 2 && batt <= 15) {
                    color = Graphics.COLOR_RED;
                }
                self.drawMetricRow(dc, xN, rowTopN, rowW, item, color);
                // Map each metric to its native Garmin detail screen
                // (Complications.exitTo on hold-to-launch).
                var cid = cids[k];
                if (cid != null) {
                    self.addHotspot(xN, rowTopN, rowW, rowH + 4, cid);
                }
            }
        }
    }

    //! Compact number for tight slots, e.g. 12345 -> "12.3k".
    private function shortNum(v as Number) as String {
        if (v >= 10000) {
            return (v * 1.0 / 1000).format("%.1f") + "k";
        }
        return v.toString();
    }
}

// Shared drawing logic for all layouts.
class MCWF27ALayoutBase {

    hidden var _engine;

    //! Fixed hit regions for "hold to launch", rebuilt every draw.
    hidden var _hotspotCount = 0;
    hidden var _hotspotX0 = 0; hidden var _hotspotY0 = 0;
    hidden var _hotspotW0 = 0; hidden var _hotspotH0 = 0;
    hidden var _hotspotCid0 = null;
    hidden var _hotspotX1 = 0; hidden var _hotspotY1 = 0;
    hidden var _hotspotW1 = 0; hidden var _hotspotH1 = 0;
    hidden var _hotspotCid1 = null;
    hidden var _hotspotX2 = 0; hidden var _hotspotY2 = 0;
    hidden var _hotspotW2 = 0; hidden var _hotspotH2 = 0;
    hidden var _hotspotCid2 = null;
    hidden var _hotspotX3 = 0; hidden var _hotspotY3 = 0;
    hidden var _hotspotW3 = 0; hidden var _hotspotH3 = 0;
    hidden var _hotspotCid3 = null;
    hidden var _hotspotX4 = 0; hidden var _hotspotY4 = 0;
    hidden var _hotspotW4 = 0; hidden var _hotspotH4 = 0;
    hidden var _hotspotCid4 = null;
    hidden var _hotspotX5 = 0; hidden var _hotspotY5 = 0;
    hidden var _hotspotW5 = 0; hidden var _hotspotH5 = 0;
    hidden var _hotspotCid5 = null;
    hidden var _hotspotX6 = 0; hidden var _hotspotY6 = 0;
    hidden var _hotspotW6 = 0; hidden var _hotspotH6 = 0;
    hidden var _hotspotCid6 = null;

    function initialize(engine) {
        _engine = engine;
    }

    //! Parse a color value from either a Number or a hex String ("0x55AA55").
    //! Falls back to a sensible default rather than white.
    private function parseColor(value, defaultColor as Number) as Number {
        if (value instanceof Lang.Number) {
            return value;
        }
        if (value instanceof Lang.String) {
            var s = value.toString();
            var prefix = s.substring(0, 2);
            if (prefix.equals("0x") || prefix.equals("0X")) {
                try {
                    return s.toNumberWithBase(16);
                } catch (e instanceof Toybox.Lang.Exception) {
                    // parse failed — fall through to default
                }
            }
        }
        return defaultColor;
    }

    hidden var _accent = null;

    function accent() as Number {
        if (_accent == null) {
            _accent = primary();
        }
        return _accent;
    }

    function primary() as Number {
        var value = Application.Properties.getValue("PrimaryColor");
        if (value instanceof Lang.Number) {
            return value;
        }
        value = Application.Properties.getValue("ForegroundColor");
        return self.parseColor(value, Graphics.COLOR_WHITE);
    }

    function data() as Number {
        var value = Application.Properties.getValue("DataColor");
        return self.parseColor(value, 0xAAFFAA);
    }

    function hourColor() as Number {
        var value = Application.Properties.getValue("HourColor");
        return self.parseColor(value, Graphics.COLOR_WHITE);
    }

    function minuteColor() as Number {
        var value = Application.Properties.getValue("MinuteColor");
        return self.parseColor(value, Graphics.COLOR_BLUE);
    }

    function dateColor() as Number {
        var value = Application.Properties.getValue("DateColor");
        return self.parseColor(value, 0xFFAA55);
    }

    function dayColor() as Number {
        var value = Application.Properties.getValue("DayColor");
        return self.parseColor(value, 0x55AAFF);
    }

    //! Accent color from the "AccentColor" setting.
    function accentColor() as Number {
        var value = Application.Properties.getValue("AccentColor");
        return self.parseColor(value, 0x55AAFF);
    }

    //! Whether metric rows show icon glyphs (setting) or text labels.
    //! Read live (not cached) so a settings change applies on the next redraw.
    //! getValue may hand back a Boolean or a Number depending on the runtime,
    //! so accept either instead of a hard `as Boolean` cast (which can yield
    //! null and silently turn icons off).
    function useIcons() as Boolean {
        var v = Application.Properties.getValue("UseIcons");
        if (v instanceof Lang.Boolean) {
            return v;
        }
        if (v instanceof Lang.Number) {
            return v != 0;
        }
        // Unset (null) or unexpected type: icons on by default.
        return true;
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
    function metricAt(px as Number, py as Number) {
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

    //! Big clock, minute smaller and dimmer, at (x, y) width w.
    //! Returns the height consumed so callers can stack content below.
    function drawBigTime(dc as Dc, x as Number, y as Number, w as Number, sleepMode as Boolean) as Number {
        var bigFont = w > 200 ? Graphics.FONT_NUMBER_THAI_HOT : Graphics.FONT_NUMBER_MEDIUM;
        var hourStr = _engine.hourStr();
        var minStr = _engine.minuteStr();
        var mainColor = sleepMode ? Graphics.COLOR_LT_GRAY : Graphics.COLOR_WHITE;
        var bigH = dc.getFontHeight(bigFont);
        var hourW = dc.getTextWidthInPixels(hourStr, bigFont);
        var minW = dc.getTextWidthInPixels(minStr, Graphics.FONT_LARGE);

        dc.setColor(mainColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, bigFont, hourStr, Graphics.TEXT_JUSTIFY_LEFT);
        if (hourW + 6 + minW <= w) {
            dc.setColor(sleepMode ? Graphics.COLOR_LT_GRAY : self.accent(), Graphics.COLOR_TRANSPARENT);
            dc.drawText(x + hourW + 6, y + bigH - dc.getFontHeight(Graphics.FONT_LARGE),
                Graphics.FONT_LARGE, minStr, Graphics.TEXT_JUSTIFY_LEFT);
            return bigH + 2;
        }
        dc.setColor(sleepMode ? Graphics.COLOR_LT_GRAY : self.accent(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + bigH + 2, Graphics.FONT_LARGE, minStr, Graphics.TEXT_JUSTIFY_LEFT);
        return bigH + dc.getFontHeight(Graphics.FONT_LARGE) + 4;
    }

    //! Day name over day number, stacked. Returns height consumed.
    function drawDayBlock(dc as Dc, x as Number, y as Number, w as Number) as Number {
        var dayFont = Graphics.FONT_LARGE;
        var numFont = Graphics.FONT_MEDIUM;
        var dayH = dc.getFontHeight(dayFont);

        dc.setColor(self.accent(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, dayFont, _engine.dayName(), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + dayH + 4, numFont, _engine.dayNum(), Graphics.TEXT_JUSTIFY_LEFT);
        return dayH + 4 + dc.getFontHeight(numFont);
    }

    //! Draw the glyph for :icon at (x, y) inside a size x size box.
    //! Unknown or missing icon: nothing drawn (caller falls back to text).
    function drawIcon(dc as Dc, kind, x as Number, y as Number, size as Number,
            color as Number, pct as Number) as Boolean {
        if (kind == null) {
            return false;
        }
        // String `==` on Monkey C can compare object identity; use equals()
        // so a String built in a dict literal matches the literal here.
        if ("steps".equals(kind)) {
            MCWF27AIcons.steps(dc, x, y, size, color);
        } else if ("heart".equals(kind)) {
            MCWF27AIcons.heart(dc, x, y, size, color);
        } else if ("stress".equals(kind)) {
            MCWF27AIcons.stress(dc, x, y, size, color);
        } else if ("resp".equals(kind)) {
            MCWF27AIcons.respiration(dc, x, y, size, color);
        } else if ("battery".equals(kind)) {
            MCWF27AIcons.battery(dc, x, y, size, color, pct);
        } else if ("body".equals(kind)) {
            MCWF27AIcons.bodyBattery(dc, x, y, size, color, pct);
        } else if ("compass".equals(kind)) {
            MCWF27AIcons.compass(dc, x, y, size, color);
        } else if ("compass".equals(kind)) {
            MCWF27AIcons.compass(dc, x, y, size, color);
        } else {
            return false;
        }
        return true;
    }

    //! Icon row: icon glyph in the label slot + right-aligned value text.
    //! Falls back to the text label when icons are disabled.
    function drawIconRow(dc as Dc, x as Number, y as Number, w as Number,
            item as Dictionary, color as Number, pct as Number) as Void {
        var iconH = dc.getFontHeight(Graphics.FONT_XTINY);
        var iconSize = iconH - 2;
        if (iconSize < 14) {
            iconSize = 14;
        }
        var drew = useIcons() && drawIcon(dc, item.get(:icon), x, y + 1, iconSize, color, pct);
        var value = item.get(:value) as String or Null;
        if (!drew) {
            var label = item.get(:label) as String;
            if (value == null || !label.equals(value)) {
                dc.setColor(MCWF27AStat.COLOR_DIM, Graphics.COLOR_TRANSPARENT);
                dc.drawText(x, y, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_LEFT);
            }
        }
        if (value != null) {
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            // With the icon drawn, the text must start right of the glyph.
            // If it still doesn't fit, trim trailing chars until it does.
            var maxW = drew ? (w - iconSize - 4) : w;
            var text = value;
            while (text.length() > 1 && dc.getTextWidthInPixels(text, Graphics.FONT_XTINY) > maxW) {
                text = text.substring(0, text.length() - 1);
            }
            dc.drawText(x + w, y, Graphics.FONT_XTINY, text, Graphics.TEXT_JUSTIFY_RIGHT);
        }
    }

    //! One metric row: icon (or tiny label) + value text above a thin bar.
    function drawMetricRow(dc as Dc, x as Number, y as Number, w as Number,
            item as Dictionary, color as Number) as Void {
        var label = item.get(:label) as String;
        var value = item.get(:value) as String or Null;
        if (value == null) {
            value = "-";
        }
        var fracObj = 0.0f;
        var raw = item.get(:fraction);
        if (raw instanceof Float) {
            if (raw < 0.0) {
                raw = 0.0f;
            } else if (raw > 1.0) {
                raw = 1.0f;
            }
            fracObj = raw;
        }

        var labelH = dc.getFontHeight(Graphics.FONT_TINY);
        // Icon replaces the label text. Draw it in the row colour so it reads
        // at the same weight as the value; the bar keeps the same colour.
        var pct = (fracObj * 100.0).toNumber();
        var iconSz = labelH;
        if (iconSz < 16) {
            iconSz = 18;
        }
        var hasIcon = useIcons() && drawIcon(dc, item.get(:icon), x, y, iconSz, color, pct);
        if (!hasIcon) {
            // Text fallback: shorten the label until it clears the value.
            if (value != null) {
                var avail = w - dc.getTextWidthInPixels(value, Graphics.FONT_TINY) - 6;
                while (label.length() > 0 && dc.getTextWidthInPixels(label, Graphics.FONT_TINY) > avail) {
                    label = label.substring(0, label.length() - 1);
                }
            }
            dc.setColor(MCWF27AStat.COLOR_DIM, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y, Graphics.FONT_TINY, label, Graphics.TEXT_JUSTIFY_LEFT);
        }
        if (value != null) {
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x + w, y, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_RIGHT);
        }
        // Thicker bar (12 px) so the widget reads larger.
        MCWF27AStat.bar(dc, x, y + labelH + 4, w, 12, fracObj, color);
    }
}
