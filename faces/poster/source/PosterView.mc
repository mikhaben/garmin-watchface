import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class PosterView extends WatchUi.WatchFace {
    private const HOURS_TOP = 0.12;
    private const LINE_GAP = 0.03;
    private const DIGITS_RIGHT = 0.64;
    private const DATE_LEFT = 0.68;
    private const DATE_LINE_GAP = 0.02;
    private const BOTTOM_BASELINE = 0.86;
    private const ROW_GROUP_GAP = 1.2;
    private const ICON_TEXT_GAP = 0.35;

    private var _digits as WatchUi.FontResource?;
    private var _small as WatchUi.FontResource?;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _digits = WatchUi.loadResource(Rez.Fonts.Digits) as WatchUi.FontResource;
        _small = WatchUi.loadResource(Rez.Fonts.Small) as WatchUi.FontResource;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var digits = _digits as WatchUi.FontResource;
        var small = _small as WatchUi.FontResource;
        var size = dc.getWidth();
        var clock = System.getClockTime();
        var now = Time.now();
        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var is24 = System.getDeviceSettings().is24Hour;

        var colors = PosterLogic.theme(PosterSettings.colorIndex(), PosterSettings.mode(), clock.hour);
        var background = colors[0];
        var ink = colors[1];
        dc.setColor(ink, background);
        dc.clear();

        var digitsAscent = Graphics.getFontAscent(digits);
        var hoursTop = (size * HOURS_TOP).toNumber();
        var hoursBaseline = hoursTop + digitsAscent;
        var minutesTop = hoursBaseline + (size * LINE_GAP).toNumber();
        var minutesBaseline = minutesTop + digitsAscent;
        var digitsRight = (size * DIGITS_RIGHT).toNumber();
        dc.drawText(digitsRight, hoursTop, digits, PosterLogic.hourText(clock.hour, is24), Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(digitsRight, minutesTop, digits, PosterLogic.minuteText(clock.min), Graphics.TEXT_JUSTIFY_RIGHT);

        var smallAscent = Graphics.getFontAscent(small);
        var dateLeft = (size * DATE_LEFT).toNumber();
        drawDate(dc, small, smallAscent, dateLeft, hoursBaseline + (size * LINE_GAP / 2).toNumber(), (size * DATE_LINE_GAP).toNumber(), date);
        if (!is24 && PosterSettings.amPmMarker()) {
            dc.drawText(dateLeft, minutesBaseline - smallAscent, small, PosterLogic.amPm(clock.hour), Graphics.TEXT_JUSTIFY_LEFT);
        }

        drawBottomRow(dc, small, smallAscent, size, ink, background);
    }

    private function drawDate(dc as Graphics.Dc, font as WatchUi.FontResource, ascent as Number, left as Number, centerY as Number, gap as Number, date as Gregorian.Info) as Void {
        var lines = PosterLogic.dateLines(PosterSettings.dateMode(), date.day_of_week as Number, date.day, date.month as Number);
        var blockHeight = lines.size() * ascent + (lines.size() - 1) * gap;
        var top = centerY - blockHeight / 2;
        for (var i = 0; i < lines.size(); i++) {
            dc.drawText(left, top + i * (ascent + gap), font, lines[i], Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    private function drawBottomRow(dc as Graphics.Dc, font as WatchUi.FontResource, ascent as Number, size as Number, ink as Number, background as Number) as Void {
        var heartRate = currentHeartRate();
        var heartText = heartRate == null ? "--" : heartRate.toString();
        var battery = (System.getSystemStats().battery + 0.5).toNumber();
        var batteryText = battery.toString() + "%";
        var batteryInk = battery <= PosterLogic.LOW_BATTERY_PERCENT ? PosterLogic.lowBatteryInk(background) : ink;

        var iconSize = ascent;
        var batteryWidth = (iconSize * 1.7).toNumber();
        var iconGap = (iconSize * ICON_TEXT_GAP).toNumber();
        var groupGap = (iconSize * ROW_GROUP_GAP).toNumber();
        var heartTextWidth = dc.getTextWidthInPixels(heartText, font);
        var batteryTextWidth = dc.getTextWidthInPixels(batteryText, font);
        var total = iconSize + iconGap + heartTextWidth + groupGap + batteryWidth + iconGap + batteryTextWidth;

        var baseline = (size * BOTTOM_BASELINE).toNumber();
        var top = baseline - ascent;
        var x = (size - total) / 2;

        drawBattery(dc, x, top, batteryWidth, iconSize, battery, batteryInk, background);
        x += batteryWidth + iconGap;
        dc.setColor(batteryInk, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, top, font, batteryText, Graphics.TEXT_JUSTIFY_LEFT);
        x += batteryTextWidth + groupGap;

        dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
        drawHeart(dc, x, top, iconSize);
        x += iconSize + iconGap;
        dc.drawText(x, top, font, heartText, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawHeart(dc as Graphics.Dc, left as Number, top as Number, size as Number) as Void {
        var radius = size * 0.27;
        var lobeY = top + size * 0.3;
        dc.fillCircle(left + size * 0.27, lobeY, radius);
        dc.fillCircle(left + size * 0.73, lobeY, radius);
        dc.fillPolygon([
            [left, lobeY + size * 0.05],
            [left + size, lobeY + size * 0.05],
            [left + size * 0.5, top + size]
        ]);
    }

    private function drawBattery(dc as Graphics.Dc, left as Number, top as Number, width as Number, height as Number, percent as Number, ink as Number, background as Number) as Void {
        var stroke = height >= 16 ? 2 : 1;
        var nub = (height * 0.15).toNumber() + 1;
        var bodyWidth = width - nub;
        var inset = (height * 0.12).toNumber();
        var bodyTop = top + inset;
        var bodyHeight = height - inset;
        dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(left, bodyTop, bodyWidth, bodyHeight);
        dc.fillRectangle(left + bodyWidth, bodyTop + bodyHeight / 4, nub, bodyHeight / 2);
        dc.setColor(background, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(left + stroke, bodyTop + stroke, bodyWidth - 2 * stroke, bodyHeight - 2 * stroke);
        var levelWidth = ((bodyWidth - 4 * stroke) * percent / 100).toNumber();
        if (levelWidth > 0) {
            dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(left + 2 * stroke, bodyTop + 2 * stroke, levelWidth, bodyHeight - 4 * stroke);
        }
    }

    private function currentHeartRate() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        var history = ActivityMonitor.getHeartRateHistory(1, true);
        var sample = history.next();
        if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }
}
