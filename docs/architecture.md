# Initial architecture

`brain.md` remains the canonical design. No autoloads or global gameplay state yet.

- `input_bindings.gd`: named action defaults, installed before the player enters the tree. Existing bindings survive repeated installation. Reserved combat/companion/menu actions have no implemented behavior.
- `player_controller.gd`: CharacterBody2D, fixed-step acceleration/deceleration and floating move_and_slide. Intent is normalized. Circle radius 16 at ground origin, not sprite bounds. Collision mask world + props. Facing uses intent; animation locomotion uses actual travel to avoid walking into a wall visually.
- `facing.gd`: eight screen-space directions; idle retains the last direction.
- `character_art.gd` / `character_visual.gd`: typed Resource contract and animation presentation; independent of collision and controller.
- `movement_lab.gd`: engineering fixture construction, UI and pause ownership. Its World child is pausable; the root/UI remain active to resume. Focus loss pauses without automatic resume. Action state and velocity clear on pause/resume.
- `scenes/actors/player.tscn`: reusable actor/collider/camera with an empty Visual anchor. No proxy graphics in this reusable scene.
- `scripts/tests/debug_marker.gd`: diagnostic marker used only in the test scene.
- `tests/run_tests.gd`: real Godot SceneTree integration harness with assertions, a watchdog, teardown and failure exit codes. No engine mocks or third-party dependency.

Camera: physics callback, positional smoothing, project physics interpolation, bounded to 3200 × 1800 lab. UI is CanvasLayer-based. Production camera composition remains pending character scale review. Debug lab is the current launch scene and must not be packaged as a finished game.

Layer bits: world 1, player 2, companion 4, enemy 8, player attack 16, enemy attack 32, interactable 64, trigger 128, props 256. Only world/player are currently instantiated. Save, combat, quests, companions, navigation and chapter management remain unimplemented.
