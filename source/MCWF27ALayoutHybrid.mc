import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

//! Layout 2 - "Digital hybrid": a compact split digital time with a
//! screenshot-inspired minute tick ring and data widgets around the dial.
class MCWF27ALayoutHybrid extends MCWF27ALayoutBase {

    function initialize(engine) {
        MCWF27ALayoutBase.initialize(engine);
    }

    function draw(dc as Dc, sleepMode as Boolean) as Void {
        self.clearHotspots();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var outerR = ((w < h ? w : h) / 2).toNumber() - 3;
        var scale = (w < h ? w : h) * 1.0 / 390.0;

        if (sleepMode) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy - dc.getFontHeight(Graphics.FONT_NUMBER_THAI_HOT) / 2,
                Graphics.FONT_NUMBER_THAI_HOT, _engine.hourStr() + ":" + _engine.minuteStr(),
                Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        self.drawMinuteTicks(dc, cx, cy, outerR);
        self.drawTimeDots(dc, cx, cy, outerR);

        // Date is centered and kept at the top; the weekday sits just below it.
        dc.setColor(self.dateColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (30 * scale).toNumber(), Graphics.FONT_SMALL,
            _engine.monthName() + " " + _engine.dayNum(), Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(self.dayColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (66 * scale).toNumber(), Graphics.FONT_TINY,
            _engine.dayName(), Graphics.TEXT_JUSTIFY_CENTER);

        // Large split digital time.
        var hourText = _engine.hourStr();
        var minuteText = _engine.minuteStr();
        var timeFont = w >= 300 ? Graphics.FONT_NUMBER_THAI_HOT : Graphics.FONT_NUMBER_MEDIUM;
        dc.setColor(self.hourColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (128 * scale).toNumber(), timeFont, hourText, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(self.minuteColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (24 * scale).toNumber(), timeFont, minuteText, Graphics.TEXT_JUSTIFY_CENTER);

        // Widget ring: placed inside the minute ring, close to it, and never
        // crossing the outer tick circle.
        var widgetR = (outerR * 0.76).toNumber();
        var widgetSize = (54 * scale).toNumber();
        var widgetH = (58 * scale).toNumber();
        var steps = _engine.steps();
        if (steps != null) {
            var goal = _engine.stepGoal();
            var fraction = (goal != null && goal > 0) ? steps * 1.0 / goal : 0.0;
            var wx = cx + (widgetR * Math.cos(220.0 * Math.PI / 180.0)).toNumber();
            var wy = cy + (widgetR * Math.sin(220.0 * Math.PI / 180.0)).toNumber();
            self.drawWidget(dc, wx, wy, "steps", self.shortNum(steps),
                self.data(), fraction);
            self.addHotspot(wx - widgetSize / 2, wy - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
        }

        var batt = _engine.batteryPct();
        var battColor = batt <= 15 ? Graphics.COLOR_RED : self.data();
        var battX = cx + (widgetR * Math.cos(320.0 * Math.PI / 180.0)).toNumber();
        var battY = cy + (widgetR * Math.sin(320.0 * Math.PI / 180.0)).toNumber();
        self.drawWidget(dc, battX, battY, "battery", batt + "%",
            battColor, batt / 100.0);
        self.addHotspot(battX - widgetSize / 2, battY - widgetH / 2, widgetSize, widgetH,
            new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY));

        var hr = _engine.heartRate();
        if (hr != null) {
            var hrX = cx + (widgetR * Math.cos(185.0 * Math.PI / 180.0)).toNumber();
            var hrY = cy + (widgetR * Math.sin(185.0 * Math.PI / 180.0)).toNumber();
            self.drawWidget(dc, hrX, hrY, "heart", hr + "", self.data(),
                (hr - 40) * 1.0 / 140);
            self.addHotspot(hrX - widgetSize / 2, hrY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE));
        }

        var st = _engine.stress();
        if (st != null) {
            var stX = cx + (widgetR * Math.cos(355.0 * Math.PI / 180.0)).toNumber();
            var stY = cy + (widgetR * Math.sin(355.0 * Math.PI / 180.0)).toNumber();
            self.drawWidget(dc, stX, stY, "stress", st + "", self.data(),
                st / 100.0);
            self.addHotspot(stX - widgetSize / 2, stY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_STRESS));
        }

        var bb = _engine.bodyBattery();
        if (bb != null) {
            var bbX = cx + (widgetR * Math.cos(145.0 * Math.PI / 180.0)).toNumber();
            var bbY = cy + (widgetR * Math.sin(145.0 * Math.PI / 180.0)).toNumber();
            self.drawWidget(dc, bbX, bbY, "body", bb + "%", self.data(),
                bb / 100.0);
            self.addHotspot(bbX - widgetSize / 2, bbY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY));
        }

