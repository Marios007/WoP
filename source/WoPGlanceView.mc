using Toybox.WatchUi;
import Toybox.Lang;
using Toybox.Graphics as G;
using Toybox.Application.Properties;

(:glance)
class WoPGlanceView extends WatchUi.GlanceView {

    private const TOTAL_WEEKS = 40.0;
    private const GAP = 5;            // gap between the trimester segments in px
    private const PEN_BACKGROUND = 7;
    private const PEN_PROGRESS = 8;

    private var _message = "";
    private var _countdown = null;  // e.g. "noch 196 Tage", null for an invalid date
    private var _appTitle;
    private var _weekFormat;
    private var _woPDates;
    private var _calc;
    private var GW;
    private var GH;
    //! x start / end of the three trimester segments, calculated once in onLayout
    private var _segStart as Array<Numeric> = [] as Array<Numeric>;
    private var _segEnd as Array<Numeric> = [] as Array<Numeric>;
    private var _colors as Array<Number> = [$.TRI1_COLOR, $.TRI2_COLOR, $.TRI3_COLOR] as Array<Number>;

    function initialize(mCalc) {
        WatchUi.GlanceView.initialize();
        _calc = mCalc;
    }

    // Load your resources here
    function onLayout(dc) {
        _appTitle = WatchUi.loadResource(Rez.Strings.glance_title);
        _weekFormat = WatchUi.loadResource(Rez.Strings.weekFormat);
        GW = dc.getWidth();
        GH = dc.getHeight();
        var tri1End = (Properties.getValue("trimester2start") - 1) / TOTAL_WEEKS * GW;
        var tri2End = (Properties.getValue("trimester3start") - 1) / TOTAL_WEEKS * GW;
        _segStart = [0, tri1End + GAP, tri2End + GAP] as Array<Numeric>;
        _segEnd = [tri1End - GAP, tri2End - GAP, GW] as Array<Numeric>;
    }

    function onShow() {
        _woPDates = _calc.getDates();
        if (!_woPDates.get(:valid)) {
            _message = WatchUi.loadResource(Rez.Strings.glance_invalid);
            _countdown = null;
            return;
        }
        _message = $.weekLine(_woPDates, _weekFormat);
        var days = _woPDates.get(:countdown);
        if (days > 1) {
            _countdown = Lang.format(WatchUi.loadResource(Rez.Strings.glance_left) as String, [days]);
        } else if (days == 1) {
            _countdown = WatchUi.loadResource(Rez.Strings.glance_left1);
        } else if (days == 0) {
            _countdown = WatchUi.loadResource(Rez.Strings.glance_today);
        } else if (days == -1) {
            _countdown = WatchUi.loadResource(Rez.Strings.glance_over1);
        } else {
            _countdown = Lang.format(WatchUi.loadResource(Rez.Strings.glance_over) as String, [-days]);
        }
    }

    function onUpdate(dc) {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var font = G.FONT_SYSTEM_XTINY;
        var heightAdj = (dc.getFontHeight(font)*0.5) + PEN_BACKGROUND;
        dc.setColor(G.COLOR_WHITE, G.COLOR_TRANSPARENT);
        // title line: app title left, countdown right; on narrow glances
        // (e.g. fenix 6: 151 px) the countdown replaces the title
        var titleY = (GH/4) - heightAdj;
        var title = _appTitle;
        if (_countdown != null) {
            if (dc.getTextWidthInPixels(_appTitle + "  " + _countdown, font) <= GW) {
                dc.drawText(GW, titleY, font, _countdown, G.TEXT_JUSTIFY_RIGHT);
            } else {
                title = _countdown;
            }
        }
        dc.drawText(0, titleY, font, title, G.TEXT_JUSTIFY_LEFT);
        dc.drawText(0, ((GH/1.333)-heightAdj), font, _message, G.TEXT_JUSTIFY_LEFT);

        var y = (GH/2) - PEN_BACKGROUND;
        var trimester = _woPDates.get(:trimester); // 0 = invalid date -> only the gray bar

        // gray background of all trimesters
        dc.setPenWidth(PEN_BACKGROUND);
        dc.setColor(G.COLOR_DK_GRAY, -1);
        for (var i = 0; i < 3; i++) {
            dc.drawLine(_segStart[i], y, _segEnd[i], y);
        }

        // past trimesters completely, the current one up to today
        var marker = null;
        dc.setPenWidth(PEN_PROGRESS);
        for (var i = 0; i < trimester; i++) {
            var end = _segEnd[i];
            if (i + 1 == trimester) {
                end = _woPDates.get(:wopWeek) / TOTAL_WEEKS * GW;
                if (end < _segStart[i]) { end = _segStart[i]; }
                if (end > _segEnd[i]) { end = _segEnd[i]; }
                marker = end;
            }
            dc.setColor(_colors[i], -1);
            dc.drawLine(_segStart[i], y, end, y);
        }

        // marker for the current position
        if (marker != null) {
            dc.setPenWidth(9);
            dc.setColor(G.COLOR_BLACK, G.COLOR_BLACK);
            dc.drawLine(marker, GH/2-2, marker, GH/2-12);
            dc.setColor(G.COLOR_WHITE, G.COLOR_BLACK);
            dc.setPenWidth(6);
            dc.drawLine(marker, GH/2-2, marker, GH/2-12);
        }
    }
}
