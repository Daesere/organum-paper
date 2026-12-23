# FIG2A-OPUS-FRAMES setup (committed before scoring; exploratory, separately labelled)

Thoma, 2026-12-22: "For this to work the frame needs to be equivalent." The pooled FIG2A-OPUS
result stays as reported. This analysis adds the frame explicitly.

- `Lewis2026.StatedFrame` names model (claude-opus-5-5, CLI 2.1.353), prompt (stated.md sha256
  0d28d3a80d8f00d4), record rule (anonymised registration), trial frame and outcome rule, plus
  whether the model said it recognised the trial. `adjustedIn f` uses only fitting records of
  frame f, so a reliability measured in one frame never enters a prediction in another.
- Recognised (118) and not recognised (67) are separate frames. The folds are the same seeded
  random split as before (`split.json`), so assignment is random within each frame. Each trial is
  predicted from the other fold's trials of its own frame.
- All arms (framed adjusted Opus, raw stated, shrunk base rate, registry) are scored on the same
  trials in each frame: Brier with 95% bootstrap, calibration error, resolution, Spiegelhalter.
- Lean: `Fig2aOpusFrames.lean` has 185 `adjustedIn` certificates and one held-out mean Brier per
  frame. It checks in 22 s.
- The recognition flag is the model's own report, so the unrecognised frame is the closer match
  to new trials but is not proven free of memory.
