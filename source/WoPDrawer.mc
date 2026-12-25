import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

//! Draws the parts all pages share, in the design of the Pregnancy watch face:
//! the ring at the edge (40 weeks in the trimester colors or the year of life), a small gray
//! label at the top, the block with illustration and large number, and the lines below it.
//! All sizes are relative to the screen; texts fall back to smaller fonts and to a second line.
class WoPDrawer {

    private const GAP = 2; // half of a gap between two parts of the ring, in degrees
    private var _dim as Array<Number>;

    //! fonts for the lines below the block, largest first
    const LINE_FONTS = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<FontDefinition>;
    private const BIG_FONTS = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<FontDefinition>;
    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    private const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    function initialize() {
        _dim = $.dimColors();
    }

    // ---------------------------------------------------------------- ring

    private function max(a as Number, b as Number) as Number {
        return (a > b) ? a : b;
    }

    private function ringWidth(dc as Dc) as Number {
        return max(dc.getWidth() / 34, 4);
    }

    //! the black gaps are wider than the ring, so they cut through it cleanly
    private function cutWidth(dc as Dc) as Number {
        return max(dc.getWidth() / 22, 6);
    }

    //! radius of the white dot for today; it runs flush along the edge of the screen
    private function dotRadius(dc as Dc) as Number {
        return max(dc.getWidth() / 48, 4);
    }

    private function radius(dc as Dc) as Number {
        var w = dc.getWidth();
        var h = dc.getHeight();
        return ((w < h) ? w : h) / 2 - dotRadius(dc) - 1;
    }

    //! arc from angle a clockwise to angle b (90 = top); empty if there is nothing to draw
    private function arc(dc as Dc, a as Number, b as Number, color as Number) as Void {
        if (a > b) {
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(dc.getWidth() / 2, dc.getHeight() / 2, radius(dc), Graphics.ARC_CLOCKWISE, a, b);
        }
    }

    //! the three trimesters: bright up to today, dark for the time to come, a white dot for today
    //! @param dates see WoPcalcDates.getDates; an invalid date shows the dark ring without the dot
    //! @param part share of the way from the top to today, see Sweep
    function drawPregnancyRing(dc as Dc, dates as Dictionary, part as Float) as Void {
        var valid = (dates[:trimester] as Number) != 0;
        var angle = valid ? sweepAngle(dates[:angle] as Number, part) : 90;
        var borders = [90, dates[:tri2angle] as Number, dates[:tri3angle] as Number, -270] as Array<Number>;
        var colors = [$.TRI1_COLOR, $.TRI2_COLOR, $.TRI3_COLOR] as Array<Number>;
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setPenWidth(ringWidth(dc));
        for (var i = 0; i < 3; i++) {
            var from = borders[i];
            var to = borders[i + 1];
            var now = (angle > from) ? from : ((angle < to) ? to : angle);
            arc(dc, now, to, _dim[i]);
            arc(dc, from, now, colors[i]);
        }
        dc.setPenWidth(cutWidth(dc));
        for (var i = 0; i < 3; i++) {
            arc(dc, borders[i] + GAP, borders[i] - GAP, Graphics.COLOR_BLACK);
        }
        if (valid) {
            drawDot(dc, angle);
        }
    }

