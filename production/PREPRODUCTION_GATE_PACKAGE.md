# Pre-Production Approval Gate Package — *Crypt of the Forgotten* (Milestones 0–4)

**Prepared For:** Game Owner (Creative & Production Sign-Off)  
**Prepared By:** Creative Director / Project Orchestrator  
**Date:** `2026-12-03`  
**Workspace:** `D:\Rishab\CRYPT OF THE FORGOTTEN`  
**Engine Target:** Godot `4.7.2.stable` (GDScript, 2D only, Windows 10/11 x64 offline)  
**Pre-Production Gate Status:** **`APPROVED FOR PRE-PRODUCTION GATE`** *(per `production/QA_GATE_REVIEWS.md` & `production/SUCCESS_AUDIT.md`)*  
**Implementation Status:** **STOPPED AT GATE** — `0` gameplay scripts (`.gd`) written; Milestone 5 begins only after your explicit approval.

---

## Owner Quick-Start: What You Are Approving

Over Milestones 0–4, the studio built the **complete, verified blueprint and production asset library** for *Crypt of the Forgotten*—a 16-bit top-down fantasy dungeon crawler across 3 interconnected floors (`R01`–`R20`) culminating in the 3-phase battle against King Malakor. Every design rule, room map, 32-color sprite sheet, sound effect, music loop, and Windows export baseline has been verified directly on disk and tested inside **Godot `4.7.2.stable`**.

---

## 1. All Design & Technical Documents

| Domain | Files Delivered (All Inside `D:\Rishab\CRYPT OF THE FORGOTTEN`) | What Each Covers in Plain English |
| :--- | :--- | :--- |
| **Technical (M0)** | `technical/TECHNICAL_SPEC.md`<br>`technical/PERFORMANCE_BUDGET.md`<br>`technical/EXPORT_SIZE_REPORT.md`<br>`technical/ASSET_PIPELINE.md` | Godot `4.7.2` `gl_compatibility` 2D setup, `320×240` pixel-crisp viewport (`1280×960` integer window), 60 FPS / 16.6 ms budgets, actual Windows `.exe`/`.pck` sizes, and lossless/loop import pipeline. |
| **Game Design (M1)** | `design/GAME_DESIGN.md`<br>`design/STORY_BIBLE.md`<br>`design/GAMEPLAY.md`<br>`design/ENEMY_DESIGN.md`<br>`design/ITEMS_AND_EQUIPMENT.md`<br>`design/PROGRESSION.md` | Game vision & pillars, Malakor lore & floor inscriptions, combat/dodge/lantern/shrine controls, 6 enemy types + 3-phase boss, 18 canonical weapons/armor/keys/relics/consumables, and full progression & Gold/Shard economy. |
| **Level Design (M2)** | `design/levels/WORLD_MAP.md`<br>`design/levels/DUNGEON_LAYOUT.md`<br>`design/levels/ROOM_DESIGN.md`<br>`design/levels/ENCOUNTER_DESIGN.md`<br>`design/levels/PUZZLE_DESIGN.md`<br>`design/levels/BOSS_ARENA.md`<br>`design/levels/dungeon_data.json` | 3-floor macro structure, adjacency & key-lock graph, exact tile dimensions (`W×H`) and top-down ASCII maps for all 20 rooms (`R01`–`R20`), enemy patrols/ambushes, step-by-step puzzle solutions, and `R20` Boss Sanctum mechanics. |
| **Visual Art (M3)** | `design/art/ART_BIBLE.md`<br>`design/art/COLOR_PALETTE.md`<br>`design/art/SPRITE_SPECIFICATIONS.md`<br>`design/art/ANIMATION_SPECIFICATIONS.md`<br>`design/art/ENVIRONMENT_ART_GUIDE.md`<br>`design/art/UI_STYLE_GUIDE.md`<br>`design/art/art_spec.json` | 3/4 oblique perspective & `45°` upper-left key lighting rules, locked 32-color palette, exact pixel cell/grid dimensions & hitboxes, frame-by-frame animation layouts, 3 biome tileset rules, and `320×240` top `24 px` HUD safe band layout. |
| **Audio (M4)** | `design/audio/AUDIO_BIBLE.md`<br>`design/audio/SOUND_INVENTORY.md` | 16-bit FM/synth sonic identity, 4-tier mix hierarchy, seamless looping rules, and complete spec/duration log for all 26 original cues. |
| **References & Production** | `references/sources.md`, `research.md`, `visual_references.md`<br>`production/DECISIONS.md`, `MILESTONE_TRACKER.md`, `ASSET_MANIFEST.md`, `QA_GATE_REVIEWS.md`, `SUCCESS_AUDIT.md` | External technical/design/visual citations (100% original IP), locked cross-team decisions, live milestone ledger, 96-asset manifest, and independent QA + Audit sign-offs. |

