import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! Settings menu; the items are created once, onShow only refreshes the sub labels
class MenuSettingsView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title=>new $.DrawableMenuTitle(Rez.Strings.menu_name)});
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.set_birthday), null, "birthday", null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.set_lmp), null, "lmp", null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.wop_Settings), null, "settings", null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.trimester2_settings), null, "triSetting2", null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.trimester3_settings), null, "triSetting3", null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.setupRestart), null, "setup", null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.info), null, "info", null));
        updateSubLabels();
    }

    function onShow() as Void {
        updateSubLabels();
    }

    //! show the current values below the menu entries
    private function updateSubLabels() as Void {
        setSubLabel("birthday", $.formatDate(Properties.getValue("day"), Properties.getValue("month"), Properties.getValue("year")));
        setSubLabel("lmp", $.formatDate(Properties.getValue("lmpDay"), Properties.getValue("lmpMonth"), Properties.getValue("lmpYear")));
        var weekText = (Properties.getValue("weekSetting") == 1) ? Rez.Strings.SettingsArea0 : Rez.Strings.SettingsArea1;
        setSubLabel("settings", WatchUi.loadResource(weekText) as String);
        var week = WatchUi.loadResource(Rez.Strings.weekLabel) as String;
        setSubLabel("triSetting2", week + " " + Properties.getValue("trimester2start"));
        setSubLabel("triSetting3", week + " " + Properties.getValue("trimester3start"));
    }

    private function setSubLabel(id as String, text as String) as Void {
        var index = findItemById(id);
        if (index >= 0) {
            var item = getItem(index) as MenuItem;
            item.setSubLabel(text);
            updateItem(item, index);
        }
    }
}

//! This is the menu input delegate for the main menu of the application
class Menu2Delegate extends WatchUi.Menu2InputDelegate {

    private var _calc;
    private var _drawer;

    //! Constructor
    //! @param calc, drawer shared with the main pages, needed by the setup summary
    public function initialize(calc, drawer) {
        Menu2InputDelegate.initialize();
        _calc = calc;
        _drawer = drawer;
    }

    //! Handle an item being selected
    //! @param item The selected menu item
    public function onSelect(item as MenuItem) as Void {
        var id = item.getId() as String;
        if (id.equals("birthday")) {
            WatchUi.pushView(new DatePicker(:dueDate), new DatePickerDelegate(:dueDate, null), WatchUi.SLIDE_LEFT );
        }
        else if (id.equals("lmp")) {
            WatchUi.pushView(new DatePicker(:lmp), new DatePickerDelegate(:lmp, null), WatchUi.SLIDE_LEFT );
        }
        else if (id.equals("settings")) {
            $.pushWeekMenu();
        }
        else if (id.equals("setup")) {
            new SetupFlow(_calc, _drawer, false).start();
        }
        else if (id.equals("triSetting2")) {
            WatchUi.pushView(new NumberPicker("trimester2start", 12, 14, Rez.Strings.trimester2_settings),
                new NumberPickerDelegate("trimester2start"), WatchUi.SLIDE_LEFT );
        }
        else if (id.equals("triSetting3")) {
            WatchUi.pushView(new NumberPicker("trimester3start", 26, 29, Rez.Strings.trimester3_settings),
                new NumberPickerDelegate("trimester3start"), WatchUi.SLIDE_LEFT );
        }
        else if (id.equals("info")) {
            WatchUi.pushView(new AboutView(), new AboutDelegate(), WatchUi.SLIDE_LEFT );
        }
    }

    //! Handle the back key being pressed
    public function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