    //! baby mode: the current year of life in 12 months, bright up to today
    //! @param fraction share of the year of life (0..1)
    function drawBabyRing(dc as Dc, fraction as Numeric, part as Float) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var angle = sweepAngle(90 - (fraction * 360).toNumber(), part);
        dc.setPenWidth(ringWidth(dc));
        arc(dc, angle, -270, _dim[3]);
        arc(dc, 90, angle, $.BABY_COLOR);
        dc.setPenWidth(cutWidth(dc));
        for (var a = 90; a > -270; a -= 30) {
            var gap = (a == 90) ? GAP : 1;
            arc(dc, a + gap, a - gap, Graphics.COLOR_BLACK);
        }
        drawDot(dc, angle);
    }

    private function sweepAngle(angle as Number, part as Float) as Number {
        return 90 - ((90 - angle) * part).toNumber();
    }

    //! white dot with a black edge at the current position on the ring
    private function drawDot(dc as Dc, angle as Number) as Void {
        var rad = Math.toRadians(angle);
        var x = (dc.getWidth() / 2 + radius(dc) * Math.cos(rad) + 0.5).toNumber();
        var y = (dc.getHeight() / 2 - radius(dc) * Math.sin(rad) + 0.5).toNumber();
        var dot = dotRadius(dc);
        dc.setPenWidth(1);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, dot + max(dot / 2, 2));
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, dot);
    }

    // ---------------------------------------------------------------- texts

    function clear(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
    }

    //! width of the free space inside the ring at the distance dy from the center
    private function innerWidth(dc as Dc, dy as Numeric) as Number {
        var r = radius(dc) - dotRadius(dc) - max(dc.getWidth() / 120, 2);
        return (dy < r) ? (2 * Math.sqrt(r * r - dy * dy)).toNumber() : 0;
    }

    //! free width for a line of text whose center is at y
    private function lineRoom(dc as Dc, y as Numeric, font as FontDefinition) as Number {
        return innerWidth(dc, (y - dc.getHeight() / 2).abs() + Graphics.getFontAscent(font) * 0.36);
    }

    private function lineHeight(dc as Dc) as Number {
        return (dc.getFontHeight(Graphics.FONT_XTINY) * 0.9).toNumber();
    }

    //! text centered at y, shortened with "..." if it does not fit into the ring
    private function drawCut(dc as Dc, y as Numeric, text as String, font as FontDefinition) as Void {
        var room = lineRoom(dc, y, font);
        if (dc.getTextWidthInPixels(text, font) > room) {
            while (text.length() > 2 && dc.getTextWidthInPixels(text + "...", font) > room) {
                text = text.substring(0, text.length() - 1) as String;
            }
            text += "...";
        }
        dc.drawText(dc.getWidth() / 2, y, font, text, CENTER);
    }

    //! break a text at the space or hyphen that fits best into two lines at y1 and y2
    //! @return [first line, second line, true if both fit], null without one
    private function split(dc as Dc, text as String, y1 as Numeric, y2 as Numeric) as Array? {
        var font = Graphics.FONT_XTINY;
        var room1 = lineRoom(dc, y1, font);
        var room2 = lineRoom(dc, y2, font);
        var best = null;
        var bestOver = 0;
        for (var i = 1; i < text.length() - 1; i++) {
            var c = text.substring(i, i + 1) as String;
            if (!c.equals(" ") && !c.equals("-")) {
                continue;
            }
            var a = text.substring(0, c.equals("-") ? i + 1 : i) as String;
            var b = text.substring(i + 1, text.length()) as String;
            var over1 = dc.getTextWidthInPixels(a, font) - room1;
            var over2 = dc.getTextWidthInPixels(b, font) - room2;
            var over = max(over1, over2);
            if (best == null || over < bestOver) {
                best = [a, b, over <= 0];
                bestOver = over;
            }
        }
        return best;
    }

    //! small text at the top; a long one takes two lines and moves down until it fits
    //! @return y of the lower edge
    function drawLabel(dc as Dc, text as String, color as Number) as Number {
        var h = dc.getHeight();
        var font = Graphics.FONT_XTINY;
        var lh = lineHeight(dc);
        var y = h * 0.14;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (dc.getTextWidthInPixels(text, font) > lineRoom(dc, y, font)) {
            var lines = null;
            for (var p = 0.125; p < 0.175; p += 0.01) {
                y = h * p;
                lines = split(dc, text, y, y + lh);
                if (lines == null || lines[2] as Boolean) {
                    break;
                }
            }
            if (lines != null) {
                drawCut(dc, y, lines[0] as String, font);
                y += lh;
                text = lines[1] as String;
            } else {
                y = h * 0.16;
            }
        }
        drawCut(dc, y, text, font);
        return (y + lh / 2 + h * 0.01).toNumber();
    }

    //! centered line in the largest font that fits, else in two small lines
    //! @return number of lines
    function drawLine(dc as Dc, y as Numeric, text as String, color as Number, fonts as Array<FontDefinition>) as Number {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var maxHeight = dc.getHeight() * 0.135;
        for (var i = 0; i < fonts.size(); i++) {
            var last = i == fonts.size() - 1;
            if ((last || dc.getFontHeight(fonts[i]) <= maxHeight)
                    && dc.getTextWidthInPixels(text, fonts[i]) <= lineRoom(dc, y, fonts[i])) {
                dc.drawText(dc.getWidth() / 2, y, fonts[i], text, CENTER);
                return 1;
            }
        }
        var lh = lineHeight(dc);
        var lines = split(dc, text, y - lh / 2, y + lh / 2);
        if (lines == null) {
            drawCut(dc, y, text, Graphics.FONT_XTINY);
            return 1;
        }
        drawCut(dc, y - lh / 2, lines[0] as String, Graphics.FONT_XTINY);
        drawCut(dc, y + lh / 2, lines[1] as String, Graphics.FONT_XTINY);
        return 2;
    }

    // ---------------------------------------------------------------- number, block and fields

    private function bigFont(dc as Dc, text as String, room as Number) as FontDefinition {
        for (var i = 0; i < BIG_FONTS.size() - 1; i++) {
            if (dc.getTextWidthInPixels(text, BIG_FONTS[i]) <= room && dc.getFontHeight(BIG_FONTS[i]) <= dc.getHeight() * 0.22) {
                return BIG_FONTS[i];
            }
        }
        return Graphics.FONT_XTINY;
    }

    //! large white text with a small gray unit behind it, on the same baseline
    private function drawBigAt(dc as Dc, x as Number, y as Numeric, font as FontDefinition, big as String, unit as String) as Void {
        var small = Graphics.FONT_XTINY;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, big, LEFT);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + dc.getTextWidthInPixels(big, font) + dc.getWidth() / 45,
            y + (Graphics.getFontAscent(font) - Graphics.getFontAscent(small)) * 0.36, small, unit, LEFT);
    }

    //! the same, centered on the screen
    function drawBig(dc as Dc, y as Numeric, big as String, unit as String) as Void {
        var unitW = dc.getTextWidthInPixels(unit, Graphics.FONT_XTINY) + dc.getWidth() / 45;
        var font = bigFont(dc, big, lineRoom(dc, y, Graphics.FONT_SMALL) - unitW);
        var x = (dc.getWidth() - dc.getTextWidthInPixels(big, font) - unitW) / 2;
        drawBigAt(dc, x, y, font, big, unit);
    }

    //! The main part of a page: the illustration on the left, next to it the large text with its unit
    //! and the first of the lines that is short enough. The other lines follow below, the last row
    //! shows the date, or the third line if none fits next to the illustration (and it is not too long).
    //! @param lines [text, color] each, empty texts are left out
    function drawBody(dc as Dc, image as BitmapResource, big as String, unit as String, lines as Array<Array>, date as String?) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var small = Graphics.FONT_XTINY;
        var y = h * 0.45;
        var gap = w / 24;
        var room = innerWidth(dc, h * 0.15) - w / 60 - image.getWidth() - gap;

        var side = null;
        var rest = [] as Array<Array>;
        for (var i = 0; i < lines.size(); i++) {
            var text = lines[i][0] as String;
            if (text.equals("")) {
                continue;
            }
            if (side == null && dc.getTextWidthInPixels(text, small) <= room) {
                side = lines[i];
            } else {
                rest.add(lines[i]);
            }
        }

        var unitW = unit.equals("") ? 0 : dc.getTextWidthInPixels(unit, small) + w / 45;
        var font = bigFont(dc, big, room - unitW);
        var textW = dc.getTextWidthInPixels(big, font) + unitW;
        if (side != null) {
            textW = max(textW, dc.getTextWidthInPixels(side[0] as String, small));
        }
        var x = (w - image.getWidth() - gap - textW) / 2;
        dc.drawBitmap(x, y - image.getHeight() / 2, image);
        x += image.getWidth() + gap;

        // both lines are centered vertically by the height of their capitals
        var cap1 = Graphics.getFontAscent(font) * 0.72;
        var cap2 = Graphics.getFontAscent(small) * 0.72;
        var total = (side == null) ? cap1 : cap1 + cap2 * 1.9;
        drawBigAt(dc, x, y - total / 2 + cap1 / 2, font, big, unit);
        if (side != null) {
            dc.setColor(side[1] as Number, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y + total / 2 - cap2 / 2, small, side[0] as String, LEFT);
        }

        if (rest.size() > 0) {
            var rows = drawLine(dc, h * 0.675, rest[0][0] as String, rest[0][1] as Number, LINE_FONTS);
            if (rows > 1) {
                // a text in two lines takes the room of the row below
                return;
            }
        }
        if (rest.size() > 1 && dc.getTextWidthInPixels(rest[1][0] as String, small) <= lineRoom(dc, h * 0.79, small)) {
            drawLine(dc, h * 0.79, rest[1][0] as String, rest[1][1] as Number, [small] as Array<FontDefinition>);
        } else if (date != null) {
            drawDate(dc, h * 0.79, date);
        }
    }

    //! last row: a small calendar and a date
    private function drawDate(dc as Dc, y as Numeric, text as String) as Void {
        var font = Graphics.FONT_XTINY;
        var s = (dc.getFontHeight(font) * 0.6).toNumber();
        var gap = s / 3;
        var textW = dc.getTextWidthInPixels(text, font);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        if (s + gap + textW > lineRoom(dc, y, font)) {
            drawCut(dc, y, text, font);
            return;
        }
        var x = (dc.getWidth() - s - gap - textW) / 2;
        dc.drawText(x + s + gap, y, font, text, LEFT);
        var top = (y - s * 0.42).toNumber();
        dc.setPenWidth((s >= 16) ? 2 : 1);
        dc.drawRectangle(x, top, s, (s * 0.88).toNumber());
        dc.fillRectangle(x, top, s, (s * 0.3).toNumber());
        dc.setPenWidth(max(s / 7, 2));
        dc.drawLine(x + s * 0.28, top - s * 0.12, x + s * 0.28, top + s * 0.1);
        dc.drawLine(x + s * 0.74, top - s * 0.12, x + s * 0.74, top + s * 0.1);
        dc.setPenWidth(1);
    }

    //! last row: two icons with their values; without the icons if the row is too long
    function drawValues(dc as Dc, y as Numeric, icon1 as BitmapResource, text1 as String, icon2 as BitmapResource, text2 as String) as Void {
        var font = Graphics.FONT_XTINY;
        var w = dc.getWidth();
        var gap = w / 60 + 1;
        var gapItem = w / 18;
        var w1 = dc.getTextWidthInPixels(text1, font);
        var w2 = dc.getTextWidthInPixels(text2, font);
        var total = icon1.getWidth() + icon2.getWidth() + 2 * gap + gapItem + w1 + w2;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        if (total > lineRoom(dc, y, font)) {
            drawCut(dc, y, text1 + " · " + text2, font);
            return;
        }
        var x = (w - total) / 2;
        dc.drawBitmap(x, y - icon1.getHeight() / 2, icon1);
        x += icon1.getWidth() + gap;
        dc.drawText(x, y, font, text1, LEFT);
        x += w1 + gapItem;
        dc.drawBitmap(x, y - icon2.getHeight() / 2, icon2);
        dc.drawText(x + icon2.getWidth() + gap, y, font, text2, LEFT);
    }
}
