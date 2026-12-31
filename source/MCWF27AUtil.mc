import Toybox.Lang;
import Toybox.System;

//! Small formatting helpers shared by layouts.
class MCWF27AUtil {

    //! Format the hour of a ClockTime honoring the 12/24 h device setting.
    //! Always zero padded to two digits, e.g. "05" or "00".
    static function formatHour(clockTime as ClockTime) as String {
        return formatHourValue(clockTime.hour, System.getDeviceSettings().is24Hour);
    }

    //! Same as formatHour() but takes the 12/24 h flag directly so it can be
    //! unit tested without a device setting.
    static function formatHourValue(hour as Number, is24Hour as Boolean) as String {
        var hours = hour;
        if (!is24Hour) {
            hours = hours % 12;
            if (hours == 0) {
                hours = 12;
            }
        }
        return hours.format("%02d");
    }

    //! 16-point compass label for a heading in degrees (0..359).
    static function headingDirection(heading as Number) as String {
        if (heading < 23 || heading >= 338) {
            return "N";
        } else if (heading < 68) {
            return "NE";
        } else if (heading < 113) {
            return "E";
        } else if (heading < 158) {
            return "SE";
        } else if (heading < 203) {
            return "S";
        } else if (heading < 248) {
            return "SW";
        } else if (heading < 293) {
            return "W";
        }
        return "NW";
    }

    //! Compass readout text: "--°" when the heading is unavailable, else
    //! e.g. "NE 45°".
    static function headingText(heading as Number or Null) as String {
        if (heading == null) {
            return "--°";
        }
        return headingDirection(heading) + " " + heading.toString() + "°";
    }

    //! Compact step counts: 12345 -> "12.3k"; below 10000 the plain number.
    static function shortNum(value as Number) as String {
        if (value >= 10000) {
            return (value * 1.0 / 1000).format("%.1f") + "k";
        }
        return value.toString();
    }

}
