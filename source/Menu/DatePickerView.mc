//! Picker that allows the user to choose a date
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Application.Properties;
import Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;

//! month names as string resource ids, index 0 = January
//! (shared by DatePicker and DatePickerDelegate)
function monthIds() as Array {
    return [Rez.Strings.month01, Rez.Strings.month02, Rez.Strings.month03,
            Rez.Strings.month04, Rez.Strings.month05, Rez.Strings.month06,
            Rez.Strings.month07, Rez.Strings.month08, Rez.Strings.month09,
            Rez.Strings.month10, Rez.Strings.month11, Rez.Strings.month12];
}

//! order of the date picker columns: English month - day - year (US order),
//! all other languages day - month - year
function isMonthFirst() as Boolean {
    return System.getDeviceSettings().systemLanguage == System.LANGUAGE_ENG;
}

class DatePicker extends WatchUi.Picker {

    //! Constructor
    //! @param mode :dueDate to pick the date of birth, :lmp to pick the last period
    public function initialize(mode as Symbol) {
        var titleText = (mode == :lmp) ? $.Rez.Strings.lmpPickerTitle : $.Rez.Strings.datePickerTitle;
        // year range relative to today: a pregnancy spans at most ~10 months,
        // so the last period lies in this or last year, the due date in last (overdue),
        // this or next year
        var thisYear = Gregorian.info(Time.now(), Time.FORMAT_SHORT).year;
        var yearStart = thisYear - 1;
        var yearStop = (mode == :lmp) ? thisYear : thisYear + 1;
        var title = new WatchUi.Text({:text=>titleText, :locX=>WatchUi.LAYOUT_HALIGN_CENTER,
            :locY=>WatchUi.LAYOUT_VALIGN_BOTTOM,:font=>Graphics.FONT_SYSTEM_TINY, :color=>Graphics.COLOR_WHITE});
        var separator = new WatchUi.Text({:text=>$.Rez.Strings.dateSeparator, :locX=>WatchUi.LAYOUT_HALIGN_CENTER,
            :locY=>WatchUi.LAYOUT_VALIGN_CENTER, :color=>Graphics.COLOR_WHITE});

        //preselect the currently stored date
        var day; var month; var year;
        if (mode == :lmp) {
            day = Properties.getValue("lmpDay");
            month = Properties.getValue("lmpMonth");
            year = Properties.getValue("lmpYear");
        } else {
            day = Properties.getValue("day");
            month = Properties.getValue("month");
            year = Properties.getValue("year");
        }
        var yearIndex = year - yearStart;
        if (yearIndex < 0) { yearIndex = 0; }
        if (yearIndex > yearStop - yearStart) { yearIndex = yearStop - yearStart; }

        var monthFactory = new $.WordFactory($.monthIds(), {:font=>Graphics.FONT_SYSTEM_TINY});
        var dayFactory = new $.NumberFactory(1, 31, 1, {:font=>Graphics.FONT_NUMBER_MEDIUM});
        var yearFactory = new $.NumberFactory(yearStart, yearStop, 1, {:font=>Graphics.FONT_SYSTEM_TINY});
        var pattern;
        var defaults;
        if ($.isMonthFirst()) {
            pattern = [monthFactory, separator, dayFactory, separator, yearFactory];
            defaults = [month - 1, 0, day - 1, 0, yearIndex];
        } else {
            pattern = [dayFactory, separator, monthFactory, separator, yearFactory];
            defaults = [day - 1, 0, month - 1, 0, yearIndex];
        }
        Picker.initialize({:title=>title, :pattern=>pattern, :defaults=>defaults});
    }

    //! Update the view
    //! @param dc Device Context
    public function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Picker.onUpdate(dc);
    }
}
