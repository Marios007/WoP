import Toybox.Lang;
import Toybox.WatchUi;

//! Step-by-step setup on the watch:
//!   start menu (due date / last period / later) -> date picker -> week counting -> summary
//! The first step is pushed onto the view stack, every further step replaces the
//! current one (switchToView), so BACK always leads to the previous step.
//! The flow holds no delegates (they hold the flow), so there is no reference cycle.
class SetupFlow {

    private var _calc;
    private var _drawer;
    private var _firstRun as Boolean;       // true: shown instead of the main pages (no date set yet)
    private var _mode as Symbol = :dueDate; // :dueDate or :lmp, chosen in the start menu

    function initialize(calc, drawer, firstRun as Boolean) {
        _calc = calc;
        _drawer = drawer;
        _firstRun = firstRun;
    }

    //! push the first step (from the welcome screen or the settings menu)
    function start() as Void {
        WatchUi.pushView(new SetupStartMenu(_firstRun, 0), new SetupStartDelegate(self), WatchUi.SLIDE_LEFT);
    }

    //! back from the date picker to the start menu
    function showStart() as Void {
        WatchUi.switchToView(new SetupStartMenu(_firstRun, (_mode == :lmp) ? 1 : 0),
            new SetupStartDelegate(self), WatchUi.SLIDE_RIGHT);
    }

    //! @param mode :dueDate or :lmp, null keeps the last choice (when going back)
    function showDatePicker(mode as Symbol?, transition as SlideType) as Void {
        if (mode != null) {
            _mode = mode;
        }
        WatchUi.switchToView(new DatePicker(_mode), new DatePickerDelegate(_mode, self), transition);
    }

    function showWeekSetting(transition as SlideType) as Void {
        WatchUi.switchToView($.createWeekMenu(), new WeekMenuDelegate(self), transition);
    }

    function showSummary() as Void {
        WatchUi.switchToView(new SetupDoneView(_calc, _drawer), new SetupDoneDelegate(self), WatchUi.SLIDE_LEFT);
    }

    //! leave the setup: on the first run the welcome screen below is replaced by
    //! the main pages, otherwise the settings menu below is closed as well
    function finish() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        if (_firstRun) {
            var views = $.getMainViews(_calc, _drawer);
            WatchUi.switchToView(views[0] as View, views[1] as BehaviorDelegate, WatchUi.SLIDE_IMMEDIATE);
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }
}

//! first setup step: which date does the user know?
class SetupStartMenu extends WatchUi.Menu2 {

    //! @param firstRun offer "later" (keep the demo date) only on the first run
    //! @param focus index of the item to focus
    function initialize(firstRun as Boolean, focus as Number) {
        Menu2.initialize({:title=>new $.DrawableMenuTitle(Rez.Strings.setupTitle)});
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.group1Title) as String,
            WatchUi.loadResource(Rez.Strings.setupDueSub) as String, :dueDate, null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.group3Title) as String,
            WatchUi.loadResource(Rez.Strings.setupLmpSub) as String, :lmp, null));
        if (firstRun) {
            addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.setupLater) as String,
                WatchUi.loadResource(Rez.Strings.setupLaterSub) as String, :later, null));
        }
        setFocus(focus);
    }
}

//! BACK closes the setup (default behaviour of Menu2InputDelegate)
class SetupStartDelegate extends WatchUi.Menu2InputDelegate {

    private var _flow as SetupFlow;

    function initialize(flow as SetupFlow) {
        Menu2InputDelegate.initialize();
        _flow = flow;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :later) {
            _flow.finish(); // keep the demo date, the setup is offered again on the next start
        } else {
            _flow.showDatePicker(id as Symbol, WatchUi.SLIDE_LEFT);
        }
    }
}
