import Toybox.Graphics;
import Toybox.Lang;

//! Tiny vector icon set drawn with Dc primitives (the Connect IQ SDK ships no
//! bitmap icon assets for these metrics, so each glyph is drawn procedurally
//! — crisp at any resolution and tinted with the row colour).
class MCWF27AIcons {

    //! Build a point ([x, y]) as expected by Dc.fillPolygon.
    private static function pt(x as Number, y as Number) as Array {
        return [x, y];
    }

    //! Friendly wrapper: fraction of a size in pixels.
    private static function f(base as Number, frac as Float) as Number {
        return (base * frac).toNumber();
    }

    //! Steps: pair of footprints inside a size x size box at (x, y).
    static function steps(dc as Dc, x as Number, y as Number, size as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Front foot (larger, upper-right), heel dot below it.
        dc.fillEllipse(x + f(size, 0.55), y + f(size, 0.18), f(size, 0.20), f(size, 0.32));
        dc.fillCircle(x + f(size, 0.62), y + f(size, 0.72), f(size, 0.10));
        // Back foot (smaller, lower-left), heel dot.
        dc.fillEllipse(x + f(size, 0.25), y + f(size, 0.52), f(size, 0.17), f(size, 0.27));
        dc.fillCircle(x + f(size, 0.28), y + f(size, 0.92), f(size, 0.09));
    }

    //! Heart: two lobes and a tapered point.
    static function heart(dc as Dc, x as Number, y as Number, size as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var rad = f(size, 0.26);
        var cy = y + f(size, 0.36);
        dc.fillCircle(x + f(size, 0.30), cy, rad);
        dc.fillCircle(x + f(size, 0.70), cy, rad);
        dc.fillPolygon([
            pt(x + f(size, 0.05), y + f(size, 0.38)),
            pt(x + f(size, 0.95), y + f(size, 0.38)),
            pt(x + f(size, 0.50), y + f(size, 0.98))
        ]);
    }

    //! Stress: lightning bolt (Garmin's stress glyph).
    static function stress(dc as Dc, x as Number, y as Number, size as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            pt(x + f(size, 0.62), y + f(size, 0.02)),
            pt(x + f(size, 0.20), y + f(size, 0.58)),
            pt(x + f(size, 0.46), y + f(size, 0.58)),
            pt(x + f(size, 0.36), y + f(size, 0.98)),
            pt(x + f(size, 0.80), y + f(size, 0.42)),
            pt(x + f(size, 0.54), y + f(size, 0.42))
        ]);
    }

    //! Respiration: two stacked breathing waves. Like a sine wave: an upper
    //! crest then a lower trough, repeated on the second row.
    static function respiration(dc as Dc, x as Number, y as Number, size as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Degrees: 0 = 3 o'clock, 90 = 12 o'clock. Each wave uses two
        // half-circles of radius r: 0..180 is the upper crest, 180..360 the
        // lower trough, meeting at the wave's baseline.
        var r = f(size, 0.19);
        var half = r * 2;
        var x0 = x + f(size, 0.12);
        var base1 = y + f(size, 0.33);
        var base2 = y + f(size, 0.73);
        dc.drawArc(x0 + r, base1, r, Graphics.ARC_CLOCKWISE, 0, 180);
        dc.drawArc(x0 + r + half, base1, r, Graphics.ARC_CLOCKWISE, 180, 360);
        dc.drawArc(x0 + r, base2, r, Graphics.ARC_CLOCKWISE, 0, 180);
        dc.drawArc(x0 + r + half, base2, r, Graphics.ARC_CLOCKWISE, 180, 360);
    }

    //! Battery: outline, terminal nub, and a fill proportional to pct (0..100).
    static function battery(dc as Dc, x as Number, y as Number, size as Number, color as Number, pct as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var bx = x + f(size, 0.04);
        var by = y + f(size, 0.24);
        var bw = f(size, 0.78);
        var bh = f(size, 0.52);
        var pen = f(size, 0.10);
        if (pen < 1) {
            pen = 1;
        }
        dc.drawRectangle(bx, by, bw, bh);
        dc.fillRectangle(bx + bw, by + f(size, 0.14), pen, f(size, 0.24));
        var innerW = bw - 2 * pen - 2;
        var innerH = bh - 2 * pen - 2;
        if (innerW > 0 && innerH > 0) {
            var p = pct;
            if (p < 0) {
                p = 0;
            } else if (p > 100) {
                p = 100;
            }
            var fillW = (innerW * p / 100.0).toNumber();
            if (fillW > 0) {
                dc.fillRectangle(bx + pen + 1, by + pen + 1, fillW, innerH);
            }
        }
    }

    //! Body Battery: a compact battery silhouette with a spark mark.
    static function bodyBattery(dc as Dc, x as Number, y as Number, size as Number,
            color as Number, pct as Number) as Void {
        battery(dc, x, y, size, color, pct);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            pt(x + f(size, 0.54), y + f(size, 0.30)),
            pt(x + f(size, 0.42), y + f(size, 0.52)),
            pt(x + f(size, 0.53), y + f(size, 0.52)),
            pt(x + f(size, 0.47), y + f(size, 0.76)),
            pt(x + f(size, 0.70), y + f(size, 0.46)),
            pt(x + f(size, 0.57), y + f(size, 0.46))
        ]);
    }

    //! Compass: a small four-point directional needle.
    static function compass(dc as Dc, x as Number, y as Number, size as Number,
            color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var cx = x + f(size, 0.50);
        var cy = y + f(size, 0.50);
        dc.fillPolygon([
            pt(cx, y),
            pt(x + f(size, 0.62), cy),
            pt(cx, y + size),
            pt(x + f(size, 0.38), cy)
        ]);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            pt(cx, y),
            pt(x + f(size, 0.62), cy),
            pt(cx, cy)
        ]);
    }

}
