import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! baby mode, page 2: birth date, week of pregnancy at the birth and the
//! difference to the due date; ring as on page 1
class BirthView extends WatchUi.View {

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

    //! week of pregnancy at the birth and "3 days late" / "13 days early"; empty if no due date
    //! is known (demo data) or if it does not belong to this birth (an older child entered
    //! later, or the due date of the next pregnancy)
    private function birthLines() as Array<Array> {
        // days after the due date, negative before
        var late = _calc.daysBetween(_calc.getDateOfBirth(), _calc.getBirthDate()) as Number;
        var pregnant = 280 + late;
        if (Properties.getValue("dateSet") != 1 || pregnant < 0 || pregnant > 300) {
            return [] as Array<Array>;
        }
        var week = $.weekTexts({:week => pregnant / 7 + 1, :exactWeek => pregnant / 7, :dayInWeek => pregnant % 7});
        var text;
        if (late == 0) {
            text = str(Rez.Strings.bornOnDue);
        } else if (late > 0) {
            text = Lang.format(str((late == 1) ? Rez.Strings.bornAfterDue1 : Rez.Strings.bornAfterDue), [late]);
        } else {
            text = Lang.format(str((late == -1) ? Rez.Strings.bornBeforeDue1 : Rez.Strings.bornBeforeDue), [-late]);
        }
        return [[week[0] + " " + str(Rez.Strings.weekUnit), $.BABY_COLOR], [text, Graphics.COLOR_WHITE]] as Array<Array>;
    }

    function onUpdate(dc as Dc) as Void {
        var name = $.babyName();
        _drawer.clear(dc);
        _drawer.drawBabyRing(dc, (_calc.getBabyAge() as Dictionary)[:fraction] as Numeric, _sweep.part());
        _drawer.drawLabel(dc, (name != null) ? Lang.format(str(Rez.Strings.bornOnName), [name]) : str(Rez.Strings.bornOn),
            Graphics.COLOR_LT_GRAY);
        var month = WatchUi.loadResource($.monthIds()[Properties.getValue("birthMonth") - 1] as ResourceId) as String;
        _drawer.drawBody(dc, _image as BitmapResource,
            Lang.format(str(Rez.Strings.dateShort), [Properties.getValue("birthDay"), month]),
            Properties.getValue("birthYear").toString(), birthLines(), null);
    }
}
