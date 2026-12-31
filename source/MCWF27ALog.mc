import Toybox.Lang;
import Toybox.System;

//! Central exception logging. Every guarded entry point funnels here so
//! errors surface in the Debug Console / simulator log instead of silently
//! wedging the watch face.
class MCWF27ALog {

    static function error(context as String, e as Exception) as Void {
        var msg = "[MCWF27A] ERROR " + context + ": ";
        msg += (e != null) ? e.getErrorMessage() : "null exception";
        System.println(msg);
    }
}