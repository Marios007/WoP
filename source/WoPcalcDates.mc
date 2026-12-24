using Toybox.System;
using Toybox.Time.Gregorian;
using Toybox.Lang;
using Toybox.Time;
using Toybox.Application.Properties;
using Toybox.Application.Storage;
using Toybox.WatchUi;

//! All date math works on calendar dates: "today" and the due date are both
//! represented as UTC midnight of the respective calendar day, so differences
//! are exact multiples of a day regardless of time zone or DST.
(:glance)
class WoPcalcDates {

    private var _dateOfBirth;
    private var _today;
    private var _weeksDict;
    private const PREGNANCY_DAYS = 280;
    private const MAX_OVERDUE_DAYS = 14; // shown as overdue until 42+0, invalid afterwards
    private const DEMO_DAYS_UNTIL_DUE = 207; // demo date: pregnant already 10 weeks 3 days


    function initialize() {
        initWeekSetting();
        _today = getToday();
        if (Properties.getValue("dateSet") == 0) {
            if (Storage.getValue("syncDue") == null) {
                // very first launch: the user may already have set the date in the phone app
                var due = [Properties.getValue("day"), Properties.getValue("month"), Properties.getValue("year")];
                if ($.sameDate(due, $.DEFAULT_DUE)) {
                    setInitialDate();
                } else {
                    $.setDatesFromDue(due[0], due[1], due[2]);
                    Properties.setValue("dateSet", 1);
                }
            } else if ($.reconcileDates()) {
                // the date was changed in the phone app -> keep it, stop showing the demo date
                Properties.setValue("dateSet", 1);
            } else {
                setInitialDate(); // still the demo date -> keep it rolling until a date is set
            }
        } else {
            $.reconcileDates(); // sync due date and last period after phone settings changed
        }
    }

    //! choose the week counting style once, depending on the watch language:
    //! German counts the started week (6W+3 = 7. SSW), everybody else completed weeks (6W+3 = week 6)
    function initWeekSetting() {
        if (Properties.getValue("weekSettingInit") == 0) {
            if (Properties.getValue("dateSet") == 0) {
                var lang = System.getDeviceSettings().systemLanguage;
                Properties.setValue("weekSetting", (lang == System.LANGUAGE_DEU) ? 1 : 0);
            }
            Properties.setValue("weekSettingInit", 1);
        }
    }

    //set initial (demo) date in 207 days from today after new install
    function setInitialDate(){
        var demoDue = getToday().add(new Time.Duration(DEMO_DAYS_UNTIL_DUE * Gregorian.SECONDS_PER_DAY));
        var demo = Gregorian.utcInfo(demoDue, Time.FORMAT_SHORT);
        $.setDatesFromDue(demo.day, demo.month, demo.year);
    }


    //! due date as UTC midnight of the stored calendar day
    function getDateOfBirth() {
        var options = {
                :year   => Properties.getValue("year"),
                :month  => Properties.getValue("month"),
                :day    => Properties.getValue("day"),
                :hour => 0
            };
            _dateOfBirth = Gregorian.moment(options);
        return _dateOfBirth;
    }

    //! today as UTC midnight of the local calendar day
    function getToday() {
        _today = localDateAsUtcMidnight(Time.now());
        return _today;
    }

    //! convert any moment to UTC midnight of its local calendar day
    function localDateAsUtcMidnight(moment as Time.Moment) as Time.Moment {
        var g = Gregorian.info(moment, Time.FORMAT_SHORT);
        return Gregorian.moment({:year => g.year, :month => g.month, :day => g.day, :hour => 0});
    }

    //! whole days from a to b, both UTC midnight moments
    function daysBetween(a as Time.Moment, b as Time.Moment) as Lang.Number {
        return (b.value() - a.value()) / Gregorian.SECONDS_PER_DAY;
    }

