import Toybox.Lang;
import Toybox.Test;

//! Unit tests for the pure-logic helpers in MCWF27AUtil. Run with the
//! Connect IQ simulator (see doc/development.md):
//!   monkeyc ... -t  ->  monkeydo <prg> <device> /t
//! Checks are inlined per test: the unit-test code generator only emits
//! (:test)-annotated functions, so shared helper methods are not available.
class MCWF27ATests {

    (:test)
    function testFormatHour24Hour(logger as Test.Logger) as Boolean {
        var ok = true;
        if (MCWF27AUtil.formatHourValue(0, true).equals("00") == false) {
            logger.error("24h: 0 should be 00");
            ok = false;
        }
        if (MCWF27AUtil.formatHourValue(13, true).equals("13") == false) {
            logger.error("24h: 13 should be 13");
            ok = false;
        }
        if (MCWF27AUtil.formatHourValue(23, true).equals("23") == false) {
            logger.error("24h: 23 should be 23");
            ok = false;
        }
        return ok;
    }

    (:test)
    function testFormatHour12Hour(logger as Test.Logger) as Boolean {
        var ok = true;
        if (MCWF27AUtil.formatHourValue(0, false).equals("12") == false) {
            logger.error("12h: 0 should be 12");
            ok = false;
        }
        if (MCWF27AUtil.formatHourValue(12, false).equals("12") == false) {
            logger.error("12h: 12 should be 12");
            ok = false;
        }
        if (MCWF27AUtil.formatHourValue(13, false).equals("01") == false) {
            logger.error("12h: 13 should be 01");
            ok = false;
        }
        if (MCWF27AUtil.formatHourValue(23, false).equals("11") == false) {
            logger.error("12h: 23 should be 11");
            ok = false;
        }
        return ok;
    }

    (:test)
    function testHeadingDirectionBoundaries(logger as Test.Logger) as Boolean {
        var ok = true;
        // Each pair is (heading, expected label) at a sector boundary.
        var headings = [0, 22, 23, 67, 68, 112, 113, 157, 158, 202, 203,
            247, 248, 292, 293, 337, 338];
        var expected = ["N", "N", "NE", "NE", "E", "E", "SE", "SE", "S",
            "S", "SW", "SW", "W", "W", "NW", "NW", "N"];
        for (var i = 0; i < headings.size(); ++i) {
            var actual = MCWF27AUtil.headingDirection(headings[i].toNumber());
            if (actual.equals(expected[i]) == false) {
                logger.error("heading " + headings[i] + ": expected "
                    + expected[i] + " but got " + actual);
                ok = false;
            }
        }
        return ok;
    }

    (:test)
    function testHeadingText(logger as Test.Logger) as Boolean {
        var ok = true;
        if (MCWF27AUtil.headingText(null).equals("--°") == false) {
            logger.error("headingText(null) should be --°");
            ok = false;
        }
        if (MCWF27AUtil.headingText(45).equals("NE 45°") == false) {
            logger.error("headingText(45) should be NE 45°");
            ok = false;
        }
        return ok;
    }

    (:test)
    function testShortNum(logger as Test.Logger) as Boolean {
        var ok = true;
        if (MCWF27AUtil.shortNum(0).equals("0") == false) {
            logger.error("shortNum(0) should be 0");
            ok = false;
        }
        if (MCWF27AUtil.shortNum(9999).equals("9999") == false) {
            logger.error("shortNum(9999) should be 9999");
            ok = false;
        }
        if (MCWF27AUtil.shortNum(10000).equals("10.0k") == false) {
            logger.error("shortNum(10000) should be 10.0k");
            ok = false;
        }
        if (MCWF27AUtil.shortNum(15600).equals("15.6k") == false) {
            logger.error("shortNum(15600) should be 15.6k");
            ok = false;
        }
        return ok;
    }

    (:test)
    function testDaysInMonth(logger as Test.Logger) as Boolean {
        var ok = true;
        var months = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
        var expected = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
        for (var i = 0; i < months.size(); ++i) {
            var actual = MCWF27AEngine.daysInMonth(2023, months[i]);
            if (actual != expected[i]) {
                logger.error("2023 month " + months[i] + ": expected "
                    + expected[i] + " days but got " + actual);
                ok = false;
            }
        }

        var years = [2024, 1900, 2000, 2100, 2400];
        var februaryDays = [29, 28, 29, 28, 29];
        for (var i = 0; i < years.size(); ++i) {
            var actual = MCWF27AEngine.daysInMonth(years[i], 2);
            if (actual != februaryDays[i]) {
                logger.error("February " + years[i] + ": expected "
                    + februaryDays[i] + " days but got " + actual);
                ok = false;
            }
        }
        return ok;
    }
}
