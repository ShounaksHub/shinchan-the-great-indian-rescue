# Next task after verified implementation

P05-PHYS-ENG-001, P04-SHIRO-ENG-001 and P06-COMBAT-ENG-001 are engineering-tested. Shared importer performance fix is committed as `3946363`; source artwork remains in the independent art-production branch, unmerged. The authorized commits `4501c82` and `264bb0f` were pushed normally to origin/main.

Track A: external artwork production and owner review continue independently. Draft locomotion exists on art-production; this does not imply model-sheet, scale, animation or production approval. Keep all approval gates intact.

Track B: the route supports traversal, physics interactions, companion behavior and a native combat encounter. Next production task P06-COMBAT-001 requires approved animation and world/movement prerequisites; P07-AI-001 also retains its recorded production prerequisites. Do not mark these passed from engineering fixtures. See TASK_REGISTRY.json for dependency order and docs/testing.md for exact evidence.

Before production integration: review the 160-frame texture budget (~480 MiB), complete standalone Windows executable export validation, and perform human gameplay/controller review. Production audiovisual feedback, Action Kamen, boss/mission/save integration and the polished vertical slice remain unfinished. No campaign expansion is authorized before slice acceptance.
