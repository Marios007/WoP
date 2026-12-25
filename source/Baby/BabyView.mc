import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! "6 weeks", "1 month 14 days": the amount with its unit, zero parts are left out
//! @param units string resources [singular, plural] of the first and the second unit
function amountText(a as Number, b as Number, units as Array) as String {
    var text = "";
    if (a > 0) {
        text = a + " " + WatchUi.loadResource(units[(a == 1) ? 0 : 1]);
    }
    if (b > 0) {
        text += ((a > 0) ? " " : "") + b + " " + WatchUi.loadResource(units[(b == 1) ? 2 : 3]);
    }
    return text;
}

//! baby mode, page 1: age of the baby in days, weeks and months (years from the
//! first birthday on) and the birth date, ring = current year of life
class BabyView extends WatchUi.View {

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
        _image = WatchUi.loadResource(Rez.Drawables.baby) as BitmapResource;
    }

    private function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    //! top line: welcome on the day of birth, highlighted on every month anniversary
    private function drawTop(dc as Dc, days as Number, months as Number, monthDays as Number) as Void {
        var name = $.babyName();
        var color = Graphics.COLOR_LT_GRAY;
        var text;
        if (days == 0) {
            color = $.BABY_COLOR;
            text = (name != null) ? Lang.format(str(Rez.Strings.welcomeName), [name]) : str(Rez.Strings.setupWelcome);
        } else if (monthDays == 0 && months > 0 && (months < 24 || months % 12 == 0)) {
            // anniversary: "3 months", "1 year 2 months", "2 years" - every month up to
            // the second birthday, from then on only on the birthday
            color = $.BABY_COLOR;
            text = Lang.format(str(Rez.Strings.babyToday), [$.amountText(months / 12, months % 12,
                [Rez.Strings.unitYear, Rez.Strings.unitYears, Rez.Strings.unitMonth, Rez.Strings.unitMonths])]);
        } else {
            text = (name != null) ? Lang.format(str(Rez.Strings.babyTopName), [name]) : str(Rez.Strings.babyTop);
        }
        _drawer.drawLabel(dc, text, color);
    }

    //! recalculated on every update, so the change of day shows up immediately
    function onUpdate(dc as Dc) as Void {
        var age = _calc.getBabyAge() as Dictionary;
        var days = age[:days] as Number;
        var months = age[:months] as Number;
        var monthDays = age[:monthDays] as Number;
        _drawer.clear(dc);
        _drawer.drawBabyRing(dc, age[:fraction] as Numeric, _sweep.part());
        drawTop(dc, days, months, monthDays);

        var big = days.toString();
        var unit = str((days == 1) ? Rez.Strings.babyDayUnit : Rez.Strings.babyDaysUnit);
        var lines = [] as Array<Array>;
        if (months >= 12) {
            // from the first birthday on only years and months: "1 year" / "2 months 5 days"
            var years = months / 12;
            big = years.toString();
            unit = str((years == 1) ? Rez.Strings.unitYear : Rez.Strings.unitYears);
            months = months % 12;
        }
        // months from the first full month on, weeks from the first full week on
        // (below that they would just repeat the days)
        lines.add([$.amountText(months, ((age[:months] as Number) > 0) ? monthDays : 0,
            [Rez.Strings.unitMonth, Rez.Strings.unitMonths, Rez.Strings.unitDay, Rez.Strings.unitDays]), $.BABY_COLOR]);
        if ((age[:months] as Number) < 12 && days >= 7) {
            lines.add([$.amountText(age[:weeks] as Number, age[:weekDays] as Number,
                [Rez.Strings.unitWeek, Rez.Strings.unitWeeks, Rez.Strings.unitDay, Rez.Strings.unitDays]), Graphics.COLOR_WHITE]);
        }
        _drawer.drawBody(dc, _image as BitmapResource, big, unit, lines,
            $.formatDate(Properties.getValue("birthDay"), Properties.getValue("birthMonth"), Properties.getValue("birthYear")));
    }
}