    //! calculate the week of pregnancy, return a dict with all information
    //! :valid      false if the due date is more than 280 days ahead or more than 14 days ago
    //! :countdown  days until the due date, negative when overdue
    //! :wopWeek    started week (1-based, "SSW" numbering) - drives trimester, arc and stats table
    //! :exactWeek  completed weeks
    //! :dayInWeek  day within the current week
    //! :week       the number to display, depending on the weekSetting
    //! :trimester  1-3, 0 if not valid
    //! :angle      today on the ring, :tri2angle / :tri3angle start of the trimesters (90 = top, clockwise)
    function getDates(){
        var countdown = daysBetween(getToday(), getDateOfBirth());
        var daysPregnant = PREGNANCY_DAYS - countdown;
        var valid = daysPregnant >= 0 && daysPregnant <= PREGNANCY_DAYS + MAX_OVERDUE_DAYS;
        if (!valid) {
            daysPregnant = 0;
        }
        var completedWeeks = daysPregnant / 7;
        var dayInWeek = daysPregnant % 7;
        var wopWeek = completedWeeks + 1;
        var week = (Properties.getValue("weekSetting") == 1) ? wopWeek : completedWeeks;
        var trimester = valid ? getTrimester(wopWeek) : 0;
        // the ring grows every day and is full from the due date on, also when overdue
        var angle = 90 - (daysPregnant > PREGNANCY_DAYS ? PREGNANCY_DAYS : daysPregnant) * 360 / PREGNANCY_DAYS;
        // a trimester starts with the beginning of its first week
        var tri2angle = getAngle(Properties.getValue("trimester2start") - 1);
        var tri3angle = getAngle(Properties.getValue("trimester3start") - 1);
        _weeksDict = {
            :valid => valid, :countdown => countdown,
            :week => week, :wopWeek => wopWeek, :exactWeek => completedWeeks, :dayInWeek => dayInWeek, :trimester => trimester,
            :angle => angle, :tri2angle => tri2angle, :tri3angle => tri3angle
        };
        return _weeksDict;
    }

    //! birth date as UTC midnight of the stored calendar day (day clamped to the month length)
    function getBirthDate() as Time.Moment {
        return monthDay(Properties.getValue("birthYear"), Properties.getValue("birthMonth"), Properties.getValue("birthDay"), 0);
    }

    //! the n-th month anniversary of y-m-d as UTC midnight; the day is clamped to the
    //! length of the target month (born on Jan 31 -> Feb 28 is one month)
    private function monthDay(y, m, d, n) as Time.Moment {
        m += n - 1;
        y += m / 12;
        m = m % 12 + 1;
        var max = $.daysInMonth(m, y);
        return Gregorian.moment({:year => y, :month => m, :day => (d > max) ? max : d, :hour => 0});
    }

    //! age of the baby in baby mode
    //! :days       days since the birth (0 on the day of birth and for a date in the future)
    //! :weeks / :weekDays    completed weeks and the days on top
    //! :months / :monthDays  completed calendar months and the days on top
    //! :fraction   share of the current year of life (0..1) for the ring and the glance bar
    function getBabyAge() {
        var y = Properties.getValue("birthYear");
        var m = Properties.getValue("birthMonth");
        var d = Properties.getValue("birthDay");
        var today = getToday();
        var days = daysBetween(monthDay(y, m, d, 0), today);
        var months = 0;
        var monthDays = 0;
        var monthLength = 30;
        if (days > 0) {
            var t = Gregorian.utcInfo(today, Time.FORMAT_SHORT);
            months = (t.year - y) * 12 + t.month - m;
            var last = monthDay(y, m, d, months);
            if (last.value() > today.value()) {
                months--;
                last = monthDay(y, m, d, months);
            }
            monthDays = daysBetween(last, today);
            monthLength = daysBetween(last, monthDay(y, m, d, months + 1));
        } else {
            days = 0;
        }
        return {
            :days => days, :weeks => days / 7, :weekDays => days % 7,
            :months => months, :monthDays => monthDays,
            :fraction => ((months % 12) + monthDays.toFloat() / monthLength) / 12
        };
    }

    // return the trimester according to the started week (SSW numbering);
    // overdue weeks still belong to the 3rd trimester
    function getTrimester(week) {
        if (week < Properties.getValue("trimester2start"))  {return 1; }
        if (week < Properties.getValue("trimester3start"))  {return 2; }
        return 3;
    }

    //! completed weeks -> angle on the ring (40 weeks = 360 degrees)
    function getAngle(week) {
        return 90 - week * 9;
    }
}

//! true after the birth was entered (watch menu, question at the due date or phone app)
(:glance)
function isBorn() as Lang.Boolean {
    return Properties.getValue("born") == true;
}

//! name of the baby (watch menu or phone app, also during the pregnancy), null if not set
(:glance)
function babyName() as Lang.String? {
    var name = Properties.getValue("babyName");
    if (name instanceof Lang.String && name.length() > 0) {
        return name;
    }
    return null;
}

//! the week as large text and small unit, e.g. ["30+4", "weeks"] or ["30+4", "31. SSW"] when the
//! started week is counted; shared by the main page, the setup summary and the glance
//! @param dates :week (displayed week), :exactWeek (completed weeks) and :dayInWeek
(:glance)
function weekTexts(dates as Lang.Dictionary) as Lang.Array<Lang.String> {
    var started = Properties.getValue("weekSetting") == 1;
    return [
        dates.get(:exactWeek) + "+" + dates.get(:dayInWeek),
        started ? Lang.format(WatchUi.loadResource(Rez.Strings.weekUnitStarted) as Lang.String, [dates.get(:week)])
            : WatchUi.loadResource(Rez.Strings.weekUnit) as Lang.String
    ] as Lang.Array<Lang.String>;
}
