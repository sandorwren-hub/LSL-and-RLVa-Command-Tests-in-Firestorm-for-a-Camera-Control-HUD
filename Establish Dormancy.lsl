// ============================================================================
//  TEST 11A -- establish dormancy (clear checkpoints)
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
vector heldPos;
vector heldFoc;

dbg(string s) {
    llOwnerSay("TEST11A :: " + s);
}

string v2r(vector v) { return (string)v.x + "/" + (string)v.y + "/" + (string)v.z; }

force_to_held() {
    llOwnerSay("@campos:" + v2r(heldPos) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
    if (havePerms) {
        llSetCameraParams([
            CAMERA_ACTIVE,          TRUE,
            CAMERA_POSITION_LOCKED, TRUE,
            CAMERA_FOCUS_LOCKED,    TRUE,
            CAMERA_POSITION,        heldPos,
            CAMERA_FOCUS,           heldFoc
        ]);
    }
}

default {
    state_entry() {
        dbg("--- TEST 11A READY ---");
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
            heldPos = av + <0.0, 0.0, 50.0>;
            heldFoc = av;
            llOwnerSay("@setcam=n");
            force_to_held();
            dbg("");
            dbg(">>> QUESTION: did camera move to BIRD'S EYE view?");
            dbg(">>> (looking straight down at top of head from above)");
            dbg(">>> tell me YES or NO before touching again.");
            return;
        }

        if (step == 3) {
            dbg("=== STEP 3: WAIT FOR ALT-DRAG ===");
            dbg("");
            dbg(">>> ACTION REQUIRED: ALT-DRAG the camera away from");
            dbg(">>>    bird's eye to a clearly different view.");
            dbg(">>> tell me when done, then touch again.");
            return;
        }

        if (step == 4) {
            dbg("=== STEP 4: TEST DORMANCY ===");
            dbg("re-firing force NOW...");
            force_to_held();
            dbg("");
            dbg(">>> QUESTION: did the camera SNAP BACK to bird's eye,");
            dbg(">>>    or STAY where you alt-dragged?");
            dbg(">>> tell me before touching again.");
            return;
        }

        if (step == 5) {
            dbg("=== STEP 5: TEST 11A COMPLETE ===");
            dbg("based on result, we decide what's next.");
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
}
