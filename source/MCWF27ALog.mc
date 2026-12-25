import Toybox.Lang;
import Toybox.System;

//! Central exception logging. Every guarded entry point funnels here so
//! errors surface in the Debug Console / simulator log instead of silently
//! wedging the watch face.
class MCWF27ALog {

    static const ENABLED = true;

    static function error(context as String, e as Exception) as Void {
        var msg = "[MCWF27A] ERROR " + context + ": ";
        msg += (e != null) ? e.getErrorMessage() : "null exception";
        System.println(msg);
    }

    static function debug(message as String) as Void {
        System.println("[MCWF27A] " + message);
    }
}

//! Guard helper: run fn.call() under try/catch, log and swallow.
//! (Monkey C has no closures-as-objects lighter than Method; each caller
//! keeps its own try/catch but reports through this class.)
