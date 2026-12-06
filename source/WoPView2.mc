import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

//! page 2: size and weight of the baby
class WoPView2 extends WatchUi.View {

    private var center_x;
    private var center_y;
    private var _currentWoP;
    private var _sizeBaby;
    private var _weightBaby;
    private var _trimester;
    private var calculator;
    private var drawer;

    function initialize(mCalc, mDrawer) {
        drawer = mDrawer;
        calculator = mCalc;
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) as Void {
        setLayout(Rez.Layouts.SecondPageLayout(dc));
        center_x = dc.getWidth()/2;
        center_y = dc.getHeight()/2;
        _sizeBaby = findDrawableById("sizeBaby");
        _weightBaby = findDrawableById("weightBaby");
        (findDrawableById("textTop") as WatchUi.TextArea).setText(WatchUi.loadResource(Rez.Strings.text_top_page2) as String);
    }

    //! recalculate the values (called on every update, see WoPView)
    private function refresh() as Void {
        _currentWoP = calculator.getDates();
        var data = $.getStats().getStatsforWeek(_currentWoP.get(:wopWeek), _currentWoP.get(:valid)) as Array;
        _sizeBaby.setText(data[1]);
        _weightBaby.setText(data[2]);
        _trimester = _currentWoP.get(:trimester);
    }

    // Update the view
    function onUpdate(dc) as Void {
        refresh();
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
        drawer.drawStatusCircle(dc, center_x, center_y, _trimester, _currentWoP.get(:angle),_currentWoP.get(:tri2angle), _currentWoP.get(:tri3angle));
    }
}
