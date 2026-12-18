import Toybox.Lang;
import Toybox.Test;

(:test)
module PosterTestAsserts {
    function lines(actual as Array<String>, expected as Array<String>) as Void {
        Test.assertEqualMessage(actual.size(), expected.size(), "line count");
        for (var i = 0; i < expected.size(); i++) {
            Test.assertMessage(actual[i].equals(expected[i]), "line " + i + ": got '" + actual[i] + "', want '" + expected[i] + "'");
        }
    }

    function text(actual as String, expected as String) as Void {
        Test.assertMessage(actual.equals(expected), "got '" + actual + "', want '" + expected + "'");
    }

    function theme(actual as Array<Number>, background as Number, ink as Number) as Void {
        Test.assertEqualMessage(actual[0], background, "background");
        Test.assertEqualMessage(actual[1], ink, "ink");
    }
}

(:test)
function twelveHourClockHasNoLeadingZeroAndShowsTwelveAtMidnightAndNoon(logger as Logger) as Boolean {
    PosterTestAsserts.text(PosterLogic.hourText(0, false), "12");
    PosterTestAsserts.text(PosterLogic.hourText(12, false), "12");
    PosterTestAsserts.text(PosterLogic.hourText(13, false), "1");
    PosterTestAsserts.text(PosterLogic.hourText(9, false), "9");
    return true;
}

(:test)
function twentyFourHourClockKeepsTwoDigits(logger as Logger) as Boolean {
    PosterTestAsserts.text(PosterLogic.hourText(9, true), "09");
    PosterTestAsserts.text(PosterLogic.hourText(0, true), "00");
    PosterTestAsserts.text(PosterLogic.hourText(23, true), "23");
    PosterTestAsserts.text(PosterLogic.minuteText(5), "05");
    return true;
}

(:test)
function amPmSwitchesAtNoon(logger as Logger) as Boolean {
    PosterTestAsserts.text(PosterLogic.amPm(0), "AM");
    PosterTestAsserts.text(PosterLogic.amPm(11), "AM");
    PosterTestAsserts.text(PosterLogic.amPm(12), "PM");
    PosterTestAsserts.text(PosterLogic.amPm(23), "PM");
    return true;
}

(:test)
function dateModesProduceWeekdayMonthOrBoth(logger as Logger) as Boolean {
    PosterTestAsserts.lines(PosterLogic.dateLines(PosterLogic.DATE_WEEKDAY, 6, 6, 11), ["FRI 6"]);
    PosterTestAsserts.lines(PosterLogic.dateLines(PosterLogic.DATE_MONTH, 6, 6, 11), ["6 NOV"]);
    PosterTestAsserts.lines(PosterLogic.dateLines(PosterLogic.DATE_BOTH, 6, 6, 11), ["FRI", "6 NOV"]);
    PosterTestAsserts.lines(PosterLogic.dateLines(PosterLogic.DATE_BOTH, 1, 22, 6), ["SUN", "22 JUN"]);
    return true;
}

(:test)
function autoModeIsDarkBeforeNoonAndLightFromNoon(logger as Logger) as Boolean {
    Test.assert(PosterLogic.isDark(PosterLogic.MODE_AUTO, 0));
    Test.assert(PosterLogic.isDark(PosterLogic.MODE_AUTO, 11));
    Test.assert(!PosterLogic.isDark(PosterLogic.MODE_AUTO, 12));
    Test.assert(!PosterLogic.isDark(PosterLogic.MODE_AUTO, 23));
    Test.assert(PosterLogic.isDark(PosterLogic.MODE_DARK, 15));
    Test.assert(!PosterLogic.isDark(PosterLogic.MODE_LIGHT, 3));
    return true;
}

(:test)
function darkThemePutsColouredDigitsOnBlack(logger as Logger) as Boolean {
    PosterTestAsserts.theme(PosterLogic.theme(0, PosterLogic.MODE_LIGHT, 9), 0xFFFF00, 0x000000);
    PosterTestAsserts.theme(PosterLogic.theme(0, PosterLogic.MODE_DARK, 15), 0x000000, 0xFFFF00);
    PosterTestAsserts.theme(PosterLogic.theme(2, PosterLogic.MODE_AUTO, 9), 0x000000, 0x00FFFF);
    PosterTestAsserts.theme(PosterLogic.theme(2, PosterLogic.MODE_AUTO, 15), 0x00FFFF, 0x000000);
    return true;
}

(:test)
function lowBatteryWarningStaysVisibleOnEveryBackground(logger as Logger) as Boolean {
    Test.assertEqual(PosterLogic.lowBatteryInk(0xFFFF00), 0xFF0000);
    Test.assertEqual(PosterLogic.lowBatteryInk(0xFFFFFF), 0xFF0000);
    Test.assertEqual(PosterLogic.lowBatteryInk(0xFF0000), 0xFFFFFF);
    Test.assertEqual(PosterLogic.lowBatteryInk(0xFF00FF), 0xFFFFFF);
    Test.assertEqual(PosterLogic.lowBatteryInk(0xAA00FF), 0xFFFFFF);
    Test.assertEqual(PosterLogic.lowBatteryInk(0x00FF00), 0xFF0000);
    Test.assertEqual(PosterLogic.lowBatteryInk(0x00FFFF), 0xFF0000);
    Test.assertEqual(PosterLogic.lowBatteryInk(0x000000), 0xFF5555);
    return true;
}
