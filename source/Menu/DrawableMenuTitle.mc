import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! Menu title: app icon followed by a localized label
class DrawableMenuTitle extends WatchUi.Drawable {

    private var _icon as BitmapResource;
    private var _label as String;

    //! Constructor: load icon and label once instead of on every draw
    //! @param label string resource of the title, e.g. Rez.Strings.menu_name
    public function initialize(label as ResourceId) {
        Drawable.initialize({});
        _icon = WatchUi.loadResource($.Rez.Drawables.LauncherIcon) as BitmapResource;
        _label = WatchUi.loadResource(label) as String;
    }

    //! Draw the application icon and main menu title
    //! @param dc Device Context
    public function draw(dc as Dc) as Void {
        var spacing = 2;
        var bitmapWidth = _icon.getWidth();
        var labelWidth = dc.getTextWidthInPixels(_label, Graphics.FONT_TINY);

        var bitmapX = (dc.getWidth() - (bitmapWidth + spacing + labelWidth)) / 2;
        var bitmapY = (dc.getHeight() - _icon.getHeight()) / 2;
        var labelX = bitmapX + bitmapWidth + spacing;
        var labelY = dc.getHeight() / 2;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.drawBitmap(bitmapX, bitmapY, _icon);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(labelX, labelY, Graphics.FONT_TINY, _label, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
