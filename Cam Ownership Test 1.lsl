// ============================================================================
//  TEST 2 -- can llSetCameraParams override ESC revert target?
// ============================================================================
//
//  Test 1 found that @setcam=n snaps the camera to the user's preset
//  AND sets that preset as ESC's revert target.  Even after @setcam=y
//  release, ESC keeps going back to the preset.
//
//  This test asks:  can llSetCameraParams set a NEW ESC-revert target
//  that overrides the preset?
//
//  SEQUENCE:
//    Touch 1:  request camera permissions (grant when asked)
//    Touch 2:  fire @setcam=n  (camera snaps to preset; preset is
//              ESC's target)
//    Touch 3:  fire llSetCameraParams to push the camera 5m above
//              and behind your avatar.  Camera should move there.
//    Touch 4:  fire @setcam=y  (release ownership)
//
//  After touch 3, BEFORE touch 4:  press ESC.  Does the camera revert
//                                   to the preset (= llSetCameraParams
//                                   did NOT override) or stay at the
//                                   high-back position (= LSL DID
//                                   override)?
//
//  After touch 4 (release):  press ESC again.  Does it go to the
//                            preset, the LSL position, or stay put?
//
//  Tell me both answers.
//
// ============================================================================

integer step = 0;
integer havePerms = FALSE;

default {
    state_entry() {
        llOwnerSay("TEST 2 ready.  Touch to begin.");
        llOwnerSay("Step 1 will request camera permissions.");
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;

        step = step + 1;

        if (step == 1) {
            llOwnerSay("Step 1:  requesting camera permissions.");
            llRequestPermissions(llGetOwner(),
                PERMISSION_CONTROL_CAMERA | PERMISSION_TRACK_CAMERA);
            return;
        }

        if (step == 2) {
            llOwnerSay("Step 2:  firing @setcam=n  (expect snap to preset)");
            llOwnerSay("@setcam=n");
            llOwnerSay("Now press ESC if you want to confirm preset is ESC target.");
            llOwnerSay("Then touch again for step 3.");
            return;
        }

        if (step == 3) {
            llOwnerSay("Step 3:  firing llSetCameraParams to push camera 5m up and back.");
            vector av = llGetPos();
            vector camPos = av + <0.0, -5.0, 5.0>;
            vector focus  = av;
            if (havePerms) {
                llSetCameraParams([
                    CAMERA_ACTIVE,   TRUE,
                    CAMERA_POSITION, camPos,
                    CAMERA_FOCUS,    focus
                ]);
                llOwnerSay("LSL camera set to " + (string)camPos + " looking at " + (string)focus);
                llOwnerSay("Now press ESC.  Tell me where the camera goes.");
                llOwnerSay("Then touch again for step 4 (release).");
            } else {
                llOwnerSay("ERROR:  no camera permissions.  Reset script and try again.");
            }
            return;
        }

        if (step == 4) {
            llOwnerSay("Step 4:  firing @setcam=y  (release ownership)");
            llOwnerSay("@setcam=y");
            llOwnerSay("Now press ESC.  Tell me where the camera goes.");
            llOwnerSay("Test complete.  Reset script to repeat.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            llOwnerSay("Permissions granted.  Touch again for step 2.");
        } else {
            llOwnerSay("Permissions denied or partial.  Reset script and grant both.");
        }
    }
}
