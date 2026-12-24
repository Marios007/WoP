using Toybox.WatchUi;
import Toybox.Lang;
using Toybox.Graphics as G;
using Toybox.Application.Properties;

//! glance: "30+4 weeks", the 40 weeks as a bar in the trimester colors and the countdown;
//! baby mode: name and age, the current year of life as a bar
(:glance)
class WoPGlanceView extends WatchUi.GlanceView {

    private const GAP = 3; // half of the gap between the trimesters in px

    private var _calc;
    private var _big as String = "";
    private var _unit as String = "";
    private var _line as String = "";
    private var _color as Number = G.COLOR_WHITE;
    private var _now as Float = -1.0;   // today on the bar (0..1), -1 for an invalid date
    //! parts of the bar: borders (0..1), colors and dark colors
    private var _borders as Array<Float> = [0.0, 1.0] as Array<Float>;
    private var _colors as Array<Number> = [G.COLOR_DK_GRAY] as Array<Number>;
    private var _dim as Array<Number> = [G.COLOR_DK_GRAY] as Array<Number>;

    function initialize(mCalc) {
        WatchUi.GlanceView.initialize();
        _calc = mCalc;
    }

    private function str(id) as String {
        return WatchUi.loadResource(id) as String;
    }

    function onShow() {
        var dim = $.dimColors();
        if ($.isBorn()) {
            showBaby();
            _borders = [0.0, 1.0] as Array<Float>;
            _colors = [$.BABY_COLOR] as Array<Number>;
            _dim = [dim[3]] as Array<Number>;
            return;
        }
        _borders = [0.0, (Properties.getValue("trimester2start") - 1) / 40.0, (Properties.getValue("trimester3start") - 1) / 40.0, 1.0] as Array<Float>;
        _colors = [$.TRI1_COLOR, $.TRI2_COLOR, $.TRI3_COLOR] as Array<Number>;
        _dim = dim;
        var dates = _calc.getDates();
        if (!dates.get(:valid)) {
            _big = str(Rez.Strings.glance_title);
            _unit = "";
            _line = str(Rez.Strings.glance_invalid);
            _color = G.COLOR_WHITE;
            _now = -1.0;
            return;
        }
        var week = $.weekTexts(dates);
        _big = week[0];
        _unit = week[1];
        _color = $.trimesterColor(dates.get(:trimester));
        var days = dates.get(:countdown);
        _now = (days > 0) ? 1 - days / 280.0 : 1.0;
        if (days > 1) {
            _line = Lang.format(str(Rez.Strings.glance_left), [days]);
        } else if (days == 1) {
            _line = str(Rez.Strings.glance_left1);
        } else if (days == 0) {
            _line = str(Rez.Strings.glance_today);
        } else if (days == -1) {
            _line = str(Rez.Strings.glance_over1);
        } else {
            _line = Lang.format(str(Rez.Strings.glance_over), [-days]);
        }
    }

    //! "Emma  45 days" and "6w 3d / 1m 14d"
    private function showBaby() as Void {
        var name = $.babyName();
        _big = (name != null) ? name : str(Rez.Strings.glance_baby);
        _color = $.BABY_COLOR;
        var age = _calc.getBabyAge();
        var days = age.get(:days);
        var months = age.get(:months);
        _now = age.get(:fraction).toFloat();
        if (months >= 12) {
            // from the first birthday on only years and months: "1 year", "2m 5d"
            var years = months / 12;
            _unit = (years == 1) ? str(Rez.Strings.glance_babyYear1) : Lang.format(str(Rez.Strings.glance_babyYears), [years]);
            _line = Lang.format(str(Rez.Strings.glance_babyMonths), [months % 12, age.get(:monthDays)]);
        } else {
            _unit = (days == 1) ? str(Rez.Strings.glance_babyDay1) : Lang.format(str(Rez.Strings.glance_babyDays), [days]);
            _line = Lang.format(str(Rez.Strings.glance_babyAge), [age.get(:weeks), age.get(:weekDays), months, age.get(:monthDays)]);
        }
    }

    function onUpdate(dc) {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var w = dc.getWidth();
        var h = dc.getHeight();
        var small = G.FONT_SYSTEM_XTINY;
        var left = G.TEXT_JUSTIFY_LEFT | G.TEXT_JUSTIFY_VCENTER;

        // first line in the largest font that fits, without the unit if it is still too long
        var fonts = [G.FONT_SYSTEM_SMALL, G.FONT_SYSTEM_TINY, small];
        var unitW = dc.getTextWidthInPixels(_unit, small) + w / 30;
        var i = 0;
        while (i < 2 && (dc.getFontHeight(fonts[i]) > h * 0.5 || dc.getTextWidthInPixels(_big, fonts[i]) + unitW > w)) {
            i++;
        }
        var bigW = dc.getTextWidthInPixels(_big, fonts[i]);
        var y = h * 0.25;
        dc.setColor(G.COLOR_WHITE, G.COLOR_TRANSPARENT);
        dc.drawText(0, y, fonts[i], _big, left);
        dc.setColor(G.COLOR_LT_GRAY, G.COLOR_TRANSPARENT);
        if (bigW + unitW <= w) {
            dc.drawText(bigW + w / 30, y + (G.getFontAscent(fonts[i]) - G.getFontAscent(small)) * 0.36, small, _unit, left);
        }
        dc.setColor(_color, G.COLOR_TRANSPARENT);
        dc.drawText(0, h * 0.82, small, _line, left);

        // the bar: bright up to today, dark for the time to come, a white dot for today
        var bar = (h > 100) ? 8 : 6;
        var top = (h * 0.54).toNumber() - bar / 2;
        var now = (_now * w).toNumber();
        for (var k = 0; k < _colors.size(); k++) {
            var from = (_borders[k] * w).toNumber() + ((k > 0) ? GAP : 0);
            var to = (_borders[k + 1] * w).toNumber() - ((k < _colors.size() - 1) ? GAP : 0);
            dc.setColor(_dim[k], G.COLOR_TRANSPARENT);
            dc.fillRectangle(from, top, to - from, bar);
            if (now > from) {
                dc.setColor(_colors[k], G.COLOR_TRANSPARENT);
                dc.fillRectangle(from, top, ((now < to) ? now : to) - from, bar);
            }
        }
        if (_now >= 0) {
            var r = bar * 3 / 4 + 1;
            if (now < r) { now = r; }
            if (now > w - r - 1) { now = w - r - 1; }
            dc.setColor(G.COLOR_BLACK, G.COLOR_TRANSPARENT);
            dc.fillCircle(now, top + bar / 2, r + 2);
            dc.setColor(G.COLOR_WHITE, G.COLOR_TRANSPARENT);
            dc.fillCircle(now, top + bar / 2, r);
        }
    }
}
