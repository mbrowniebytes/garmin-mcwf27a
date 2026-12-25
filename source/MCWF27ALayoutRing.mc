import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;

//! Layout C - "Circular gauges": compact date and time in the center,
//! with six clearly separated icon/value widgets around the perimeter.
class MCWF27ALayoutRing extends MCWF27ALayoutBase {

    function initialize(engine) {
        MCWF27ALayoutBase.initialize(engine);
    }

    function draw(dc as Dc, sleepMode as Boolean) as Void {
        // Fresh hit regions each frame (hold-to-launch).
        self.clearHotspots();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var rOuter = (((w < h ? w : h) * 0.46).toNumber());

        if (sleepMode) {
            // Dimmed minimal face: hour:minute centered only.
            // LT_GRAY so it stays legible on the AMOLED low-power backdrop.
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy - dc.getFontHeight(Graphics.FONT_NUMBER_THAI_HOT) / 2,
                Graphics.FONT_NUMBER_THAI_HOT, _engine.hourStr() + ":" + _engine.minuteStr(),
                Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        // Ring segments. Each metric owns an angular slice; the slice fills
        // clockwise with the metric fraction.
        var segW = (rOuter * 0.13).toNumber();
        var r2 = (rOuter * 0.70).toNumber();
        var r3 = (rOuter * 0.50).toNumber();

        // Fixed perimeter positions keep text out of the clock and prevent
        // neighboring widgets from colliding at wake and sleep boundaries.
        var topY = (cy - rOuter * 0.82).toNumber();
        var upperY = (cy - rOuter * 0.20).toNumber();
        var lowerY = (cy + rOuter * 0.52).toNumber();
        var leftX = (cx - rOuter * 0.68).toNumber();
        var rightX = (cx + rOuter * 0.68).toNumber();
        var labelH = dc.getFontHeight(Graphics.FONT_XTINY);

        // Primary ring (outer): steps (top-left), battery (top-right).
        var steps = _engine.steps();
        if (steps != null) {
            var f = _engine.stepGoal();
            f = (f != null && f > 0) ? steps * 1.0 / f : 0.0;
            self.drawOrbitalMetric(dc, (cx - rOuter * 0.50).toNumber(), topY,
                "steps", self.shortNum(steps), Graphics.COLOR_WHITE, f);
            self.addHotspot((cx - rOuter * 0.78).toNumber(), topY - 4,
                (rOuter * 0.56).toNumber(), labelH + dc.getFontHeight(Graphics.FONT_TINY) + 8,
                new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
        }
        var batt = _engine.batteryPct();
        self.drawOrbitalMetric(dc, (cx + rOuter * 0.50).toNumber(), topY,
            "battery", batt + "%", batt <= 15 ? Graphics.COLOR_RED : Graphics.COLOR_WHITE, batt / 100.0);
        self.addHotspot((cx + rOuter * 0.22).toNumber(), topY - 4,
            (rOuter * 0.56).toNumber(), labelH + dc.getFontHeight(Graphics.FONT_TINY) + 8,
            new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY));

        // Middle ring: HR upper right, stress lower right.
        var hr = _engine.heartRate();
        if (hr != null) {
            MCWF27AStat.ringArc(dc, cx, cy, r2, 30.0, 80.0, (hr - 40) * 1.0 / 140,
                Graphics.COLOR_RED, segW);
            self.drawOrbitalMetric(dc, rightX, upperY,
                "heart", hr + " bpm", Graphics.COLOR_RED, (hr - 40) * 1.0 / 140);
            self.addHotspot((rightX - rOuter * 0.24).toNumber(), upperY - 4,
                (rOuter * 0.48).toNumber(), labelH + dc.getFontHeight(Graphics.FONT_TINY) + 8,
                new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE));
        }
        var st = _engine.stress();
        if (st != null) {
            MCWF27AStat.ringArc(dc, cx, cy, r2, 110.0, 80.0, st / 100.0,
                Graphics.COLOR_YELLOW, segW);
            self.drawOrbitalMetric(dc, rightX, lowerY,
                "stress", st + "", Graphics.COLOR_YELLOW, st / 100.0);
            self.addHotspot((rightX - rOuter * 0.24).toNumber(), lowerY - 4,
                (rOuter * 0.48).toNumber(), labelH + dc.getFontHeight(Graphics.FONT_TINY) + 8,
                new Complications.Id(Complications.COMPLICATION_TYPE_STRESS));
        }

        // Inner ring: respiration upper left, body battery lower left.
        var bb = _engine.bodyBattery();
        if (bb != null) {
            MCWF27AStat.ringArc(dc, cx, cy, r3, 240.0, 100.0, bb / 100.0,
                Graphics.COLOR_GREEN, segW);
            self.drawOrbitalMetric(dc, leftX, lowerY,
                "battery", bb + "", Graphics.COLOR_GREEN, bb / 100.0);
            self.addHotspot((leftX - rOuter * 0.24).toNumber(), lowerY - 4,
                (rOuter * 0.48).toNumber(), labelH + dc.getFontHeight(Graphics.FONT_TINY) + 8,
                new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY));
        }
        var rr = _engine.respiration();
        if (rr != null) {
            MCWF27AStat.ringArc(dc, cx, cy, r3, 340.0, 80.0, rr / 30.0,
                Graphics.COLOR_ORANGE, segW);
            self.drawOrbitalMetric(dc, leftX, upperY,
                "resp", rr + "/m", Graphics.COLOR_ORANGE, rr / 30.0);
        }

        // Center block: the date and time remain dominant, but no longer crowd
        // the perimeter widgets.
        var dayText = _engine.dayName() + " " + _engine.dayNum();
        var dayH = dc.getFontHeight(Graphics.FONT_XTINY);
        dc.setColor(self.accent(), Graphics.COLOR_TRANSPARENT);
        var timeStr = _engine.hourStr() + ":" + _engine.minuteStr();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (w >= 300) {
            var bigH = dc.getFontHeight(Graphics.FONT_NUMBER_MILD);
            dc.drawText(cx, cy - (bigH / 2).toNumber() - dayH - 6,
                Graphics.FONT_XTINY, dayText, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(cx, cy - (bigH / 2).toNumber(), Graphics.FONT_NUMBER_MILD, timeStr,
                Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var bigH = dc.getFontHeight(Graphics.FONT_NUMBER_MILD);
            dc.drawText(cx, cy - (bigH / 2).toNumber() - dayH - 6,
                Graphics.FONT_XTINY, dayText, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(cx, cy - (bigH / 2).toNumber(), Graphics.FONT_NUMBER_MILD, timeStr,
                Graphics.TEXT_JUSTIFY_CENTER);
        }

    }

    //! Draw one compact icon/value pair plus a small arc graph.
    private function drawOrbitalMetric(dc as Dc, x as Number, y as Number,
            kind as String, value as String, color as Number, fraction as Float) as Void {
        var cx = x.toNumber();
        var iconSize = 20;
        var pct = (fraction * 100.0).toNumber();
        self.drawIcon(dc, kind, cx - iconSize / 2, y, iconSize, color, pct);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y + iconSize + 2, Graphics.FONT_TINY, value,
            Graphics.TEXT_JUSTIFY_CENTER);
        MCWF27AStat.ringArc(dc, cx, y + iconSize + dc.getFontHeight(Graphics.FONT_TINY) + 12,
            12, 220.0, 100.0, fraction, color, 2);
    }

    //! Compact number for tight perimeter labels.
    private function shortNum(v as Number) as String {
        if (v >= 10000) {
            return (v * 1.0 / 1000).format("%.1f") + "k";
        }
        return v.toString();
    }
}
