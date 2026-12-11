# Smear / doubled silhouette around characters (searched 2026-12-10)

the player: smearing/blur around characters with FSR 4.1.2 (plus11 and plus12), FG off.

- **larpcity/larp#2908 (open, 31 comments)** is the tracking issue: translucent doubled silhouette on moving
  characters, clean on v1.1.12, present on v1.2.3 / v1.2.4 / v1.3.0, with every upscaler incl. the title's own,
  motion blur off changes nothing. #3079, #4547, #4007 merged into it.
  - NVIDIA users: driver 621.47 fixed it for several (not applicable to RADV).
  - vanya890 links it to #2915: `host view heap: title slots past 606782 read a null slot` (descriptor range
    mismatch). **Our play.log has the same line** (count=1245184 end=606782).
  - A frame-generation-only part (car bumpers doubled) has a fix branch by c0ldpiston (amd-fsr3fix-car); not our
    case (FG off).
- #4616 (open draft, supersedes #3362): removes the title's fast-camera-turn motion-vector clamp when an external
  upscaler runs (`LARP_TURN_LIMIT=1` opts out). For smear on fast turns, not the character ghost. Unproven.
- #4416 / #1811 (open): DLSS smear above ~0.70 render scale; upscaler off at native is clean.
- #4653 (open): scene-wide blur moving forward with the camera pitched down.
- Pending test: F10 upscaler off (now possible, run.sh patch 2026-12-10). Ghost stays -> #2908 (title/descriptor side).
