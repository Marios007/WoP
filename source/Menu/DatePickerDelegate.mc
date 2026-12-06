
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
    //! @param values The values chosen in the picker: [month resource id, separator, day, separator, year]
    //!               in English, [day, separator, month resource id, separator, year] otherwise
    //! @return true if handled, false otherwise
    public function onAccept(values) as Boolean {
        var monthFirst = $.isMonthFirst();
        var month = $.monthIds().indexOf(values[monthFirst ? 0 : 2]) + 1; // 0 if not found
        var day = values[monthFirst ? 2 : 0];
        var year = values[4];
        if (month > 0 && day != null && year != null) {
            if (_mode == :lmp) {
                $.setDatesFromLmp(day, month, year);
            } else {
                $.setDatesFromDue(day, month, year);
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
