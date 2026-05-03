// ============================================================================
//  TEST 9 -- does dormant force wake up after user stops moving?
// ============================================================================
//  Setup:  @setcam=n + continuous force to bird's-eye.
//  Sequence:
//    Touch 1: permissions
//    Touch 2: setup, camera at bird's-eye
//    Touch 3: timer starts firing.  Watch — should be still.
//    Touch 4: alt-drag camera AWAY from bird's-eye.  Stop moving.
//             Wait several seconds while NOT touching anything.
//             Does the camera pull BACK to bird's-eye, or stay where
//             you dragged it to?
//    Touch 5: report position via llGetCameraPos.  Cleanup.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
integer firing = FALSE;
vector heldPos;
vector heldFoc;

dbg(string s) {
    llOwnerSay("TEST9 :: " + s);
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
            dbg("camera at bird's-eye.  touch for step 3.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            dbg("timer firing @campos:force + @camfocus:force at 22x/sec");
            dbg("camera should be still.  touch for step 4 when ready.");
            firing = TRUE;
            llSetTimerEvent(0.045);
            return;
        }

        if (step == 4) {
            dbg("=== TOUCH 4 ===");
            dbg("now ALT-DRAG the camera AWAY from bird's-eye.");
            dbg("then STOP touching anything.");
            dbg("wait several seconds without input.");
            dbg("does the camera pull BACK to bird's-eye, or stay where");
            dbg("you dragged it?");
            dbg("touch step 5 when you've waited and observed.");
            return;
        }

        if (step == 5) {
            dbg("=== TOUCH 5 ===");
            vector p = llGetCameraPos();
            dbg("llGetCameraPos = " + (string)p);
            dbg("compare to bird's-eye " + (string)heldPos);
            firing = FALSE;
            llSetTimerEvent(0.0);
            llOwnerSay("@campos=y,@camfocus=y,@setcam=y");
            dbg("cleanup done.  send me the chat plus visual notes.");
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
