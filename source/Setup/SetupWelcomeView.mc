import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Shown instead of the main pages as long as no date has been set.
//! A plain view (not a menu) on purpose: on watches with a widget loop the first
//! view is shown inside the loop, where UP/DOWN scroll to the next widget.
class SetupWelcomeView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.SetupWelcomeLayout(dc));
        (findDrawableById("title") as TextArea).setColor($.TRI1_COLOR);
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);
        $.drawStartHint(dc);
    }
}

//! START / tap opens the setup
class SetupWelcomeDelegate extends WatchUi.BehaviorDelegate {

    private var _flow as SetupFlow;

    function initialize(flow as SetupFlow) {
        BehaviorDelegate.initialize();
        _flow = flow;
    }

    function onSelect() as Boolean {
        _flow.start();
        return true;
    }

    function onTap(clickEvent as ClickEvent) as Boolean {
        return onSelect();
    }
}

//! short arc next to the START button (2 o'clock) on round watches
function drawStartHint(dc as Dc) as Void {
    if (System.getDeviceSettings().screenShape != System.SCREEN_SHAPE_ROUND) {
        return;
    }
    if (dc has :setAntiAlias) {
        dc.setAntiAlias(true);
    }
    var center = dc.getWidth() / 2;
    var pen = center / 12;
    dc.setPenWidth(pen);
    dc.setColor($.TRI1_COLOR, Graphics.COLOR_TRANSPARENT);
    dc.drawArc(center, center, center - pen / 2 - 1, Graphics.ARC_COUNTER_CLOCKWISE, 20, 40);
}
