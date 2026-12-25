import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! Last setup step: shows the result (week, due date, trimester arc).
//! START finishes the setup, BACK goes back to the week counting.
class SetupDoneView extends WatchUi.View {

    private var _calc;
    private var _drawer as WoPDrawer;
    private var _sweep as Sweep = new Sweep();

    function initialize(calc, drawer) {
        View.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    private function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function onShow() as Void {
        _sweep.start();
    }

    function onHide() as Void {
        _sweep.stop();
    }

    function onUpdate(dc as Dc) as Void {
        var dates = _calc.getDates() as Dictionary;
        var trimester = dates[:trimester] as Number;
        var h = dc.getHeight();
        var small = [Graphics.FONT_XTINY] as Array<FontDefinition>;
        _drawer.clear(dc);
        _drawer.drawPregnancyRing(dc, dates, _sweep.part());
        if (trimester == 0) {
            // date out of range -> BACK leads to the date picker again
            _drawer.drawLine(dc, h * 0.28, str(Rez.Strings.glance_invalid), Graphics.COLOR_ORANGE, _drawer.LINE_FONTS);
        } else {
            _drawer.drawLine(dc, h * 0.17, str(Rez.Strings.setupDoneTitle), $.trimesterColor(trimester), _drawer.LINE_FONTS);
            var week = $.weekTexts(dates);
            _drawer.drawBig(dc, h * 0.35, week[0], week[1]);
        }
        _drawer.drawLine(dc, h * 0.52, str(Rez.Strings.datePickerTitle), Graphics.COLOR_LT_GRAY, small);
        _drawer.drawLine(dc, h * 0.63, $.formatDate(Properties.getValue("day"), Properties.getValue("month"),
            Properties.getValue("year")), Graphics.COLOR_WHITE, _drawer.LINE_FONTS);
        _drawer.drawLine(dc, h * 0.79, str(Rez.Strings.setupHint), Graphics.COLOR_LT_GRAY, small);
        $.drawStartHint(dc);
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
