# Milestone Tracker — *Crypt of the Forgotten*

**Scope:** Pre-Production (M0–M4), M5 Vertical Slice Design, M6 Vertical Slice Gameplay Implementation & M7 Full 20-Room Dungeon Production  
**Last Updated:** 2026-12-05 (Milestone 7 QA & Independent Success Audit Passed — Milestone 7 Completion Gate)  
**Workspace:** `D:\Rishab\CRYPT OF THE FORGOTTEN`

---

## Executive Progress Snapshot (At a Glance)

> **For the Game Owner:** Pre-Production (Milestones 0 through 4), **Milestone 5 (Vertical Slice Design for `R09`: *Sunken Cistern*)**, **Milestone 6 (Playable Vertical Slice Gameplay Implementation for `R09`: *Sunken Cistern*)**, and **Milestone 7 (Full 20-Room Dungeon Production `R01`–`R20` from Title Screen through King Malakor Victory Appraisal)** have all passed technical, QA, and Independent Success Audit verification. Milestone 7 achieved Gate 1 (`11/11` checks, `125/125` M6 + `213/213` M7 runtime assertions, `0` GDScript errors, `0` warnings, and `0` ObjectDB/Resource leaks), Gate 2 QA/Critic (`Gate M7: PASS` in `production/QA_GATE_REVIEWS.md`), Empirical Challenger (`72/72` probes passed, `0` defects), Independent Success Audit (`APPROVED FOR MILESTONE 7 COMPLETION` in `production/SUCCESS_AUDIT.md`), and clean Windows x64 Release/Debug export + live binary smoke verification, with `README.md` untouched; stopping cleanly at the Milestone 7 Completion Gate.

