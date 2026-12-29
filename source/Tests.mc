import Toybox.Activity;
import Toybox.Lang;
import Toybox.Test;

(:test)
module Tests {
    function zones() as Zones {
        return new Zones([95, 113, 132, 151, 170, 190] as Array<Number>);
    }

    function buzzes(readings as Array<Number?>) as Array<Number> {
        var alert = new ZoneAlert(zones());
        var result = [] as Array<Number>;
        for (var i = 0; i < readings.size(); i++) {
            var buzz = alert.check(readings[i]);
            if (buzz != 0) {
                result.add(buzz);
            }
        }
        return result;
    }

    function step(type as Activity.WorkoutStepDurationType, value as Numeric?) as Activity.WorkoutStep {
        var result = new Activity.WorkoutStep();
        result.durationType = type;
        result.durationValue = value as Number or Float or Null;
        return result;
    }

    (:test)
    function zoneEdges(logger as Logger) as Boolean {
        var z = zones();
        Test.assertEqual(z.zoneOf(94), 0);
        Test.assertEqual(z.zoneOf(95), 1);
        Test.assertEqual(z.zoneOf(113), 1);
        Test.assertEqual(z.zoneOf(114), 2);
        Test.assertEqual(z.zoneOf(170), 4);
        Test.assertEqual(z.zoneOf(171), 5);
        Test.assertEqual(z.zoneOf(200), 5);
        Test.assertEqual(z.minOf(3), 133);
        Test.assertEqual(z.maxOf(3), 151);
        Test.assertEqual(z.positionIn(5, 200), 1.0);
        return true;
    }

    (:test)
    function hoveringOnEdgeIsSilent(logger as Logger) as Boolean {
        return buzzes([150, 151, 152, 151, 152, 153, 152, 151, 153, 153, 152, 150]).size() == 0;
    }

    (:test)
    function crossingBuzzesOnce(logger as Logger) as Boolean {
        var up = buzzes([150, 153, 154, 155, 156, 156, 156, 156]);
        var down = buzzes([155, 150, 149, 148, 148, 148]);
        Test.assertEqual(up.size(), 1);
        Test.assertEqual(up[0], 1);
        Test.assertEqual(down.size(), 1);
        Test.assertEqual(down[0], -1);
        return true;
    }

    (:test)
    function missingReadingRestartsHold(logger as Logger) as Boolean {
        return buzzes([150, 155, 155, null, 155, 155]).size() == 0;
    }

    (:test)
    function segmentAverageResets(logger as Logger) as Boolean {
        var segment = new Segment();
        Test.assert(segment.average() == null);
        segment.addHeartRate(150);
        segment.addHeartRate(153);
        Test.assertEqual(segment.average() as Number, 152);
        segment.restart(1000, 0.0);
        Test.assert(segment.average() == null);
        return true;
    }

    (:test)
    function progressByStepType(logger as Logger) as Boolean {
        var segment = new Segment();
        segment.restart(60000, 100.0);
        var timed = step(Activity.WORKOUT_STEP_DURATION_TIME, 120);
        var distance = step(Activity.WORKOUT_STEP_DURATION_DISTANCE, 1609.34);
        var open = step(Activity.WORKOUT_STEP_DURATION_OPEN, null);
        Test.assertEqual(segment.progress(timed, 75000, 100.0, new Units(true, true)), "1:45 left");
        Test.assertEqual(segment.progress(timed, 999000, 100.0, new Units(true, true)), "0:00 left");
        Test.assertEqual(segment.progress(distance, 75000, 904.67, new Units(true, true)), "0.50 mi left");
        Test.assertEqual(segment.progress(open, 75000, 100.0, new Units(true, true)), "0:15");
        Test.assertEqual(segment.progress(null, 3720000, 100.0, new Units(false, false)), "1:01:00");
        return true;
    }

