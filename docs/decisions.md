# Decisions

## 2026-12-12 — Initial scope

Follow Section 12 and the narrow Phase 02/03 overlap. Phase 01 reference inventory is incomplete; Phase 02 art acceptance is blocked. Build independent engineering foundations without advancing to Kolkata, combat or story content. No creative baseline changes.

## Engine pin

Godot 4.6.3 stable standard Windows x86_64, GDScript, compatibility renderer. No local engine was found on PATH or in the inspected usual installation/download locations. Selected a specific stable maintenance version from the [official archive](https://godotengine.org/download/archive/4.6.3-stable/), not a claim about the latest release. The [4.6 CharacterBody2D documentation](https://docs.godotengine.org/en/4.6/classes/class_characterbody2d.html) supports floating mode for top-down motion. Installation/run verification is tracked in progress.md.

## Test framework

Use an in-repository SceneTree harness for the first small scope; it runs real engine physics. This is a documented deviation from the proposed GUT dependency, avoiding an unnecessary external plugin before the project has one. GUT can be evaluated later. No framework compatibility claim is made.

## Art and tuning

No new model sheet is generated without the missing owner references. Proposed frame sizes, anchors and animation timing live in art-bible.md. Walk/run speeds 240/360 units/s and acceleration/deceleration 2400/3200 units/s² are engineering tuning values, not approved gameplay feel. No invented character heights or substitutes.

## Keyboard matching and camera initialization

Use named logical keys for initial defaults. Windows Computer Use supplied logical D=68 with synthetic physical code 4194313, so physical-only bindings rejected it. Raw logical events with mismatching scan codes now have regression coverage, and Escape works through the desktop tool. Real hardware keyboard/layout tuning and remapping remain later review work. Set the Camera2D physics callback before enabling smoothing during scene construction to avoid an initialization warning under physics interpolation; callback 0 is physics, per the [Camera2D documentation](https://docs.godotengine.org/en/4.6/classes/class_camera2d.html).

## Corner test timing correction

Initial test demanded x>1130 and y<870 after only 20 physics ticks of reversal from the inside corner. Diagnostic position was (1128.601, 871.3973), with correct northeast velocity (169.7056, -169.7056): input was not stuck. Retained the same clearance assertions and allowed 30 ticks (0.5 s) for the existing acceleration model; measured (1156.885, 843.113) then passed. No controller speed/acceleration was changed to hide the test. The preceding render-cap test-helper review also corrected counting of physics ticks, rather than rendered frames.
