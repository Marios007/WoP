import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class WoPApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // called when the app settings were changed on the phone
    function onSettingsChanged() as Void {
        if ($.reconcileDates()) {
            // the user set a date in the phone app -> no more demo date on start
            Application.Properties.setValue("dateSet", 1);
        }
        WatchUi.requestUpdate(); // the views recalculate in onUpdate
    }


    // Return the initial view of your application here:
    // the welcome screen of the setup as long as no date has been set, from the due date on
    // the question whether the baby is here, else the main pages (pregnancy or baby mode)
    function getInitialView()  {
        var calc = new WoPcalcDates(); // may already take over a date set in the phone app
        var drawer = new WoPDrawer();
        if (Application.Properties.getValue("dateSet") == 0 && !$.isBorn()) {
            return [new SetupWelcomeView(), new SetupWelcomeDelegate(new SetupFlow(calc, drawer, true))];
        }
        if ($.shouldAskBorn(calc)) {
            return [new BornQuestionView(), new BornQuestionDelegate(new BornFlow(calc, drawer, true, 0))];
        }
        return $.getMainViews(calc, drawer);
    }

    // Return the initial glance view of your widget here
    (:glance)
    function getGlanceView() {
        return [new WoPGlanceView(new WoPcalcDates())];
    }
}

function getApp() as WoPApp {
    return Application.getApp() as WoPApp;
}
