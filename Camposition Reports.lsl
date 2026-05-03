// ============================================================================
//  TEST 5 -- what does llGetCameraPos actually report?
// ============================================================================
//  Touch the HUD nine times in order.  After each touch, follow the
//  instructions printed to chat.  Send me the full chat afterward.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;

dbg(string s) {
    llOwnerSay("TEST5 :: " + s);
}

print_pos(string label) {
    vector p = llGetCameraPos();
    dbg(label + " llGetCameraPos = " + (string)p);
}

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
            dbg("baseline.  nothing forcing.  reading position.");
            print_pos("baseline");
            dbg("note where camera is visually.  then touch again.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            dbg("firing @setcam=n  (camera will snap to preset)");
            llOwnerSay("@setcam=n");
            print_pos("after @setcam=n");
            dbg("note where camera is visually.  then alt-drag");
            dbg("camera somewhere different.  then touch again.");
            return;
        }

        if (step == 4) {
            dbg("=== TOUCH 4 ===");
            dbg("you should have alt-dragged camera somewhere new.");
            dbg("reading position now:");
            print_pos("after alt-drag");
            dbg("note where camera is visually.  then touch again.");
            return;
        }

        if (step == 5) {
            if (!havePerms) { dbg("ERROR no perms"); return; }
            dbg("=== TOUCH 5 ===");
            vector av = llGetPos();
            vector camPos = av + <0.0, 0.0, 50.0>;
            dbg("LSL force to bird's-eye 50m up.  camera will move there.");
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        camPos,
                CAMERA_FOCUS,           av
            ]);
            print_pos("after LSL force locks-on");
            dbg("note where camera is visually (top of head from above).");
            dbg("then alt-drag camera somewhere different.");
            dbg("then touch again.");
            return;
        }

        if (step == 6) {
            dbg("=== TOUCH 6 ===");
            dbg("you should have alt-dragged camera away from bird's-eye.");
            dbg("reading position now:");
            print_pos("after alt-drag from bird's eye");
            dbg("note where camera is visually.  then touch again.");
            return;
        }

        if (step == 7) {
            dbg("=== TOUCH 7 ===");
            llClearCameraParams();
            llOwnerSay("@setcam=y");
            dbg("cleanup done.  test complete.  send me the chat.");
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
