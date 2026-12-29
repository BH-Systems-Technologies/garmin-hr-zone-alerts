import Toybox.Lang;

class Zones {
    private var _limits as Array<Number>;

    // Garmin's order: zone 1 min, then the max of zones 1 to 5.
    function initialize(limits as Array<Number>) {
        _limits = limits;
    }

    // 0 means below zone 1.
    function zoneOf(hr as Number) as Number {
        if (hr < _limits[0]) {
            return 0;
        }
        for (var zone = 1; zone < 5; zone++) {
            if (hr <= _limits[zone]) {
                return zone;
            }
        }
        return 5;
    }

    function minOf(zone as Number) as Number {
        if (zone == 0) {
            return 0;
        }
        return zone == 1 ? _limits[0] : _limits[zone - 1] + 1;
    }

    function maxOf(zone as Number) as Number {
        return zone == 0 ? _limits[0] - 1 : _limits[zone];
    }

    function positionIn(zone as Number, hr as Number) as Float {
        var span = maxOf(zone) - minOf(zone);
        if (span <= 0) {
            return 0.0;
        }
        var position = (hr - minOf(zone)).toFloat() / span;
        return position > 1.0 ? 1.0 : position;
    }
}
