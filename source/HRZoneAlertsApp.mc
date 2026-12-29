import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class HRZoneAlertsApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new HRZoneAlertsView()];
    }

    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        var menu = Settings.sideMenu();
        return [menu, new SideDelegate()];
    }
}
