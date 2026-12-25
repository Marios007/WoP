import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! page 1: week of pregnancy, trimester, countdown and due date
class WoPView extends WatchUi.View {

    private var _calc;
    private var _drawer as WoPDrawer;
    private var _sweep as Sweep = new Sweep();
    private var _image as BitmapResource?;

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
        _image = WatchUi.loadResource(Rez.Drawables.woman) as BitmapResource;
    }

    private function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    //! "68 days to go", "1 day to go", "Due date is today!", "3 days overdue"
    private function countdownText(days as Number) as String {
        if (days > 0) {
            return str(Rez.Strings.text_countdown1) + days
                + str((days == 1) ? Rez.Strings.text_countdown3 : Rez.Strings.text_countdown2);
        } else if (days == 0) {
            return str(Rez.Strings.text_due_today);
        }
        return Lang.format(str((days == -1) ? Rez.Strings.text_overdue_day : Rez.Strings.text_overdue_days), [-days]);
    }

    //! recalculated on every update, so that changes from the phone app and the change of day
    //! show up immediately
    function onUpdate(dc as Dc) as Void {
        var dates = _calc.getDates() as Dictionary;
        var trimester = dates[:trimester] as Number;
        _drawer.clear(dc);
        _drawer.drawPregnancyRing(dc, dates, _sweep.part());
        if (trimester == 0) {
            drawHint(dc, dates[:countdown] as Number);
            return;
        }

        if (Properties.getValue("dateSet") == 0) {
            // no date set yet -> point out that the demo date is shown
            _drawer.drawLabel(dc, str(Rez.Strings.demoHint), Graphics.COLOR_ORANGE);
        } else {
            _drawer.drawLabel(dc, str(Rez.Strings.text_top), Graphics.COLOR_LT_GRAY);
        }
        var names = [Rez.Strings.trimester1, Rez.Strings.trimester2, Rez.Strings.trimester3] as Array<ResourceId>;
        var week = $.weekTexts(dates);
        _drawer.drawBody(dc, _image as BitmapResource, week[0], week[1], [
                [str(names[trimester - 1]), $.trimesterColor(trimester)],
                [countdownText(dates[:countdown] as Number), Graphics.COLOR_WHITE]
            ] as Array<Array>,
            $.formatDate(Properties.getValue("day"), Properties.getValue("month"), Properties.getValue("year")));
    }

    //! no valid due date: the illustration and what to do
    private function drawHint(dc as Dc, countdown as Number) as Void {
        var h = dc.getHeight();
        var image = _image as BitmapResource;
        dc.drawBitmap((dc.getWidth() - image.getWidth()) / 2, h * 0.31 - image.getHeight() / 2, image);
        if (countdown < 0 && Properties.getValue("dateSet") == 1) {
            // more than 2 weeks past the due date: the baby is most likely here
            _drawer.drawLine(dc, h * 0.56, str(Rez.Strings.bornQuestion), Graphics.COLOR_WHITE, _drawer.LINE_FONTS);
            _drawer.drawLine(dc, h * 0.72, str(Rez.Strings.bornMenuHint), Graphics.COLOR_LT_GRAY, [Graphics.FONT_XTINY] as Array<FontDefinition>);
        } else {
            _drawer.drawLine(dc, h * 0.60, str(Rez.Strings.size43), Graphics.COLOR_WHITE, _drawer.LINE_FONTS);
        }
    }
}
