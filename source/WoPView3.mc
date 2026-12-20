import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

//! page 3: size comparison with a fruit or vegetable
class WoPView3 extends WatchUi.View {

    private var center_x;
    private var center_y;
    private var _currentWoP;
    private var _textSize;
    private var _textTop;
    private var _trimester;
    private var calculator;
    private var drawer;
    private var _image;
    private var _imageRezId = null;

    function initialize(mCalc, mDrawer) {
        drawer = mDrawer;
        calculator = mCalc;
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) as Void {
        setLayout(Rez.Layouts.ThirdPageLayout(dc));
        center_x = dc.getWidth()/2;
        center_y = dc.getHeight()/2;
        _textSize = findDrawableById("textSizeName");
        _textTop = findDrawableById("textTop");
        _imageRezId = null; // the layout was recreated -> set text and image again
    }

    //! recalculate the values (called on every update, see WoPView);
    //! text and image are only reloaded when the week changes
    private function refresh() as Void {
        _currentWoP = calculator.getDates();
        _trimester = _currentWoP.get(:trimester);
        var data = $.getStats().getStatsforWeek(_currentWoP.get(:wopWeek), _currentWoP.get(:valid)) as Array;
        if (data[4] != _imageRezId) {
            _imageRezId = data[4];
            _textSize.setText(WatchUi.loadResource(data[3]));
            // weeks 0-3 ("still too small") and the invalid date row are complete
            // sentences on their own, so "Your baby is the size of" is left out
            var week = data[0] as Number;
            _textTop.setText((week < 4 || week == 43) ? "" : WatchUi.loadResource(Rez.Strings.firstLine) as String);
            _image = new WatchUi.Bitmap({:rezId=>data[4], :locX=>center_x, :locY=>center_y});
            var dims = _image.getDimensions();
            _image.setLocation(center_x - (dims[0]/2), center_y - (dims[1]/2));
        }
    }

    // Update the view
    function onUpdate(dc) as Void {
        refresh();
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
        drawer.drawStatusCircle(dc, center_x, center_y, _trimester, _currentWoP.get(:angle),_currentWoP.get(:tri2angle), _currentWoP.get(:tri3angle));
        _image.draw(dc);
    }
}
