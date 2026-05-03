// ============================================================================
//  TEST 6 -- does @campos:force work after user has alt-dragged?
// ============================================================================
//  Touch the HUD in order.  Each touch tells you what to do next.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;

dbg(string s) {
    llOwnerSay("TEST6 :: " + s);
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
            dbg("firing @setcam=n  (camera will snap to preset)");
            llOwnerSay("@setcam=n");
            print_pos("after @setcam=n");
            dbg("note where camera is.  then alt-drag camera somewhere new.");
            dbg("then touch again.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            dbg("you should have alt-dragged.");
            print_pos("after alt-drag");
            vector av = llGetPos();
            vector camPos = av + <0.0, 0.0, 50.0>;
            dbg("now firing @campos:force to bird's-eye " + (string)camPos);
            llOwnerSay("@campos:" + v2r(camPos) + "=force");
            dbg("did camera VISUALLY move to bird's-eye?");
            dbg("then touch again to read position.");
            return;
        }

        if (step == 4) {
            dbg("=== TOUCH 4 ===");
            print_pos("after @campos:force");
            dbg("compare to bird's eye coords above.");
            dbg("then alt-drag camera somewhere new.");
            dbg("then touch again.");
            return;
        }

        if (step == 5) {
            dbg("=== TOUCH 5 ===");
            print_pos("after second alt-drag");
            dbg("did the alt-drag work?  or did @campos hold you?");
            dbg("then touch again to release.");
            return;
        }

        if (step == 6) {
            dbg("=== TOUCH 6 ===");
            llOwnerSay("@campos=y");
            dbg("released @campos.  position now:");
            print_pos("after @campos=y");
            dbg("then touch for cleanup.");
            return;
        }

        if (step == 7) {
            dbg("=== TOUCH 7 ===");
            llOwnerSay("@setcam=y");
            dbg("released @setcam.  test complete.  send me the chat.");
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
