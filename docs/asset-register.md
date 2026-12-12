# Asset register — 2026-12-12

Initial workspace contained only brain.md. On 2026-12-12 the owner supplied `reference/characters/shinchan_character_references.zip` plus README. The archive was extracted into ignored `.tools/reference-inspection/` for inspection; the source ZIP remains in place. `python tools/verify_references.py` confirmed nine valid WebP images with exact filename parity to brain.md section 2.1. Dimensions, hashes and RGB modes are recorded in `docs/reference-verification.json`.

| Original reference | Subject from brief (not visually verified) | Local status | Provenance / rights |
|---|---|---|---|
| image(2).webp | Shinchan full body | Verified 850×1510 RGB | Owner-supplied archive; rights unverified |
| image(3).webp | Misae | Verified 720×1339 RGB | Same |
| image(5).webp | Hiroshi | Verified 368×414 RGB | Same |
| image(6).webp | Shinchan and Shiro | Verified 736×679 RGB | Same |
| image(7).webp | Action Kamen and Shinchan | Verified 590×688 RGB | Same |
| image(8).webp | Himawari | Verified 860×836 RGB | Same |
| image(9).webp | Friends / amusement park | Verified 860×1529 RGB | Same |
| image(10).webp | Group portrait | Verified 500×926 RGB | Same |
| image(20261212-120341).webp | Five friends | Verified 860×645 RGB | Same |

Hashes are recorded in reference-verification.json. The nine images were visually inspected. `image(2)` shows front three-quarter Shinchan in a raised-hand pose on a white matte; `image(6)` is a small two-character perspective/scale composite; `image(7)` shows Action Kamen in a dynamic pose next to Shinchan on white. They do not provide clean directional turnarounds or animation sheets. Mask extraction and the Action Kamen silhouette edge need professional cleanup; no converted reference is used in-game. Raw references remain excluded from Godot import and ignored by Git. No character runtime art is approved or finished.

One generated environment concept plate is at `assets/environments/kolkata_lane_bg.png` (1672×941 RGB; actual generator output dimensions). It is a static background concept, not layered environment production art. Integrated screenshots at target resolutions are in ignored evidence/. Its provenance and limitations are in the environment README. No external audio is included.

For every future runtime asset record: ID, file, SHA-256, source/creator, license, dimensions, frame count, foot anchor, FPS, approval revision/date/reviewer and intended use. Approval does not establish redistribution rights.
