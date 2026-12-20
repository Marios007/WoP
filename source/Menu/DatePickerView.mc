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
//! Chinese year - month - day, all other languages day - month - year
//! @return indexes of [day, month, year] in the picker pattern
function dateColumns() as Array<Number> {
    var lang = System.getDeviceSettings().systemLanguage;
    if (lang == System.LANGUAGE_ENG) {
        return [2, 0, 4];
    }
    if (lang == System.LANGUAGE_CHS) {
        return [4, 2, 0];
    }
    return [0, 2, 4];
}

class DatePicker extends WatchUi.Picker {

    //! Constructor
    //! @param mode :dueDate to pick the due date, :lmp to pick the last period,
    //!             :birth to pick the day the baby was born
    public function initialize(mode as Symbol) {
        var titleText = (mode == :lmp) ? $.Rez.Strings.lmpPickerTitle : $.Rez.Strings.datePickerTitle;
        // year range relative to today: a pregnancy spans at most ~10 months,
        // so the last period lies in this or last year, the due date in last (overdue),
        // this or next year; the birth lies in the past (up to 5 years, also for an older child)
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var thisYear = now.year;
        var yearStart = thisYear - 1;
        var yearStop = (mode == :dueDate) ? thisYear + 1 : thisYear;
        var title = new WatchUi.Text({:text=>titleText, :locX=>WatchUi.LAYOUT_HALIGN_CENTER,
            :locY=>WatchUi.LAYOUT_VALIGN_BOTTOM,:font=>Graphics.FONT_SYSTEM_TINY, :color=>Graphics.COLOR_WHITE});
        var separator = new WatchUi.Text({:text=>$.Rez.Strings.dateSeparator, :locX=>WatchUi.LAYOUT_HALIGN_CENTER,
            :locY=>WatchUi.LAYOUT_VALIGN_CENTER, :color=>Graphics.COLOR_WHITE});

        //preselect the currently stored date
        var day; var month; var year;
        if (mode == :birth) {
            titleText = $.Rez.Strings.birthDate;
            yearStart = thisYear - 5;
            if ($.isBorn()) {
                day = Properties.getValue("birthDay");
                month = Properties.getValue("birthMonth");
                year = Properties.getValue("birthYear");
            } else {
                // not entered yet: most likely today
                day = now.day;
                month = now.month;
                year = thisYear;
            }
        } else if (mode == :lmp) {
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
        var columns = $.dateColumns();
        var pattern = [separator, separator, separator, separator, separator];
        var defaults = [0, 0, 0, 0, 0];
        pattern[columns[0]] = dayFactory;
        pattern[columns[1]] = monthFactory;
        pattern[columns[2]] = yearFactory;
        defaults[columns[0]] = day - 1;
        defaults[columns[1]] = month - 1;
        defaults[columns[2]] = yearIndex;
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
