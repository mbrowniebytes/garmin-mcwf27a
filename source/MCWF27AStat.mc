import Toybox.Graphics;
import Toybox.Lang;

//! Drawing primitives shared by every layout: labeled metric bars, ring
//! segments, text blocks. Everything is parameterized by dc dimensions so the
//! layouts stay resolution independent. All routines avoid allocations that
//! could churn the heap on minute ticks.
class MCWF27AStat {

    static const COLOR_WARN = 0xFF5500;
    static const COLOR_OK = 0x00AA55;
    static const COLOR_DIM = 0x555555;

    //! Horizontal bar: thin filled portion + dim remainder. fraction 0..1.
    static function bar(dc as Dc, x as Number, y as Number, w as Number, h as Number,
            fraction as Float, color as Number) as Void {
        if (fraction < 0.0) {
            fraction = 0.0;
        } else if (fraction > 1.0) {
            fraction = 1.0;
        }
        var fill = (w * fraction).toNumber();
        var yc = y + (h / 2).toNumber();
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(h);
        dc.drawLine(x, yc, x + fill, yc);
        if (fill < w) {
            dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(x + fill, yc, x + w, yc);
        }
        dc.setPenWidth(1);
    }

    //! Ring arc segment. Angles in degrees, 0 at 12 o'clock, increasing
    //! clockwise; unfilled remainder drawn thin and dim.
    static function ringArc(dc as Dc, cx as Number, cy as Number, r as Number,
            startAngle as Float, sweepDegrees as Float, fraction as Float,
            color as Number, penWidth as Number) as Void {
        if (fraction < 0.0) {
            fraction = 0.0;
        } else if (fraction > 1.0) {
            fraction = 1.0;
        }
        var s = (90.0 - startAngle).toNumber();
        var filled = (sweepDegrees * fraction).toNumber();
        var total = sweepDegrees.toNumber();
        dc.setPenWidth(penWidth);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, s, s - filled);
        if (filled < total) {
            dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, s - filled, s - total);
        }
        dc.setPenWidth(1);
    }

    //! Small dim label centered at (cx, y); value drawn below in the accent
    //! color when present.
    static function labeledValue(dc as Dc, cx as Number, y as Number, label as String,
            value as String or Null, accent as Number) as Void {
        dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y, Graphics.FONT_TINY, label, Graphics.TEXT_JUSTIFY_CENTER);
        if (value != null) {
            dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, y + dc.getFontHeight(Graphics.FONT_TINY),
                Graphics.FONT_SMALL, value, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    //! Circle graph arc around a widget position. fraction 0..1 shows filled
    //! portion; remainder drawn thin and dim. Arc is centered at (cx, cy)
    //! with radius r, sweeping 360 degrees clockwise.
    static function circleGraph(dc as Dc, cx as Number, cy as Number, r as Number,
            fraction as Float, color as Number, penWidth as Number) as Void {
        if (fraction < 0.0) {
            fraction = 0.0;
        } else if (fraction > 1.0) {
            fraction = 1.0;
        }
        dc.setPenWidth(penWidth);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, 0.0, -(fraction * 360.0).toNumber());
        if (fraction < 1.0) {
            dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, -(fraction * 360.0).toNumber(), -360);
        }
        dc.setPenWidth(1);
    }

    //! Semi-circle graph oriented to face an angle in degrees (standard math
    //! convention: 0 at 3 o'clock, increasing COUNTER-clockwise). Internally
    //! converts to Connect IQ angle convention (0 at 12 o'clock, CW) for
    //! drawArc. The arc sweeps 180° centered on the facing direction; fraction
    //! 0..1 shows the filled portion growing from the back of the arc toward
    //! the facing direction.
    static function semiCircleGraph(dc as Dc, cx as Number, cy as Number, r as Number,
            facingAngle as Float, fraction as Float, color as Number, penWidth as Number) as Void {
        if (fraction < 0.0) {
            fraction = 0.0;
        } else if (fraction > 1.0) {
            fraction = 1.0;
        }
        // fraction = 0.2; // test value

        // Convert math angle (0 at 3 o'clock, CCW) to CI angle (0 at 12 o'clock, CW).
        // Mapping: math 0° (3h) → CI 90°, math 90° (12h) → CI 0°, math 180° (9h) → CI 270°
        // Formula: ciAngle = (90 - mathAngle) mod 360
        if (facingAngle < 0) { facingAngle += 360.0; }
        if (facingAngle >= 360) { facingAngle -= 360.0; }
        var ciFacing = (0.0 + facingAngle).toNumber();
        if (ciFacing < 0) { ciFacing += 360.0; }
        if (ciFacing >= 360) { ciFacing -= 360.0; }

        // Arc spans 180° centered on facing direction.
        var halfArc = 90.0;
        var ciStart = (ciFacing - halfArc).toNumber();
        var ciEnd = (ciFacing + halfArc).toNumber();

        // Normalize start/end to [0, 360)
        if (ciStart < 0) { ciStart += 360.0; }
        if (ciStart >= 360) { ciStart -= 360.0; }
        if (ciEnd < 0) { ciEnd += 360.0; }
        if (ciEnd >= 360) { ciEnd -= 360.0; }

        // Flip fill direction for left-side widgets (ciFacing 90°-270°).
        // Right widgets fill ciStart→ciEnd (bottom→top visually).
        // Left widgets fill ciEnd→ciStart to also grow bottom→top.
        var isLeft = (ciFacing >= 90.0 && ciFacing < 270.0);
        var fillEnd = 0.0;

        // values should always start at bottom of graph
        if (isLeft) {
            fraction = 1.0 - fraction;
        }
        var filledSpan = (-180.0 * fraction).toNumber();
        fillEnd = (ciStart + filledSpan).toNumber();

        if (fillEnd < 0) { fillEnd += 360.0; }
        if (fillEnd >= 360) { fillEnd -= 360.0; }

        if (fraction > 0.0) {
            
            if (isLeft) {
                // Draw unfilled remainder  
                dc.setPenWidth(1);
                dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
            } else {
                // Draw filled arc (only if fraction > 0 to avoid zero-length spurious draws)
                dc.setPenWidth(penWidth);
                dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, ciStart, fillEnd);
            
        }
        if (fraction < 1.0) {
            if (isLeft) {
                // Draw filled arc (only if fraction > 0 to avoid zero-length spurious draws)
                dc.setPenWidth(penWidth);
                dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            } else {
                // Draw unfilled remainder  
                dc.setPenWidth(1);
                dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, fillEnd, ciEnd);
        }
        dc.setPenWidth(1);
    }
}
