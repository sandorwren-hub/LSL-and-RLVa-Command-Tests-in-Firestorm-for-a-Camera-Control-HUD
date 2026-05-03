# Firestorm Camera Control: LSL + RLVa Test Archive

In-world test results documenting how Linden Scripting Language (LSL) camera functions and RLVa camera commands behave in the Firestorm viewer when run as a worn HUD attachment.

These tests were written and run on Saturday May 2, 2026, to characterize specific aspects of camera control: ownership claims, force behavior, ESC reversion targets, release sequences, continuous force firing, and persistence of state across user input.

All observations are recorded as observed in-world. Interpretations are kept separate from observations.

---

## Source Provenance

Each test in this archive is marked **INWORLD** or **RECREATED**:

- **INWORLD**: The script source comes directly from the file saved out of Firestorm after running the test in-world. This is the exact code that was executed.
- **RECREATED**: The script source was reconstructed from memory after the original was discarded during the session. The recreated version is functionally equivalent to what was run, but if any detail looks wrong when cross-referenced against the test results, the recreation is the suspect.

Provenance summary:

- **Test 1** — RECREATED
- **Test 2** — INWORLD
- **Test 3** — INWORLD
- **Test 4** — INWORLD
- **Test 5** — INWORLD
- **Test 6** — INWORLD
- **Test 7** — INWORLD
- **Test 8** — INWORLD
- **Test 9** — INWORLD
- **Test 10** — RECREATED
- **Test 11A** — INWORLD
- **Test 11B** — RECREATED
- **Test 12** — INWORLD

---

## Off-Limits Commands

These commands are suspected to write to the user's Firestorm camera presets (Front, Rear, Group, Object) and were NOT tested out of an abundance of caution:

- `@setcam_eyeoffset` family
- `@setcam_focusoffset` family
- `@setcam_focus` (suspected; needs verification)

---

## Test 1 — @setcam=n master ownership

**Source file:** `Test1_setcam_ownership.lsl`  
**Provenance:** RECREATED

### Results

**Setup:** Worn HUD prim. Touch fires `@setcam=n`. Touch again to release.

**User input observed under `@setcam=n`:**
- Firestorm camera presets: blocked
- Ctrl+0 (zoom in): works
- Ctrl+8 (zoom out): works
- Alt-left-click on object (alt-zoom): works
- Alt-drag (orbit): works
- Scroll wheel: works
- Mouselook entry: works
- ESC: when camera is at the preset, ESC does nothing visible. When the user has manually moved the camera away from the preset, ESC returns the camera to the preset.

**Side observation:** Touching the prim that fires `@setcam=n` snapped the camera to whatever Firestorm preset was currently active, regardless of where the user had manually moved the camera before touching. Replicated.

### Source code

```lsl
// ============================================================================
//  TEST 1 -- @setcam=n  (master camera ownership)
// ============================================================================
//
//  This script does ONE thing:  fires @setcam=n once at touch, then
//  fires @setcam=y at next touch.  Nothing else.  No locks, no
//  position commands, no focus commands.  Just the master ownership
//  toggle.
//
//  WHAT TO TEST WHILE OWNED (after first touch):
//    1. Try to switch a Firestorm camera preset.  Does it switch?
//    2. Try Ctrl+0 (zoom in).
//    3. Try Ctrl+8 (zoom out).
//    4. Try alt-left-click on something (alt-zoom).
//    5. Try alt-drag (orbit).
//    6. Try scroll wheel.
//    7. Try entering Mouselook (M key).
//    8. Try ESC.
//
//  Tell me which WORK and which are BLOCKED.
//  Touch a second time to release ownership (@setcam=y).
//
// ============================================================================

integer owned = FALSE;

default {
    state_entry() {
        llOwnerSay("TEST 1 ready.  Touch to fire @setcam=n.");
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        if (!owned) {
            owned = TRUE;
            llOwnerSay("Firing @setcam=n  (claiming ownership)");
            llOwnerSay("@setcam=n");
            llOwnerSay("Now test:  presets, Ctrl+0, Ctrl+8, alt-click, alt-drag, scroll, Mouselook, ESC.");
            llOwnerSay("Touch again to release.");
        } else {
            owned = FALSE;
            llOwnerSay("Firing @setcam=y  (releasing ownership)");
            llOwnerSay("@setcam=y");
            llOwnerSay("Touch again to re-claim.");
        }
    }
}
```

