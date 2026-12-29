import Toybox.Lang;

class Units {
    private var _distanceMeters as Float;
    private var _paceMeters as Float;
    private var _name as String;

    function initialize(milesForDistance as Boolean, milesForPace as Boolean) {
        _distanceMeters = milesForDistance ? 1609.344 : 1000.0;
        _paceMeters = milesForPace ? 1609.344 : 1000.0;
        _name = milesForDistance ? "mi" : "km";
    }

    function distance(meters as Numeric) as String {
        return (meters.toFloat() / _distanceMeters).format("%.2f");
    }

    function distanceWithUnit(meters as Numeric) as String {
        return distance(meters) + " " + _name;
    }

    function pace(metersPerSecond as Float?) as String {
        if (metersPerSecond == null || metersPerSecond < 0.4) {
            return "--";
        }
        return time((_paceMeters / metersPerSecond + 0.5).toNumber());
    }

    function time(seconds as Number) as String {
        if (seconds < 3600) {
            return (seconds / 60) + ":" + (seconds % 60).format("%02d");
        }
        return (seconds / 3600) + ":" + (seconds / 60 % 60).format("%02d") + ":" + (seconds % 60).format("%02d");
    }
}
