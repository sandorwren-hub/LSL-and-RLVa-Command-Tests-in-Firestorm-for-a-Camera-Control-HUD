// ============================================================================
//  TEST 7 -- which release commands cause a visual snap?
// ============================================================================
//  Setup:  start with @setcam=n + @campos:force + @camfocus:force +
//          llSetCameraParams locked.  All restrictions active at a
//          known framing.  Then release each one, one at a time,
//          and observe whether the camera visually snaps.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;

dbg(string s) {
    llOwnerSay("TEST7 :: " + s);
}

print_pos(string label) {
    vector p = llGetCameraPos();
    dbg(label + " llGetCameraPos = " + (string)p);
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
            dbg("setting up:  @setcam=n + force position + force focus +");
            dbg("              LSL lock at bird's-eye view.");
            llOwnerSay("@setcam=n");
            vector av = llGetPos();
            vector camPos = av + <0.0, 0.0, 50.0>;
            vector focusPt = av;
            llOwnerSay("@campos:" + v2r(camPos) + "=force");
            llOwnerSay("@camfocus:" + v2r(focusPt) + "=force");
            llOwnerSay("@setcam_fov:1.0472=force,@setcam_fovmin:1.0472=force,@setcam_fovmax:1.0472=force");
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        camPos,
                CAMERA_FOCUS,           focusPt
            ]);
            print_pos("after full setup");
            dbg("camera should be at BIRD'S EYE view (top of head).");
            dbg("if so, all locks took.  touch for step 3.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            dbg("releasing @campos=y  (position only)");
            llOwnerSay("@campos=y");
            print_pos("after @campos=y");
            dbg("did camera VISUALLY move?  to where?");
            dbg("touch for step 4.");
            return;
        }

        if (step == 4) {
            dbg("=== TOUCH 4 ===");
            dbg("releasing @camfocus=y  (focus only)");
            llOwnerSay("@camfocus=y");
            print_pos("after @camfocus=y");
            dbg("did camera VISUALLY move?  to where?");
            dbg("touch for step 5.");
            return;
        }

        if (step == 5) {
            dbg("=== TOUCH 5 ===");
            dbg("releasing FOV bracket (@setcam_fov=y plus min/max)");
            llOwnerSay("@setcam_fov=y,@setcam_fovmin=y,@setcam_fovmax=y");
            print_pos("after FOV release");
            dbg("did camera VISUALLY move?  to where?");
            dbg("touch for step 6.");
            return;
        }

        if (step == 6) {
            dbg("=== TOUCH 6 ===");
            dbg("calling llClearCameraParams  (drop LSL state)");
            llClearCameraParams();
            print_pos("after llClearCameraParams");
            dbg("did camera VISUALLY move?  to where?");
            dbg("touch for step 7.");
            return;
        }

        if (step == 7) {
            dbg("=== TOUCH 7 ===");
            dbg("releasing @setcam=y  (master ownership)");
            llOwnerSay("@setcam=y");
            print_pos("after @setcam=y");
            dbg("did camera VISUALLY move?  to where?");
            dbg("test complete.  send me the chat plus visual notes.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            dbg("permissions granted.  touch again for next step.");
        } else {
            dbg("permissions denied or partial.  reset and grant both.");
        }
    }
}
