import Toybox.Graphics;

class WoPDrawer {

    private var thickness = 2;

    function initialize() {
        }

    // drawing the grey arc and the status of pregnancy as arc
    function drawStatusCircle(dc,center_x,center_y, trimester, angle, tri2angle, tri3angle) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true); // smooth arc edges
        }
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        var radius;
        if (center_x < center_y) {
            radius = center_x-3;
        } 
        else {
            radius = center_y-3;
        }

        //draw 1 gray arcs
        dc.setPenWidth(((dc.getWidth()/32)).toNumber());
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 0, 360);
        // draw week on arc 
        dc.setPenWidth(((dc.getWidth()/25)).toNumber());
        switch (trimester) {
            case 1:
                dc.setColor($.TRI1_COLOR, Graphics.COLOR_BLACK);
                dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 90, angle);
                break;
            case 2:
                dc.setColor($.TRI1_COLOR, Graphics.COLOR_BLACK);
                dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 90, tri2angle);
                dc.setColor($.TRI2_COLOR, Graphics.COLOR_BLACK);
                dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, tri2angle + thickness, angle);
                break;
            case 3:
                dc.setColor($.TRI1_COLOR, Graphics.COLOR_BLACK);
                dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 90, tri2angle);
                dc.setColor($.TRI2_COLOR, Graphics.COLOR_BLACK);
                dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, tri2angle + thickness, tri3angle + thickness);
                dc.setColor($.TRI3_COLOR, Graphics.COLOR_BLACK);
                dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, tri3angle + thickness, angle);
                break;
            case 0:
                break;
        }


        // draw 3 black rectangle to seperate grey arc
        dc.setPenWidth(((dc.getWidth()/15)).toNumber());
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 92, 88);
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, tri2angle + thickness, tri2angle - thickness);
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, tri3angle + thickness, tri3angle - thickness);
        // draw white arc for current week on the circle (not for an invalid date)
        if (trimester == 0) {
            return;
        }
        drawMarker(dc, center_x, center_y, radius, angle);
    }

    //! baby mode: the current year of life as a ring of 12 months, filled up to today
    //! @param fraction share of the year of life (0..1)
    function drawBabyCircle(dc, center_x, center_y, fraction) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var radius = ((center_x < center_y) ? center_x : center_y) - 3;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.setPenWidth(((dc.getWidth()/32)).toNumber());
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 0, 360);
        var angle = 90 - (fraction * 360).toNumber();
        if (angle < 89) {
            dc.setColor($.BABY_COLOR, Graphics.COLOR_BLACK);
            dc.setPenWidth(((dc.getWidth()/25)).toNumber());
            dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 90, angle);
        }
        // gaps between the months, a wider one at the birthday
        dc.setPenWidth(((dc.getWidth()/15)).toNumber());
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, 92, 88);
        for (var a = 60; a > -270; a -= 30) {
            dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, a + 1, a - 1);
        }
        drawMarker(dc, center_x, center_y, radius, angle);
    }

    //! white mark at the current position on the ring
    private function drawMarker(dc, center_x, center_y, radius, angle) as Void {
        dc.setPenWidth(((dc.getWidth()/15)).toNumber());
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, angle+2, angle-2);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, angle+3, angle+2);
        dc.drawArc(center_x, center_y, radius, Graphics.ARC_CLOCKWISE, angle-2, angle-3);
    }
}
