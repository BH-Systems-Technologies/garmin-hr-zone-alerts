import Toybox.Lang;

class ZoneClock {
    private var _ms as Array<Number> = [0, 0, 0, 0, 0, 0] as Array<Number>;
    private var _lastMs as Number? = null;

    function reset() as Void {
        _ms = [0, 0, 0, 0, 0, 0] as Array<Number>;
        _lastMs = null;
    }

    function add(zone as Number?, timerMs as Number) as Void {
        var last = _lastMs;
        _lastMs = timerMs;
        if (zone != null && last != null && timerMs > last) {
            _ms[zone] += timerMs - last;
        }
    }

    function seconds(zone as Number) as Number {
        return _ms[zone] / 1000;
    }
}
