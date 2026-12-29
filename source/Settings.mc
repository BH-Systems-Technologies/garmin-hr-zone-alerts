import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

module Settings {
    const LEFT = "left";
    const RIGHT = "right";

    function metricFor(side as String) as Number {
        var saved = Application.Storage.getValue(side);
        if (saved instanceof Number && saved >= 0 && saved < Metrics.NAMES.size()) {
            return saved;
        }
        return side.equals(LEFT) ? Metrics.RUN_HR : Metrics.SEGMENT_HR;
    }

    function sideMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "HR Zone Alerts"});
        menu.addItem(new WatchUi.MenuItem("Left number", Metrics.NAMES[metricFor(LEFT)], LEFT, null));
        menu.addItem(new WatchUi.MenuItem("Right number", Metrics.NAMES[metricFor(RIGHT)], RIGHT, null));
        return menu;
    }

    function metricMenu(side as String) as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => side.equals(LEFT) ? "Left number" : "Right number", :focus => metricFor(side)});
        for (var metric = 0; metric < Metrics.NAMES.size(); metric++) {
            menu.addItem(new WatchUi.MenuItem(Metrics.NAMES[metric], null, metric, null));
        }
        return menu;
    }
}

class SideDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var side = item.getId() as String;
        WatchUi.pushView(Settings.metricMenu(side), new MetricDelegate(side, item), WatchUi.SLIDE_LEFT);
    }
}

class MetricDelegate extends WatchUi.Menu2InputDelegate {
    private var _side as String;
    private var _sideItem as WatchUi.MenuItem;

    function initialize(side as String, sideItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _side = side;
        _sideItem = sideItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var metric = item.getId() as Number;
        Application.Storage.setValue(_side, metric);
        _sideItem.setSubLabel(Metrics.NAMES[metric]);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
