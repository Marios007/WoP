import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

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
//! first birthday on), ring = current year of life
class BabyView extends WatchUi.View {

    private var _calc;
    private var _drawer;
    private var _age;
    private var _textTop;
    private var _days;
    private var _weeks;
    private var _months;

    function initialize(calc, drawer) {
        View.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.BabyLayout(dc));
        _textTop = findDrawableById("textTop") as TextArea;
        _days = findDrawableById("days") as TextArea;
        _weeks = findDrawableById("weeks") as TextArea;
        _months = findDrawableById("months") as TextArea;
        _months.setColor($.BABY_COLOR);
    }

    //! recalculate on every update, so the change of day shows up immediately
    private function refresh() as Void {
        _age = _calc.getBabyAge();
        var days = _age.get(:days) as Number;
        var months = _age.get(:months) as Number;
        var monthDays = _age.get(:monthDays) as Number;

        // anniversary: "3 months", "1 year 2 months", "2 years" - every month up to
        // the second birthday, from then on only on the birthday
        var anniversary = null;
        if (monthDays == 0 && months > 0 && (months < 24 || months % 12 == 0)) {
            anniversary = $.amountText(months / 12, months % 12,
                [Rez.Strings.unitYear, Rez.Strings.unitYears, Rez.Strings.unitMonth, Rez.Strings.unitMonths]);
        }

        // top line: welcome on the day of birth, highlighted on every month anniversary
        _textTop.setColor(Graphics.COLOR_WHITE);
        var name = $.babyName();
        if (days == 0) {
            _textTop.setText((name != null)
                ? Lang.format(WatchUi.loadResource(Rez.Strings.welcomeName) as String, [name])
                : WatchUi.loadResource(Rez.Strings.setupWelcome) as String);
        } else if (anniversary != null) {
            _textTop.setColor($.BABY_COLOR);
            _textTop.setText(Lang.format(WatchUi.loadResource(Rez.Strings.babyToday) as String, [anniversary]));
        } else {
            _textTop.setText((name != null)
                ? Lang.format(WatchUi.loadResource(Rez.Strings.babyTopName) as String, [name])
                : WatchUi.loadResource(Rez.Strings.babyTop) as String);
        }

        if (months >= 12) {
            // from the first birthday on only years and months: "1 year" / "2 months 5 days"
            _days.setText($.amountText(months / 12, 0, [Rez.Strings.unitYear, Rez.Strings.unitYears, null, null]));
            _weeks.setColor($.BABY_COLOR);
            _weeks.setText($.amountText(months % 12, monthDays,
                [Rez.Strings.unitMonth, Rez.Strings.unitMonths, Rez.Strings.unitDay, Rez.Strings.unitDays]));
            _months.setText("");
            return;
        }
        _weeks.setColor(Graphics.COLOR_WHITE);
        _days.setText((days == 1) ? WatchUi.loadResource(Rez.Strings.babyDayOld) as String
            : Lang.format(WatchUi.loadResource(Rez.Strings.babyDaysOld) as String, [days]));
        // weeks only from the first full week on, months from the first full month on
        // (below that they would just repeat the days)
        _weeks.setText((days >= 7) ? $.amountText(_age.get(:weeks), _age.get(:weekDays),
            [Rez.Strings.unitWeek, Rez.Strings.unitWeeks, Rez.Strings.unitDay, Rez.Strings.unitDays]) : "");
        _months.setText((months == 0) ? "" : $.amountText(months, monthDays,
            [Rez.Strings.unitMonth, Rez.Strings.unitMonths, Rez.Strings.unitDay, Rez.Strings.unitDays]));
    }

    function onUpdate(dc as Dc) as Void {
        refresh();
        View.onUpdate(dc);
        _drawer.drawBabyCircle(dc, dc.getWidth() / 2, dc.getHeight() / 2, _age.get(:fraction));
    }
}
