import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;
import Toybox.Application.Storage;
using Toybox.Time;
using Toybox.Time.Gregorian;

//! should the app ask "Is your baby here?" instead of showing the main pages?
//! From the due date on, as long as no birth was entered and not answered "not yet" today.
function shouldAskBorn(calc) as Boolean {
    return Properties.getValue("dateSet") == 1 && !$.isBorn()
        && calc.getDates().get(:countdown) <= 0
        && Storage.getValue("bornAskDay") != $.todayNumber(calc);
}

//! today as a day number, to remember the day of the "not yet" answer
function todayNumber(calc) as Number {
    return calc.getToday().value() / Gregorian.SECONDS_PER_DAY;
}

//! Entering the birth, either from the question at app start
//!   question view -> menu yes / not yet -> date picker -> baby pages
//! or from the settings menu
//!   date picker -> baby pages (or back to the menu when only the date was corrected)
//! The flow holds no delegates (they hold the flow), so there is no reference cycle.
class BornFlow {

    private var _calc;
    private var _drawer;
    private var _question as Boolean;  // true: started from the question view at app start
    private var _pagesBelow as Number; // settings menu: pushed pages below the menu (no ViewLoop)

    function initialize(calc, drawer, question as Boolean, pagesBelow as Number) {
        _calc = calc;
        _drawer = drawer;
        _question = question;
        _pagesBelow = pagesBelow;
    }

    //! the yes / not yet menu above the question view
    //! @param push true when coming from the question view, false when coming back from the picker
    function showAnswers(push as Boolean) as Void {
        var menu = new WatchUi.Menu2({:title=>new $.DrawableMenuTitle(Rez.Strings.glance_baby)});
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.bornYes) as String,
            WatchUi.loadResource(Rez.Strings.bornYesSub) as String, :yes, null));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.bornNotYet) as String,
            WatchUi.loadResource(Rez.Strings.bornNotYetSub) as String, :notYet, null));
        if (push) {
            WatchUi.pushView(menu, new BornAnswerDelegate(self), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.switchToView(menu, new BornAnswerDelegate(self), WatchUi.SLIDE_RIGHT);
        }
    }

    //! @param push true from the settings menu, false when replacing the answer menu
    function showPicker(push as Boolean) as Void {
        if (push) {
            WatchUi.pushView(new DatePicker(:birth), new BirthPickerDelegate(self), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.switchToView(new DatePicker(:birth), new BirthPickerDelegate(self), WatchUi.SLIDE_LEFT);
        }
    }

    //! "not yet": ask again tomorrow, show the pregnancy pages now
    function notYet() as Void {
        Storage.setValue("bornAskDay", $.todayNumber(_calc));
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // the answer menu
        $.restartMainViews(_calc, _drawer, 0);    // replaces the question view
    }

    function cancelPicker() as Void {
        if (_question) {
            showAnswers(false);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }

    //! store the birth date and show the baby pages
    function setBirth(day as Number, month as Number, year as Number) as Void {
        var max = $.daysInMonth(month, year);
        if (day > max) {
            day = max;
        }
        // a date in the future is most likely a typo for today
        var today = _calc.getToday();
        if (Gregorian.moment({:year => year, :month => month, :day => day, :hour => 0}).value() > today.value()) {
            var t = Gregorian.utcInfo(today, Time.FORMAT_SHORT);
            day = t.day;
            month = t.month;
            year = t.year;
        }
        Properties.setValue("birthDay", day);
        Properties.setValue("birthMonth", month);
        Properties.setValue("birthYear", year);
        var wasBorn = $.isBorn();
        Properties.setValue("born", true);

        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // the picker
        if (wasBorn) {
            return; // only the date was corrected -> back in the menu, the pages recalculate on update
        }
        // question view or settings menu and pregnancy pages -> baby pages
        $.restartMainViews(_calc, _drawer, _question ? 0 : 1 + _pagesBelow);
        if ($.babyName() == null) {
            $.askBabyName();
        }
    }
}

//! Shown instead of the main pages from the due date on (see shouldAskBorn).
//! A plain view like the setup welcome view, because of the widget loop.
class BornQuestionView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.BornQuestionLayout(dc));
        (findDrawableById("title") as TextArea).setColor($.BABY_COLOR);
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);
        // the full ring of the pregnancy
        new WoPDrawer().drawPregnancyRing(dc, {:trimester => 3, :angle => -270, :tri2angle => -18, :tri3angle => -162}, 1.0);
        $.drawStartHint(dc);
    }
}

//! START / tap opens the answers
class BornQuestionDelegate extends WatchUi.BehaviorDelegate {

    private var _flow as BornFlow;

    function initialize(flow as BornFlow) {
        BehaviorDelegate.initialize();
        _flow = flow;
    }

    function onSelect() as Boolean {
        _flow.showAnswers(true);
        return true;
    }

    function onTap(clickEvent as ClickEvent) as Boolean {
        return onSelect();
    }
}

//! yes -> date picker, not yet -> pregnancy pages; BACK returns to the question
class BornAnswerDelegate extends WatchUi.Menu2InputDelegate {

    private var _flow as BornFlow;

    function initialize(flow as BornFlow) {
        Menu2InputDelegate.initialize();
        _flow = flow;
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() == :yes) {
            _flow.showPicker(false);
        } else {
            _flow.notYet();
        }
    }
}

class BirthPickerDelegate extends WatchUi.PickerDelegate {

    private var _flow as BornFlow;

    function initialize(flow as BornFlow) {
        PickerDelegate.initialize();
        _flow = flow;
    }

    function onCancel() as Boolean {
        _flow.cancelPicker();
        return true;
    }

    function onAccept(values) as Boolean {
        var date = $.pickedDate(values);
        if (date == null) {
            _flow.cancelPicker();
        } else {
            _flow.setBirth(date[0], date[1], date[2]);
        }
        return true;
    }
}
