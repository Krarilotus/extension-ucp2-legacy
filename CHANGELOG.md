# 2.16.0

- Improved attack waves keep one target cycle per player instead of one shared by all AIs.
- Another module can give a player its own cycle length through `attackWaveCycle()`; 0 keeps the slider value.
- Saves keep every player's cycle step. An older save gives its shared step to every player.
- A saved step at or above a lowered slider value no longer refuses the save; that cycle starts again at its next pick.

# 2.15.4

- Describe the improved attack waves value as the cycle it is: of every that many attackers, 4 attack walls, 2 towers or gatehouses and the rest buildings.

# 2.15.3

- Require UCP 3.0.8 and verify the speed, ladder and running-spearmen patch sites before writing.
- Leave the affected fix off and report a startup error when its patch site is missing or ambiguous.

# 2.15.2

- Preserve the improved AI attack target cycle, wall-defense counts and ladder
  destinations in saved games and replay starting worlds. Previously these
  values remained in process memory, so loading a world could change later AI
  decisions even when all RNG values had been restored.
- Initialize this state when loading maps or older saves that do not contain it.
  The missing state of an old save cannot be reconstructed exactly.
- Require map-extensions 1.0.0 and UCP 3.0.7 for the existing custom save-section
  mechanism. Save and restore happen at world boundaries, with no new tick hooks.
- Expose the same serializer as a read-only export for multiplayer world captures,
  where invoking the native save routine is unsuitable.
