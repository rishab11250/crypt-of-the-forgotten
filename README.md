# Crypt of the Forgotten

> [!IMPORTANT]
> **AI-Generated Project Notice**
>
> All design documents, level designs, 16-bit pixel art assets, audio assets, Godot resources/scenes, validation scripts, and code in this repository were created by AI.

## Overview

**Crypt of the Forgotten** is a 16-bit top-down fantasy dungeon crawler built with **Godot 4.7.2 (`stable`)** and **GDScript**, targeting **Windows 10/11 x64** as a single-player offline experience.

- **Engine:** Godot `4.7.2.stable` (`gl_compatibility` renderer)
- **Language:** GDScript
- **Target Platform:** Windows 10/11 x64 (single-player, offline)
- **Display & Grid:** `320 × 240` internal resolution (`1280 × 960` integer `4×` window), `16 × 16` pixel tile grid, `Nearest` texture filtering

---

## Milestone Status

| Stage | Milestone | Status | Summary |
| :--- | :--- | :--- | :--- |
| **Pre-M0 & M0** | Environment & Technical Verification | Completed & Verified | Godot `4.7.2.stable`, Windows x64 export templates, Python/Pillow/ffmpeg toolchain, baseline `project.godot` |
| **M1** | Game Design | Completed & Verified | 20-room game design, story bible, combat/puzzle rules, enemy roster, items, and Floor 1–3 progression |
| **M2** | World & Level Design | Completed & Verified | 3-floor / 20-room (`R01`–`R20`) layouts, `dungeon_data.json`, and rendered map previews |
| **M3** | Visual Development | Completed & Verified | 16-bit art standards, locked 32-color `art_spec.json`, sprite/animation specs, and concept sheets |
| **M4** | Production Assets & Audio | Completed & Verified | 92 engine-validated production assets (66 pixel-art PNGs + 18 `.wav` SFX + 8 `.ogg` BGM/ambience) & manifest |
| **M5** | Vertical Slice Design (`R09` *Sunken Cistern*) | Completed & Verified | Vertical slice spec, `TS_FLOODED_RELIQUARY.tres`, 10 `SpriteFrames` `.tres`, `R09_SunkenCistern.tscn`, and preview |
| **M6** | Vertical Slice Gameplay Implementation | Starting | GDScript gameplay systems, player/enemy/puzzle logic, HUD, and audio integration |

---

## Repository Structure

```text
.
├── assets/         # Production pixel-art PNGs (characters, enemies, bosses, tilesets, props, items, ui, effects), audio (.wav/.ogg), and isolated concept sheets
├── design/         # Game design, story, progression, level designs (design/levels/), art specs (design/art/), audio docs (design/audio/), and vertical slice spec
├── production/     # Milestone tracker, asset manifest, QA gate reviews, success audits, contact sheet, and previews
├── references/     # Research notes, sources, and visual references
├── resources/      # Godot .tres resources (SpriteFrames animations, tilesets, audio bus layout)
├── scenes/         # Godot .tscn scenes (boot check and R09_SunkenCistern vertical slice)
├── technical/      # Engine setup, technical specs, and Windows x64 export size reports
└── tools/          # Python & PowerShell validation, rendering, and asset-check scripts
```

---

## Validation Commands

Run the automated project validators from the repository root:

```powershell
# Validate dungeon level data, room connectivity, and item-gated progression
py tools/validate_levels.py --input design/levels/dungeon_data.json

# Validate all 92 production pixel-art and audio assets against art_spec.json
py tools/validate_assets.py

# Validate the M5 vertical slice scene, resources, and specifications
py tools/validate_vertical_slice.py
```