| Stage | Milestone Name | Current Status | Owner | Summary of Verified Deliverables |
| :--- | :--- | :--- | :--- | :--- |
| **Pre-M0** | Environment Verification | `QA PASSED` | Technical Director | Verified Godot `4.7.2.stable.official.ed1daf0bf`, Windows x64 Release/Debug export templates, Python `3.14.4` (`Pillow 12.2.0`, `numpy 2.4.6`), `ffmpeg 9.0.2`, and `git` on disk. |
| **M0** | Technical Research & Verification | `QA PASSED` | Technical Director | Minimal empty Godot project (`project.godot`, `export_presets.cfg`, `scenes/boot_check.tscn`), measured Windows x64 Release/Debug `.exe` + `.pck` exports (`exports/*`), 4 technical docs (`technical/*.md`), `references/sources.md`, and 4 validation scripts (`tools/*`). |
| **M1** | Game Design | `QA PASSED` | Game Director / Game Designer | Complete 20-room game design across 6 design docs (`design/*.md`) + `references/research.md`, locking canonical IDs, `starting_items`, combat/puzzle rules, enemy roster, and Floor 1–3 balance. |
| **M2** | Level Design | `QA PASSED` | Level Designer | Complete 3-floor / 20-room (`R01`–`R20`) blueprint across 6 docs (`design/levels/*.md`), `dungeon_data.json` (`validate_levels.py` exit `0`), and 4 rendered map previews (`design/levels/previews/*.png`). |
| **M3** | Visual Development | `QA PASSED` | Pixel Art Director | Complete 16-bit art standards across 6 docs (`design/art/*.md`), locked 32-color `art_spec.json`, `references/visual_references.md`, and 4 isolated concept sheets (`assets/concepts/*.png`, `status: concept`). |
| **M4** | Production Assets, Audio & Manifest | `QA PASSED` | Audio Designer / Asset Artists A & B / Technical Director | `design/audio/` (2 docs), **92** `engine-validated` production assets (`66` pixel-art PNGs across 8 folders + `18` `.wav` SFX + `8` `.ogg` BGM/ambience), `4` `concept` sheets excluded from production counts, `production/ASSET_MANIFEST.md`, `CONTACT_SHEET.png`, `previews/*.png`, `validate_assets.py` (exit `0`), and `godot_validate.ps1` (`92` `.import` sidecars, exit `0`). |
| **Gate** | Final Pre-Production Gate | `APPROVED & SIGNED OFF` | QA/Critic, Challenger, Success Auditor, Creative Director | `production/QA_GATE_REVIEWS.md` (`Pre-M0`–`M4` all `PASS`), `production/SUCCESS_AUDIT.md` (`APPROVED FOR PRE-PRODUCTION GATE`), `production/PREPRODUCTION_GATE_PACKAGE.md`, owner approval received (`2026-12-03`). |
| **M5** | Vertical Slice Design (`R09` *Sunken Cistern*) | `QA PASSED` | Creative Director, Designers, Art/Audio/Tech Directors | `design/VERTICAL_SLICE_SPEC.md`, `DECISIONS.md` §6, M4 cleanups (`R09` SW moat `(1..2,9)` & `(5..6,13)`, `PROGRESSION.md` `271` Gold, `AUDIO_BIBLE.md`/`SOUND_INVENTORY.md`, `render_map_preview.py`, `validate_assets.py`), `default_bus_layout.tres`, `TS_FLOODED_RELIQUARY.tres`, `10` `resources/animations/*.tres`, `scenes/vertical_slice/R09_SunkenCistern.tscn`, `production/VERTICAL_SLICE_PREVIEW.png`, `tools/validate_vertical_slice.py`, `Gate M5: PASS`, `APPROVED FOR MILESTONE 5 COMPLETION`, **`0` `.gd` scripts**. |
| **M6** | Vertical Slice Gameplay Implementation (`R09` *Sunken Cistern*) | `QA PASSED` | Creative Director, Core/Combat/Enemy/UI/Scene Implementers, QA/Critic, Challenger, Success Auditor | Playable `R09` vertical slice (`project.godot`, `17` GDScript files under `scripts/`, `R09_SunkenCistern.tscn` wiring), Gate 1 `8/8` checks (`validate_vertical_slice.py` `13/13`, `tests/run_m6_tests.gd` `125/125` assertions, `0` errors/warnings/leaks), rebuilt Windows x64 exports + `--quit-after 3` OpenGL `3.3.0` smoke pass, `Gate M6: PASS`, Challenger `5B6` guard-arc regression verified (`0` defects), `APPROVED FOR MILESTONE 6 COMPLETION`, `README.md` untouched. |
| **M7** | Full 20-Room Dungeon Production (`R01`–`R20`) | `QA PASSED` | Creative Director, Core/Data/Combat/Enemy/Boss/Prop/UI/Scene Implementers, QA/Critic, Challenger, Success Auditor | Complete 20-room dungeon (`43` GDScript files, `3` TileSets, `21` `SpriteFrames`, `DungeonData`, `TitleScreen.tscn`, `DungeonGame.tscn`, `VictoryScreen.tscn`), Gate 1 `11/11` checks (`validate_m7.py` `11/11`, `125/125` M6 + `213/213` M7 assertions, `0` errors/warnings/leaks), Challenger `72/72` probes passed (`0` defects), Windows x64 Release/Debug exports + `--quit-after 3` OpenGL `3.3.0` smoke pass, `Gate M7: PASS`, `APPROVED FOR MILESTONE 7 COMPLETION`, `README.md` untouched (Milestone 7 Completion Gate). |

---

## Detailed Milestone Ledger

