
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;


//! Stores the number chosen in a NumberPicker in the given property
class NumberPickerDelegate extends WatchUi.PickerDelegate {

    private var _key as String;

    //! Constructor
    //! @param key property that receives the picked value
    public function initialize(key as String) {
        PickerDelegate.initialize();
        _key = key;
    }

    //! Handle a cancel event from the picker
    //! @return true if handled, false otherwise
    public function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    //! Handle a confirm event from the picker
    //! @param values The values chosen in the picker
    //! @return true if handled, false otherwise
    public function onAccept(values) as Boolean {
        if (values[0] != null) {
            Properties.setValue(_key, values[0]);
        }
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

}
