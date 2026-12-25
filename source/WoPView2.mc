import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//! page 2: size comparison with a fruit or vegetable, length and weight of the baby
class WoPView2 extends WatchUi.View {

    private var _calc;
    private var _drawer as WoPDrawer;
    private var _sweep as Sweep = new Sweep();
    private var _image as BitmapResource?;
    private var _imageId as ResourceId?;
    private var _ruler as BitmapResource?;
    private var _scale as BitmapResource?;

    function initialize(calc, drawer) {
        View.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    function onShow() as Void {
        _sweep.start();
    }

    function onHide() as Void {
        _sweep.stop();
    }

    function onLayout(dc as Dc) as Void {
        _ruler = WatchUi.loadResource(Rez.Drawables.ruler) as BitmapResource;
        _scale = WatchUi.loadResource(Rez.Drawables.scale) as BitmapResource;
    }

    function onUpdate(dc as Dc) as Void {
        var dates = _calc.getDates() as Dictionary;
        var data = $.getStats().getStatsforWeek(dates[:wopWeek] as Number, dates[:valid] as Boolean) as Array;
        if (data[4] != _imageId) {
            _image = null; // free the old illustration first
            _imageId = data[4] as ResourceId;
            _image = WatchUi.loadResource(_imageId as ResourceId) as BitmapResource;
        }
        var image = _image as BitmapResource;
        var h = dc.getHeight();
        _drawer.clear(dc);
        _drawer.drawPregnancyRing(dc, dates, _sweep.part());

        // weeks 0-3 ("still too small") and the invalid date row are complete
        // sentences on their own, so "Your baby is the size of" is left out
        var week = data[0] as Number;
        var top = 0;
        if (week >= 4 && week != 43) {
            top = _drawer.drawLabel(dc, WatchUi.loadResource(Rez.Strings.firstLine) as String, Graphics.COLOR_LT_GRAY);
        }
        // below the label, in the middle of the space above the name
        var y = h * 0.42;
        if (top + image.getHeight() / 2 > y) {
            y = top + image.getHeight() / 2;
        }
        dc.drawBitmap((dc.getWidth() - image.getWidth()) / 2, y - image.getHeight() / 2, image);
        var name = WatchUi.loadResource(data[3] as ResourceId) as String;
        var lines = _drawer.drawLine(dc, h * 0.655, name, Graphics.COLOR_WHITE, _drawer.LINE_FONTS);
        if (week != 43) {
            _drawer.drawValues(dc, h * ((lines == 1) ? 0.78 : 0.805), _ruler as BitmapResource, data[1] as String, _scale as BitmapResource, data[2] as String);
        }
    }
}
