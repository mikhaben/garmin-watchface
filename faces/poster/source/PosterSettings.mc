import Toybox.Application;
import Toybox.Lang;

module PosterSettings {
    const KEY_COLOR = "color";
    const KEY_MODE = "mode";
    const KEY_DATE = "date";
    const KEY_AMPM = "ampm";
    const KEY_PRESET_HASH = "presetHash";

    function colorIndex() as Number {
        return indexValue(KEY_COLOR, PosterLogic.PRESET_COLORS.size(), DevPreset.COLOR);
    }

    function mode() as Number {
        return indexValue(KEY_MODE, PosterLogic.MODE_COUNT, DevPreset.MODE);
    }

    function dateMode() as Number {
        return indexValue(KEY_DATE, PosterLogic.DATE_MODE_COUNT, DevPreset.DATE);
    }

    function amPmMarker() as Boolean {
        var value = Storage.getValue(KEY_AMPM);
        return value instanceof Boolean ? value : DevPreset.AMPM;
    }

    function setColorIndex(index as Number) as Void {
        Storage.setValue(KEY_COLOR, index);
    }

    function setMode(value as Number) as Void {
        Storage.setValue(KEY_MODE, value);
    }

    function setDateMode(value as Number) as Void {
        Storage.setValue(KEY_DATE, value);
    }

    function setAmPmMarker(enabled as Boolean) as Void {
        Storage.setValue(KEY_AMPM, enabled);
    }

    function applyPresetIfChanged() as Void {
        if (DevPreset.HASH == Storage.getValue(KEY_PRESET_HASH)) {
            return;
        }
        Storage.setValue(KEY_COLOR, DevPreset.COLOR);
        Storage.setValue(KEY_MODE, DevPreset.MODE);
        Storage.setValue(KEY_DATE, DevPreset.DATE);
        Storage.setValue(KEY_AMPM, DevPreset.AMPM);
        Storage.setValue(KEY_PRESET_HASH, DevPreset.HASH);
    }

    function indexValue(key as String, count as Number, fallback as Number) as Number {
        var value = Storage.getValue(key);
        if (value instanceof Number && value >= 0 && value < count) {
            return value;
        }
        return fallback;
    }
}
