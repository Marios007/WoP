import Toybox.Graphics;
import Toybox.WatchUi;
using Toybox.Lang;
import Toybox.Application.Properties;

class WoPView extends WatchUi.View {

    private var _textTop;
    private var _currentWoP;
    private var _currentWoPLabel;
    private var _countdownDaysLabel;
    private var _trimesterLabel;
    private var center_x;
    private var center_y;
    private var _trimester;
    private var calculator;
    private var drawer;
    private var _strTextTop;
    private var _strDemo;
    private var _strCountdown1;
    private var _strCountdown2;
    private var _strCountdown3;
    private var _strDueToday;
    private var _strOverdueDays;
    private var _strOverdueDay;
    private var _strWeekFormat;
    private var _strTri1;
    private var _strTri2;
    private var _strTri3;
    private var _strWrongDate1;
    private var _strWrongDate2;
    private var _strWrongDate3;
    private var _strBornQuestion;
    private var _strBornMenuHint;

    function initialize(mCalc, mDrawer) {
        drawer = mDrawer;
        calculator = mCalc;
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) as Void {
        setLayout(Rez.Layouts.MainLayout(dc));
        _textTop = findDrawableById("textTop");
        _currentWoPLabel = findDrawableById("week");
        _countdownDaysLabel = findDrawableById("countdown");
        _trimesterLabel = findDrawableById("trimester");
        center_x = dc.getWidth()/2;
        center_y = dc.getHeight()/2;
        _strTextTop    = WatchUi.loadResource(Rez.Strings.text_top);
        _strDemo       = WatchUi.loadResource(Rez.Strings.demoHint);
        _strCountdown1 = WatchUi.loadResource(Rez.Strings.text_countdown1);
        _strCountdown2 = WatchUi.loadResource(Rez.Strings.text_countdown2);
        _strCountdown3 = WatchUi.loadResource(Rez.Strings.text_countdown3);
        _strDueToday   = WatchUi.loadResource(Rez.Strings.text_due_today);
        _strOverdueDays = WatchUi.loadResource(Rez.Strings.text_overdue_days);
        _strOverdueDay = WatchUi.loadResource(Rez.Strings.text_overdue_day);
        _strWeekFormat = WatchUi.loadResource(Rez.Strings.weekFormat);
        _strTri1       = WatchUi.loadResource(Rez.Strings.trimester1);
        _strTri2       = WatchUi.loadResource(Rez.Strings.trimester2);
        _strTri3       = WatchUi.loadResource(Rez.Strings.trimester3);
        _strWrongDate1 = WatchUi.loadResource(Rez.Strings.text_wrong_date1);
        _strWrongDate2 = WatchUi.loadResource(Rez.Strings.text_wrong_date2);
        _strWrongDate3 = WatchUi.loadResource(Rez.Strings.text_wrong_date3);
        _strBornQuestion = WatchUi.loadResource(Rez.Strings.bornQuestion);
        _strBornMenuHint = WatchUi.loadResource(Rez.Strings.bornMenuHint);
    }

    //! recalculate all values and set the texts; called on every update so that
    //! changes from the phone app and the change of day show up immediately
    private function refresh() as Void {
        _currentWoP = calculator.getDates();
        // no date set yet -> point out that the demo date is shown
        if (Properties.getValue("dateSet") == 0) {
            _textTop.setColor(Graphics.COLOR_ORANGE);
            _textTop.setText(_strDemo);
        } else {
            _textTop.setColor(Graphics.COLOR_WHITE);
            _textTop.setText(_strTextTop);
        }
        _countdownDaysLabel.setText(countdownText(_currentWoP.get(:countdown)));
        _currentWoPLabel.setText($.weekLine(_currentWoP, _strWeekFormat));

        _trimester = _currentWoP.get(:trimester);
        switch (_trimester){
            case 1:
                _trimesterLabel.setColor($.TRI1_COLOR);
                _trimesterLabel.setText(_strTri1);
                break;
            case 2:
                _trimesterLabel.setColor($.TRI2_COLOR);
                _trimesterLabel.setText(_strTri2);
                break;
            case 3:
                _trimesterLabel.setColor($.TRI3_COLOR);
                _trimesterLabel.setText(_strTri3);
                break;
            case 0 :
                _trimesterLabel.setColor(Graphics.COLOR_WHITE);
                _textTop.setText("");
                if (_currentWoP.get(:countdown) < 0 && Properties.getValue("dateSet") == 1) {
                    // more than 2 weeks past the due date: the baby is most likely here
                    _currentWoPLabel.setText(_strBornQuestion);
                    _trimesterLabel.setText("");
                    _countdownDaysLabel.setText(_strBornMenuHint);
                } else {
                    _currentWoPLabel.setText(_strWrongDate1);
                    _trimesterLabel.setText(_strWrongDate2);
                    _countdownDaysLabel.setText(_strWrongDate3);
                }
                break;
        }
    }

    //! "196 days remaining", "1 day remaining", "due date today", "3 days overdue"
    private function countdownText(days as Lang.Number) as Lang.String {
        if (days > 1) {
            return _strCountdown1 + days + _strCountdown2;
        } else if (days == 1) {
            return _strCountdown1 + days + _strCountdown3;
        } else if (days == 0) {
            return _strDueToday;
        } else if (days == -1) {
            return Lang.format(_strOverdueDay, [-days]);
        }
        return Lang.format(_strOverdueDays, [-days]);
    }

    // Update the view
    function onUpdate(dc) as Void {
        refresh();
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
        drawer.drawStatusCircle(dc, center_x, center_y, _trimester, _currentWoP.get(:angle),_currentWoP.get(:tri2angle), _currentWoP.get(:tri3angle));
    }
}
