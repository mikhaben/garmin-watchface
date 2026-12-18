import Toybox.Lang;

module PosterLogic {
    const PRESET_COLORS = [0xFFFF00, 0x00FF00, 0x00FFFF, 0xFF00FF, 0xFF0000, 0xAA00FF, 0xFFFFFF] as Array<Number>;
    const PRESET_NAMES = ["Yellow", "Green", "Cyan", "Magenta", "Red", "Violet", "White"] as Array<String>;

    const DATE_WEEKDAY = 0;
    const DATE_MONTH = 1;
    const DATE_BOTH = 2;
    const DATE_MODE_COUNT = 3;

    const MODE_LIGHT = 0;
    const MODE_DARK = 1;
    const MODE_AUTO = 2;
    const MODE_COUNT = 3;
    const AUTO_LIGHT_FROM_HOUR = 12;

    const INK_ON_COLOR = 0x000000;
    const DARK_BACKGROUND = 0x000000;
    const LOW_BATTERY_INK_LIGHT = 0xFF0000;
    const LOW_BATTERY_INK_ON_RED_OR_VIOLET = 0xFFFFFF;
    const LOW_BATTERY_INK_DARK = 0xFF5555;
    const LOW_BATTERY_PERCENT = 15;

    const DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"] as Array<String>;
    const MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"] as Array<String>;

    function hourText(hour as Number, is24 as Boolean) as String {
        if (is24) {
            return hour.format("%02d");
        }
        var twelveHour = hour % 12;
        return (twelveHour == 0 ? 12 : twelveHour).toString();
    }

    function minuteText(minute as Number) as String {
        return minute.format("%02d");
    }

    function amPm(hour as Number) as String {
        return hour < 12 ? "AM" : "PM";
    }

    function dateLines(mode as Number, dayOfWeek as Number, day as Number, month as Number) as Array<String> {
        var weekday = DAYS[dayOfWeek - 1];
        var dayMonth = day.toString() + " " + MONTHS[month - 1];
        if (mode == DATE_WEEKDAY) {
            return [weekday + " " + day.toString()];
        }
        if (mode == DATE_MONTH) {
            return [dayMonth];
        }
        return [weekday, dayMonth];
    }

    function isDark(mode as Number, hour as Number) as Boolean {
        return mode == MODE_DARK || (mode == MODE_AUTO && hour < AUTO_LIGHT_FROM_HOUR);
    }

    function theme(colorIndex as Number, mode as Number, hour as Number) as Array<Number> {
        var color = PRESET_COLORS[colorIndex];
        if (isDark(mode, hour)) {
            return [DARK_BACKGROUND, color];
        }
        return [color, INK_ON_COLOR];
    }

    function lowBatteryInk(background as Number) as Number {
        if (background == DARK_BACKGROUND) {
            return LOW_BATTERY_INK_DARK;
        }
        var green = (background >> 8) & 0xFF;
        return green <= 0x55 ? LOW_BATTERY_INK_ON_RED_OR_VIOLET : LOW_BATTERY_INK_LIGHT;
    }
}
