# Input adapter implementation design

**Status:** native keyboard and synthetic joypad actions are implemented and automated/rendered checks pass. Physical-controller review and user-facing rebinding remain open. This is not a claim of hardware certification.

## Existing contract

`scripts/core/input_bindings.gd` owns stable action names and installs defaults before the player enters the scene. `PlayerController` reads movement with `Input.get_vector()` and sprint with `Input.is_action_pressed()`. The pause menu consumes the `pause` action. Modal focus and pause suppression are owned by the existing controller/UI paths. Existing InputMap events are preserved when an action is already configured.

## Selected implementation

Keep Godot 4.6.3 `InputMap` as the only runtime mapping owner. Add standard D-pad and left-stick events to the existing movement actions, and standard joypad button defaults to the reserved action names. Keyboard defaults and action names remain unchanged. Use normalized `Input.get_vector()` behavior for analog movement and retain action-level reads for buttons. Device-specific remapping, prompt glyph selection and multiple active mapping contexts remain future work.

## Upstream candidate review

The assigned candidate was inspected at G.U.I.D.E tag `v0.14.0`, commit `14498eeb947b38a5f8e6cbd58d42b649a36e9346`. Relevant runtime components are `addons/guide/guide.gd`, `guide_input_tracker.gd`, `guide_mapping_context.gd`, `guide_action.gd`, `guide_input_mapping.gd`, `inputs/` and `remapping/`. The repository declares MIT. Its project metadata advertises Godot 4.2; the README also warns about limited use and rough edges. A 4.6.3 headless startup reached runtime without G.U.I.D.E parse errors, but the cloned demo project emitted a `user://C:` write error and had exit-time resource leaks. Its bundled GdUnit4 editor plugin separately failed to parse on Godot 4.6.3 (`FileAccess.get_as_text()` argument mismatch). This does not prove a G.U.I.D.E defect; it means the repository cannot currently provide a clean, full-project compatibility result. Do not integrate the addon or its bundled test dependency. Re-evaluate only if native support cannot meet a measured requirement.

## Verification

- Automated engine tests inspect the D-pad/left-stick bindings, inject synthetic left-stick and D-pad movement, test face-button press/release, and open/resume pause with the Start button through named actions.
- Render smoke injects keyboard movement and synthetic left-stick movement, pauses, and captures the preview at 1280×720 and 1920×1080.
- These tests validate event routing and gameplay response. They do not replace manual checks with a physical controller, hardware-specific axis calibration, or accessibility review.

## Acceptance still open

1. Test at least one physical XInput-compatible controller, including analog deadzone, D-pad, face buttons, pause/resume and reconnect.
2. Review keyboard/controller coexistence and input prompts on the target Windows build.
3. Implement and persist rebinding only after controls UI scope is approved; reject invalid/duplicate bindings without losing the prior map.
4. Preserve the existing regression suite and native InputMap fallback through every change.