    (:test)
    function countdownRoundsDown(logger as Logger) as Boolean {
        var segment = new Segment();
        var timed = step(Activity.WORKOUT_STEP_DURATION_TIME, 30);
        Test.assertEqual(segment.progress(timed, 0, 0.0, new Units(false, false)), "0:30 left");
        Test.assertEqual(segment.progress(timed, 28400, 0.0, new Units(false, false)), "0:01 left");
        Test.assertEqual(segment.progress(timed, 29400, 0.0, new Units(false, false)), "0:00 left");
        return true;
    }

    (:test)
    function lateStepChangeStartsOnTime(logger as Logger) as Boolean {
        var segment = new Segment();
        var first = step(Activity.WORKOUT_STEP_DURATION_TIME, 30);
        var second = step(Activity.WORKOUT_STEP_DURATION_TIME, 60);
        segment.progress(first, 29400, 0.0, new Units(false, false));
        segment.progress(second, 30400, 0.0, new Units(false, false));
        Test.assertEqual(segment.nextStart(31400), 30000);
        segment.restart(segment.nextStart(31400), 0.0);
        Test.assertEqual(segment.progress(second, 32000, 0.0, new Units(false, false)), "0:58 left");
        return true;
    }

    (:test)
    function skippedStepStartsNow(logger as Logger) as Boolean {
        var segment = new Segment();
        segment.progress(step(Activity.WORKOUT_STEP_DURATION_TIME, 30), 9400, 0.0, new Units(false, false));
        Test.assertEqual(segment.nextStart(10000), 10000);
        return true;
    }

    (:test)
    function previewStartsAtFifteenSeconds(logger as Logger) as Boolean {
        var segment = new Segment();
        var timed = step(Activity.WORKOUT_STEP_DURATION_TIME, 60);
        var distance = step(Activity.WORKOUT_STEP_DURATION_DISTANCE, 400.0);
        var open = step(Activity.WORKOUT_STEP_DURATION_OPEN, null);
        Test.assert(!segment.isEnding(timed, 44000, 0.0, 3.0, 15));
        Test.assert(segment.isEnding(timed, 45000, 0.0, 3.0, 15));
        Test.assert(!segment.isEnding(distance, 0, 350.0, 3.0, 15));
        Test.assert(segment.isEnding(distance, 0, 355.0, 3.0, 15));
        Test.assert(!segment.isEnding(distance, 0, 355.0, null, 15));
        Test.assert(!segment.isEnding(open, 45000, 0.0, 3.0, 15));
        return true;
    }

    (:test)
    function zoneClockAddsRunningTime(logger as Logger) as Boolean {
        var clock = new ZoneClock();
        clock.add(2, 5000);
        clock.add(2, 6000);
        clock.add(3, 8000);
        clock.add(null, 9000);
        clock.add(2, 10000);
        Test.assertEqual(clock.seconds(2), 2);
        Test.assertEqual(clock.seconds(3), 2);
        clock.reset();
        Test.assertEqual(clock.seconds(2), 0);
        return true;
    }

    (:test)
    function metricText(logger as Logger) as Boolean {
        var info = new Activity.Info();
        var segment = new Segment();
        var units = new Units(true, true);
        segment.restart(100000, 1000.0);
        Test.assertEqual(Metrics.text(Metrics.PACE, info, segment, units), "--");
        info.currentSpeed = 2.68224;
        info.averageSpeed = 3.0;
        info.elapsedDistance = 1300.0;
        info.timerTime = 200000;
        info.averageHeartRate = 141;
        Test.assertEqual(Metrics.text(Metrics.PACE, info, segment, units), "10:00");
        Test.assertEqual(Metrics.text(Metrics.SEGMENT_PACE, info, segment, units), "8:56");
        Test.assertEqual(Metrics.text(Metrics.DISTANCE, info, segment, units), "0.81");
        Test.assertEqual(Metrics.text(Metrics.SEGMENT_DISTANCE, info, segment, units), "0.19");
        Test.assertEqual(Metrics.text(Metrics.TIME, info, segment, units), "3:20");
        Test.assertEqual(Metrics.text(Metrics.RUN_HR, info, segment, units), "141");
        Test.assertEqual(Metrics.text(Metrics.SEGMENT_HR, info, segment, units), "--");
        return true;
    }
}
