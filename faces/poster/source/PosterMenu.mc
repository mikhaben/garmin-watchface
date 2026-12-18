import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class PosterMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.Settings});
        addItem(new WatchUi.MenuItem(Rez.Strings.Colour, PosterLogic.PRESET_NAMES[PosterSettings.colorIndex()], :colour, {}));
        addItem(new WatchUi.MenuItem(Rez.Strings.Mode, modeLabel(PosterSettings.mode()), :mode, {}));
        addItem(new WatchUi.MenuItem(Rez.Strings.Date, dateModeLabel(PosterSettings.dateMode()), :date, {}));
        if (!System.getDeviceSettings().is24Hour) {
            addItem(new WatchUi.ToggleMenuItem(Rez.Strings.AmPm, null, :ampm, PosterSettings.amPmMarker(), {}));
        }
    }
}

class PosterMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :colour) {
            var color = (PosterSettings.colorIndex() + 1) % PosterLogic.PRESET_COLORS.size();
            PosterSettings.setColorIndex(color);
            item.setSubLabel(PosterLogic.PRESET_NAMES[color]);
        } else if (id == :mode) {
            var mode = (PosterSettings.mode() + 1) % PosterLogic.MODE_COUNT;
            PosterSettings.setMode(mode);
            item.setSubLabel(modeLabel(mode));
        } else if (id == :date) {
            var dateMode = (PosterSettings.dateMode() + 1) % PosterLogic.DATE_MODE_COUNT;
            PosterSettings.setDateMode(dateMode);
            item.setSubLabel(dateModeLabel(dateMode));
        } else if (id == :ampm) {
            PosterSettings.setAmPmMarker((item as WatchUi.ToggleMenuItem).isEnabled());
        }
        WatchUi.requestUpdate();
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}

function modeLabel(mode as Number) as String {
    var labels = [Rez.Strings.ModeLight, Rez.Strings.ModeDark, Rez.Strings.ModeAuto];
    return WatchUi.loadResource(labels[mode]) as String;
}

function dateModeLabel(mode as Number) as String {
    var labels = [Rez.Strings.Weekday, Rez.Strings.Month, Rez.Strings.Both];
    return WatchUi.loadResource(labels[mode]) as String;
}
