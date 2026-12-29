import Toybox.Activity;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.UserProfile;
import Toybox.WatchUi;

class HRZoneAlertsView extends WatchUi.DataField {
    private const DESIGN_SIZE = 416.0;
    private const PREVIEW_SECONDS = 15;
    private const COLORS = [0xB3B3B3, 0xB3B3B3, 0x4A9BED, 0x74B52B, 0xFF9F27, 0xFF5250] as Array<Number>;
    private const DIM_COLORS = [0x484848, 0x484848, 0x1E3E5F, 0x2E4811, 0x664010, 0x662120] as Array<Number>;

    private var _zones as Zones;
    private var _alert as ZoneAlert;
    private var _segment as Segment = new Segment();
    private var _hr as Number? = null;
    private var _info as Activity.Info = new Activity.Info();
    private var _clock as ZoneClock = new ZoneClock();
    private var _units as Units;
    private var _left as Number = Metrics.RUN_HR;
    private var _right as Number = Metrics.SEGMENT_HR;
    private var _timerMs as Number = 0;
    private var _meters as Float = 0.0;
    private var _inWorkout as Boolean = false;
    private var _label as String = "";
    private var _progress as String = "0:00";
    private var _scale as Float = 1.0;
    private var _fonts as Dictionary<Number, Graphics.FontType> = {};

    function initialize() {
        DataField.initialize();
        _zones = new Zones(UserProfile.getHeartRateZones(UserProfile.getCurrentSport()));
        _alert = new ZoneAlert(_zones);
        var settings = System.getDeviceSettings();
        _units = new Units(settings.distanceUnits == System.UNIT_STATUTE, settings.paceUnits == System.UNIT_STATUTE);
        _scale = settings.screenWidth / DESIGN_SIZE;
        readSettings();
    }

    function onShow() as Void {
        readSettings();
    }

    private function readSettings() as Void {
        _left = Settings.metricFor(Settings.LEFT);
        _right = Settings.metricFor(Settings.RIGHT);
    }

    function onWorkoutStarted() as Void {
        restartSegment();
        if (_timerMs < 3000) {
            _segment.restart(0, 0.0);
        }
    }

    function onWorkoutStepComplete() as Void {
        restartSegment();
    }

    function onTimerLap() as Void {
        if (!_inWorkout) {
            restartSegment();
        }
    }

    function onTimerReset() as Void {
        _clock.reset();
        _segment.restart(0, 0.0);
    }

    private function restartSegment() as Void {
        var info = Activity.getActivityInfo();
        if (info != null) {
            readProgress(info);
        }
        _segment.restart(_segment.nextStart(_timerMs), _meters);
    }

    private function readProgress(info as Activity.Info) as Void {
        var time = info.timerTime;
        var distance = info.elapsedDistance;
        _timerMs = time == null ? 0 : time;
        _meters = distance == null ? 0.0 : distance;
    }

    function compute(info as Activity.Info) as Void {
        readProgress(info);
        _hr = info.currentHeartRate;
        _info = info;
        updateHeartRate(info.timerState == Activity.TIMER_STATE_ON);
        updateStep();
    }

    private function updateHeartRate(running as Boolean) as Void {
        var hr = _hr;
        _clock.add(hr == null ? null : _zones.zoneOf(hr), _timerMs);
        if (!running) {
            _alert.follow(hr);
            return;
        }
        if (hr != null) {
            _segment.addHeartRate(hr);
        }
        buzz(_alert.check(hr));
    }

    private function buzz(direction as Number) as Void {
        if (direction == 0) {
            return;
        }
        var pattern = direction > 0
            ? [new Attention.VibeProfile(100, 300), new Attention.VibeProfile(0, 200), new Attention.VibeProfile(100, 300)]
            : [new Attention.VibeProfile(100, 800)];
        Attention.vibrate(pattern as Array<Attention.VibeProfile>);
    }

    private function updateStep() as Void {
        var stepInfo = Activity.getCurrentWorkoutStep();
        _inWorkout = stepInfo != null;
        _label = stepInfo == null ? "Lap" : labelFor(stepInfo.intensity);
        var step = stepInfo == null ? null : activeStep(stepInfo);
        _progress = _segment.progress(step, _timerMs, _meters, _units);
        if (_segment.isEnding(step, _timerMs, _meters, _info.currentSpeed, PREVIEW_SECONDS)) {
            showNextStep();
        }
    }

