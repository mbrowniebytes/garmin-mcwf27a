import Toybox.Graphics;
import Toybox.Lang;

//! Drawing primitives shared by every layout: labeled metric bars and the
//! semi-circle widget graphs. Everything is parameterized by dc dimensions so
//! the layouts stay resolution independent. All routines avoid allocations that
//! could churn the heap on minute ticks.
class MCWF27AStat {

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

    //! Semi-circle graph centered on the supplied facing angle. The angle is
    //! normalized to 0°–360° and used directly for the Connect IQ arc endpoints.
    //! The arc spans 180° (90° on either side of facing); left-side widgets
    //! reverse the fill direction so values progress consistently.
    static function semiCircleGraph(dc as Dc, cx as Number, cy as Number, r as Number,
            facingAngle as Float, fraction as Float, color as Number, penWidth as Number) as Void {
        if (fraction < 0.0) {
            fraction = 0.0;
        } else if (fraction > 1.0) {
            fraction = 1.0;
        }

        // Normalize the input angle, then use it directly as the Connect IQ angle.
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

        // Reverse fill direction for left-side widgets (ciFacing 90°-270°).
        // Invert the fraction and swap filled/dim arc styling to keep the
        // visible fill direction consistent.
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
