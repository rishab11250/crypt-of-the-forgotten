# Milestone Tracker — *Crypt of the Forgotten*

**Scope:** Pre-Production Only (Pre-M0 through M4 + Final Pre-Production Gate)  
**Last Updated:** 2026-12-01 (Paused at Clean M4 Asset-Complete Checkpoint)  
**Workspace:** `D:\Rishab\CRYPT OF THE FORGOTTEN`

---

## Executive Progress Snapshot (At a Glance)

> **For the Game Owner:** Pre-Production builds the complete blueprint, technical foundation, visual direction, levels, and production-ready art & sound before any gameplay coding begins in Milestone 5. Milestones **Pre-M0 through M3** have all passed independent QA review (`production/QA_GATE_REVIEWS.md`). **Milestone 4** has completed all audio design/production and all 66 production pixel-art PNGs on disk; remaining work is Technical Director manifest/contact-sheet generation + Godot 4.7.2 headless import validation, QA Gate M4, Success Audit, and the Final Pre-Production Gate Package.

| Stage | Milestone Name | Current Status | Owner | What Has Been Done / What Remains |
| :--- | :--- | :--- | :--- | :--- |
| **Pre-M0** | Environment Verification | `QA PASSED` | Technical Director | Verified Godot `4.7.2.stable`, Windows x64 Release/Debug export templates, Python `3.14.4` (`Pillow 12.2.0`, `numpy 2.4.6`), `ffmpeg 9.0.2`, and `git` on disk. Signed off in `production/QA_GATE_REVIEWS.md`. |
| **M0** | Technical Research & Verification | `QA PASSED` | Technical Director | Minimal Godot project created; Windows Release & Debug `.exe`/`.pck` exported and launched cleanly (`gl_compatibility`, exit code `0`); all 4 technical docs + 4 validation tools delivered and signed off in `QA_GATE_REVIEWS.md`. |
| **M1** | Game Design | `QA PASSED` | Game Director / Game Designer | Complete 20-room game design, lore, combat/puzzle rules, enemy roster, 18 canonical items, economy/pacing math, and 16-bit research delivered across 7 docs and signed off in `QA_GATE_REVIEWS.md`. |
| **M2** | Level Design | `QA PASSED` | Level Designer | All 6 level docs, `dungeon_data.json` (`validate_levels.py` PASS), and 4 rendered preview PNGs delivered, visually inspected, and signed off in `QA_GATE_REVIEWS.md`. |
| **M3** | Visual Development | `QA PASSED` | Pixel Art Director | All 6 art docs, `art_spec.json` (32 locked colors, 66 asset specs), `visual_references.md`, and 4 concept sheets (`assets/concepts/*.png`) delivered, visually inspected, and signed off in `QA_GATE_REVIEWS.md`. |
| **M4** | Production Assets, Audio & Manifest | `IN PROGRESS (Assets Generated — Pending Manifest, Godot Import & QA)` | Audio Designer / Asset Artists / Technical Director | **Done:** `design/audio/*` (2 docs), 26 original audio files (`18` `.wav`, `8` `.ogg`), and all **66** production PNGs across `characters/`, `enemies/`, `bosses/`, `tilesets/`, `props/`, `items/`, `ui/`, `effects/` verified intact on disk.<br>**Remaining:** `production/ASSET_MANIFEST.md`, `tools/validate_assets.py` (generating `CONTACT_SHEET.png` & `previews/*`), `tools/godot_validate.ps1` (`engine-validated` promotion), and Gate M4 QA review. |
| **Gate** | Final Pre-Production Gate | `PENDING` | QA/Critic, Success Auditor, Creative Director | `QA_GATE_REVIEWS.md` (`Gate M4`), `production/SUCCESS_AUDIT.md`, `production/PREPRODUCTION_GATE_PACKAGE.md` (with Milestone 5 Vertical Slice Plan), final git tag/checkpoint `M4-preproduction-complete`, and owner approval pending. |

---

## Detailed Milestone Ledger

