import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Math;

//! Caches every value the watch face shows so all layouts draw from one
//! snapshot per update cycle. "Unavailable" data reads back as null so the
//! layouts can skip drawing it.
class MCWF27AEngine {

    private static const DAY_NAMES = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    private static const MONTH_NAMES = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
        "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];

    private var _dayName = null;
    private var _dayNum = null;
    private var _steps = null;
    private var _stepGoal = null;
    private var _hr = null;
    private var _stress = null;
    private var _respiration = null;
    private var _bodyBattery = null;
    private var _heading = null;
    private var _failed = false;

    function initialize() {
    }

    //! Drop cached values; called once per onUpdate cycle.
    function refresh() as Void {
        _dayName = null;
        _dayNum = null;
        _steps = null;
        _stepGoal = null;
        _hr = null;
        _stress = null;
        _respiration = null;
        _bodyBattery = null;
        _heading = null;
        _failed = false;
    }

    //! Formatted hour (12/24 h already applied).
    function hourStr() as String {
        return MCWF27AUtil.formatHour(System.getClockTime());
    }

    //! Minute, zero padded.
    function minuteStr() as String {
        return System.getClockTime().min.format("%02d");
    }

    //! Short upper case weekday name, e.g. "WED".
    function dayName() as String {
        if (_dayName == null) {
            var dow = Gregorian.info(Time.now(), Time.FORMAT_SHORT).day_of_week;
            _dayName = dow instanceof String ? dow : DAY_NAMES[dow.toNumber() - 1];
        }
        return _dayName;
    }

    //! Day of month as string.
    function dayNum() as String {
        if (_dayNum == null) {
            _dayNum = Gregorian.info(Time.now(), Time.FORMAT_SHORT).day.format("%d");
        }
        return _dayNum;
    }

    //! Day of month, zero padded to two digits (e.g. "05") for the date widget.
    function dayNumPadded() as String {
        return Gregorian.info(Time.now(), Time.FORMAT_SHORT).day.format("%02d");
    }

    //! Short month name, e.g. "DEC".
    function monthName() as String {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var month = info.month.toNumber();
        if (month >= 1 && month <= 12) {
            return MONTH_NAMES[month - 1];
        }
        return "";
    }

    //! Number of days in the month with the given year (1..12 month index).
    static function daysInMonth(year as Number, month as Number) as Number {
        if (month == 2) {
            var leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
            return leap ? 29 : 28;
        }
        if (month == 4 || month == 6 || month == 9 || month == 11) {
            return 30;
        }
        return 31;
    }

    //! Fraction of the current month elapsed: day / days in this month.
    //! Used to size the date bar as "days into the month".
    function monthProgress() as Float {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var total = daysInMonth(info.year.toNumber(), info.month.toNumber());
        return info.day.toFloat() / total.toFloat();
    }

    //! Today's step count, or null when unavailable.
    function steps() as Number or Null {
        if (_steps == null && !_failed) {
            info();
        }
        return _steps;
    }

    //! Daily step goal, or null when unknown.
    function stepGoal() as Number or Null {
        steps();
        return _stepGoal;
    }

    //! One ActivityMonitor.Info read backs steps, goal, stress and respiration.
    private function info() as Void {
        try {
            var am = ActivityMonitor.getInfo();
            if (am != null) {
                _steps = am.steps.toNumber();
                _stepGoal = (am.stepGoal != null) ? am.stepGoal.toNumber() : null;
                _stress = (am.stressScore != null && am.stressScore >= 0)
                    ? am.stressScore.toNumber() : -1;
                _respiration = (am has :respirationRate && am.respirationRate != null)
                    ? am.respirationRate.toNumber() : -1;
            }
        } catch (e instanceof Toybox.Lang.Exception) {
            MCWF27ALog.error("Engine.info", e);
            _failed = true; // sensor stack unavailable; skip until next refresh
        }
    }

    //! Current heart rate, or null when no fresh reading.
    function heartRate() as Number or Null {
        if (_hr == null && !_failed) {
            var hr = null;
            try {
                var it = ActivityMonitor.getHeartRateHistory(1, true);
                if (it != null) {
                    var sample = it.next();
                    if (sample != null) {
                        hr = sample.heartRate;
                    }
                }
            } catch (e instanceof Toybox.Lang.Exception) {
                MCWF27ALog.error("Engine.heartRate", e);
                _failed = true;
            }
            if (hr != null && hr != ActivityMonitor.INVALID_HR_SAMPLE && hr > 0) {
                _hr = hr;
            } else {
                _hr = -1; // remember "no reading" for this cycle
            }
        }
        return _hr != null && _hr >= 0 ? _hr : null;
    }

    //! Battery percentage 0..100.
    function batteryPct() as Number {
        return System.getSystemStats().battery.toNumber();
    }

    //! Current stress score (approx. 0..100), or null if not supported.
    function stress() as Number or Null {
        if (_stress == null && !_failed) {
            info();
        }
        return _stress >= 0 ? _stress : null;
    }

    //! Current respiration rate (breaths/min), or null if not supported.
    function respiration() as Number or Null {
        if (_respiration == null && !_failed) {
            info();
        }
        // No Number.round() in Monkey C: add a half then truncate.
        return _respiration >= 0 ? ((_respiration + 0.5).toNumber()) : null;
    }

    //! Body Battery level (0..100), or null if not supported.
    function bodyBattery() as Number or Null {
        if (_bodyBattery == null && !_failed) {
            var v = null;
            try {
                if (Toybox has :SensorHistory) {
                    var it = SensorHistory.getBodyBatteryHistory({ :order => SensorHistory.ORDER_NEWEST_FIRST });
                    if (it != null) {
                        var sample = it.next();
                        if (sample != null) {
                            v = sample.data;
                        }
                    }
                }
            } catch (e instanceof Toybox.Lang.Exception) {
                MCWF27ALog.error("Engine.bodyBattery", e);
                _failed = true;
            }
            _bodyBattery = (v != null) ? v.toNumber() : -1;
        }
        return _bodyBattery != null && _bodyBattery >= 0 ? _bodyBattery : null;
    }

    //! Compass heading in degrees 0..359, or null when unavailable.
    function heading() as Number or Null {
        if (_heading == null) {
            try {
                if (Toybox has :Position) {
                    var info = Position.getInfo();
                    if (info != null && info.heading != null) {
                        var degrees = (info.heading * 180.0 / Math.PI).toNumber();
                        if (degrees < 0) {
                            degrees += 360;
                        }
                        _heading = degrees % 360;
                    } else {
                        _heading = -1;
                    }
                } else {
                    _heading = -1;
                }
            } catch (e instanceof Toybox.Lang.Exception) {
                MCWF27ALog.error("Engine.heading", e);
                _heading = -1;
            }
        }
        return _heading >= 0 ? _heading : null;
    }

}
