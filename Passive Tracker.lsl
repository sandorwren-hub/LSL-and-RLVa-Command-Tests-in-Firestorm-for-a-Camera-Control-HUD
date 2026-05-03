// ============================================================================
//  TEST 4 -- locks OFF, LSL pos = current camera pos.  jitter or not?
// ============================================================================
//
//  Test 3 found that LSL with locks OFF still moves the camera --
//  some "softened" pull toward the requested position.  That would
//  jitter if we update continuously to track the live view.
//
//  This test asks:  if we set CAMERA_POSITION to llGetCameraPos()
//  itself (no delta), does the camera stay completely still, or does
//  it still pull/jitter?
//
//  If COMPLETELY STILL:  we can update LSL to the live position 22x
//                         per second with no visual effect.  ESC will
//                         then revert to "what the user sees."  Clean
//                         passive tracker.
//
//  If JITTERS:           continuous updates are not safe.  We need
//                         a different mechanism for ESC-revert.
//
//  SEQUENCE:
//    Touch 1:  request permissions.  Grant.
//    Touch 2:  @setcam=n  (snap to preset)
//    Touch 3:  start a 22x/sec timer that calls
//                  llSetCameraParams([CAMERA_ACTIVE, TRUE,
//                                     CAMERA_POSITION_LOCKED, FALSE,
//                                     CAMERA_POSITION, llGetCameraPos()])
//              for 5 seconds.  Move the camera with alt-drag during
//              this.  Tell me:  does the camera feel WEIGHTED, JITTERY,
//              LAGGY, or NORMAL?
//    Touch 4:  test ends.  Then alt-drag camera somewhere new, press
//              ESC.  Tell me where ESC put the camera.
//    Touch 5:  llClearCameraParams + report.  Reset complete.
//
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
integer trackerOn = FALSE;
integer trackTicks = 0;

dbg(string s) {
    llOwnerSay("TEST4 :: " + s);
}

default {
    state_entry() {
        dbg("ready.  touch to begin.  step 1 will request permissions.");
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        step = step + 1;

        if (step == 1) {
            dbg("step 1: requesting camera permissions");
            llRequestPermissions(llGetOwner(),
                PERMISSION_CONTROL_CAMERA | PERMISSION_TRACK_CAMERA);
            return;
        }

        if (step == 2) {
            dbg("step 2: firing @setcam=n  (expect snap to preset)");
            llOwnerSay("@setcam=n");
            dbg("camera at preset.  touch again for step 3.");
            return;
        }

        if (step == 3) {
            if (!havePerms) { dbg("ERROR no perms"); return; }
            dbg("step 3: starting passive tracker for 5 seconds (110 ticks)");
            dbg("MOVE THE CAMERA with alt-drag NOW during the test.");
            dbg("tell me:  weighted, jittery, laggy, or normal?");
            trackerOn  = TRUE;
            trackTicks = 0;
            llSetTimerEvent(0.045);
            return;
        }

        if (step == 4) {
            dbg("step 4: tracker stopped.  alt-drag camera somewhere new, press ESC.");
            dbg("tell me where ESC put the camera.");
            dbg("touch again for step 5.");
            trackerOn = FALSE;
            llSetTimerEvent(0.0);
            return;
        }

        if (step == 5) {
            llClearCameraParams();
            llOwnerSay("@setcam=y");
            dbg("step 5: cleared LSL, released setcam.  reset script to repeat.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            dbg("permissions granted.  touch again for step 2.");
        } else {
            dbg("permissions denied or partial.  reset and grant both.");
        }
    }

    timer() {
        if (!trackerOn) {
            llSetTimerEvent(0.0);
            return;
        }
        vector live = llGetCameraPos();
        llSetCameraParams([
            CAMERA_ACTIVE,          TRUE,
            CAMERA_POSITION_LOCKED, FALSE,
            CAMERA_POSITION,        live
        ]);
        trackTicks = trackTicks + 1;
        // Stop after ~5 seconds (110 ticks at 0.045s)
        if (trackTicks >= 110) {
            trackerOn = FALSE;
            llSetTimerEvent(0.0);
            dbg("tracker stopped after 5 seconds.  touch for step 4.");
        }
    }
}
