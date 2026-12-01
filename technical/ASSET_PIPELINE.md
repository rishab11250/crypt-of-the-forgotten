# Asset Pipeline & Import Specification — *Crypt of the Forgotten*

**Milestone:** M0 — Technical Research & Verification  
**Owner:** Technical Director  

---

## What This Means for the Game (Plain-English Summary)

- **Automatic Pixel Protection:** Godot is pre-configured so every PNG dropped into the project stays 100% sharp (`Nearest` filtering, lossless compression, zero blurry mipmaps).
- **Clear Separation Between Sketches & Final Art:** Concept art lives in `assets/concepts/` and is ignored by the game engine (`.gdignore`), so rough moodboards can never accidentally leak into the game or inflate production asset counts.
- **Automated Quality Gate:** Before any asset is called "done," Python and Godot command-line validators automatically check image dimensions, transparency, 32-color palette compliance, audio specs, and clean Godot `.import` generation, plus build a visual `CONTACT_SHEET.png` for human review.

---

## 1. Directory Layout & `.gdignore` Rules

| Directory | Contents | Godot Ignored (`.gdignore`)? | Lifecycle Tier |
| :--- | :--- | :---: | :--- |
| `assets/concepts/` | Hero, Enemy, Boss, Biome concept sheets | **Yes** | `concept` |
| `assets/characters/` | `PLR_HERO.png` (`24×24` cell, `8×6` = `192×144`) | No | `production-ready` -> `engine-validated` |
| `assets/enemies/` | `ENM_*.png` (`24×24`, `16×16`, or `32×32` cells) | No | `production-ready` -> `engine-validated` |
| `assets/bosses/` | `BOSS_FORGOTTEN_KING.png` (`48×48` cell, `8×5` = `384×240`) | No | `production-ready` -> `engine-validated` |
| `assets/tilesets/` | `TS_*.png` (`256×256` px = `16×16` grid of `16×16` tiles) | No | `production-ready` -> `engine-validated` |
| `assets/props/` | `DOR_*.png`, `PRP_*.png`, `TRP_*.png` | No | `production-ready` -> `engine-validated` |
| `assets/items/` | `WPN_*`, `ARM_*`, `SHD_*`, `KEY_*`, `CON_*`, `REL_*.png` (`16×16`) | No | `production-ready` -> `engine-validated` |
| `assets/ui/` | `UI_*.png` (HUD, 9-slice frames, bitmap font, title logo) | No | `production-ready` -> `engine-validated` |
| `assets/effects/` | `VFX_*.png` (horizontal strip sheets) | No | `production-ready` -> `engine-validated` |
| `assets/audio/bgm/` | 5 `BGM_*.ogg` tracks | No | `production-ready` -> `engine-validated` |
| `assets/audio/ambience/` | 3 `AMB_*.ogg` loops | No | `production-ready` -> `engine-validated` |
| `assets/audio/sfx/` | 18 `SFX_*.wav` cues | No | `production-ready` -> `engine-validated` |

---

## 2. Godot `4.7.2` Import Defaults (`project.godot`)

Configured under `[importer_defaults]`:
- **2D Textures (`ResourceImporterTexture`):**
  - `compress/mode = 0` (Lossless — zero blocky compression artifacts on pixel art)
  - `mipmaps/generate = false` (prevents downscale bleeding)
  - Global canvas filter: `rendering/textures/canvas_textures/default_texture_filter = 0` (`Nearest`)
- **BGM & Ambience (`ResourceImporterOggVorbis`):**
  - `loop = true` (seamless looping enabled by default for `.ogg` tracks)

---

## 3. Image & Audio Technical Rules

### Spritesheets, Tilesets & UI (`.png`)
- **Color Format:** 32-bit RGBA PNG, transparent background (`RGBA(0,0,0,0)`).
- **Alpha Rule:** Binary alpha (`0` or `255` only) for all sprites, tiles, props, doors, traps, items, and UI. Only `VFX_*` explicitly marked `alpha_mode: "indexed_or_translucent"` in `design/art/art_spec.json` may use semi-transparent pixels.
- **Palette Rule:** Every non-transparent pixel must match one of the 32 `#RRGGBB` colors locked in `design/art/art_spec.json`.
- **Grid Alignment:** Exact integer dimensions `cell_w * cols` × `cell_h * rows` with zero padding/gutter bleed unless specified in `art_spec.json`.

### Audio (`.wav` & `.ogg`)
- **SFX (`assets/audio/sfx/*.wav`):** 16-bit PCM, `44,100 Hz`, mono, normalized to `-3 dBFS` peak, zero DC offset, trimmed silence, duration `>= 0.03s`.
- **BGM & Ambience (`assets/audio/bgm/*.ogg`, `assets/audio/ambience/*.ogg`):** Ogg Vorbis, `44,100 Hz`, stereo (2 channels), `-14 LUFS` target / `-1.5 dBFS` peak, duration `>= 10.0s`, seamless loop boundaries.

---

## 4. Automated Validation Pipeline (`tools/`)

| Script | Purpose | Milestone Used |
| :--- | :--- | :--- |
| `py tools/validate_levels.py` | Checks `R01`–`R20` presence, `>= 12×10` dims, canonical IDs, and item-gated BFS from `R01` to `R20` | M2 |
| `py tools/render_map_preview.py` | Renders `floor1_map.png`, `floor2_map.png`, `floor3_map.png`, `world_flow.png` | M2 |
| `py tools/validate_assets.py` | Checks `ASSET_MANIFEST.md` completeness, PNG grid/alpha/palette, WAV/OGG specs, builds `CONTACT_SHEET.png` + `production/previews/*` | M4 |
| `pwsh tools/godot_validate.ps1` | Runs Godot 4.7.2 `--headless --import --quit`, verifies 0 errors & `.import` sidecars, promotes passing assets to `engine-validated` | M4 |
