import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class MCWF27AComplicationDrawable extends WatchUi.Drawable {

    hidden var _text as String = "";
    hidden var _color as Graphics.ColorType = Graphics.COLOR_WHITE;
    hidden var _font as Graphics.FontType = Graphics.FONT_TINY;
    hidden var _centerX as Number = 0;
    hidden var _centerY as Number = 0;

    function initialize(options as {
                :text as String or ResourceId,
                :color as Graphics.ColorType,
                :backgroundColor as Graphics.ColorType,
                :font as Graphics.FontType,
                :justification as TextJustification or Number,
                :identifier as Object,
                :locX as Numeric,
                :locY as Numeric,
                :width as Numeric,
                :height as Numeric,
                :visible as Boolean
            }) {
        Drawable.initialize(options);
        _centerX = (locX + (width / 2)).toNumber();
        _centerY = (locY + (height / 2)).toNumber();
        var text = options[:text] as String?;
        var color = options[:color] as Graphics.ColorType?;
        var font = options[:font] as Graphics.FontType?;
        if (text != null) {
            _text = text;
        }
        if (color != null) {
            _color = color;
        }
        if (font != null) {
            _font = font;
        }
    }

    function calculateTextDimensions(dc as Dc) as Void {
        var dimensions = dc.getTextDimensions(_text, _font);
        setBounds(dc.getWidth() / 2, _centerY, dc.getWidth(), dimensions[1]);
    }

    function setBounds(centerX as Number, centerY as Number, drawableWidth as Number, drawableHeight as Number) as Void {
        _centerX = centerX;
        _centerY = centerY;
        locX = centerX - drawableWidth / 2;
        locY = centerY - drawableHeight / 2;
        width = drawableWidth;
        height = drawableHeight;
    }

    function setColor(color as Graphics.ColorType) as Void {
        _color = color;
    }

    function setText(text as String) as Void {
        _text = text;
    }

    function getBoundingBox() as Graphics.BoundingBox {
        var boundingBox = new Graphics.BoundingBox();
        boundingBox.addRectangle(locX.toNumber(), locY.toNumber(), width.toNumber(), height.toNumber());
        return boundingBox;
    }

    function containsPoint(x as Number, y as Number) as Boolean {
        return getBoundingBox().includesPoint(x, y);
    }

    function draw(dc as Dc) as Void {
        if (!isVisible) {
            return;
        }
        dc.setColor(_color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_centerX, _centerY - dc.getFontHeight(_font) / 2, _font,
            _text, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