---

## Test 2 — Can llSetCameraParams override ESC revert target

**Source file:** `Test2_lsl_overrides_esc.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Touch 1: permissions. Touch 2: `@setcam=n`. Touch 3: `llSetCameraParams` with `CAMERA_POSITION_LOCKED = TRUE` to a position 5m back/up of avatar. Touch 4: `@setcam=y`.

**Observations:**
- Touch 3 visually moved the camera to the LSL-set position. The LSL position became ESC's revert target.
- Touch 4 did not visually move the camera. ESC after touch 4 continued to revert to the LSL-set position.

### Source code

```lsl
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
```

---

## Test 3 — LSL with locks OFF, behavior with bird's-eye and side view

**Source file:** `Test3_lsl_locks_off.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Touch 3: LSL force locks ON to bird's-eye 50m up of avatar. Touch 4: LSL force locks OFF to position 50m east of avatar.

**Observations:**
- Touch 3 (locks ON, bird's-eye): camera visually moved to bird's-eye view (looking straight down).
- Touch 4 (locks OFF, side view): camera moved, but not to the requested 50m-east position. User reported "from behind, a bit wider."
- After touch 4, alt-drag away, ESC: camera reverted to wherever LSL had last set it (the touch 4 result).
- `llGetCameraPos` at touch 5: `<170.33, 24.98, 3998.41>`. Test prim was at avatar position, so this is near the avatar — not at the side view target.

### Source code

```lsl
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
```

---

## Test 4 — Continuous LSL locks-off self-tracking

**Source file:** `Test4_passive_tracker.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Touch 3 starts a 5-second timer firing `llSetCameraParams` with locks OFF, setting `CAMERA_POSITION = llGetCameraPos()` 22 times per second.

**Observations:**
- During the 5-second tracker: camera felt "normal" — no jitter, no weight, no fight. Replicated twice with identical results.
- After tracker stopped, alt-drag camera to new view, press ESC: camera reverted to the original Firestorm preset, not to any of the tracker's set positions.

### Source code

```lsl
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
```

---

## Test 5 — What does llGetCameraPos actually report

**Source file:** `Test5_what_llGetCameraPos_reports.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Reads `llGetCameraPos` at multiple states. User reports visual position at each.

**Observations:**
- Touch 2 baseline (no force): `<169.66, 29.01, 3999.11>`. Camera visually at preset.
- Touch 3 after `@setcam=n`: `<169.66, 29.01, 3999.11>`. Same value.
- Touch 4 after user alt-drag: `<166.86, 27.15, 3998.82>`. Different value. User had moved camera.
- Touch 5 after LSL force locks ON to bird's-eye `<170.13, 27.98, 4048.41>`: read value `<166.86, 27.15, 3998.82>`. User reported camera did NOT visually move to bird's-eye — stayed where alt-drag had put it.
- Touch 6 after another alt-drag: `<171.77, 26.63, 3998.43>`. Different value.

Replicated once with the same pattern.

### Source code

```lsl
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
```

---

## Test 6 — @campos:force after user alt-drag under @setcam=n

**Source file:** `Test6_rlva_campos_force.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Touch 2: `@setcam=n`. User alt-drags. Touch 3: fires `@campos:force` to bird's-eye. Touch 4: reads position. Touch 5: reads position after another alt-drag.

**Observations:**
- After touch 3 (`@campos:force` to bird's-eye): camera did NOT visually move to bird's-eye. Stayed at user's alt-dragged position.
- After touch 4 reads: alt-drag worked freely.
- Position reads showed continuing user-controlled movement.

### Source code

```lsl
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
```

---

## Test 7 — Which release commands cause snaps

**Source file:** `Test7_release_snap.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Touch 2: full setup with `@setcam=n` + force + LSL locks all to bird's-eye. Subsequent touches release one restriction at a time.

**Observations:**
- Touch 3 (`@campos=y`): camera stayed at bird's-eye. No snap.
- Touch 4 (`@camfocus=y`): no visible change.
- Touch 5 (FOV bracket release): no visible change.
- Touch 6 (`llClearCameraParams`): camera SNAPPED back to the user's preset.
- Touch 7 (`@setcam=y`): no visible change.

Position reads lagged actual visual position in some cases.

### Source code

```lsl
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
```

---

## Test 8 — Continuous @campos:force + @camfocus:force at 22x/sec

**Source file:** `Test8_continuous_force.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Setup at bird's-eye, then continuous fire of `@campos:force` + `@camfocus:force` at 22x/sec to the same bird's-eye position.

**Observations:**
- Camera visually still — no flicker, no twitch, no jitter. Replicated.
- During the continuous fire, alt-drag worked freely. Camera moved as if no script was running.
- During the continuous fire, Ctrl+0 worked normally. Ctrl+8 worked normally.
- Scroll wheel worked initially; appeared to stop working at one point in the first run, but worked fully in the second run (operator error reported by tester).
- ESC during continuous fire (no user input yet): no visible change.

### Source code

```lsl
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
```

---

## Test 9 — Does continuous force pull camera back if user stops moving

**Source file:** `Test9_force_wakeup.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Bird's-eye setup, continuous force timer running, user alt-drags away from bird's-eye, then stops touching anything for 5 seconds.

**Observations:**
- After alt-drag: camera at user's manually-dragged position.
- During 5 seconds of no input: camera did not move back to bird's-eye. Stayed at alt-dragged position.
- ESC during this: no visible change.
- Position read `<170.53, 32.12, 3998.40>` — at ground level, not bird's-eye.

### Source code

```lsl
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
```

---

## Test 10 — Multiple wake-up attempts after user alt-drag

**Source file:** `Test10_force_wakeup_attempts.lsl`  
**Provenance:** RECREATED

### Results

**Setup:** Worn HUD. Bird's-eye setup, user alt-drags away. Then various commands fired in sequence to attempt to move the camera again.

**Observations:** Each attempt produced no visible camera movement. Camera stayed at user's alt-dragged position throughout.
- Re-firing `@campos:force`: no movement.
- Re-firing `llSetCameraParams` locks ON: no movement.
- Releasing `@setcam=y` then re-claiming `@setcam=n` then forcing: no movement. (Notably, the second `@setcam=n` did NOT snap to preset as it had in earlier tests.)
- Full release of all RLVa + `llClearCameraParams` + full re-setup: no movement. (`llClearCameraParams` did NOT snap to preset as it had in Test 7.)

### Source code

```lsl
// ============================================================================
//  TEST 10 -- what wakes dormant force back up?
// ============================================================================
//  Setup:  @setcam=n + force to bird's-eye, then user alt-drags away
//          (force becomes dormant).  Then try various wake-up
//          attempts.  Tell me at each one whether the camera snaps
//          back to bird's-eye, or stays where you dragged it.
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
vector heldPos;
vector heldFoc;

dbg(string s) {
    llOwnerSay("TEST10 :: " + s);
}

string v2r(vector v) { return (string)v.x + "/" + (string)v.y + "/" + (string)v.z; }

fire_force() {
    llOwnerSay("@campos:" + v2r(heldPos) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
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
            dbg("requesting camera permissions.");
            llRequestPermissions(llGetOwner(),
                PERMISSION_CONTROL_CAMERA | PERMISSION_TRACK_CAMERA);
            return;
        }

        if (step == 2) {
            dbg("=== TOUCH 2 ===");
            dbg("@setcam=n + initial force to bird's-eye");
            llOwnerSay("@setcam=n");
            vector av = llGetPos();
            heldPos = av + <0.0, 0.0, 50.0>;
            heldFoc = av;
            fire_force();
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        heldPos,
                CAMERA_FOCUS,           heldFoc
            ]);
            dbg("camera at bird's-eye.  now ALT-DRAG away from bird's-eye.");
            dbg("then touch step 3.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            dbg("WAKE-UP ATTEMPT 1:  fire @campos:force again");
            fire_force();
            dbg("did camera snap back to bird's-eye, or stay where you are?");
            dbg("touch step 4 for next attempt.");
            return;
        }

        if (step == 4) {
            dbg("=== TOUCH 4 ===");
            dbg("WAKE-UP ATTEMPT 2:  fire llSetCameraParams again");
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        heldPos,
                CAMERA_FOCUS,           heldFoc
            ]);
            dbg("did camera snap back, or stay?");
            dbg("touch step 5 for next attempt.");
            return;
        }

        if (step == 5) {
            dbg("=== TOUCH 5 ===");
            dbg("WAKE-UP ATTEMPT 3:  release @setcam=y, then re-claim @setcam=n");
            llOwnerSay("@setcam=y");
            llOwnerSay("@setcam=n");
            fire_force();
            dbg("did camera snap?  to bird's-eye, to preset, or stay?");
            dbg("touch step 6 for next attempt.");
            return;
        }

        if (step == 6) {
            dbg("=== TOUCH 6 ===");
            dbg("WAKE-UP ATTEMPT 4:  release ALL, then full re-setup");
            llOwnerSay("@campos=y,@camfocus=y,@setcam=y");
            llClearCameraParams();
            dbg("(brief gap)");
            llOwnerSay("@setcam=n");
            fire_force();
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        heldPos,
                CAMERA_FOCUS,           heldFoc
            ]);
            dbg("did camera snap?  to bird's-eye, to preset, or stay?");
            dbg("touch step 7 for cleanup.");
            return;
        }

        if (step == 7) {
            dbg("=== TOUCH 7 ===");
            llOwnerSay("@campos=y,@camfocus=y,@setcam=y");
            dbg("cleanup done.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            dbg("permissions granted.  touch again for next step.");
        } else {
            dbg("permissions denied.");
        }
    }
}
```

---

## Test 11A — Establish post-alt-drag state before detach

**Source file:** `Test11A_establish_dormancy.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Establishes the post-alt-drag state (bird's-eye snap, then alt-drag away, then re-fire confirms force is no longer effective).

**Observations:**
- Touch 2 snap to bird's-eye: worked. Camera moved to bird's-eye view.
- After alt-drag away from bird's-eye, then touch 4 re-fire: camera stayed where alt-dragged. Force ineffective.

When run a second time (after script reset but in the same attached session), touch 2 did NOT snap to bird's-eye — confirming the state survived across script resets within the same attach.

### Source code

```lsl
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
```

---

## Test 11B — Check if detach/reattach resets the state

**Source file:** `Test11B_check_reset.lsl`  
**Provenance:** RECREATED

### Results

**Setup:** After Test 11A established the post-alt-drag state, HUD physically detached and reattached. Then this script run from scratch — fires `@setcam=n` + force at touch 2, no alt-drag first.

**Observations:**
- After detach + reattach + permissions re-granted: firing `@setcam=n` + force at touch 2 SNAPPED the camera to bird's-eye visually.

The state cleared when the HUD was detached and reattached. Force commands worked again from a fresh attach.

### Source code

```lsl
// ============================================================================
//  TEST 11B -- did detach/reattach reset dormancy?
//  (run AFTER detach/reattach; replace Test11A in the prim)
// ============================================================================
//  Steps:
//    Touch 1: permissions
//    Touch 2: fire @campos:force + LSL force to bird's-eye.
//             DO NOT alt-drag first.
//             - if camera SNAPS to bird's eye = dormancy was RESET
//               by detach/reattach.  Force works again.
//             - if camera STAYS where you are = dormancy SURVIVED
//               detach/reattach.  Force is permanently dead until
//               something else (region cross? logout?) resets it.
//    Touch 3: cleanup
// ============================================================================

integer step = 0;
integer havePerms = FALSE;
vector heldPos;
vector heldFoc;

dbg(string s) {
    llOwnerSay("TEST11B :: " + s);
}

string v2r(vector v) { return (string)v.x + "/" + (string)v.y + "/" + (string)v.z; }

default {
    state_entry() {
        dbg("ready (after reattach).  touch to begin.");
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        step = step + 1;

        if (step == 1) {
            dbg("=== TOUCH 1 ===");
            dbg("requesting camera permissions.");
            llRequestPermissions(llGetOwner(),
                PERMISSION_CONTROL_CAMERA | PERMISSION_TRACK_CAMERA);
            return;
        }

        if (step == 2) {
            dbg("=== TOUCH 2 ===");
            vector av = llGetPos();
            heldPos = av + <0.0, 0.0, 50.0>;
            heldFoc = av;
            dbg("firing @setcam=n + force to bird's-eye " + (string)heldPos);
            llOwnerSay("@setcam=n");
            llOwnerSay("@campos:" + v2r(heldPos) + "=force,@camfocus:" + v2r(heldFoc) + "=force");
            llSetCameraParams([
                CAMERA_ACTIVE,          TRUE,
                CAMERA_POSITION_LOCKED, TRUE,
                CAMERA_FOCUS_LOCKED,    TRUE,
                CAMERA_POSITION,        heldPos,
                CAMERA_FOCUS,           heldFoc
            ]);
            dbg("did camera SNAP to bird's eye?");
            dbg("if YES = dormancy was RESET by detach/reattach.");
            dbg("if NO  = dormancy SURVIVED.  force is dead.");
            dbg("touch step 3 for cleanup.");
            return;
        }

        if (step == 3) {
            dbg("=== TOUCH 3 ===");
            llOwnerSay("@campos=y,@camfocus=y,@setcam=y");
            dbg("cleanup done.");
            return;
        }
    }

    run_time_permissions(integer perm) {
        if ((perm & PERMISSION_CONTROL_CAMERA) && (perm & PERMISSION_TRACK_CAMERA)) {
            havePerms = TRUE;
            dbg("permissions granted.  touch again for next step.");
        } else {
            dbg("permissions denied.");
        }
    }
}
```

---

## Test 12 — Does pan-style sequential moving target bypass the state

**Source file:** `Test12_pan_bypass_dormancy.lsl`  
**Provenance:** INWORLD

### Results

**Setup:** Worn HUD. Bird's-eye setup, user alt-drags away, single re-fire confirmed no movement (matching Test 10/11). Then 5-second pan with continuously changing position (10m linear sweep) at 22x/sec.

**Observations:**
- During the pan: camera did not visually move. Stayed at user's alt-dragged position.
- User reported "there is no pan."

This appears to contradict known reliable behavior of camera-control HUDs that do successful pan playback after user input. The contradiction is unresolved by these isolated tests.

### Source code

```lsl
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
```

---

## Confirmed Observations

The following observations are consistent across multiple tests:

- `@setcam=n` blocks Firestorm camera presets; allows Ctrl+0/+8/alt-zoom/alt-drag/scroll/Mouselook/ESC.
- `@setcam=y` does not snap the camera.
- `@campos=y`, `@camfocus=y`, `@setcam_fov=y` (with min/max), `@setcam=y` released individually do not snap the camera.
- `llClearCameraParams` snapped the camera to preset in Test 7 (when called after a fresh setup with no user input). It did NOT snap in Test 10 (when called after user alt-drag). The conditions for snap-vs-no-snap are not understood.
- `llGetCameraPos` reads the visual camera position, with possible one-tick lag.
- Continuous `@campos:force` + `@camfocus:force` to the same position is silent (no visual disturbance) and does not interfere with user input.
- HUD detach + reattach clears whatever state had built up in the previous attach session.

---

## Unresolved Questions

- Why did `llClearCameraParams` snap the camera in Test 7 but not in Test 10? What state difference accounts for this.
- Why do isolated test prims show force commands as ineffective after user alt-drag, while real-world camera-control HUDs perform pan playback successfully after recording sessions?
- Region cross behavior — what state survives, what does not.
- Mouselook interactions with `@setcam=n`.
- `@setcam_focus` — does it write to viewer presets?