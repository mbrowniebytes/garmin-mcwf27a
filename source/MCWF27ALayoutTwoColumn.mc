import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Curved two-column layout with rows inset to the round display's bezel.
class MCWF27ALayoutTwoColumn extends MCWF27ALayoutBase {

    function initialize(engine as MCWF27AEngine) {
        MCWF27ALayoutBase.initialize(engine);
    }

    function draw(dc as Dc, sleepMode as Boolean) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var r = ((w < h ? w : h) / 2).toNumber() - 8;
        self.clearHotspots();

        var bigFont = w > 200 ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_NUMBER_MILD;
        var bigH = dc.getFontHeight(bigFont);
        var timeY = cy - r + bigH / 16;
        var hourText = _engine.hourStr();
        var minuteText = _engine.minuteStr();
        if (sleepMode) {
            var dayFont = Graphics.FONT_XTINY;
            var dayText = _engine.monthName() + " " + _engine.dayNum() + "  " + _engine.dayName();
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, timeY, bigFont, hourText + ":" + minuteText,
                Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(cx, timeY + bigH, dayFont, dayText, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        var hourWidth = dc.getTextWidthInPixels(hourText, bigFont);
        var colonWidth = dc.getTextWidthInPixels(":", bigFont);
        var minuteWidth = dc.getTextWidthInPixels(minuteText, bigFont);
        var timeX = (cx - (hourWidth + colonWidth + minuteWidth) / 2).toNumber();
        dc.setColor(self.hourColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(timeX, timeY, bigFont, hourText, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(self.accent(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(timeX + hourWidth, timeY, bigFont, ":", Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(self.minuteColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(timeX + hourWidth + colonWidth, timeY, bigFont, minuteText,
            Graphics.TEXT_JUSTIFY_LEFT);
    }

    function positionComplicationSlots(dc as Dc,
            drawables as Array<MCWF27AComplicationDrawable or Null>) as Void {
        self.positionMetricSlot(dc, drawables[0] as MCWF27AComplicationDrawable?, 0, true);
        self.positionMetricSlot(dc, drawables[1] as MCWF27AComplicationDrawable?, 1, true);
        self.positionMetricSlot(dc, drawables[3] as MCWF27AComplicationDrawable?, 2, true);
        self.positionMetricSlot(dc, drawables[5] as MCWF27AComplicationDrawable?, 1, false);
        self.positionMetricSlot(dc, drawables[2] as MCWF27AComplicationDrawable?, 2, false);
    }

    function drawConfiguredComplications(dc as Dc,
            drawables as Array<MCWF27AComplicationDrawable or Null>,
            complicationIds as Array<Complications.Id>, dataColor as Number,
            sleepMode as Boolean) as Void {
        if (sleepMode) {
            return;
        }

        var dateX = self.rowX(dc, 0, false);
        var dateY = self.rowTop(dc, 0);
        var dateWidth = self.rowWidth(dc, 0);
        self.drawDateRow(dc, dateX, dateY, dateWidth);

        self.drawConfiguredWidget(dc, drawables[0] as MCWF27AComplicationDrawable?,
            complicationIds[0] as Complications.Id?, self.rowX(dc, 0, true),
            self.rowTop(dc, 0), self.rowWidth(dc, 0), dataColor);
        self.drawConfiguredWidget(dc, drawables[1] as MCWF27AComplicationDrawable?,
            complicationIds[1] as Complications.Id?, self.rowX(dc, 1, true),
            self.rowTop(dc, 1), self.rowWidth(dc, 1), dataColor);
        self.drawConfiguredWidget(dc, drawables[3] as MCWF27AComplicationDrawable?,
            complicationIds[3] as Complications.Id?, self.rowX(dc, 2, true),
            self.rowTop(dc, 2), self.rowWidth(dc, 2), dataColor);
        self.drawConfiguredWidget(dc, drawables[5] as MCWF27AComplicationDrawable?,
            complicationIds[5] as Complications.Id?, self.rowX(dc, 1, false),
            self.rowTop(dc, 1), self.rowWidth(dc, 1), dataColor);
        self.drawConfiguredWidget(dc, drawables[2] as MCWF27AComplicationDrawable?,
            complicationIds[2] as Complications.Id?, self.rowX(dc, 2, false),
            self.rowTop(dc, 2), self.rowWidth(dc, 2), dataColor);
        self.drawCompass(dc, dataColor);
    }

    private function positionMetricSlot(dc as Dc,
            drawable as MCWF27AComplicationDrawable or Null,
            rowIndex as Number, leftSide as Boolean) as Void {
        var x = self.rowX(dc, rowIndex, leftSide);
        var y = self.rowTop(dc, rowIndex);
        var width = self.rowWidth(dc, rowIndex);
        var height = self.rowHeight(dc) + 4;
        self.positionComplication(drawable, x + width / 2, y + height / 2, width, height);
    }

    private function drawConfiguredWidget(dc as Dc,
            drawable as MCWF27AComplicationDrawable or Null,
            complicationId as Complications.Id or Null,
            x as Number, y as Number, width as Number, dataColor as Number) as Void {
        var height = self.rowHeight(dc) + 4;
        self.positionComplication(drawable, x + width / 2, y + height / 2, width, height);
        if (complicationId == null) {
            return;
        }

        var type = Complications.getComplication(complicationId as Complications.Id).getType();
        var fraction = 0.0f;
        var value = "-";
        var hasFraction = false;
        var color = dataColor;
        if (type == Complications.COMPLICATION_TYPE_STEPS) {
            var steps = _engine.steps();
            var goal = _engine.stepGoal();
            if (steps != null) {
                value = MCWF27AUtil.shortNum(steps);
            }
            if (steps != null && goal != null && goal > 0) {
                fraction = steps * 1.0 / goal;
                hasFraction = true;
            }
        } else if (type == Complications.COMPLICATION_TYPE_HEART_RATE) {
            var heartRate = _engine.heartRate();
            if (heartRate != null) {
                fraction = (heartRate - 40) * 1.0 / 140.0;
                value = heartRate.toString();
                hasFraction = true;
            }
        } else if (type == Complications.COMPLICATION_TYPE_BATTERY) {
            var battery = _engine.batteryPct();
            fraction = battery / 100.0;
            value = battery.toString() + "%";
            hasFraction = true;
            if (battery <= 15) {
                color = Graphics.COLOR_RED;
            }
        } else if (type == Complications.COMPLICATION_TYPE_STRESS) {
            var stress = _engine.stress();
            if (stress != null) {
                fraction = stress / 100.0;
                value = stress.toString();
                hasFraction = true;
            }
        } else if (type == Complications.COMPLICATION_TYPE_BODY_BATTERY) {
            var bodyBattery = _engine.bodyBattery();
            if (bodyBattery != null) {
                fraction = bodyBattery / 100.0;
                value = bodyBattery.toString() + "%";
                hasFraction = true;
            }
        } else if (type == Complications.COMPLICATION_TYPE_RESPIRATION_RATE) {
            var respiration = _engine.respiration();
            if (respiration != null) {
                fraction = respiration / 30.0;
                value = respiration.toString();
                hasFraction = true;
            }
        } else {
            self.drawComplication(dc, drawable, x + width / 2, y + height / 2,
                width, height, dataColor, complicationId);
            return;
        }

        if (fraction < 0.0) {
            fraction = 0.0f;
        } else if (fraction > 1.0) {
            fraction = 1.0f;
        }
        self.drawMetricRow(dc, x, y, width, type, value, fraction,
            hasFraction, color);
        self.addHotspot(x, y, width, height, complicationId);
    }

    private function drawMetricRow(dc as Dc, x as Number, y as Number, width as Number,
            type as Complications.Type, value as String, fraction as Float,
            hasFraction as Boolean, color as Number) as Void {
        var scale = (dc.getWidth() < dc.getHeight() ? dc.getWidth() : dc.getHeight())
            * 1.0 / 390.0;
        var labelHeight = dc.getFontHeight(Graphics.FONT_TINY);
        var iconSize = (14 * scale).toNumber();
        if (iconSize < 12) {
            iconSize = 12;
        }
        var percent = (fraction * 100.0).toNumber();
        self.drawMetricIcon(dc, type, x, y, iconSize, color, percent);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + width, y, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_RIGHT);
        var barHeight = (12 * scale).toNumber();
        if (barHeight < 6) {
            barHeight = 6;
        }
        MCWF27AStat.bar(dc, x, y + labelHeight + 4, width, barHeight,
            hasFraction ? fraction : 0.0f, color);
    }

    private function drawDateRow(dc as Dc, x as Number, y as Number, width as Number) as Void {
        var labelHeight = dc.getFontHeight(Graphics.FONT_TINY);
        dc.setColor(self.dayColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, Graphics.FONT_TINY, _engine.dayName(), Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(self.dateColor(), Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + width, y, Graphics.FONT_TINY, _engine.dayNumPadded(),
            Graphics.TEXT_JUSTIFY_RIGHT);
        var scale = (dc.getWidth() < dc.getHeight() ? dc.getWidth() : dc.getHeight())
            * 1.0 / 390.0;
        var barHeight = (12 * scale).toNumber();
        if (barHeight < 4) {
            barHeight = 4;
        }
        MCWF27AStat.bar(dc, x, y + labelHeight + 4, width, barHeight,
            _engine.monthProgress(), self.dateColor());
    }

    private function drawMetricIcon(dc as Dc, type as Complications.Type,
            x as Number, y as Number, size as Number, color as Number, percent as Number) as Void {
        if (type == Complications.COMPLICATION_TYPE_STEPS) {
            MCWF27AIcons.steps(dc, x, y, size, color);
        } else if (type == Complications.COMPLICATION_TYPE_HEART_RATE) {
            MCWF27AIcons.heart(dc, x, y, size, color);
        } else if (type == Complications.COMPLICATION_TYPE_BATTERY) {
            MCWF27AIcons.battery(dc, x, y, size, color, percent);
        } else if (type == Complications.COMPLICATION_TYPE_STRESS) {
            MCWF27AIcons.stress(dc, x, y, size, color);
        } else if (type == Complications.COMPLICATION_TYPE_BODY_BATTERY) {
            MCWF27AIcons.bodyBattery(dc, x, y, size, color, percent);
        } else if (type == Complications.COMPLICATION_TYPE_RESPIRATION_RATE) {
            MCWF27AIcons.respiration(dc, x, y, size, color);
        }
    }

    private function drawCompass(dc as Dc, dataColor as Number) as Void {
        var cx = dc.getWidth() / 2;
        var minDimension = dc.getWidth() < dc.getHeight() ? dc.getWidth() : dc.getHeight();
        var scale = minDimension * 1.0 / 390.0;
        var compassY = self.rowTop(dc, 3) + self.rowHeight(dc) / 2.0;
        var iconSize = (16 * scale).toNumber();
        if (iconSize < 8) {
            iconSize = 8;
        }
        var headingText = MCWF27AUtil.headingText(_engine.heading());
        var headingWidth = dc.getTextWidthInPixels(headingText, Graphics.FONT_XTINY);
        var gap = (4 * scale).toNumber();
        var groupWidth = iconSize + gap + headingWidth;
        var groupX = (cx - groupWidth / 2).toNumber();
        var iconY = (compassY - iconSize / 2).toNumber();
        var textY = (compassY - dc.getFontHeight(Graphics.FONT_XTINY) / 2).toNumber();
        MCWF27AIcons.compass(dc, groupX, iconY, iconSize, dataColor);
        dc.setColor(dataColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(groupX + iconSize + gap, textY, Graphics.FONT_XTINY,
            headingText, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function rowTop(dc as Dc, rowIndex as Number) as Number {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cy = h / 2;
        var r = ((w < h ? w : h) / 2).toNumber() - 1;
        var bigFont = w > 200 ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_NUMBER_MILD;
        var bigH = dc.getFontHeight(bigFont);
        var timeY = cy - r + bigH / 16;
        var labelHeight = dc.getFontHeight(Graphics.FONT_TINY);
        var rowHeight = self.rowHeight(dc);
        var bandTop = timeY + bigH + 1;
        var compassClearance = rowHeight * 0.6;
        var bandBottom = cy + r - (labelHeight + 4 + compassClearance);
        var spacing = (bandBottom - bandTop - rowHeight) / 4.0;
        if (spacing < rowHeight * 1.25) {
            spacing = rowHeight * 1.25;
        }
        return (bandTop + rowIndex * spacing).toNumber();
    }

    private function rowX(dc as Dc, rowIndex as Number, leftSide as Boolean) as Number {
        var cx = dc.getWidth() / 2;
        var w = self.rowWidth(dc, rowIndex);
        var halfChord = w + self.rowInset(dc, rowIndex) + 8;
        var inset = self.rowInset(dc, rowIndex);
        if (leftSide) {
            return (cx - halfChord + inset).toNumber();
        }
        return (cx + 8).toNumber();
    }

    private function rowWidth(dc as Dc, rowIndex as Number) as Number {
        var cy = dc.getHeight() / 2;
        var r = ((dc.getWidth() < dc.getHeight() ? dc.getWidth() : dc.getHeight()) / 2)
            .toNumber() - 8;
        var rowCenterY = self.rowTop(dc, rowIndex) + self.rowHeight(dc) / 2.0;
        var dy = rowCenterY - cy;
        var ratio = dy / r;
        if (ratio > 1.0) {
            ratio = 1.0;
        } else if (ratio < -1.0) {
            ratio = -1.0;
        }
        var halfChord = Math.sqrt((1.0 - ratio * ratio) * r * r).toNumber();
        var inset = (halfChord * 0.18).toNumber() + 4;
        var width = halfChord - inset - 8;
        return width < 0 ? 0 : width.toNumber();
    }

    private function rowInset(dc as Dc, rowIndex as Number) as Number {
        var cy = dc.getHeight() / 2;
        var r = ((dc.getWidth() < dc.getHeight() ? dc.getWidth() : dc.getHeight()) / 2)
            .toNumber() - 8;
        var rowCenterY = self.rowTop(dc, rowIndex) + self.rowHeight(dc) / 2.0;
        var dy = rowCenterY - cy;
        var ratio = dy / r;
        if (ratio > 1.0) {
            ratio = 1.0;
        } else if (ratio < -1.0) {
            ratio = -1.0;
        }
        var halfChord = Math.sqrt((1.0 - ratio * ratio) * r * r).toNumber();
        return (halfChord * 0.18).toNumber() + 4;
    }

    private function rowHeight(dc as Dc) as Number {
        return dc.getFontHeight(Graphics.FONT_TINY) + 4 + 10;
    }

}
