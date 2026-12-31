import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

//! Layout 2 - "Digital hybrid": a compact split digital time with a
//! screenshot-inspired minute tick ring and fixed icon data widgets.
class MCWF27ALayoutHybrid extends MCWF27ALayoutBase {

    private var _tickWidth as Number = -1;
    private var _tickHeight as Number = -1;
    private var _tickX1 as Array<Number> = [];
    private var _tickY1 as Array<Number> = [];
    private var _tickX2 as Array<Number> = [];
    private var _tickY2 as Array<Number> = [];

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

        self.drawMinuteTicks(dc, cx, cy, outerR, w, h);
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
    }

    function positionComplicationSlots(dc as Dc,
            drawables as Array<MCWF27AComplicationDrawable or Null>) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var minDimension = w < h ? w : h;
        var cx = w / 2;
        var cy = h / 2;
        var outerR = (minDimension / 2).toNumber() - 3;
        var scale = minDimension * 1.0 / 390.0;
        var widgetR = (outerR * 0.74).toNumber();
        var slotWidth = (60 * scale).toNumber();
        var slotHeight = (62 * scale).toNumber();
        self.positionComplication(drawables[0] as MCWF27AComplicationDrawable?,
            self.widgetX(cx, widgetR, 220.0), self.widgetY(cy, widgetR, 220.0), slotWidth, slotHeight);
        self.positionComplication(drawables[1] as MCWF27AComplicationDrawable?,
            self.widgetX(cx, widgetR, 185.0), self.widgetY(cy, widgetR, 185.0), slotWidth, slotHeight);
        self.positionComplication(drawables[2] as MCWF27AComplicationDrawable?,
            self.widgetX(cx, widgetR, 320.0), self.widgetY(cy, widgetR, 320.0), slotWidth, slotHeight);
        self.positionComplication(drawables[3] as MCWF27AComplicationDrawable?,
            self.widgetX(cx, widgetR, 357.0), self.widgetY(cy, widgetR, 357.0), slotWidth, slotHeight);
        self.positionComplication(drawables[4] as MCWF27AComplicationDrawable?,
            self.widgetX(cx, widgetR, 145.0), self.widgetY(cy, widgetR, 145.0), slotWidth, slotHeight);
        self.positionComplication(drawables[5] as MCWF27AComplicationDrawable?,
            self.widgetX(cx, widgetR, 35.0), self.widgetY(cy, widgetR, 35.0), slotWidth, slotHeight);
    }

    function drawConfiguredComplications(dc as Dc,
            drawables as Array<MCWF27AComplicationDrawable or Null>,
            complicationIds as Array<Complications.Id>, dataColor as Number,
            sleepMode as Boolean) as Void {
        if (sleepMode) {
            return;
        }
        var w = dc.getWidth();
        var h = dc.getHeight();
        var minDimension = w < h ? w : h;
        var cx = w / 2;
        var cy = h / 2;
        var outerR = (minDimension / 2).toNumber() - 3;
        var scale = minDimension * 1.0 / 390.0;
        var widgetR = (outerR * 0.74).toNumber();
        var slotWidth = (60 * scale).toNumber();
        var slotHeight = (62 * scale).toNumber();
        self.drawConfiguredWidget(dc, drawables[0] as MCWF27AComplicationDrawable?,
            complicationIds[0] as Complications.Id?, cx, cy, self.widgetX(cx, widgetR, 220.0),
            self.widgetY(cy, widgetR, 220.0), slotWidth, slotHeight, dataColor,
            scale);
        self.drawConfiguredWidget(dc, drawables[1] as MCWF27AComplicationDrawable?,
            complicationIds[1] as Complications.Id?, cx, cy, self.widgetX(cx, widgetR, 185.0),
            self.widgetY(cy, widgetR, 185.0), slotWidth, slotHeight, dataColor,
            scale);
        self.drawConfiguredWidget(dc, drawables[2] as MCWF27AComplicationDrawable?,
            complicationIds[2] as Complications.Id?, cx, cy, self.widgetX(cx, widgetR, 320.0),
            self.widgetY(cy, widgetR, 320.0), slotWidth, slotHeight, dataColor,
            scale);
        self.drawConfiguredWidget(dc, drawables[3] as MCWF27AComplicationDrawable?,
            complicationIds[3] as Complications.Id?, cx, cy, self.widgetX(cx, widgetR, 357.0),
            self.widgetY(cy, widgetR, 357.0), slotWidth, slotHeight, dataColor,
            scale);
        self.drawConfiguredWidget(dc, drawables[4] as MCWF27AComplicationDrawable?,
            complicationIds[4] as Complications.Id?, cx, cy, self.widgetX(cx, widgetR, 145.0),
            self.widgetY(cy, widgetR, 145.0), slotWidth, slotHeight, dataColor,
            scale);
        self.drawConfiguredWidget(dc, drawables[5] as MCWF27AComplicationDrawable?,
            complicationIds[5] as Complications.Id?, cx, cy, self.widgetX(cx, widgetR, 35.0),
            self.widgetY(cy, widgetR, 35.0), slotWidth, slotHeight, dataColor,
            scale);
        self.drawCompass(dc, cx, cy, outerR, scale, dataColor);
    }

    private function drawConfiguredWidget(dc as Dc,
            drawable as MCWF27AComplicationDrawable or Null,
            complicationId as Complications.Id or Null,
            cx as Number, cy as Number, x as Number, y as Number,
            width as Number, height as Number, dataColor as Number,
            scale as Float) as Void {
        self.positionComplication(drawable, x, y, width, height);
        if (drawable == null || complicationId == null) {
            return;
        }

        var complication = Complications.getComplication(complicationId as Complications.Id);
        var type = complication.getType();
        var fraction = 0.0;
        var color = dataColor;
        var value = "-";
        if (type == Complications.COMPLICATION_TYPE_STEPS) {
            var steps = _engine.steps();
            var goal = _engine.stepGoal();
            if (steps != null) {
                value = MCWF27AUtil.shortNum(steps);
            }
            if (steps != null && goal != null && goal > 0) {
                fraction = steps * 1.0 / goal;
            }
        } else if (type == Complications.COMPLICATION_TYPE_HEART_RATE) {
            var heartRate = _engine.heartRate();
            if (heartRate != null) {
                fraction = (heartRate - 40) * 1.0 / 140.0;
                value = heartRate.toString();
            }
            y += 4;
        } else if (type == Complications.COMPLICATION_TYPE_BATTERY) {
            var battery = _engine.batteryPct();
            fraction = battery / 100.0;
            value = battery.toString() + "%";
            if (battery <= 15) {
                color = Graphics.COLOR_RED;
            }
        } else if (type == Complications.COMPLICATION_TYPE_STRESS) {
            var stress = _engine.stress();
            if (stress != null) {
                fraction = stress / 100.0;
                value = stress.toString();
            }
        } else if (type == Complications.COMPLICATION_TYPE_BODY_BATTERY) {
            var bodyBattery = _engine.bodyBattery();
            if (bodyBattery != null) {
                fraction = bodyBattery / 100.0;
                value = bodyBattery.toString() + "%";
            }
        } else if (type == Complications.COMPLICATION_TYPE_RESPIRATION_RATE) {
            var respiration = _engine.respiration();
            if (respiration != null) {
                fraction = respiration / 30.0;
                value = respiration.toString();
            }
        } else {
            self.drawComplication(dc, drawable, x, y, width, height, dataColor, complicationId);
            return;
        }

        self.drawMetricIcon(dc, cx, cy, x, y, type, fraction, value, color, scale);
        self.addHotspot(x - width / 2, y - height / 2, width, height, complicationId);
    }

    private function drawCompass(dc as Dc, cx as Number, cy as Number,
            outerR as Number, scale as Float, dataColor as Number) as Void {
        var compassY = cy + outerR - (62 * scale).toNumber();
        var iconSize = (20 * scale).toNumber();
        MCWF27AIcons.compass(dc, cx - iconSize / 2, compassY - (18 * scale).toNumber(),
            iconSize, dataColor);

        var headingText = MCWF27AUtil.headingText(_engine.heading());
        dc.setColor(dataColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, compassY + (5 * scale).toNumber(), Graphics.FONT_XTINY,
            headingText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawMetricIcon(dc as Dc, cx as Number, cy as Number,
            x as Number, y as Number, type as Complications.Type, fraction as Float,
            value as String, color as Number, scale as Float) as Void {
        var facingAngle = Math.atan2(cy - y, x - cx) * 180.0 / Math.PI;
        var widgetSize = (60 * scale).toNumber();
        MCWF27AStat.semiCircleGraph(dc, x, y + (5 * scale).toNumber(),
            (widgetSize * 0.7).toNumber(), facingAngle, fraction, color, 2);

        var iconSize = (22 * scale).toNumber();
        var iconX = x - iconSize / 2;
        var iconY = y - (18 * scale).toNumber();
        var pct = (fraction * 100.0).toNumber();
        if (type == Complications.COMPLICATION_TYPE_STEPS) {
            MCWF27AIcons.steps(dc, iconX, iconY, iconSize, color);
        } else if (type == Complications.COMPLICATION_TYPE_HEART_RATE) {
            MCWF27AIcons.heart(dc, iconX, iconY, iconSize, color);
        } else if (type == Complications.COMPLICATION_TYPE_BATTERY) {
            MCWF27AIcons.battery(dc, iconX, iconY, iconSize, color, pct);
        } else if (type == Complications.COMPLICATION_TYPE_STRESS) {
            MCWF27AIcons.stress(dc, iconX, iconY, iconSize, color);
        } else if (type == Complications.COMPLICATION_TYPE_BODY_BATTERY) {
            MCWF27AIcons.bodyBattery(dc, iconX, iconY, iconSize, color, pct);
        } else if (type == Complications.COMPLICATION_TYPE_RESPIRATION_RATE) {
            MCWF27AIcons.respiration(dc, iconX, iconY, iconSize, color);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + (10 * scale).toNumber(), Graphics.FONT_XTINY, value,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function widgetX(cx as Number, radius as Number, angle as Float) as Number {
        return cx + (radius * Math.cos(angle * Math.PI / 180.0)).toNumber();
    }

    private function widgetY(cy as Number, radius as Number, angle as Float) as Number {
        return cy + (radius * Math.sin(angle * Math.PI / 180.0)).toNumber();
    }

    //! 60 evenly spaced ticks, with longer marks at five-minute intervals.
    private function drawMinuteTicks(dc as Dc, cx as Number, cy as Number,
            outerR as Number, w as Number, h as Number) as Void {
        self.cacheMinuteTickGeometry(w, h, cx, cy, outerR);
        var majorTickColor = self.accent();
        for (var i = 0; i < 60; ++i) {
            dc.setColor(i % 5 == 0 ? majorTickColor : MCWF27AStat.COLOR_DIM,
                Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(i % 5 == 0 ? 3 : 1);
            dc.drawLine(_tickX1[i], _tickY1[i], _tickX2[i], _tickY2[i]);
        }
        dc.setPenWidth(1);
    }

    private function cacheMinuteTickGeometry(w as Number, h as Number,
            cx as Number, cy as Number, outerR as Number) as Void {
        if (_tickWidth == w && _tickHeight == h) {
            return;
        }

        _tickX1 = [];
        _tickY1 = [];
        _tickX2 = [];
        _tickY2 = [];
        var twoPi = Math.PI * 2.0;
        for (var i = 0; i < 60; ++i) {
            var angle = (i * 1.0 / 60.0) * twoPi - Math.PI / 2.0;
            var innerR = (i % 5 == 0) ? outerR - 16 : outerR - 8;
            _tickX1.add(cx + (outerR * Math.cos(angle)).toNumber());
            _tickY1.add(cy + (outerR * Math.sin(angle)).toNumber());
            _tickX2.add(cx + (innerR * Math.cos(angle)).toNumber());
            _tickY2.add(cy + (innerR * Math.sin(angle)).toNumber());
        }
        _tickWidth = w;
        _tickHeight = h;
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
        dc.setColor(self.accent(), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx + (dotR * Math.cos(secondAngle)).toNumber(),
            cy + (dotR * Math.sin(secondAngle)).toNumber(), 5);
    }

}
