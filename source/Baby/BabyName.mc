import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;

//! longest name that still fits the top line of the baby page
const MAX_NAME_LENGTH = 20;

//! edit the name on the watch: text picker where the watch has one, otherwise a
//! hint to enter the name in the Connect IQ app on the phone
//! @param replace true: replace the current view (name question), false: push (settings menu)
function editBabyName(replace as Boolean) as Void {
    if (WatchUi has :TextPicker) {
        var name = $.babyName();
        var picker = new WatchUi.TextPicker((name != null) ? name : "");
        // the text picker closes itself after the input
        if (replace) {
            WatchUi.switchToView(picker, new BabyNameDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(picker, new BabyNameDelegate(), WatchUi.SLIDE_LEFT);
        }
        return;
    }
    var view = new $.SimpleTextView(WatchUi.loadResource(Rez.Strings.nameInApp) as String);
    if (replace) {
        WatchUi.switchToView(view, new $.SimpleTextDelegate(1), WatchUi.SLIDE_LEFT);
    } else {
        WatchUi.pushView(view, new $.SimpleTextDelegate(1), WatchUi.SLIDE_LEFT);
    }
}

//! after the birth was entered: offer to enter the name now, or later on the watch or
//! in the Connect IQ app (pushed on top of the freshly built baby pages)
function askBabyName() as Void {
    var menu = new WatchUi.Menu2({:title=>new $.DrawableMenuTitle(Rez.Strings.nameTitle)});
    menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.nameEnter) as String,
        WatchUi.loadResource(Rez.Strings.nameEnterSub) as String, :enter, null));
    menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.nameLater) as String,
        WatchUi.loadResource(Rez.Strings.nameLaterSub) as String, :later, null));
    WatchUi.pushView(menu, new NameQuestionDelegate(), WatchUi.SLIDE_LEFT);
}

class NameQuestionDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        if (item.getId() == :enter) {
            $.editBabyName(true);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

//! stores the entered name; an empty input removes the name
class BabyNameDelegate extends WatchUi.TextPickerDelegate {

    function initialize() {
        TextPickerDelegate.initialize();
    }

    function onTextEntered(text as String, changed as Boolean) as Boolean {
        if (text.length() > MAX_NAME_LENGTH) {
            text = text.substring(0, MAX_NAME_LENGTH) as String;
        }
        Properties.setValue("babyName", text);
        WatchUi.requestUpdate();
        return true;
    }

    function onCancel() as Boolean {
        return true;
    }
}
