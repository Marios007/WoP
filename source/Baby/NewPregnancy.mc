import Toybox.Lang;
import Toybox.WatchUi;
using Toybox.Application.Properties;
using Toybox.Application.Storage;

//! "New pregnancy" from the baby mode menu: asks first, then clears the birth and the
//! name and runs the setup assistant like on the first start.
//! Week counting style and trimester starts are kept.
class NewPregnancyMenu extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title=>new $.DrawableMenuTitle(Rez.Strings.newPregnancy)});
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.newPregnancyYes) as String,
            WatchUi.loadResource(Rez.Strings.newPregnancyYesSub) as String, :yes, null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.newPregnancyCancel) as String,
            null, :cancel, null));
        setFocus(1); // safe default: cancel
    }
}

//! BACK and "cancel" return to the settings menu (default behaviour of Menu2InputDelegate)
class NewPregnancyDelegate extends WatchUi.Menu2InputDelegate {

    private var _calc;
    private var _drawer;
    private var _pagesBelow as Number;

    //! @param pagesBelow pushed pages below the settings menu (no ViewLoop)
    function initialize(calc, drawer, pagesBelow as Number) {
        Menu2InputDelegate.initialize();
        _calc = calc;
        _drawer = drawer;
        _pagesBelow = pagesBelow;
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() != :yes) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        Properties.setValue("born", false);
        Properties.setValue("babyName", "");
        Properties.setValue("dateSet", 0);
        Storage.deleteValue("bornAskDay");
        _calc.setInitialDate(); // demo date until the new due date is set, as after a new install
        // close this menu, the settings menu and the pushed pages, then show the pregnancy pages
        $.restartMainViews(_calc, _drawer, 2 + _pagesBelow);
        new SetupFlow(_calc, _drawer, true).start();
    }
}
