import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

//! Layout 2 - "Digital hybrid": a compact split digital time with a
//! screenshot-inspired minute tick ring and data widgets around the dial.
//! Metrics use the "DataColor" setting; major minute ticks use "AccentColor".
class MCWF27ALayoutHybrid extends MCWF27ALayoutBase {

    hidden var _showAll = true;
    hidden var _showStepsBat = false;
    hidden var _showHeartStress = false;
    hidden var _showBodyBat = false;
    hidden var _showCompass = false;

    function initialize(engine) {
        MCWF27ALayoutBase.initialize(engine);
        self.refreshDataConfig();
    }

    //! Read the "Data" setting and cache which metrics to show.
    private function refreshDataConfig() as Void {
        var dataSetting = Application.Properties.getValue("Data");
        _showAll = (dataSetting instanceof Lang.Number) ? dataSetting == 0 : true;
        _showStepsBat = (dataSetting instanceof Lang.Number) ? dataSetting == 1 : false;
        _showHeartStress = (dataSetting instanceof Lang.Number) ? dataSetting == 2 : false;
        _showBodyBat = (dataSetting instanceof Lang.Number) ? dataSetting == 3 : false;
        _showCompass = (dataSetting instanceof Lang.Number) ? dataSetting == 4 : false;
    }

    //! Should this metric kind be shown given the current Data setting?
    private function shouldShow(kind as String) as Boolean {
        if (_showAll) {
            return true;
        }
        if (_showStepsBat) {
            return "steps".equals(kind) || "battery".equals(kind);
        }
        if (_showHeartStress) {
            return "heart".equals(kind) || "stress".equals(kind);
        }
        if (_showBodyBat) {
            return "body".equals(kind);
        }
        if (_showCompass) {
            return "compass".equals(kind);
        }
        return false;
    }

    function draw(dc as Dc, sleepMode as Boolean) as Void {
        self.clearHotspots();
        self.refreshDataConfig(); // re-read on each update so settings changes apply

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
        dc.drawText(cx, cy - (115 * scale).toNumber(), timeFont, hourText, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(self.minuteColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (15 * scale).toNumber(), timeFont, minuteText, Graphics.TEXT_JUSTIFY_CENTER);

        // Widget ring: placed inside the minute ring, close to it, and never
        // crossing the outer tick circle.
        var widgetR = (outerR * 0.74).toNumber();
        var widgetSize = (60 * scale).toNumber(); // increased for larger widgets
        var widgetH = (62 * scale).toNumber();

        var steps = _engine.steps();
        var goal = _engine.stepGoal();
        var stepsFraction = (goal != null && goal > 0) ? steps * 1.0 / goal : 0.0;
        var stepsX = cx + (widgetR * Math.cos(220.0 * Math.PI / 180.0)).toNumber();
        stepsX += 0;
        var stepsY = cy + (widgetR * Math.sin(220.0 * Math.PI / 180.0)).toNumber();
        stepsY -= 0;
        var stepsVal = (steps != null) ? self.shortNum(steps) : "-";
        var stepsAngle = Math.atan2(cy - stepsY, stepsX - cx) * 180.0 / Math.PI;
        if (self.shouldShow("steps")) {
            self.drawWidget(dc, stepsX, stepsY, "steps", stepsVal,
                self.data(), stepsFraction);
            // Semi-circle graph facing outward from watch center
            MCWF27AStat.semiCircleGraph(dc, stepsX, stepsY + 5, (widgetSize * 0.7).toNumber(),
                stepsAngle, stepsFraction, self.data(), 2);
            self.addHotspot(stepsX - widgetSize / 2, stepsY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_STEPS));
        }

        var batt = _engine.batteryPct();
        var battColor = batt <= 15 ? Graphics.COLOR_RED : self.data();
        var battX = cx + (widgetR * Math.cos(320.0 * Math.PI / 180.0)).toNumber();
        battX -= 0;
        var battY = cy + (widgetR * Math.sin(320.0 * Math.PI / 180.0)).toNumber();
        battY -= 0;
        var battAngle = Math.atan2(cy - battY, battX - cx) * 180.0 / Math.PI;
        if (self.shouldShow("battery")) {
            self.drawWidget(dc, battX, battY, "battery", batt + "%",
                battColor, batt / 100.0);
            // Semi-circle graph facing outward from watch center
            MCWF27AStat.semiCircleGraph(dc, battX, battY + 5, (widgetSize * 0.7).toNumber(),
                battAngle, batt / 100.0, battColor, 2);
            self.addHotspot(battX - widgetSize / 2, battY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY));
        }

