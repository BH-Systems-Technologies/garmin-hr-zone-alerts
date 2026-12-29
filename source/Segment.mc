import Toybox.Activity;
import Toybox.Lang;

class Segment {
    private const EARLY_MS = 1000;
    private const LATE_MS = 3000;

    private var _startMs as Number = 0;
    private var _endMs as Number? = null;
    private var _startMeters as Float = 0.0;
    private var _hrSum as Number = 0;
    private var _hrCount as Number = 0;

    function restart(timerMs as Number, meters as Float) as Void {
        _startMs = timerMs;
        _endMs = null;
        _startMeters = meters;
        _hrSum = 0;
        _hrCount = 0;
    }

    // The watch reports a finished step late, so start the next one when this one was due to end.
    function nextStart(timerMs as Number) as Number {
        var end = _endMs;
        if (end == null || timerMs < end - EARLY_MS || timerMs > end + LATE_MS) {
            return timerMs;
        }
        return end;
    }

    function addHeartRate(hr as Number) as Void {
        _hrSum += hr;
        _hrCount++;
    }

    function average() as Number? {
        return _hrCount == 0 ? null : (_hrSum.toFloat() / _hrCount + 0.5).toNumber();
    }

    function meters(totalMeters as Float) as Float {
        return atLeastZero(totalMeters - _startMeters).toFloat();
    }

    function speed(timerMs as Number?, totalMeters as Float?) as Float? {
        if (timerMs == null || totalMeters == null || timerMs <= _startMs) {
            return null;
        }
        return meters(totalMeters) * 1000 / (timerMs - _startMs);
    }

    function progress(step as Activity.WorkoutStep?, timerMs as Number, totalMeters as Float, units as Units) as String {
        var seconds = timeLeft(step, timerMs);
        if (seconds != null) {
            return units.time(seconds) + " left";
        }
        var left = metersLeft(step, totalMeters);
        if (left != null) {
            return units.distanceWithUnit(left) + " left";
        }
        return units.time(elapsedMs(timerMs) / 1000);
    }

    function isEnding(step as Activity.WorkoutStep?, timerMs as Number, totalMeters as Float, metersPerSecond as Float?, withinSeconds as Number) as Boolean {
        var seconds = timeLeft(step, timerMs);
        if (seconds != null) {
            return seconds <= withinSeconds;
        }
        var left = metersLeft(step, totalMeters);
        return left != null && metersPerSecond != null && left <= metersPerSecond * withinSeconds;
    }

    private function timeLeft(step as Activity.WorkoutStep?, timerMs as Number) as Number? {
        var target = step == null ? null : step.durationValue;
        if (step == null || target == null || step.durationType != Activity.WORKOUT_STEP_DURATION_TIME) {
            return null;
        }
        var targetMs = (target * 1000).toNumber();
        noteEnd(_startMs + targetMs, timerMs);
        return atLeastZero(targetMs - elapsedMs(timerMs)).toNumber() / 1000;
    }

    private function metersLeft(step as Activity.WorkoutStep?, totalMeters as Float) as Float? {
        var target = step == null ? null : step.durationValue;
        if (step == null || target == null || step.durationType != Activity.WORKOUT_STEP_DURATION_DISTANCE) {
            return null;
        }
        return atLeastZero(target - meters(totalMeters)).toFloat();
    }

    private function elapsedMs(timerMs as Number) as Number {
        return atLeastZero(timerMs - _startMs).toNumber();
    }

    private function noteEnd(endMs as Number, timerMs as Number) as Void {
        var known = _endMs;
        if (known == null || timerMs < known) {
            _endMs = endMs;
        }
    }

    private function atLeastZero(value as Numeric) as Numeric {
        return value < 0 ? 0 : value;
    }
}
