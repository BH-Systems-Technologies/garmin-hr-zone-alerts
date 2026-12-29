import Toybox.Activity;
import Toybox.Lang;

module Metrics {
    enum {
        RUN_HR,
        SEGMENT_HR,
        MAX_HR,
        PACE,
        RUN_PACE,
        SEGMENT_PACE,
        DISTANCE,
        SEGMENT_DISTANCE,
        TIME,
        CADENCE,
        CALORIES
    }

    const NAMES = ["Avg HR", "Segment HR", "Max HR", "Pace", "Avg pace", "Segment pace",
        "Distance", "Segment dist", "Time", "Cadence", "Calories"] as Array<String>;
    const SHORT_NAMES = ["Avg HR", "Seg HR", "Max HR", "Pace", "Avg pace", "Seg pace",
        "Distance", "Seg dist", "Time", "Cadence", "Calories"] as Array<String>;

    function heartRate(metric as Number, info as Activity.Info, segment as Segment) as Number? {
        switch (metric) {
            case RUN_HR: return info.averageHeartRate;
            case SEGMENT_HR: return segment.average();
            case MAX_HR: return info.maxHeartRate;
            default: return null;
        }
    }

    function text(metric as Number, info as Activity.Info, segment as Segment, units as Units) as String {
        var meters = info.elapsedDistance;
        var ms = info.timerTime;
        switch (metric) {
            case PACE: return units.pace(info.currentSpeed);
            case RUN_PACE: return units.pace(info.averageSpeed);
            case SEGMENT_PACE: return units.pace(segment.speed(ms, meters));
            case DISTANCE: return meters == null ? "--" : units.distance(meters);
            case SEGMENT_DISTANCE: return meters == null ? "--" : units.distance(segment.meters(meters));
            case TIME: return ms == null ? "--" : units.time(ms / 1000);
            case CADENCE: return numberText(info.currentCadence);
            case CALORIES: return numberText(info.calories);
            default: return numberText(heartRate(metric, info, segment));
        }
    }

    function numberText(value as Number?) as String {
        return value == null ? "--" : value.toString();
    }
}