        var hr = _engine.heartRate();
        var hrX = cx + (widgetR * Math.cos(185.0 * Math.PI / 180.0)).toNumber();
        hrX += 0;
        var hrY = cy + (widgetR * Math.sin(185.0 * Math.PI / 180.0)).toNumber();
        hrY -= 0;
        var hrVal = (hr != null) ? hr.toString() : "-";
        var hrFraction = (hr != null) ? (hr - 40) * 1.0 / 140 : 0.0;
        var hrAngle = Math.atan2(cy - hrY, hrX - cx) * 180.0 / Math.PI;
        if (self.shouldShow("heart")) {
            self.drawWidget(dc, hrX, hrY, "heart", hrVal, self.data(), hrFraction);
            // Semi-circle graph facing outward from watch center
            MCWF27AStat.semiCircleGraph(dc, hrX, hrY + 10, (widgetSize * 0.7).toNumber(),
                hrAngle, hrFraction, self.data(), 2);
            self.addHotspot(hrX - widgetSize / 2, hrY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE));
        }

        var st = _engine.stress();
        var stX = cx + (widgetR * Math.cos(357.0 * Math.PI / 180.0)).toNumber();
        stX -= 0;
        var stY = cy + (widgetR * Math.sin(357.0 * Math.PI / 180.0)).toNumber();
        stY -= 0;
        var stVal = (st != null) ? st + "" : "-";
        var stFraction = (st != null) ? st / 100.0 : 0.0;
        var stAngle = Math.atan2(cy - stY, stX - cx) * 180.0 / Math.PI;
        if (self.shouldShow("stress")) {
            self.drawWidget(dc, stX, stY, "stress", stVal, self.data(), stFraction);
            // Semi-circle graph facing outward from watch center
            MCWF27AStat.semiCircleGraph(dc, stX, stY + 5, (widgetSize * 0.7).toNumber(),
                stAngle, stFraction, self.data(), 2);
            self.addHotspot(stX - widgetSize / 2, stY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_STRESS));
        }

        var bb = _engine.bodyBattery();
        var bbX = cx + (widgetR * Math.cos(145.0 * Math.PI / 180.0)).toNumber();
        bbX += 0;
        var bbY = cy + (widgetR * Math.sin(145.0 * Math.PI / 180.0)).toNumber();
        bbY -= 0;
        var bbVal = (bb != null) ? bb + "%" : "-";
        var bbFraction = (bb != null) ? bb / 100.0 : 0.0;
        var bbAngle = Math.atan2(cy - bbY, bbX - cx) * 180.0 / Math.PI;
        if (self.shouldShow("body")) {
            self.drawWidget(dc, bbX, bbY, "body", bbVal, self.data(), bbFraction);
            // Semi-circle graph facing outward from watch center
            MCWF27AStat.semiCircleGraph(dc, bbX, bbY + 5, (widgetSize * 0.7).toNumber(),
                bbAngle, bbFraction, self.data(), 2);
            self.addHotspot(bbX - widgetSize / 2, bbY - widgetH / 2, widgetSize, widgetH,
                new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY));
        }

        var rr = _engine.respiration();
        var rrX = cx + (widgetR * Math.cos(35.0 * Math.PI / 180.0)).toNumber();
        rrX -= 0;
        var rrY = cy + (widgetR * Math.sin(35.0 * Math.PI / 180.0)).toNumber();
        rrY -= 0;
        var rrVal = (rr != null) ? rr.toString() : "-";
        var rrFraction = (rr != null) ? rr / 30.0 : 0.0;
        var rrAngle = Math.atan2(cy - rrY, rrX - cx) * 180.0 / Math.PI;
        if (self.shouldShow("resp")) {
            self.drawWidget(dc, rrX, rrY, "resp", rrVal, self.data(), rrFraction);
            // Semi-circle graph facing outward from watch center
            MCWF27AStat.semiCircleGraph(dc, rrX, rrY + 5, (widgetSize * 0.7).toNumber(),
                rrAngle, rrFraction, self.data(), 2);
        }

        var heading = _engine.heading();
        var compassY = cy + (outerR - widgetSize).toNumber();
        compassY -= 3;
        var headingVal = (heading != null) ? heading.toString() : "-";
        var headingFraction = (heading != null) ? heading / 360.0 : 0.0;
        if (self.shouldShow("compass")) {
            self.drawWidget(dc, cx, compassY, "compass", headingVal, self.data(), headingFraction);
            // Circle graph around compass widget
            // MCWF27AStat.circleGraph(dc, cx, compassY + 5, (widgetSize * 0.7).toNumber(),
            //     headingFraction, self.primary(), 2);
        }
    }

    //! 60 evenly spaced ticks, with longer marks at five-minute intervals.
    private function drawMinuteTicks(dc as Dc, cx as Number, cy as Number, outerR as Number) as Void {
        var twoPi = Math.PI * 2.0;
        var majorTickColor = self.accentColor();
        for (var i = 0; i < 60; ++i) {
            var angle = (i * 1.0 / 60.0) * twoPi - Math.PI / 2.0;
            var innerR = (i % 5 == 0) ? outerR - 16 : outerR - 8;
            var x1 = cx + (outerR * Math.cos(angle)).toNumber();
            var y1 = cy + (outerR * Math.sin(angle)).toNumber();
            var x2 = cx + (innerR * Math.cos(angle)).toNumber();
            var y2 = cy + (innerR * Math.sin(angle)).toNumber();
            dc.setColor(i % 5 == 0 ? majorTickColor : MCWF27AStat.COLOR_DIM,
                Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(i % 5 == 0 ? 3 : 1);
            dc.drawLine(x1, y1, x2, y2);
        }
        dc.setPenWidth(1);
    }

    //! Live dots mark hour, minute and second on the outer minute ring.
    private function drawTimeDots(dc as Dc, cx as Number, cy as Number, outerR as Number) as Void {
        var clock = System.getClockTime();
        var dotR = outerR - 5;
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