        var rr = _engine.respiration();
        if (rr != null) {
            var rrX = cx + (widgetR * Math.cos(35.0 * Math.PI / 180.0)).toNumber();
            var rrY = cy + (widgetR * Math.sin(35.0 * Math.PI / 180.0)).toNumber();
            self.drawWidget(dc, rrX, rrY, "resp", rr.toString(), self.data(),
                rr / 30.0);
        }

        var heading = _engine.heading();
        if (heading != null) {
            var compassY = cy + (widgetR * 0.70).toNumber();
            self.drawWidget(dc, cx, compassY, "compass", heading + " deg",
                self.primary(), heading / 360.0);
        }
    }

    //! 60 evenly spaced ticks, with longer marks at five-minute intervals.
    private function drawMinuteTicks(dc as Dc, cx as Number, cy as Number, outerR as Number) as Void {
        var twoPi = Math.PI * 2.0;
        for (var i = 0; i < 60; ++i) {
            var angle = (i * 1.0 / 60.0) * twoPi - Math.PI / 2.0;
            var innerR = (i % 5 == 0) ? outerR - 16 : outerR - 8;
            var x1 = cx + (outerR * Math.cos(angle)).toNumber();
            var y1 = cy + (outerR * Math.sin(angle)).toNumber();
            var x2 = cx + (innerR * Math.cos(angle)).toNumber();
            var y2 = cy + (innerR * Math.sin(angle)).toNumber();
            dc.setColor(i % 5 == 0 ? Graphics.COLOR_LT_GRAY : MCWF27AStat.COLOR_DIM,
                Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(i % 5 == 0 ? 3 : 1);
            dc.drawLine(x1, y1, x2, y2);
        }
        dc.setPenWidth(1);
    }

    //! Live dots mark hour, minute and second on the outer minute ring.
    private function drawTimeDots(dc as Dc, cx as Number, cy as Number, outerR as Number) as Void {
        var clock = System.getClockTime();
        var dotR = outerR - 20;
        var twoPi = Math.PI * 2.0;

        var minuteAngle = (clock.min * 1.0 / 60.0) * twoPi - Math.PI / 2.0;
        dc.setColor(self.minuteColor(), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx + (dotR * Math.cos(minuteAngle)).toNumber(),
            cy + (dotR * Math.sin(minuteAngle)).toNumber(), 6);

        var hour = clock.hour % 12;
        var hourValue = (hour * 60.0 + clock.min) / 720.0;
        var hourAngle = hourValue * twoPi - Math.PI / 2.0;
        dc.setColor(self.hourColor(), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx + (dotR * Math.cos(hourAngle)).toNumber(),
            cy + (dotR * Math.sin(hourAngle)).toNumber(), 7);

        var secondAngle = (clock.sec * 1.0 / 60.0) * twoPi - Math.PI / 2.0;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx + (dotR * Math.cos(secondAngle)).toNumber(),
            cy + (dotR * Math.sin(secondAngle)).toNumber(), 5);
    }

    //! Icon and value for one perimeter widget.
    private function drawWidget(dc as Dc, x as Number, y as Number, kind as String,
            value as String, color as Number, fraction as Float) as Void {
        var iconSize = 22;
        var pct = (fraction * 100.0).toNumber();
        self.drawIcon(dc, kind, x - iconSize / 2, y - 18, iconSize, color, pct);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + 10, Graphics.FONT_XTINY, value,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function shortNum(v as Number) as String {
        if (v >= 10000) {
            return (v * 1.0 / 1000).format("%.1f") + "k";
        }
        return v.toString();
    }
}
