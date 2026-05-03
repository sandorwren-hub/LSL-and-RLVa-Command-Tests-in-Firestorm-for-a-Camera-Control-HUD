// ============================================================================
//  TEST 3 -- does LSL with locks OFF track or force?
// ============================================================================
//
//  Test 2 confirmed llSetCameraParams overrides what @setcam=n set.
//  This test asks:  with CAMERA_POSITION_LOCKED = FALSE and
//  CAMERA_FOCUS_LOCKED = FALSE, does setting CAMERA_POSITION:
//    A) actively MOVE the camera there (force), or
//    B) just register the position as "last set" without moving the
//       camera (passive, ESC reverts there)?
//
//  Positions are chosen to be UNAMBIGUOUS at any zoom level:
//
//    Step 3 (locks ON):  camera 50m straight up from avatar, looking
//                         straight DOWN at avatar.  You will see the
//                         top of your head from above, like a bird's
//                         eye view.  Unmistakable.
//
//    Step 4 (locks OFF): camera 50m to the east, at avatar height,
//                         looking at avatar.  You will see your
//                         avatar from very far away, sideways.
//                         Unmistakable, and a different "world" from
//                         step 3.
//
//  SEQUENCE:
//    Touch 1:  request permissions.  Grant when asked.
//    Touch 2:  @setcam=n  (camera snaps to preset)
//    Touch 3:  LSL push to bird's-eye view, locks ON.  Confirm
//              visually:  you should see top of your head from above.
//    Touch 4:  LSL push to side view 50m east, locks OFF.  Tell me:
//              did camera MOVE to the side view (= force), or STAY
//              at bird's-eye (= passive)?
//
//  Then BEFORE next touch:  alt-drag the camera somewhere obviously
//                            different.  Press ESC.  Tell me:  does
//                            ESC return camera to side view (touch 4
//                            LSL set), to bird's-eye (touch 3 LSL
//                            set), to preset, or stay where you
//                            alt-dragged?
//
//    Touch 5:  print llGetCameraPos for comparison with what you see.
//
// ============================================================================

integer step = 0;
integer havePerms = FALSE;

dbg(string s) {
    llOwnerSay("TEST3 :: " + s);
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
            dbg("camera should now be at preset.  touch again for step 3.");
            return;
        }

        if (step == 3) {
            if (!havePerms) { dbg("ERROR no perms"); return; }
            vector av = llGetPos();
            vector camPos = av + <0.0, 0.0, 50.0>;   // 50m straight up
            vector focus  = av;                       // looking down at avatar
            dbg("step 3: LSL push BIRD'S EYE VIEW, locks ON");
            dbg("camPos=" + (string)camPos + "  focus=" + (string)focus);
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        camPos,
                CAMERA_FOCUS,           focus
            ]);
            dbg("you should see TOP OF YOUR HEAD from above.  touch again for step 4.");
            return;
        }

        if (step == 4) {
            if (!havePerms) { dbg("ERROR no perms"); return; }
            vector av = llGetPos();
            vector camPos = av + <50.0, 0.0, 0.0>;    // 50m east
            vector focus  = av;                        // looking at avatar
            dbg("step 4: LSL push SIDE VIEW 50m east, locks OFF");
            dbg("camPos=" + (string)camPos + "  focus=" + (string)focus);
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, FALSE,
                CAMERA_FOCUS_LOCKED,    FALSE,
                CAMERA_POSITION,        camPos,
                CAMERA_FOCUS,           focus
            ]);
            dbg("did camera MOVE to side view, or STAY at bird's eye?");
            dbg("then alt-drag camera elsewhere, press ESC, tell me what ESC did.");
            dbg("touch again for step 5.");
            return;
        }

        if (step == 5) {
            vector live = llGetCameraPos();
            dbg("step 5: llGetCameraPos returns " + (string)live);
            dbg("compare to what you VISUALLY see.  match or differ?");
            dbg("test complete.  reset script to repeat.");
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
}
