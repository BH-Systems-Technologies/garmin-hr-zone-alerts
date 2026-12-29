import Toybox.Lang;

class ZoneAlert {
    private const MARGIN_BPM = 2;
    private const HOLD_SECONDS = 3;

    private var _zones as Zones;
    private var _zone as Number? = null;
    private var _direction as Number = 0;
    private var _held as Number = 0;

    function initialize(zones as Zones) {
        _zones = zones;
    }

    function follow(hr as Number?) as Void {
        _zone = hr == null ? null : _zones.zoneOf(hr);
        _held = 0;
    }

    // Call once a second. Returns 1 to buzz for up, -1 for down, 0 for no buzz.
    function check(hr as Number?) as Number {
        if (hr == null) {
            _held = 0;
            return 0;
        }
        var zone = _zone;
        if (zone == null) {
            follow(hr);
            return 0;
        }
        var direction = directionFrom(zone, hr);
        _held = direction != 0 && direction == _direction ? _held + 1 : direction.abs();
        _direction = direction;
        if (_held < HOLD_SECONDS) {
            return 0;
        }
        follow(hr);
        return direction;
    }

    private function directionFrom(zone as Number, hr as Number) as Number {
        if (zone < 5 && hr >= _zones.maxOf(zone) + MARGIN_BPM) {
            return 1;
        }
        if (zone > 0 && hr <= _zones.minOf(zone) - MARGIN_BPM) {
            return -1;
        }
        return 0;
    }
}
