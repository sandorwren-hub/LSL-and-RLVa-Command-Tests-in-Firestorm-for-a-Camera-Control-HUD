// ============================================================================
//  TEST 12 -- does sequential changing position (pan-style) bypass dormancy?
// ============================================================================
//  Test 11 found that re-firing force to the SAME position after user
//  alt-drag is dormant.  But pan playback fires force to a SEQUENCE
//  of CHANGING positions, and works in real-world rigs.
//
//  This test asks:  if force fires to a moving target (different
//  position each tick), does that bypass dormancy?
//
//  SEQUENCE:
//    Touch 1: permissions
//    Touch 2: @setcam=n + force to bird's eye.  ALT-DRAG away.
//    Touch 3: confirm dormancy with single re-fire to bird's eye.
//             camera should stay where you dragged.
//    Touch 4: starts a 5-second moving pan -- force fires every tick
//             to a position that moves smoothly from one corner to
//             another (10m horizontal sweep).  watch the camera.
//             does it move with the pan, or stay where you alt-dragged?
//    Touch 5: cleanup.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
integer panActive = FALSE;
integer panTicks = 0;
vector startPos;
vector endPos;
vector heldFoc;
vector dormantPos;  // where we tried to hold first

dbg(string s) {
    llOwnerSay("TEST12 :: " + s);
}

string v2r(vector v) { return (string)v.x + "/" + (string)v.y + "/" + (string)v.z; }

default {
    state_entry() {
        dbg("--- TEST 12 READY ---");
        dbg("touch to begin step 1.");
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        step = step + 1;

        if (step == 1) {
            dbg("=== STEP 1: PERMISSIONS ===");
            llRequestPermissions(llGetOwner(),
                PERMISSION_CONTROL_CAMERA | PERMISSION_TRACK_CAMERA);
            return;
        }

        if (step == 2) {
            dbg("=== STEP 2: SNAP TO BIRD'S EYE ===");
            vector av = llGetPos();
            dormantPos = av + <0.0, 0.0, 50.0>;
            heldFoc = av;
            llOwnerSay("@setcam=n");
            llOwnerSay("@campos:" + v2r(dormantPos) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        dormantPos,
                CAMERA_FOCUS,           heldFoc
            ]);
            dbg("");
            dbg(">>> camera should be at BIRD'S EYE.");
            dbg(">>> now ALT-DRAG away to a clearly different view.");
            dbg(">>> tell me when done, then touch step 3.");
            return;
        }

        if (step == 3) {
            dbg("=== STEP 3: CONFIRM DORMANCY ===");
            llOwnerSay("@campos:" + v2r(dormantPos) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
            dbg("");
            dbg(">>> single re-fire of same position.");
            dbg(">>> did camera STAY where you alt-dragged?");
            dbg(">>> tell me, then touch step 4.");
            return;
        }

        if (step == 4) {
            dbg("=== STEP 4: PAN STYLE MOVING TARGET ===");
            vector av = llGetPos();
            // Sweep from 10m west to 10m east at avatar height,
            // looking at avatar.
            startPos = av + <-10.0, 0.0, 5.0>;
            endPos   = av + <10.0,  0.0, 5.0>;
            heldFoc  = av;
            panActive = TRUE;
            panTicks  = 0;
            llSetTimerEvent(0.045);
            dbg("");
            dbg(">>> 5-second pan from west to east starting NOW.");
            dbg(">>> watch the camera.  does it move with the pan,");
            dbg(">>> or stay where you alt-dragged?");
            dbg(">>> tell me when done.  then touch step 5 for cleanup.");
            return;
        }

        if (step == 5) {
            dbg("=== STEP 5: CLEANUP ===");
            panActive = FALSE;
            llSetTimerEvent(0.0);
            llOwnerSay("@campos=y,@camfocus=y,@setcam=y");
            dbg("done.  send chat plus visual notes.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            dbg("permissions granted.  touch to continue.");
        } else {
            dbg("permissions denied or partial.");
        }
    }

    timer() {
        if (!panActive) {
            llSetTimerEvent(0.0);
            return;
        }
        panTicks = panTicks + 1;
        // Linear interpolation from startPos to endPos over 110 ticks (~5s)
        float t = (float)panTicks / 110.0;
        if (t > 1.0) t = 1.0;
        vector p = startPos + (endPos - startPos) * t;
        llOwnerSay("@campos:" + v2r(p) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
        if (havePerms) {
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        p,
                CAMERA_FOCUS,           heldFoc
            ]);
        }
        if (panTicks >= 110) {
            panActive = FALSE;
            llSetTimerEvent(0.0);
            dbg("pan complete.  touch step 5.");
        }
    }
}
