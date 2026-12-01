# Technical Specification — *Crypt of the Forgotten*

**Milestone:** M0 — Technical Research & Verification  
**Owner:** Technical Director  
**Engine Lock:** Godot `4.7.2.stable` (`4.7.2.stable.official.ed1daf0bf`) — GDScript only, 2D only  
**Target Platform:** Windows 10 / 11 (x86_64), 100% offline, single-player  

---

## What This Means for the Game (Plain-English Summary)

- **Crisp 16-bit Pixel Look on Any Monitor:** The game runs natively at a classic **320 × 240** pixel canvas (the exact proportions of 1990s console/PC dungeon crawlers) and scales up by whole numbers (4× by default to **1280 × 960**) with zero blurring or shimmering pixels.
- **Fast, Lightweight & Reliable on Older PCs:** By using Godot's **Compatibility (OpenGL 3.3)** 2D renderer instead of heavy 3D/Vulkan pipelines, the game avoids unnecessary 3D GPU overhead, boots cleanly without Vulkan registry warnings, and runs smoothly even on modest laptops.
- **Clean Room Framing & HUD Space:** The top **24 pixels** of the screen are permanently reserved for health hearts, mana, equipped weapon/lantern, and keys so the HUD never covers gameplay tiles.
- **Pre-Production Scope Guardrail:** Right now in Milestone 0, only a blank `BootCheck` scene exists to verify engine settings and Windows exports. Zero gameplay scripts exist yet; full systems start in Milestone 5 only after Pre-Production approval.

---

## 1. Engine & Renderer Architecture

| Setting Key (`project.godot`) | Locked Value | Rationale |
| :--- | :--- | :--- |
| `application/config/name` | `"Crypt of the Forgotten"` | Canonical project title |
| `application/run/main_scene` | `"res://scenes/boot_check.tscn"` | M0/M4 validation boot target (empty `Node2D`) |
| `application/config/features` | `PackedStringArray("4.7", "GL Compatibility")` | Godot 4.7.2 feature lock |
| `rendering/renderer/rendering_method` | `"gl_compatibility"` | Lightweight 2D OpenGL 3.3 pipeline; zero 3D overhead |
| `rendering/textures/canvas_textures/default_texture_filter` | `0` (`Nearest`) | Enforces hard-edge pixel art globally |
| `rendering/2d/snap/snap_2d_transforms_to_pixel` | `true` | Prevents sub-pixel sprite/tile jitter |
| `rendering/2d/snap/snap_2d_vertices_to_pixel` | `true` | Prevents polygon edge swimming during camera pans |

### Renderer Verification (`gl_compatibility` vs `forward_plus`)
Tested directly against exported `CryptOfTheForgotten_debug.console.exe` on Windows 11 Pro (`NVIDIA GeForce RTX 3050 6GB Laptop GPU`):
- **`gl_compatibility` (Selected):** Detected `OpenGL API 3.3.0 NVIDIA 610.62 - Compatibility`, compiled 14 lightweight GLES3 shaders, loaded `boot_check.tscn` with **0 warnings** and **exit code 0**.
- **`forward_plus` (Rejected for 2D scope):** Initialized `Vulkan 1.4.341 - Forward+`, emitted a `Loader Message: windows_read_data_files_in_registry` warning, and loaded unnecessary 3D raytracing/acceleration-structure extensions.

---

## 2. Display, Viewport & Room Framing Contract

- **Internal Viewport:** `320 × 240` px (`20 × 15` base tiles at `16 × 16` px per tile).
- **Default Window Size:** `1280 × 960` px (exact `4×` integer scale).
- **Stretch Settings:**
  - `display/window/stretch/mode = "viewport"`
  - `display/window/stretch/aspect = "keep"` (letterboxes/pillarboxes cleanly on non-4:3 displays)
  - `display/window/stretch/scale_mode = "integer"` (locks whole-number scaling factors `1×, 2×, 3×, 4×...`)
- **Top HUD Safe Band:** Top `24 px` (`1.5` tiles) reserved for `CanvasLayer` HUD (`UI_HUD_HEART`, `UI_HUD_MANA`, weapon/lantern slot, key counter). Playable viewport height below HUD = `216 px` (`13.5` tiles).
- **Room Size Rules:**
  - **Minimum Room (`>= 12 × 10` tiles):** Centered below the `24 px` HUD band inside solid crypt void borders.
  - **Single-Screen Room (`20 × 15` tiles):** Fits viewport edge-to-edge with outer border walls.
  - **Multi-Screen Room (`> 20 × 15` tiles, e.g., `R20` Boss Sanctum):** `Camera2D` clamps smoothly to `[0 .. room_w * 16]` horizontally and `[-24 .. room_h * 16]` vertically so the HUD never obscures upper walls.

---

## 3. Planned Godot 4.7.2 Node Hierarchy (For Milestone 5+)

> **Note:** Not implemented in M0–M4. Locked here so Level Design (M2) and Art Specs (M3) align seamlessly with engine nodes.

```text
Main (Node)
├── WorldRoot (Node2D)
│   └── ActiveRoom (Node2D)
│       ├── GroundLayer (TileMapLayer)         # Floor tiles, pits, water (z=0)
│       ├── WallDecalLayer (TileMapLayer)      # 3/4 oblique wall bases, carpets, cracks (z=1)
│       ├── YSortEntities (Node2D, y_sort=true)# PLR_HERO, ENM_*, BOSS_*, DOR_*, PRP_*, TRP_*
│       ├── WallCapLayer (TileMapLayer)        # Upper wall caps occluding heads cleanly (z=10)
│       └── LightingVFXLayer (Node2D)          # VFX_*, torch glow sprites (CanvasItem)
├── Camera2D                                   # Pixel-snapped, clamped to room bounds
├── HUDLayer (CanvasLayer)                   # Top 24px HUD band + minimap + boss bar
└── AudioManager (Node)                        # BGM_*, AMB_* (OggVorbis), SFX_* pool (WAV)
```

### Why `TileMapLayer` (Not Legacy `TileMap`)
In Godot 4.3–4.7, `TileMapLayer` replaces the deprecated monolithic `TileMap` node. Each `TileMapLayer` is an independent `Node2D` sharing one `TileSet` resource per floor biome (`TS_CRYPT_STONE`, `TS_FLOODED_RELIQUARY`, `TS_SANCTUM_MARBLE`), allowing clean Z-ordering (`GroundLayer` below entities, `WallCapLayer` above entities) and collision separation without workarounds.

---

## 4. Prohibited Technologies & Isolation Guardrails

- **Allowed:** Godot `4.7.2.stable` built-in 2D nodes (`Node2D`, `TileMapLayer`, `Sprite2D`, `AnimatedSprite2D`, `CharacterBody2D`, `Area2D`, `Camera2D`, `CanvasLayer`, `AudioStreamPlayer`), GDScript, local JSON/Resource files.
- **Forbidden:** 3D nodes, third-party Godot addons/GDExtensions, heavy post-processing shaders, Web/HTML5/Electron wrappers, external databases, or network APIs.
- **Directory Isolation (`.gdignore`):** Placed in `design/`, `references/`, `technical/`, `production/`, `tools/`, `exports/`, and `assets/concepts/` so Godot never imports docs, Python scripts, build artifacts, or concept moodboards into `.godot/`.
