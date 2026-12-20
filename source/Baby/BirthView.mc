import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! baby mode, page 2: birth date, week of pregnancy at the birth and the
//! difference to the due date; ring as on page 1
class BirthView extends WatchUi.View {

    private var _calc;
    private var _drawer;
    private var _age;

    function initialize(calc, drawer) {
        View.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.BirthLayout(dc));
    }

    //! set the texts on every show: the birth date may have been corrected in the menu
    function onShow() as Void {
        var name = $.babyName();
        (findDrawableById("textTop") as TextArea).setText((name != null)
            ? Lang.format(WatchUi.loadResource(Rez.Strings.bornOnName) as String, [name])
            : WatchUi.loadResource(Rez.Strings.bornOn) as String);
        (findDrawableById("date") as TextArea).setText($.formatDate(Properties.getValue("birthDay"),
            Properties.getValue("birthMonth"), Properties.getValue("birthYear")));
        var week = findDrawableById("week") as TextArea;
        var due = findDrawableById("due") as TextArea;
        week.setColor($.BABY_COLOR);
        week.setText("");
        due.setText("");
        if (Properties.getValue("dateSet") != 1) {
            return; // no real due date known (demo data) -> only the birth date
        }
        // days after the due date, negative before
        var late = _calc.daysBetween(_calc.getDateOfBirth(), _calc.getBirthDate());
        var pregnant = 280 + late;
        if (pregnant < 0 || pregnant > 300) {
            // the due date does not belong to this birth (e.g. an older child entered
            // later, or the due date of the next pregnancy) -> only the birth date
            return;
        }
        var completed = pregnant / 7;
        var started = (Properties.getValue("weekSetting") == 1);
        week.setText($.weekLine({:week => started ? completed + 1 : completed,
            :exactWeek => completed, :dayInWeek => pregnant % 7},
            WatchUi.loadResource(Rez.Strings.weekFormat) as String));
        var text;
        if (late == 0) {
            text = WatchUi.loadResource(Rez.Strings.bornOnDue) as String;
        } else if (late == 1) {
            text = WatchUi.loadResource(Rez.Strings.bornAfterDue1) as String;
        } else if (late > 1) {
            text = Lang.format(WatchUi.loadResource(Rez.Strings.bornAfterDue) as String, [late]);
        } else if (late == -1) {
            text = WatchUi.loadResource(Rez.Strings.bornBeforeDue1) as String;
        } else {
            text = Lang.format(WatchUi.loadResource(Rez.Strings.bornBeforeDue) as String, [-late]);
        }
        due.setText(text);
    }

    function onUpdate(dc as Dc) as Void {
        _age = _calc.getBabyAge();
        View.onUpdate(dc);
        _drawer.drawBabyCircle(dc, dc.getWidth() / 2, dc.getHeight() / 2, _age.get(:fraction));
    }
}
