# Milestone Tracker — *Crypt of the Forgotten*

**Scope:** Pre-Production Only (Pre-M0 through M4 + Final Pre-Production Gate)  
**Last Updated:** 2026-12-03 (Pre-Production Gate Package Complete — Awaiting Owner Approval)  
**Workspace:** `D:\Rishab\CRYPT OF THE FORGOTTEN`

---

## Executive Progress Snapshot (At a Glance)

> **For the Game Owner:** Pre-Production (Milestones 0 through 4) is **100% complete** and has passed every independent QA/Critic gate (`Pre-M0` through `M4`), Gate 1 automated validation (`GATE_RESULT.md`), Gate 2 empirical adversarial probing, and the final **Independent Success Audit** (`production/SUCCESS_AUDIT.md` — **`APPROVED FOR PRE-PRODUCTION GATE`**). **Zero gameplay code (`.gd`) has been written**; work is paused here pending your explicit approval to begin Milestone 5 (Vertical Slice).

| Stage | Milestone Name | Current Status | Owner | Summary of Verified Deliverables |
| :--- | :--- | :--- | :--- | :--- |
| **Pre-M0** | Environment Verification | `QA PASSED` | Technical Director | Verified Godot `4.7.2.stable.official.ed1daf0bf`, Windows x64 Release/Debug export templates, Python `3.14.4` (`Pillow 12.2.0`, `numpy 2.4.6`), `ffmpeg 9.0.2`, and `git` on disk. |
| **M0** | Technical Research & Verification | `QA PASSED` | Technical Director | Minimal empty Godot project (`project.godot`, `export_presets.cfg`, `scenes/boot_check.tscn`), measured Windows x64 Release/Debug `.exe` + `.pck` exports (`exports/*`), 4 technical docs (`technical/*.md`), `references/sources.md`, and 4 validation scripts (`tools/*`). |
| **M1** | Game Design | `QA PASSED` | Game Director / Game Designer | Complete 20-room game design across 6 design docs (`design/*.md`) + `references/research.md`, locking canonical IDs, `starting_items`, combat/puzzle rules, enemy roster, and Floor 1–3 balance. |
| **M2** | Level Design | `QA PASSED` | Level Designer | Complete 3-floor / 20-room (`R01`–`R20`) blueprint across 6 docs (`design/levels/*.md`), `dungeon_data.json` (`validate_levels.py` exit `0`), and 4 rendered map previews (`design/levels/previews/*.png`). |
| **M3** | Visual Development | `QA PASSED` | Pixel Art Director | Complete 16-bit art standards across 6 docs (`design/art/*.md`), locked 32-color `art_spec.json`, `references/visual_references.md`, and 4 isolated concept sheets (`assets/concepts/*.png`, `status: concept`). |
| **M4** | Production Assets, Audio & Manifest | `QA PASSED` | Audio Designer / Asset Artists A & B / Technical Director | `design/audio/` (2 docs), **92** `engine-validated` production assets (`66` pixel-art PNGs across 8 folders + `18` `.wav` SFX + `8` `.ogg` BGM/ambience), `4` `concept` sheets excluded from production counts, `production/ASSET_MANIFEST.md`, `CONTACT_SHEET.png`, `previews/*.png`, `validate_assets.py` (exit `0`), and `godot_validate.ps1` (`92` `.import` sidecars, exit `0`). |
| **Gate** | Final Pre-Production Gate | `APPROVED FOR GATE (Awaiting Owner Sign-Off)` | QA/Critic, Challenger, Success Auditor, Creative Director | `production/QA_GATE_REVIEWS.md` (`Pre-M0`–`M4` all `PASS`), `production/SUCCESS_AUDIT.md` (`APPROVED FOR PRE-PRODUCTION GATE`), `production/PREPRODUCTION_GATE_PACKAGE.md` (R7 items 1–9 + Milestone 5 Vertical Slice Plan). |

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

### Final Pre-Production Gate (`APPROVED FOR PRE-PRODUCTION GATE — Hard Stop`)
- **Gate Documents:**
  - `production/QA_GATE_REVIEWS.md` (`Pre-M0`, `M0`, `M1`, `M2`, `M3`, `M4` all `PASS`)
  - `production/SUCCESS_AUDIT.md` (`APPROVED FOR PRE-PRODUCTION GATE`)
  - `production/PREPRODUCTION_GATE_PACKAGE.md` (Executive R7 Gate Package + Milestone 5 Vertical Slice Plan)
- **Next Action:** **STOP** and await explicit game owner approval before starting **Milestone 5 (Vertical Slice)**.