### Pre-Milestone 0 & Milestone 0 — Environment & Technical Verification (`QA PASSED`)
- **Godot Version:** `4.7.2.stable.official.ed1daf0bf` (`C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`)
- **Export Templates:** `C:\Users\ADMIN\AppData\Roaming\Godot\export_templates\4.7.2.stable\` (`version.txt` = `4.7.2.stable`)
- **Measured Windows x64 Exports (`technical/EXPORT_SIZE_REPORT.md`):**
  - Release: `CryptOfTheForgotten_release.exe` (`109,268,480` B) + `.pck` (`2,304` B) = `109,270,784` bytes (`104.2087 MiB`)
  - Debug: `CryptOfTheForgotten_debug.exe` (`103,176,704` B) + `.console.exe` (`188,928` B) + `.pck` (`2,304` B) = `103,367,936` bytes (`98.5794 MiB`)
- **Renderer & Display Lock:** `gl_compatibility`, `320 × 240` internal resolution (`1280 × 960` integer `4×` window), `Nearest` texture filter, pixel snapping, lossless PNG import, `oggvorbisstr` `loop = true`.
- **QA Sign-off:** `PASS` (`0` defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 1 — Game Design (`QA PASSED`)
- **Deliverables:** `design/GAME_DESIGN.md`, `STORY_BIBLE.md`, `GAMEPLAY.md`, `ENEMY_DESIGN.md`, `ITEMS_AND_EQUIPMENT.md`, `PROGRESSION.md`, `references/research.md`.
- **QA Sign-off:** `PASS` (`0` defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 2 — World & Level Design (`QA PASSED`)
- **Deliverables:** `design/levels/WORLD_MAP.md`, `DUNGEON_LAYOUT.md`, `ROOM_DESIGN.md`, `ENCOUNTER_DESIGN.md`, `PUZZLE_DESIGN.md`, `BOSS_ARENA.md`, `dungeon_data.json`, `design/levels/previews/*.png` (`4` PNGs).
- **Automated Check:** `py tools/validate_levels.py --input design/levels/dungeon_data.json` -> exit `0` (`20/20` rooms `R01`–`R20`, canonical IDs, item-gated BFS passed).
- **QA Sign-off:** `PASS` (`0` blocking defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 3 — Visual Development & Quality Control (`QA PASSED`)
- **Deliverables:** `design/art/ART_BIBLE.md`, `COLOR_PALETTE.md`, `SPRITE_SPECIFICATIONS.md`, `ANIMATION_SPECIFICATIONS.md`, `ENVIRONMENT_ART_GUIDE.md`, `UI_STYLE_GUIDE.md`, `art_spec.json` (`32` colors, `66` visual specs), `references/visual_references.md`, `assets/concepts/*.png` (`4` sheets, `status: concept`, `.gdignore` isolated).
- **QA Sign-off:** `PASS` (`0` defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 4 — Production Assets, Audio Design & Manifest (`QA PASSED`)
- **Deliverables:**
  - `design/audio/AUDIO_BIBLE.md`, `design/audio/SOUND_INVENTORY.md`
  - `assets/audio/` (`5` `BGM_*.ogg`, `3` `AMB_*.ogg`, `18` `SFX_*.wav` = `26` original audio files)
  - Visual Production Sheets (`66` PNGs): `assets/characters/` (`1`), `assets/enemies/` (`6`), `assets/bosses/` (`1`), `assets/tilesets/` (`3`), `assets/props/` (`22`), `assets/items/` (`18`), `assets/ui/` (`8`), `assets/effects/` (`7`)
  - `production/ASSET_MANIFEST.md` (`92` `engine-validated` + `4` `concept` = `96` tracked files; `0` `production-ready` remaining)
  - `production/CONTACT_SHEET.png` + `production/previews/preview_*.png` (`8` category strips)
  - `92` Godot `.import` sidecars (`0` in `assets/concepts/`)
- **Automated & Engine Checks:**
  - `py tools/validate_assets.py` -> exit `0` (`92` production assets validated, `4` concept sheets excluded)
  - `& '.\tools\godot_validate.ps1'` -> exit `0` (`0` Godot errors, `92` `.import` sidecars verified)
  - `Godot_v4.7.2-stable_win64_console.exe --headless --quit` -> exit `0`
- **QA Sign-off:** `PASS` (`0` blocking defects) in `production/QA_GATE_REVIEWS.md`.

### Final Pre-Production Gate (`APPROVED FOR PRE-PRODUCTION GATE — Owner Approved`)
- **Gate Documents:**
  - `production/QA_GATE_REVIEWS.md` (`Pre-M0`, `M0`, `M1`, `M2`, `M3`, `M4` all `PASS`)
  - `production/SUCCESS_AUDIT.md` (`APPROVED FOR PRE-PRODUCTION GATE`)
  - `production/PREPRODUCTION_GATE_PACKAGE.md` (Executive R7 Gate Package + Milestone 5 Vertical Slice Plan)
- **Outcome:** Owner approved Pre-Production (`2026-12-03`), authorizing Milestone 5 Vertical Slice Design.

### Milestone 5 — Vertical Slice Design (`R09` *Sunken Cistern*) (`QA PASSED`)
- **Design & Governance Deliverables:**
  - `design/VERTICAL_SLICE_SPEC.md` (plain-English Owner Summary, `R09` vs `R04`/`R05` reconciliation, sealed SW moat layout, `TS_FLOODED_RELIQUARY` atlas mapping, `15`-entity collider table, complete M6 GDScript blueprint, `24 px` HUD + `Camera2D` `-24..0` scroll slack, `14` `SFX_*` cue map, performance budget alignment, M6 checklist)
  - `production/DECISIONS.md` (§6 M5 vertical slice, `BridgeLayer`/`GroundLayer` collision swap, `Camera2D` `-24..0` slack, `DOR_SECRET_WALL_N` `(160,0)` / `32×16` offset `(0,8)`, and `autoplay`-omitted audio playback locks)
- **M4 Non-Blocking Cleanup Fixes:**
  - Sealed `R09` SW moat at `(1..2, 9)` (`#~~~~~~......~~~~..#`) and `(5..6, 13)` (`#..P.~~.........P..#`) across `design/levels/dungeon_data.json`, `ROOM_DESIGN.md`, `PUZZLE_DESIGN.md`, and regenerated `design/levels/previews/*.png` (clean ASCII `-` headers + staggered non-overlapping `world_flow.png`)
  - Updated `design/PROGRESSION.md` exact fixed `CON_GOLD_COIN` totals (`79` F1 + `122` F2 + `70` F3 = `271` total)
  - Updated `design/audio/AUDIO_BIBLE.md` (`oggvorbisstr`) and `design/audio/SOUND_INVENTORY.md` (`26 / 26 engine-validated`)
  - Updated `tools/validate_assets.py` (`im.get_flattened_data()`, zero Pillow `DeprecationWarning`) and `tools/render_map_preview.py`
- **Engine-Ready Godot `4.7.2.stable` Resources, Scene & Visual Preview:**
  - `resources/audio/default_bus_layout.tres` (`Master` Limiter `-1.0 dB`, `BGM` `-6.0 dB`, `Ambience` `-12.0 dB`, `SFX` `0.0 dB`), wired in `project.godot`
  - `resources/tilesets/TS_FLOODED_RELIQUARY.tres` (`16×16`, `physics_layer_0`)
  - `10` `resources/animations/*.tres` `SpriteFrames` (`PLR_HERO`, `ENM_SLIME_OOZE`, `ENM_BONE_ARCHER`, `PRP_TORCH_SCONCE`, `TRP_DART_WALL`, `VFX_SLASH_ARC`, `VFX_HIT_SPARK`, `VFX_DUST_PUFF`, `VFX_TORCH_FLAME`, `VFX_DEATH_POOF`)
  - `scenes/vertical_slice/R09_SunkenCistern.tscn` (`0` `.gd` scripts, `GroundLayer`, `BridgeLayer`, `WallDecalLayer`, `YSortEntities`, `WallCapLayer`, `LightingVFXLayer`, `Camera2D`, `HUDLayer`, `AudioManager` omitting `autoplay`)
  - `production/VERTICAL_SLICE_PREVIEW.png` (`640 × 480 px` `2×` nearest-neighbor viewport preview)
  - `tools/validate_vertical_slice.py` + **`0` `.gd` scripts** across the workspace
- **QA Sign-off & Success Audit:**
  - `production/QA_GATE_REVIEWS.md`: **`Gate M5: PASS`** (`0` defects; automated checks, Godot `4.7.2.stable` headless scene load, and visual inspection of `VERTICAL_SLICE_PREVIEW.png` & map previews verified).
  - `production/SUCCESS_AUDIT.md`: **`APPROVED FOR MILESTONE 5 COMPLETION`** (`0` `.gd` scripts, `0` Godot errors/warnings, ready for Milestone 6 GDScript implementation upon owner authorization).

### Milestone 6 — Vertical Slice Gameplay Implementation (`R09` *Sunken Cistern*) (`QA PASSED`)
- **`project.godot` & Global Configuration:**
  - `run/main_scene="res://scenes/vertical_slice/R09_SunkenCistern.tscn"` (`gl_compatibility`, `320 × 240` viewport / `1280 × 960` integer `4×` window).
  - `[autoload]` singletons: `GameState` (`*res://scripts/autoload/game_state.gd`) and `AudioManager` (`*res://scripts/autoload/audio_manager.gd`), with zero colliding `class_name` declarations.
  - `[layer_names]` 8 `2d_physics` layers (`world_solid`, `player_body`, `enemy_body`, `player_hitbox`, `player_hurtbox`, `enemy_hitbox`, `enemy_hurtbox`, `interactable`) and 12 `[input]` bindings (`move_up`, `move_down`, `move_left`, `move_right`, `attack`, `lantern_flare`, `dodge`, `guard`, `interact`, `use_herb`, `pause`, `restart`).
- **Playable GDScript Systems (`17` files under `scripts/`) & Scene Wiring:**
  - `scripts/autoload/`: `game_state.gd`, `audio_manager.gd` (`14` `R09` `SFX_*.wav` cues + bus ducking).
  - `scripts/audio/`: `room_audio_controller.gd` (`BGM_FLOOR2_RELIQUARY` & `AMB_CRYPT_DRIP` lifecycle with leak-free teardown).
  - `scripts/vfx/`: `vfx_oneshot.gd` (`VFXOneShot` spawner + `VFX_HEAL_GLOW` `SpriteFrames` cache).
  - `scripts/combat/`: `projectile.gd` (`arrow_projectile` & `dart_projectile`, `world_solid`/player resolution, single-consume parry reflection at `140 px/s` for `4` dmg).
  - `scripts/player/`: `player_hero.gd` (`96 px/s` 8-way movement, `DODGE_ROLL` `25 STA` / `0.18s` i-frames, `ATTACK` `2` dmg / `+2 MP`, `CHARGE_HOLD` -> `SPIN_ATTACK` `30 STA` `3` dmg / `+4 MP` + `< 30 STA` slash fallback, `LANTERN_FLARE` `15 MP` `2` Fire dmg / `4` vs slime, `GUARD` `15 STA` frontal arc block / `< 15 STA` `GUARD_BREAK` / `0.18s` parry, Toxin & `CON_ANTIDOTE_HERB` `15.0s` immunity, `DEAD` checkpoint respawn).
  - `scripts/enemies/`: `enemy_slime_ooze.gd` (`6 HP`, patrol/chase/telegraph/lunge/recover, `2×` Fire weakness, Toxin contact, drops) and `enemy_bone_archer.gd` (`4 HP`, `< 40 px` retreat, `0.65s` telegraph, `140 px/s` arrow, drops).
  - `scripts/traps/`: `trap_dart_wall.gd` (`2.20s` fixed idle/warning/fire cadence firing `140 px/s` `2 HP` darts).
  - `scripts/props/`: `pickup_item.gd`, `prop_lever_switch.gd`, `prop_chest_wood.gd`, `prop_urn.gd`, `door_wood_open.gd`, `door_secret_wall.gd` (`36 px` shimmer, shatter, `R13` vault `SHD_IRON_BUCKLER` stub).
  - `scripts/ui/`: `hud_controller.gd` (Hearts, Stamina bar + `#EB4B56` guard-break flash, Mana crystals, 3 Equipment slots, `UI_FONT_BITMAP` `KeyGlyph_*`/`GoldGlyph_*`, `ToxinBadge`, `PROCESS_MODE_ALWAYS` `StatusBanner`).
  - `scripts/rooms/`: `r09_sunken_cistern.gd` (`BridgeLayer` + `GroundLayer` `Vector2i(0,4)` swap, `Camera2D` `[-24.0, 0.0]` clamp, signal wiring, `R08`/`R13` slice boundary transitions, `KEY_ESCAPE` pause & `KEY_R` restart).
  - `scenes/vertical_slice/R09_SunkenCistern.tscn`: attached scripts and export properties strictly onto existing M5 nodes while preserving all `25` `REQUIRED_SCENE_NODES` paths.
- **Automated Verification (`8/8` Gate 1 Checks, `0` Errors/Warnings/Leaks):**
  - `py tools/validate_levels.py --input design/levels/dungeon_data.json` -> exit `0` (`20/20` rooms `R01`–`R20`, canonical IDs, item-gated BFS passed).
  - `py tools/validate_assets.py` -> exit `0` (`92` production assets, `4` concept assets excluded).
  - `pwsh -NoProfile -File tools/godot_validate.ps1` -> exit `0` (`92` `.import` sidecars, `0` Godot errors; `resources/` & `scenes/boot_check.tscn` untouched).
  - `py tools/validate_vertical_slice.py` -> exit `0` (`13/13` check groups passed, `0` errors).
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --quit` -> exit `0` (`0` errors/warnings/ObjectDB leaks).
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --script res://tests/run_m6_tests.gd` -> exit `0` (`125/125` runtime assertions across all 8 test groups, `0` errors/warnings/ObjectDB leaks).
- **Rebuilt Windows x64 Exports & Live Smoke Verification:**
  - Release: `exports/CryptOfTheForgotten_release.exe` (`109,268,480` B) + `CryptOfTheForgotten_release.pck` (`2,272,812` B) = `111,541,292` bytes (`106.3741 MiB`).
  - Debug: `exports/CryptOfTheForgotten_debug.exe` (`103,176,704` B) + `CryptOfTheForgotten_debug.console.exe` (`188,928` B) + `CryptOfTheForgotten_debug.pck` (`2,272,812` B) = `105,638,444` bytes (`100.7447 MiB`).
  - Live smoke launch: `exports\CryptOfTheForgotten_debug.console.exe --quit-after 3` -> exit `0` (`OpenGL API 3.3.0 NVIDIA 610.62 - Compatibility`, `0` runtime errors, `0` leaks).
- **QA Gate, Empirical Challenger, Success Audit & Preservation:**
  - `production/QA_GATE_REVIEWS.md`: **`Gate M6: PASS`**.
  - Empirical Challenger: **`0` defects** after `scripts/player/player_hero.gd` guard-arc fix, with regression test `5B6` (`dot < 0` rear melee hit during frontal `_block_cooldown` NOT blocked) verified in `tests/run_m6_tests.gd` (`125/125` assertions).
  - `production/SUCCESS_AUDIT.md`: **`APPROVED FOR MILESTONE 6 COMPLETION`**.
  - `README.md` (`7bcc889`) preserved completely untouched (`git diff README.md` empty); full 20-room gameplay remains deferred pending owner authorization.

### Milestone 7 — Full 20-Room Dungeon Production (R01–R20) (QA PASSED)
- **`project.godot` & Global Configuration:**
  - `run/main_scene="res://scenes/ui/TitleScreen.tscn"` (`320 × 240` viewport / `1280 × 960` integer `4×` window, `gl_compatibility`, `Nearest` filter, `default_bus_layout.tres`, `GameState` and `AudioManager` autoloads, `8` physics layers, `16` `[input]` actions including `inventory`, `use_heal_vial`, `use_mana_flask`, `toggle_skill`).
- **Full Dungeon Resources, Data, Scripts (`43` `.gd` files) & Scenes:**
  - `resources/tilesets/*.tres` (`3` files): `TS_CRYPT_STONE.tres`, `TS_FLOODED_RELIQUARY.tres` (preserved), and `TS_SANCTUM_MARBLE.tres`.
  - `resources/animations/*.tres` (`21` files): `10` preserved M5 `SpriteFrames` plus `11` M7 `SpriteFrames` (`ENM_SKELETON`, `ENM_GARGOYLE`, `ENM_WRAITH`, `ENM_WARDEN_KNIGHT`, `BOSS_FORGOTTEN_KING`, `PRP_BRAZIER`, `PRP_SHRINE_HEAL`, `TRP_FLOOR_SPIKES`, `TRP_POISON_VENT`, `VFX_DARK_BOLT`, `VFX_HEAL_GLOW`).
  - `scripts/data/dungeon_data.gd` (`DungeonData`): 100% parity with `design/levels/dungeon_data.json` (`20` rooms `R01`–`R20`, grids, `19` bidirectional connections, `3` puzzles, `4` door lock flags, `6` lore tablets, `18` canonical items).
  - `scripts/**/*.gd` (`43` files): Autoloads (`game_state.gd`, `audio_manager.gd` with all `26` preloaded audio assets), `room_audio_controller.gd`, `projectile.gd` (including piercing Ember Bolt), `dungeon_data.gd`, `player_hero.gd`, `7` enemy/boss scripts (`enemy_slime_ooze.gd`, `enemy_bone_archer.gd`, `enemy_skeleton.gd`, `enemy_gargoyle.gd`, `enemy_wraith.gd`, `enemy_warden_knight.gd`, `boss_forgotten_king.gd`), `16` props/doors, `3` rooms (`room_builder.gd`, `dungeon_controller.gd`, `r09_sunken_cistern.gd`), `3` traps (`trap_dart_wall.gd`, `trap_floor_spikes.gd`, `trap_poison_vent.gd`), `7` UI controllers (`title_screen.gd`, `hud_controller.gd`, `pause_menu.gd`, `lore_popup.gd`, `shrine_menu.gd`, `game_over_overlay.gd`, `victory_screen.gd`), and `vfx_oneshot.gd`.
  - `scenes/**/*.tscn`: `TitleScreen.tscn`, `DungeonGame.tscn`, `VictoryScreen.tscn`, plus preserved `R09_SunkenCistern.tscn` and `boot_check.tscn`.
- **Automated Verification (`11/11` Gate 1 Checks, `0` Errors/Warnings/Leaks):**
  - `py tools/validate_levels.py --input design/levels/dungeon_data.json` -> exit `0` (`20/20` rooms `R01`–`R20`, canonical IDs, item-gated BFS passed).
  - `py tools/validate_assets.py` -> exit `0` (`92` production assets validated, `4` concept assets excluded).
  - `pwsh -NoProfile -File tools/godot_validate.ps1` -> exit `0` (`92` `.import` sidecars verified, `0` Godot errors).
  - `py tools/validate_vertical_slice.py` -> exit `0` (`13/13` check groups passed).
  - `py tools/validate_m7.py` -> exit `0` (`11/11` check groups passed).
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --quit` -> exit `0` (`0` errors/warnings/leaks).
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --script res://tests/run_m6_tests.gd` -> exit `0` (`125/125` assertions across `8/8` groups, `0` errors/warnings/leaks).
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --script res://tests/run_m7_tests.gd` -> exit `0` (`213/213` assertions across `6/6` groups, `0` errors/warnings/leaks).
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_m7_challenger_probes.gd` -> exit `0` (`72/72` Challenger assertions passed, `0` errors/warnings/leaks).
- **Windows x64 Exports & Live Smoke Verification:**
  - Release: `exports/CryptOfTheForgotten_release.exe` (`109,268,480` B) + `CryptOfTheForgotten_release.pck` (`2,719,280` B) = `111,987,760` bytes (`106.7999 MiB`).
  - Debug: `exports/CryptOfTheForgotten_debug.exe` (`103,176,704` B) + `CryptOfTheForgotten_debug.console.exe` (`188,928` B) + `CryptOfTheForgotten_debug.pck` (`2,719,280` B) = `106,084,912` bytes (`101.1705 MiB`).
  - Live smoke launch: `exports\CryptOfTheForgotten_debug.console.exe --quit-after 3` -> exit `0` (`OpenGL API 3.3.0 NVIDIA 610.62 - Compatibility`, `0` errors/warnings/leaks).
- **QA Gate, Empirical Challenger, Success Audit & Preservation:**
  - `production/QA_GATE_REVIEWS.md`: **`Gate M7: PASS`** (`0` defects; `72/72` Challenger probes verified).
  - `production/SUCCESS_AUDIT.md`: **`APPROVED FOR MILESTONE 7 COMPLETION`**.
  - `README.md` preserved completely untouched (`git diff README.md` empty); stopping cleanly at the Milestone 7 Completion Gate.
