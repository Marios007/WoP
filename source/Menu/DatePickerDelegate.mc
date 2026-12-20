
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.WatchUi;


//! Responds to a date picker selection or cancellation
class DatePickerDelegate extends WatchUi.PickerDelegate {

    private var _mode as Symbol;
    private var _flow as SetupFlow?;

    //! Constructor
    //! @param mode :dueDate if the picked date is the due date, :lmp if it is the last period
    //! @param flow the running setup, null if opened from the settings menu
    public function initialize(mode as Symbol, flow as SetupFlow?) {
        PickerDelegate.initialize();
        _mode = mode;
        _flow = flow;
    }

    //! Handle a cancel event from the picker
    //! @return true if handled, false otherwise
    public function onCancel() as Boolean {
        var flow = _flow;
        if (flow != null) {
            flow.showStart();
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
        return true;
    }

    //! Handle a confirm event from the picker
    //! @param values The values chosen in the picker, column order see dateColumns()
    //! @return true if handled, false otherwise
    public function onAccept(values) as Boolean {
        var date = $.pickedDate(values);
        if (date != null) {
            if (_mode == :lmp) {
                $.setDatesFromLmp(date[0], date[1], date[2]);
            } else {
                $.setDatesFromDue(date[0], date[1], date[2]);
            }
            Properties.setValue("dateSet", 1);
        }
        var flow = _flow;
        if (flow != null) {
            flow.showWeekSetting(WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
        return true;
    }
}

//! the date chosen in a DatePicker
//! @param values day, month resource id and year with separators, column order see dateColumns()
//! @return [day, month, year], null if a value is missing
function pickedDate(values as Array) as Array? {
    var columns = $.dateColumns();
    var month = $.monthIds().indexOf(values[columns[1]]) + 1; // 0 if not found
    var day = values[columns[0]];
    var year = values[columns[2]];
    if (month > 0 && day != null && year != null) {
        return [day, month, year];
    }
    return null;
}
