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
        // the empty ring of the pregnancy, it fills up with the date
        new WoPDrawer().drawPregnancyRing(dc, {:trimester => 0, :tri2angle => -18, :tri3angle => -162}, 1.0);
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

//! short arc inside the ring, next to the START button (2 o'clock) on round watches
function drawStartHint(dc as Dc) as Void {
    if (System.getDeviceSettings().screenShape != System.SCREEN_SHAPE_ROUND) {
        return;
    }
    if (dc has :setAntiAlias) {
        dc.setAntiAlias(true);
    }
    var center = dc.getWidth() / 2;
    dc.setPenWidth((center < 130) ? 4 : center / 32);
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawArc(center, center, center * 0.87, Graphics.ARC_COUNTER_CLOCKWISE, 20, 40);
}
