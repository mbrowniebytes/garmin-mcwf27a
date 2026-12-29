import Toybox.Lang;
import Toybox.System;

//! Small formatting helpers shared by layouts.
class MCWF27AUtil {

    //! Clock time minute-of-day (0..1439) plus running seconds for smooth bars.
    static function minuteOfDay() as Number {
        var t = System.getClockTime();
        return t.hour * 60 + t.min;
    }

    //! Format the hour of a ClockTime honoring the 12/24 h device setting.
    //! Always zero padded to two digits, e.g. "05" or "00".
    static function formatHour(clockTime as ClockTime) as String {
        var is24 = System.getDeviceSettings().is24Hour;
        var hours = clockTime.hour;
        if (!is24) {
            hours = hours % 12;
            if (hours == 0) {
                hours = 12;
            }
        }
        return hours.format("%02d");
    }

    //! Clamp a value into 0..1.
    static function clamp01(v as Float) as Float {
        if (v < 0.0) {
            return 0.0;
        }
        if (v > 1.0) {
            return 1.0;
        }
        return v;
    }
}
