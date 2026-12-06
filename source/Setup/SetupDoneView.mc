import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! Last setup step: shows the result (week, due date, trimester arc).
//! START finishes the setup, BACK goes back to the week counting.
class SetupDoneView extends WatchUi.View {

    private var _calc;
    private var _drawer;
    private var _dates;

    function initialize(calc, drawer) {
        View.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.SetupDoneLayout(dc));
    }

    function onShow() as Void {
        _dates = _calc.getDates();
        var title = findDrawableById("title") as TextArea;
        var week = findDrawableById("week") as TextArea;
        var trimester = _dates.get(:trimester);
        if (trimester == 0) {
            // date out of range -> BACK leads to the date picker again
            title.setColor(Graphics.COLOR_ORANGE);
            title.setText(WatchUi.loadResource(Rez.Strings.glance_invalid) as String);
            week.setText("");
        } else {
            title.setColor([$.TRI1_COLOR, $.TRI2_COLOR, $.TRI3_COLOR][trimester - 1]);
            title.setText(WatchUi.loadResource(Rez.Strings.setupDoneTitle) as String);
            week.setText($.weekLine(_dates, WatchUi.loadResource(Rez.Strings.weekFormat) as String));
        }
        (findDrawableById("dueDate") as TextArea).setText($.formatDate(
            Properties.getValue("day"), Properties.getValue("month"), Properties.getValue("year")));
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);
        _drawer.drawStatusCircle(dc, dc.getWidth() / 2, dc.getHeight() / 2, _dates.get(:trimester),
            _dates.get(:angle), _dates.get(:tri2angle), _dates.get(:tri3angle));
    }
}

class SetupDoneDelegate extends WatchUi.BehaviorDelegate {

    private var _flow as SetupFlow;

    function initialize(flow as SetupFlow) {
        BehaviorDelegate.initialize();
        _flow = flow;
    }

    function onSelect() as Boolean {
        _flow.finish();
        return true;
    }

    function onTap(clickEvent as ClickEvent) as Boolean {
        return onSelect();
    }

    function onBack() as Boolean {
        _flow.showWeekSetting(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
