import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class PosterApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        PosterSettings.applyPresetIfChanged();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new PosterView()];
    }

    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return [new PosterMenu(), new PosterMenuDelegate()];
    }
}
