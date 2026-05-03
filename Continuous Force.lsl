// ============================================================================
//  TEST 8 -- continuous @campos:force, touch-driven sub-tests
// ============================================================================
//  The timer fires @campos:force + @camfocus:force 22x/sec to the
//  SAME bird's-eye position from touch 3 onward.  It keeps firing
//  until you touch step 9 (cleanup).  No time limit on any sub-test.
//
//  Touch when YOU are ready to move to the next observation.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
integer firing = FALSE;
vector heldPos;
vector heldFoc;

dbg(string s) {
    llOwnerSay("TEST8 :: " + s);
}

string v2r(vector v) { return (string)v.x + "/" + (string)v.y + "/" + (string)v.z; }

default {
    state_entry() {
        dbg("ready.  touch to begin.");
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        step = step + 1;

        if (step == 1) {
            dbg("=== TOUCH 1 ===");
            dbg("requesting camera permissions.  grant when asked.");
            llRequestPermissions(llGetOwner(),
                PERMISSION_CONTROL_CAMERA | PERMISSION_TRACK_CAMERA);
            return;
        }

        if (step == 2) {
            dbg("=== TOUCH 2 ===");
            dbg("setting up:  @setcam=n + initial force to bird's-eye");
            llOwnerSay("@setcam=n");
            vector av = llGetPos();
            heldPos = av + <0.0, 0.0, 50.0>;
            heldFoc = av;
            llOwnerSay("@campos:" + v2r(heldPos) + "=force");
            llOwnerSay("@camfocus:" + v2r(heldFoc) + "=force");
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        heldPos,
                CAMERA_FOCUS,           heldFoc
            ]);
            dbg("camera should be at BIRD'S EYE.  touch for step 3 to start firing.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            dbg("starting timer:  @campos:force + @camfocus:force at 22x/sec");
            dbg("from now until cleanup, the rig is firing continuously.");
            dbg("just WATCH first.  any flicker, twitch, jitter?");
            dbg("touch step 4 when ready to test alt-drag.");
            firing = TRUE;
            llSetTimerEvent(0.045);
            return;
        }

        if (step == 4) {
            dbg("=== TOUCH 4 ===");
            dbg("now try ALT-DRAG.  does the camera fight you, snap back,");
            dbg("or feel free?  take your time.");
            dbg("touch step 5 when ready to test Ctrl+0.");
            return;
        }

        if (step == 5) {
            dbg("=== TOUCH 5 ===");
            dbg("now try CTRL+0  (zoom in).  does it work, fight, or blocked?");
            dbg("touch step 6 when ready to test Ctrl+8.");
            return;
        }

        if (step == 6) {
            dbg("=== TOUCH 6 ===");
            dbg("now try CTRL+8  (zoom out).  works, fights, or blocked?");
            dbg("touch step 7 when ready to test scroll wheel.");
            return;
        }

        if (step == 7) {
            dbg("=== TOUCH 7 ===");
            dbg("now try SCROLL WHEEL.  works, fights, or blocked?");
            dbg("touch step 8 when ready to test ESC.");
            return;
        }

        if (step == 8) {
            dbg("=== TOUCH 8 ===");
            dbg("now press ESC.  where does the camera go?");
            dbg("touch step 9 for cleanup.");
            return;
        }

        if (step == 9) {
            dbg("=== TOUCH 9 ===");
            firing = FALSE;
            llSetTimerEvent(0.0);
            llOwnerSay("@campos=y,@camfocus=y,@setcam=y");
            dbg("cleanup done.  send me the chat plus your observations.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            dbg("permissions granted.  touch again for next step.");
        } else {
            dbg("permissions denied or partial.");
        }
    }

    timer() {
        if (!firing) {
            llSetTimerEvent(0.0);
            return;
        }
        llOwnerSay("@campos:" + v2r(heldPos) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
    }
}