### Pre-Milestone 0 — Environment Verification (`QA PASSED`)
- **Verified Environment Facts (Observed Directly on Disk & CLI):**
  - **Workspace:** `D:\Rishab\CRYPT OF THE FORGOTTEN`
  - **Godot Engine:** `4.7.2.stable.official.ed1daf0bf` (`C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`)
  - **Export Templates:** `C:\Users\ADMIN\AppData\Roaming\Godot\export_templates\4.7.2.stable\` (`version.txt` = `4.7.2.stable`; `windows_release_x86_64.exe` = `109,268,480` bytes; `windows_debug_x86_64.exe` = `103,176,704` bytes)
  - **Host Test Machine:** Windows 11 Pro (`10.0.26200`, 64-bit), 13th Gen Intel Core i7-13620H, 15.64 GiB RAM, NVIDIA GeForce RTX 3050 6GB Laptop GPU (`OpenGL API 3.3.0 NVIDIA 610.62`)
  - **Media & Validation Tooling:** Python `3.14.4`, Pillow `12.2.0`, NumPy `2.4.6`, FFmpeg `9.0.2-full_build`, Git `2.56.0.windows.4`
- **QA Sign-off:** `PASS` (0 defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 0 — Technical Research & Verification (`QA PASSED`)
- **Measured Build & Runtime Evidence (`technical/EXPORT_SIZE_REPORT.md`, `technical/PERFORMANCE_BUDGET.md`):**
  - **Headless Import & Boot (`scenes/boot_check.tscn`):** Exit code `0`, 0 errors (`--import --quit` and `--quit`).
  - **Windows x64 Release Export (`exports/CryptOfTheForgotten_release.exe` + `.pck`):** `109,268,480` B `.exe` + `2,304` B `.pck` = `109,270,784` bytes (`104.2087 MiB`).
  - **Windows x64 Debug Export (`exports/CryptOfTheForgotten_debug.exe` + `.console.exe` + `.pck`):** `103,176,704` B `.exe` + `188,928` B `.console.exe` + `2,304` B `.pck` = `103,367,936` bytes (`98.5794 MiB`).
  - **Renderer Lock:** `gl_compatibility` (`OpenGL API 3.3.0 NVIDIA 610.62`, 0 warnings).
- **Deliverables Verified on Disk:** `project.godot`, `export_presets.cfg`, `.gitignore`, `scenes/boot_check.tscn`, `.gdignore` files, `technical/*.md` (4 docs), `references/sources.md`, `tools/*` (4 validation scripts), gitignored binaries in `exports/`.
- **QA Sign-off:** `PASS` (0 defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 1 — Game Design (`QA PASSED`)
- **Deliverables Verified on Disk:** `design/GAME_DESIGN.md`, `STORY_BIBLE.md`, `GAMEPLAY.md`, `ENEMY_DESIGN.md`, `ITEMS_AND_EQUIPMENT.md`, `PROGRESSION.md`, `references/research.md`.
- **QA Sign-off:** `PASS` (0 defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 2 — World & Level Design (`QA PASSED`)
- **Deliverables Verified on Disk:**
  - `design/levels/WORLD_MAP.md`, `DUNGEON_LAYOUT.md`, `ROOM_DESIGN.md`, `ENCOUNTER_DESIGN.md`, `PUZZLE_DESIGN.md`, `BOSS_ARENA.md`
  - `design/levels/dungeon_data.json` (verified via `py tools/validate_levels.py`: exit `0`, all 20 rooms `R01`–`R20`, canonical IDs, item-gated BFS passed)
  - `design/levels/previews/floor1_map.png`, `floor2_map.png`, `floor3_map.png`, `world_flow.png`
- **QA Sign-off:** `PASS` (0 blocking defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 3 — Visual Development & Quality Control (`QA PASSED`)
- **Deliverables Verified on Disk:**
  - `design/art/ART_BIBLE.md`, `COLOR_PALETTE.md`, `SPRITE_SPECIFICATIONS.md`, `ANIMATION_SPECIFICATIONS.md`, `ENVIRONMENT_ART_GUIDE.md`, `UI_STYLE_GUIDE.md`, `art_spec.json`
  - `references/visual_references.md`
  - `assets/concepts/CONCEPT_HERO.png`, `CONCEPT_ENEMIES.png`, `CONCEPT_BOSS_MALAKOR.png`, `CONCEPT_BIOMES.png` (`status: concept`, 0 off-palette colors)
- **QA Sign-off:** `PASS` (0 defects) in `production/QA_GATE_REVIEWS.md`.

### Milestone 4 — Production Assets, Audio Design & Manifest (`IN PROGRESS`)
- **Completed & Verified on Disk (Unvalidated by Godot Import / Manifest Pending):**
  - `design/audio/AUDIO_BIBLE.md`, `design/audio/SOUND_INVENTORY.md`
  - `assets/audio/bgm/*.ogg` (5 tracks: `BGM_TITLE`, `BGM_FLOOR1_VESTIBULE`, `BGM_FLOOR2_RELIQUARY`, `BGM_FLOOR3_SANCTUM`, `BGM_BOSS_KING`)
  - `assets/audio/ambience/*.ogg` (3 loops: `AMB_CRYPT_DRIP`, `AMB_WIND_HOLLOW`, `AMB_SANCTUM_HUM`)
  - `assets/audio/sfx/*.wav` (18 cues: 16-bit PCM, 44,100 Hz, mono, `-3.00 dBFS` peak)
  - `assets/characters/PLR_HERO.png` (1 sheet, `192x144`)
  - `assets/enemies/*.png` (6 sheets: `ENM_SKELETON`, `ENM_BONE_ARCHER`, `ENM_WRAITH`, `ENM_GARGOYLE`, `ENM_SLIME_OOZE`, `ENM_WARDEN_KNIGHT`)
  - `assets/bosses/BOSS_FORGOTTEN_KING.png` (1 sheet, `384x240`)
  - `assets/tilesets/*.png` (3 atlases, `256x256`: `TS_CRYPT_STONE`, `TS_FLOODED_RELIQUARY`, `TS_SANCTUM_MARBLE`)
  - `assets/props/*.png` (22 sheets: 7 `DOR_*`, 12 `PRP_*`, 3 `TRP_*`)
  - `assets/items/*.png` (18 icons, `16x16`)
  - `assets/ui/*.png` (8 sheets: `UI_HUD_HEART`, `UI_HUD_MANA`, `UI_FRAME_PANEL`, `UI_INVENTORY_SLOT`, `UI_MINIMAP_TILES`, `UI_BOSS_BAR`, `UI_TITLE_LOGO`, `UI_FONT_BITMAP`)
  - `assets/effects/*.png` (7 VFX strips)
  - Integrity check on pause: 4 concept PNGs + 66 production PNGs (exact `art_spec.json` sizes, RGBA, binary alpha, 0 off-palette pixels) + 18 WAVs + 8 OGGs = 96 asset files on disk, 0 corrupt/zero-byte files, 0 `.gd` gameplay scripts.
- **Remaining for Next Session:**
  1. Technical Director writes `production/ASSET_MANIFEST.md` (registering all 96 files: 4 `concept` + 92 production assets).
  2. Run `py tools/validate_assets.py` to validate all manifest entries and generate `production/CONTACT_SHEET.png` + `production/previews/*`, then visually inspect `CONTACT_SHEET.png` & preview strips.
  3. Run `pwsh tools/godot_validate.ps1 -UpdateManifest` (Godot `4.7.2.stable --headless --import --quit`) to generate `.import` sidecars (excluding `assets/concepts/`) and upgrade production assets to `engine-validated`.

### Final Pre-Production Gate (`PENDING`)
- **Remaining for Next Session:**
  1. Independent QA / Critic executes **Gate M4 Review** in `production/QA_GATE_REVIEWS.md`.
  2. Independent **Success Auditor** completes `production/SUCCESS_AUDIT.md`.
  3. Creative Director compiles `production/PREPRODUCTION_GATE_PACKAGE.md` (items 1–9 of R7, including **Milestone 5 Vertical Slice Plan**).
  4. Commit final `M4-preproduction-complete` Git checkpoint and stop for owner approval.