    private function showNextStep() as Void {
        var next = nextStep();
        if (next != null) {
            _label = "Next: " + labelFor(next.intensity) + lengthOf(activeStep(next));
        }
    }

    private function nextStep() as Activity.WorkoutStepInfo? {
        try {
            return Activity.getNextWorkoutStep();
        } catch (e instanceof Lang.OperationNotAllowedException) {
            return null;
        }
    }

    private function lengthOf(step as Activity.WorkoutStep?) as String {
        var value = step == null ? null : step.durationValue;
        if (step == null || value == null) {
            return "";
        }
        if (step.durationType == Activity.WORKOUT_STEP_DURATION_TIME) {
            return " " + _units.time(value.toNumber());
        }
        if (step.durationType == Activity.WORKOUT_STEP_DURATION_DISTANCE) {
            return " " + _units.distanceWithUnit(value);
        }
        return "";
    }

    private function activeStep(stepInfo as Activity.WorkoutStepInfo) as Activity.WorkoutStep? {
        var step = stepInfo.step;
        if (!(step instanceof Activity.WorkoutIntervalStep)) {
            return step as Activity.WorkoutStep?;
        }
        var resting = stepInfo.intensity == Activity.WORKOUT_INTENSITY_REST
            || stepInfo.intensity == Activity.WORKOUT_INTENSITY_RECOVERY;
        return resting ? step.restStep : step.activeStep;
    }

