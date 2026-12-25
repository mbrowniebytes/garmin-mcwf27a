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
}