---

## 2. Dungeon Map Previews

Visual top-down floor maps and the world progression flow diagram generated deterministically from `design/levels/dungeon_data.json`:
- `design/levels/previews/floor1_map.png` — **Floor 1: The Sunken Vestibule (`R01`–`R07`)** (includes guaranteed `WPN_CRYPT_LANTERN` in `R03`, `R04` Bone-Gate push-block puzzle, `KEY_IRON_CRYPT` in `R06`, and `DOR_IRON_LOCKED` stairwell in `R07`).
- `design/levels/previews/floor2_map.png` — **Floor 2: The Flooded Reliquary (`R08`–`R14`)** (cistern water channels & bridges, `R10` 4-brazier lantern puzzle, `R11` Gargoyle ambush, `R12` `ENM_WARDEN_KNIGHT` mini-boss dropping `KEY_SILVER_RELIQUARY`, `R13` secret vault, `R14` descent).
- `design/levels/previews/floor3_map.png` — **Floor 3: The Forgotten Sanctum (`R15`–`R20`)** (`R16` 3-rune Ritual Pillar puzzle awarding `KEY_SANCTUM_SEAL`, `R17` Ash Gallery, `R18` Pre-Boss Sanctuary, `R19` optional Elite overlook, and `R20` `28×22` Forgotten King's Sanctum).
- `design/levels/previews/world_flow.png` — Macro 20-room progression graph showing unlocked (`DOR_WOOD_OPEN`) vs. gated (`DOR_PUZZLE_GATE`, `DOR_IRON_LOCKED`, `DOR_SILVER_LOCKED`, `DOR_SEAL_GATE`, `DOR_BOSS_GATE`) routes.

---

## 3. Original Artwork & Asset Previews

- **Concept Art (`assets/concepts/` — `status: concept`, `.gdignore` isolated from Godot):**
  - `assets/concepts/CONCEPT_HERO.png` — `PLR_HERO` 5-pose turnaround & `24×24` / `12×12` scale check.
  - `assets/concepts/CONCEPT_ENEMIES.png` — Silhouettes & telegraph studies for all 6 `ENM_*` types.
  - `assets/concepts/CONCEPT_BOSS_MALAKOR.png` — `BOSS_FORGOTTEN_KING` Phase 1/2/3 evolution & `UI_BOSS_BAR` scale study.
  - `assets/concepts/CONCEPT_BIOMES.png` — 3-floor biome dioramas, `320×24` top HUD mockup, and full 32-color swatch strip.
- **Production Visual Contact Sheet & Category Strips (`production/`):**
  - **Master Contact Sheet:** `production/CONTACT_SHEET.png` (all `66` production PNGs inspected).
  - **Category Previews:** `production/previews/preview_characters.png`, `preview_enemies.png`, `preview_bosses.png`, `preview_tilesets.png`, `preview_props.png`, `preview_items.png`, `preview_ui.png`, `preview_effects.png`.

---

## 4. Complete Asset Inventory (`production/ASSET_MANIFEST.md`)

Strict 3-tier status separation is enforced (`concept` assets are never counted as production assets):

| Category | Folder | Count | Format / Spec | Status Tier |
| :--- | :--- | :---: | :--- | :--- |
| **Concept Sheets** *(excluded)* | `assets/concepts/` | **4** | PNG (32-color palette, `.gdignore` isolated) | `concept` |
| **Player Character** | `assets/characters/` | **1** | `PLR_HERO.png` (`192×144`, `8×6` @ `24×24`) | `engine-validated` |
| **Enemies & Mini-Boss** | `assets/enemies/` | **6** | `ENM_*` (`16×16`, `24×24`, `32×32` cells) | `engine-validated` |
| **Final Boss** | `assets/bosses/` | **1** | `BOSS_FORGOTTEN_KING.png` (`384×240`, `8×5` @ `48×48`) | `engine-validated` |
| **Dungeon Tilesets** | `assets/tilesets/` | **3** | `TS_*` (`256×256` = `16×16` grid of `16×16` tiles) | `engine-validated` |
| **Doors, Props & Traps** | `assets/props/` | **22** | `7` `DOR_*` (`64×64`), `12` `PRP_*`, `3` `TRP_*` | `engine-validated` |
| **Items, Keys & Relics** | `assets/items/` | **18** | Individual `16×16` PNG icons | `engine-validated` |
| **UI & Bitmap Font** | `assets/ui/` | **8** | HUD hearts/mana, 9-slice panel, slots, minimap, boss bar, logo, `UI_FONT_BITMAP` | `engine-validated` |
| **VFX Strips** | `assets/effects/` | **7** | `16×16` / `32×32` horizontal animation strips | `engine-validated` |
| **Music & Ambience** | `assets/audio/bgm/`, `ambience/` | **8** | `5` `BGM_*.ogg` (`16.0s`) + `3` `AMB_*.ogg` (`12.0s`), `44.1 kHz` stereo, `loop=true` | `engine-validated` |
| **Sound Effects** | `assets/audio/sfx/` | **18** | `SFX_*.wav`, 16-bit PCM, `44.1 kHz` mono, `-3.0 dBFS` peak | `engine-validated` |
| **TOTALS** | `assets/` | **96** | **`92` Engine-Validated Production Assets** + **`4` Concept Sheets** | **`0` Placeholders** |

---

## 5. Actual Technical Export Measurements (`technical/EXPORT_SIZE_REPORT.md`)

Measured directly from Windows 11 Pro x64 (`Godot 4.7.2.stable.official.ed1daf0bf`, minimal empty `scenes/boot_check.tscn`, `gl_compatibility`):

| Build Preset | Files Measured (`exports/`) | Exact Measured Sizes | Combined Total |
| :--- | :--- | :--- | :---: |
| **Windows x64 Release** | `CryptOfTheForgotten_release.exe` + `.pck` | `109,268,480` B + `2,304` B | **`109,270,784` B (`104.2087 MiB`)** |
| **Windows x64 Debug** | `CryptOfTheForgotten_debug.exe` + `.console.exe` + `.pck` | `103,176,704` B + `188,928` B + `2,304` B | **`103,367,936` B (`98.5794 MiB`)** |

- **Runtime Baseline:** Release smoke launch (`PID 1636`): `201.71 MiB` working set at 2s idle, clean window creation; Debug smoke run (`--verbose --quit-after 3`): exit `0`, `OpenGL API 3.3.0 NVIDIA 610.62`, 14 GLES3 shaders, **0 warnings**, WASAPI audio active (`48000 Hz`, `10 ms`).

---

## 6. Automated Validation & Adversarial Probe Results

| Check / Tool | Outcome | Key Measured Evidence |
| :--- | :---: | :--- |
| **`py tools/validate_levels.py --input design/levels/dungeon_data.json`** | **PASS** (`0`) | All `20` rooms (`R01`–`R20`), canonical IDs, and item-gated BFS from `R01` to `R20` passed (`0` soft-locks). |
| **`py tools/validate_assets.py`** | **PASS** (`0`) | `92` production assets (`66` PNG + `26` audio) validated against `art_spec.json` & `ASSET_MANIFEST.md`; `4` concept sheets excluded; `0` off-palette pixels; `0` non-binary alpha pixels. |
| **`& '.\tools\godot_validate.ps1'`** | **PASS** (`0`) | Godot `4.7.2.stable` headless `--import --quit` exited `0` with `0` errors; `92` `.import` sidecars verified (`66` PNG `compress/mode=0`, `8` OGG `loop=true`, `18` WAV); `0` `.import` files in `assets/concepts/`. |
| **Godot Headless Boot (`--headless --quit`)** | **PASS** (`0`) | Clean boot/quit on minimal `scenes/boot_check.tscn`. |
| **Gate 1 (`GATE_RESULT.md`)** | **PASS** | Independent read-only execution of all CLI checks + `0` `.gd` scripts + `0` prohibited tech confirmed. |
| **Gate 2 Empirical Challenger** | **PASS** | Per-cell slicing across all `66` PNGs (`0` empty populated frames; only ASCII Space `0x20` empty in `UI_FONT_BITMAP`), all `18` WAVs (`0.000000` DC offset, `-3.00 dBFS`), all `8` OGGs (`-14.1` to `-13.9 LUFS`, `< 0.017` loop seam jump), and `20/20` room geometry check. |

---

## 7. Incomplete Deliverables, Open Notes & Blockers

- **Blocking Issues for Pre-Production Gate:** **None (`0` blockers).**
- **Intentionally Unstarted (Gated on Owner Approval):** All Milestone 5+ gameplay scenes, `TileSet` `.tres` resources, `default_bus_layout.tres`, and GDScript gameplay implementation (`0` `.gd` files in repo).
- **Non-Blocking Polish Notes Logged Honestly for Milestone 5 Cleanup:**
  1. **`R09` (*Sunken Cistern*) SW Moat Bypass:** In `ROOM_DESIGN.md` & `dungeon_data.json`, the SW moat (`~` at `x=5..6, y=10..12`) leaves row `y=13` walkable (`.`), allowing the player to walk around `y=13` to the `CON_ANCIENT_SHARD` #3 chest without flipping the `PRP_LEVER_SWITCH` bridge. **M5 Fix:** Extend the SW moat `~` down to `y=13` when authoring the `R09` `TileMapLayer` scene.
  2. **Minor Doc / Preview Notes:** `design/audio/AUDIO_BIBLE.md:52` writes `oggvorbis` in prose where `project.godot:33` correctly uses `oggvorbisstr`; `design/audio/SOUND_INVENTORY.md:16-19` retains pre-import `production-ready` snapshot text while `ASSET_MANIFEST.md` tracks the authoritative `engine-validated` state; `PROGRESSION.md` estimates `~180–235` Gold while fixed `CON_GOLD_COIN` placements sum to `271`; `render_map_preview.py`'s default bitmap font draws `—` as a box glyph.

---

## 8. Independent QA/Critic & Success Auditor Findings

- **QA / Critic (`production/QA_GATE_REVIEWS.md`):**
  - **Pre-M0:** `PASS` (`0` defects)
  - **Gate M0:** `PASS` (`0` defects)
  - **Gate M1:** `PASS` (`0` defects)
  - **Gate M2:** `PASS` (`0` blocking defects)
  - **Gate M3:** `PASS` (`0` defects)
  - **Gate M4:** `PASS` (`0` blocking defects)
- **Independent Success Auditor (`production/SUCCESS_AUDIT.md`):**
  - Verdict: **`APPROVED FOR PRE-PRODUCTION GATE`** (verified all R1–R7 requirements, workspace/IP integrity, `0` `.gd` scripts, and honest reporting).

---

## 9. Recommended Milestone 5 Plan — Vertical Slice (Floor 1: `R01`–`R07`)

**Status:** **PENDING OWNER APPROVAL** *(Do not execute until explicitly approved.)*

Once you approve this Pre-Production Gate, Milestone 5 will prove the full core gameplay loop end-to-end inside Godot `4.7.2.stable` across **Floor 1 (`R01`–`R07`)** before scaling to Floors 2–3:

1. **M5.1 Engine Resources & Core Autoloads:**
   - Create `default_bus_layout.tres` (`Master` -> `BGM`, `Ambience`, `SFX`) and build the `TS_CRYPT_STONE` `TileSet` `.tres` resource (physics collision layer + Y-sort layer + animated water/torch tiles).
   - Implement lightweight `GameState` (inventory, keys, relics, health/mana/stamina, room flags) and `AudioManager` (`BGM_FLOOR1_VESTIBULE`, `AMB_CRYPT_DRIP`, `SFX_*` pooling).
2. **M5.2 `PLR_HERO` & Top `24 px` HUD:**
   - Build `PLR_HERO` scene (`CharacterBody2D`, `12×12` foot collider, `AnimationTree`/`AnimatedSprite2D` from `PLR_HERO.png`, 4-dir movement at `96 px/s`, 3-hit/spin slash with `VFX_SLASH_ARC`, dodge roll with i-frames, `WPN_CRYPT_LANTERN` ignite/flare).
   - Build persistent `CanvasLayer` HUD inside the reserved top `24 px` safe band (`UI_HUD_HEART`, `UI_HUD_MANA`, stamina gauge, `UI_INVENTORY_SLOT`, keys, Gold, `UI_FONT_BITMAP`).
3. **M5.3 Floor 1 Rooms (`R01`–`R07`), Combat & Puzzle Slice:**
   - Author `R01`–`R07` scenes using `TileMapLayer` (`GroundLayer`, `WallDecalLayer`, `YSortEntities`, `WallCapLayer`, `LightingVFXLayer`) and `2`-tile (`32 px`) doorways (`DOR_WOOD_OPEN`, `DOR_PUZZLE_GATE`, `DOR_IRON_LOCKED`).
   - Implement `ENM_SKELETON` (patrol/telegraph/slash), `ENM_BONE_ARCHER` (ranged bow + arrow projectile), `TRP_FLOOR_SPIKES` (`1.5s / 0.5s / 1.2s` cycle), `PRP_SHRINE_HEAL` + `WPN_CRYPT_LANTERN` pedestal (`R03`), `R04` Bone-Gate push-block + pressure-plate puzzle, `KEY_IRON_CRYPT` chest (`R06`), and `R07` stairwell descent trigger.
4. **M5.4 Vertical Slice Verification & Playable Windows Export:**
   - Run automated GUT/headless scene smoke tests + Windows x64 playable vertical-slice export test (`exports/`), verifying 60 FPS target (`<= 16.6 ms` frame time) and complete `R01 -> R07` playthrough without soft-locks.

---

**Gate Decision Requested:** Please review the documents, map previews, `CONTACT_SHEET.png`, and `SUCCESS_AUDIT.md`, and confirm whether you approve **Pre-Production (M0–M4)** and authorize starting **Milestone 5 (Vertical Slice)**.