    private function labelFor(intensity as Activity.WorkoutIntensity?) as String {
        if (intensity == null) {
            return "Run";
        }
        switch (intensity) {
            case Activity.WORKOUT_INTENSITY_WARMUP: return "Warm up";
            case Activity.WORKOUT_INTENSITY_COOLDOWN: return "Cool down";
            case Activity.WORKOUT_INTENSITY_RECOVERY: return "Recover";
            case Activity.WORKOUT_INTENSITY_REST: return "Rest";
            default: return "Run";
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        var width = dc.getWidth() / _scale;
        var height = dc.getHeight() / _scale;
        if (width > 400 && height > 400) {
            drawFull(dc);
        } else if (width > 400 && height > 190) {
            drawHalf(dc, height);
        } else {
            drawSmall(dc, width, height);
        }
    }

    private function drawFull(dc as Dc) as Void {
        var hr = _hr;
        var zone = hr == null ? 0 : _zones.zoneOf(hr);
        drawArcs(dc, zone);
        drawText(dc, 208, 143, 128, Metrics.numberText(hr), Graphics.COLOR_WHITE);
        if (hr != null) {
            drawZone(dc, zone, hr);
        }
        drawMetrics(dc);
        drawText(dc, 208, 341, 24, _label, 0xD1D1D1);
        drawText(dc, 208, 374, 32, _progress, Graphics.COLOR_WHITE);
    }

    private function drawHalf(dc as Dc, height as Float) as Void {
        var bottom = isObscured(OBSCURE_BOTTOM);
        drawText(dc, 208, bottom ? height - 36 : 36, 28, zoneTitle(true), colorOf(_hr));
        drawText(dc, 208, bottom ? 82 : height - 82, 116, Metrics.numberText(_hr), colorOf(_hr));
        drawSide(dc, 60, bottom ? 50 : height - 94, _left);
        drawSide(dc, 356, bottom ? 50 : height - 94, _right);
    }

    private function drawSide(dc as Dc, x as Numeric, y as Numeric, metric as Number) as Void {
        var text = Metrics.text(metric, _info, _segment, _units);
        drawText(dc, x, y, 20, Metrics.SHORT_NAMES[metric], 0xB3B3B3);
        drawText(dc, x, y + 36, text.length() > 5 ? 26 : 38, text, metricColor(metric));
    }

    private function drawSmall(dc as Dc, width as Float, height as Float) as Void {
        var x = width / 2;
        if (width < 400 && height > 190) {
            x += isObscured(OBSCURE_LEFT) ? 20 : -20;
        }
        if (height < 110) {
            drawText(dc, x, height / 2, (height * 0.75).toNumber(), Metrics.numberText(_hr), colorOf(_hr));
            return;
        }
        var bottom = isObscured(OBSCURE_BOTTOM);
        var titleY = height * 0.22;
        var hrY = height * 0.62;
        drawText(dc, x, bottom ? height - titleY : titleY, 26, zoneTitle(width > 400), colorOf(_hr));
        drawText(dc, x, bottom ? height - hrY : hrY, height > 190 ? 96 : (height * 0.62).toNumber(), Metrics.numberText(_hr), colorOf(_hr));
    }

    private function isObscured(side as Number) as Boolean {
        return (getObscurityFlags() & side) != 0;
    }

    private function zoneTitle(withTime as Boolean) as String {
        var hr = _hr;
        if (hr == null) {
            return "";
        }
        var zone = _zones.zoneOf(hr);
        if (zone == 0) {
            return withTime ? "Below zone 1" : "Below 1";
        }
        return "Zone " + zone + (withTime ? " · " + _units.time(_clock.seconds(zone)) : "");
    }

    private function drawArcs(dc as Dc, current as Number) as Void {
        for (var zone = 1; zone <= 5; zone++) {
            var start = 209 - (zone - 1) * 48;
            dc.setPenWidth(px(zone == current ? 24 : 12));
            dc.setColor(zone == current ? COLORS[zone] : DIM_COLORS[zone], Graphics.COLOR_TRANSPARENT);
            dc.drawArc(px(208), px(208), px(188), Graphics.ARC_CLOCKWISE, start, (start - 46 + 360) % 360);
        }
    }

    private function drawZone(dc as Dc, zone as Number, hr as Number) as Void {
        var position = _zones.positionIn(zone, hr);
        drawText(dc, 208, 72, 28, zoneTitle(true), COLORS[zone]);
        if (zone > 0) {
            drawDot(dc, zone, position);
            drawText(dc, 92, 204, 32, _zones.minOf(zone).toString(), 0xD1D1D1);
        }
        drawText(dc, 324, 204, 32, _zones.maxOf(zone).toString(), 0xD1D1D1);
        drawBar(dc, 160, 0x444444);
        drawBar(dc, 8 + (152 * position).toNumber(), COLORS[zone]);
    }

    private function drawDot(dc as Dc, zone as Number, position as Float) as Void {
        var angle = Math.toRadians(151 + (zone - 1) * 48 + 46 * position);
        var x = px(208 + 188 * Math.cos(angle));
        var y = px(208 + 188 * Math.sin(angle));
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, px(13));
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, px(9));
    }

    private function drawBar(dc as Dc, width as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(px(128), px(200), px(width), px(8), px(4));
    }

    private function drawMetrics(dc as Dc) as Void {
        dc.setPenWidth(px(2));
        dc.setColor(0x444444, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(px(208), px(238), px(208), px(316));
        drawMetric(dc, 136, _left);
        drawMetric(dc, 280, _right);
    }

    private function drawMetric(dc as Dc, x as Number, metric as Number) as Void {
        var text = Metrics.text(metric, _info, _segment, _units);
        drawText(dc, x, 248, 24, Metrics.NAMES[metric], 0xB3B3B3);
        drawText(dc, x, 292, metricSize(text), text, metricColor(metric));
    }

    private function metricSize(text as String) as Number {
        if (text.length() <= 3) {
            return 64;
        }
        return text.length() <= 5 ? 50 : 36;
    }

    private function metricColor(metric as Number) as Number {
        return colorOf(Metrics.heartRate(metric, _info, _segment));
    }

    private function colorOf(hr as Number?) as Number {
        return hr == null ? Graphics.COLOR_WHITE : COLORS[_zones.zoneOf(hr)];
    }

    private function drawText(dc as Dc, x as Numeric, y as Numeric, size as Number, text as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(x), px(y), fontOf(size), text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function fontOf(size as Number) as Graphics.FontType {
        var font = _fonts[size];
        if (font == null) {
            font = Graphics.getVectorFont({:face => "RobotoRegular", :size => px(size)});
            if (font == null) {
                font = size > 100 ? Graphics.FONT_NUMBER_HOT : (size > 50 ? Graphics.FONT_LARGE : Graphics.FONT_XTINY);
            }
            _fonts[size] = font;
        }
        return font;
    }

    private function px(value as Numeric) as Number {
        return (value * _scale + 0.5).toNumber();
    }
}
