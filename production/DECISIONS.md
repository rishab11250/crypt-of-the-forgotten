# Locked Pre-Production Decisions — *Crypt of the Forgotten*

**Scope:** Cross-Team Architectural, Design, Art & Audio Locks (M0–M4)  
**Last Updated:** 2026-12-01  
**Audience:** Game Owner & All Production Specialists  

> **Plain-English Purpose:** This document records the shared rules every specialist must obey so Level Design, Pixel Art, Audio, and Technical Engineering fit together cleanly without rework or broken dependencies.

---

## 1. Engine, Platform & Renderer Lock

- **Engine Version:** **Godot `4.7.2.stable`** (`4.7.2.stable.official.ed1daf0bf`), **GDScript only**, **2D only**. No engine version substitutions.
- **Target Platform:** Windows 10 / 11 (`x86_64`), 100% offline, single-player.
- **2D Renderer Choice (`gl_compatibility`):**
  - Locked `rendering/renderer/rendering_method = "gl_compatibility"` (OpenGL 3.3).
  - **Evidence from M0 (`technical/EXPORT_SIZE_REPORT.md` & `technical/TECHNICAL_SPEC.md`):** Testing `CryptOfTheForgotten_debug.console.exe` on Windows 11 Pro showed `gl_compatibility` initialized `OpenGL API 3.3.0`, compiled 14 lightweight GLES3 shaders, and exited cleanly (`0`, **0 warnings**). By contrast, `--rendering-method forward_plus` initialized `Vulkan 1.4.341`, loaded unnecessary 3D raytracing extensions, and emitted a Vulkan registry loader warning (`windows_read_data_files_in_registry`).
- **Node Architecture Standard (M5+):** Room rendering uses Godot 4's `TileMapLayer` (`GroundLayer`, `WallDecalLayer`, `YSortEntities`, `WallCapLayer`, `LightingVFXLayer`) rather than legacy `TileMap`.
- **Prohibited Technologies:** 3D systems, third-party Godot addons/plugins, heavy post-processing shaders, HTML5/web wrappers, Phaser/JS/TS/React/Electron/Node.js, external databases, or online/account systems.
- **Pre-Production Scope Guardrail:** Only a minimal empty `scenes/boot_check.tscn` exists in M0–M4 for export and import verification; zero gameplay scripts are permitted until Milestone 5 approval.

---

## 2. Display, Pixel Grid & Room-to-HUD Framing

- **Internal Resolution:** **`320 × 240` px** (`20 × 15` base tiles).
- **Default Window Size:** **`1280 × 960` px** (`4×` integer scale).
- **Viewport & Pixel Crispness (`project.godot`):**
  - `display/window/stretch/mode = "viewport"`
  - `display/window/stretch/aspect = "keep"`
  - `display/window/stretch/scale_mode = "integer"`
  - `rendering/textures/canvas_textures/default_texture_filter = 0` (`Nearest`)
  - `rendering/2d/snap/snap_2d_transforms_to_pixel = true`
  - `rendering/2d/snap/snap_2d_vertices_to_pixel = true`
- **Tile Grid:** **`16 × 16` px** base tile size across all 3 floors.
- **Top `24 px` HUD Safe Band:**
  - The top **`24 px`** (`1.5` tiles) of the `320 × 240` viewport is permanently reserved for the `CanvasLayer` HUD (`UI_HUD_HEART`, `UI_HUD_MANA`, stamina mini-gauge, equipped weapon/lantern/shield, key count, Gold).
  - Playable viewport below HUD = **`320 × 216` px** (`20 × 13.5` tiles).
  - **Small Rooms (`< 20 × 15` tiles, minimum `12 × 10` tiles):** Centered below the `24 px` HUD band inside solid crypt void/wall borders.
  - **Standard Single-Screen Rooms (`20 × 15` tiles):** Exact viewport fit with outer border walls.
  - **Multi-Screen Rooms (`> 20 × 15` tiles, e.g., `R20` Boss Sanctum):** `Camera2D` clamps smoothly to `[0 .. room_w * 16]` horizontally and `[-24 .. room_h * 16]` vertically so the HUD never obscures upper walls.
- **Doorway Footprint:** Every doorway (`DOR_*`) spans an even **`2`-tile (`32 px`)** opening centered on wall tile coordinates so the player's `16 × 16` collision clears cleanly (`32 × 32` px per state cell for N/S and E/W doorway variants).

---

## 3. Canonical 20-Room / 3-Floor Dungeon Scope & Soft-Lock Fixes

- **Dungeon Structure:** Exactly **3 interconnected floors totaling 20 handcrafted rooms (`R01`–`R20`)**:
  - **Floor 1 — The Sunken Vestibule (`R01`–`R07`, 7 rooms, `TS_CRYPT_STONE`):** Crypt Entrance Hall (`R01`), West Ossuary (`R02`), East Rest Alcove (`R03`), Bone-Gate Puzzle (`R04`), Catacomb Gauntlet (`R05`), Crypt-Keeper's Study (`R06`), Vestibule Stairwell (`R07`).
  - **Floor 2 — The Flooded Reliquary (`R08`–`R14`, 7 rooms, `TS_FLOODED_RELIQUARY`):** Reliquary Landing (`R08`), Sunken Cistern (`R09`), Torch-Brazier Puzzle (`R10`), Cursed Treasury (`R11`), Warden's Barracks (`R12`), Secret Shadow Vault (`R13`), Reliquary Descent (`R14`).
  - **Floor 3 — The Forgotten Sanctum (`R15`–`R20`, 6 rooms, `TS_SANCTUM_MARBLE`):** Sanctum Antechamber (`R15`), Ritual Pillar Puzzle (`R16`), Ash Gallery (`R17`), Pre-Boss Sanctuary (`R18`), High Crypt Overlook (`R19`, optional), The Forgotten King's Sanctum (`R20`).
- **Starting Gear Contract:** `starting_items = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]` equipped on `PLR_HERO` at game start in `R01`.
- **Soft-Lock Prevention Locks:**
  1. **`R03` `WPN_CRYPT_LANTERN` Gate Fix:** `WPN_CRYPT_LANTERN` is guaranteed on a visible pedestal/chest in `R03` (East Rest Alcove, Floor 1) before descending to Floor 2, guaranteeing the player always owns the lantern prior to `R10`'s 4-brazier light puzzle.
  2. **`R16` -> `KEY_SANCTUM_SEAL` Lock:** Solving `R16`'s 3-rune Ritual Pillar Puzzle awards `KEY_SANCTUM_SEAL`, which is the sole key unlocking `R18`'s `DOR_SEAL_GATE` (where `PRP_SHRINE_HEAL` and `KEY_BOSS_CROWN` sit ahead of `R20`).
  3. **All Mandatory Keys Ahead of Locks:** `KEY_IRON_CRYPT` (`R06`) precedes `DOR_IRON_LOCKED` (`R07`); `KEY_SILVER_RELIQUARY` (`R12` mini-boss drop) precedes `DOR_SILVER_LOCKED` (`R14`); `KEY_BOSS_CROWN` (`R18`) precedes `DOR_BOSS_GATE` (`R20`). Optional secret chambers (`R13`, `R19`) never gate main progression.
- **Canonical IDs:** All documents, `dungeon_data.json`, `art_spec.json`, `SOUND_INVENTORY.md`, and `ASSET_MANIFEST.md` must use exact registered IDs (`PLR_HERO`, 6 `ENM_*`, `BOSS_FORGOTTEN_KING`, 18 item IDs, 3 `TS_*`, 7 `DOR_*`, 12 `PRP_*`, 3 `TRP_*`, 8 `UI_*`, 7 `VFX_*`, 26 audio cues).

---

## 4. Art Standard, Palette & 3-Tier Asset Lifecycle

- **Master 32-Color Palette:** Exactly **32 `#RRGGBB` colors** locked in M3 `design/art/COLOR_PALETTE.md` and `design/art/art_spec.json`. Every pixel across production sprites, tilesets, props, items, UI, and VFX must match the locked palette.
- **Perspective & Lighting:** Top-down 3/4 oblique view, 45-degree upper-left key light, bottom-right shadow, tinted dark outlines (no pure `#000000` unless explicitly assigned as the darkest ramp color in `COLOR_PALETTE.md`).
- **Binary-Alpha 16-Bit Standard:**
  - All production PNGs use **32-bit RGBA** with transparent background (`RGBA(0,0,0,0)`) and **binary alpha (`0` or `255`)** using crisp 16-bit dithering—never blurry semi-transparent anti-aliasing.
  - Rare `VFX_*` sheets requiring translucency must be explicitly flagged `alpha_mode: "indexed_or_translucent"` in `design/art/art_spec.json`.
  - Godot `[importer_defaults]` (`ResourceImporterTexture`): `compress/mode = 0` (Lossless), `mipmaps/generate = false`, global filter `Nearest`.
- **Locked Cell Grids:** `PLR_HERO` (`24×24`, `8×6`), `ENM_SKELETON`/`ENM_BONE_ARCHER`/`ENM_WRAITH`/`ENM_GARGOYLE` (`24×24`, `6×4`), `ENM_SLIME_OOZE` (`16×16`, `6×3`), `ENM_WARDEN_KNIGHT` (`32×32`, `6×4`), `BOSS_FORGOTTEN_KING` (`48×48`, `8×5`), `TS_*` (`256×256` = `16×16` tiles), `DOR_*` (`32×32` per state cell), `PRP_*`/`TRP_*` (`16×16` or `32×32` strips), `WPN_*`/`ARM_*`/`SHD_*`/`KEY_*`/`CON_*`/`REL_*` (`16×16` individual PNGs), `VFX_*` (`16×16` or `32×32` strips), `UI_*` per `UI_STYLE_GUIDE.md` & `art_spec.json`.
- **Three-Tier Asset Lifecycle (Anti-Placeholder Rule):**
  1. **`concept`:** Exploratory moodboards and concept sheets in `assets/concepts/`. Ignored by Godot (`.gdignore`), listed in `ASSET_MANIFEST.md` with `status: concept`, and **never** counted toward `production-ready` or `engine-validated` totals.
  2. **`production-ready`:** Final assets in `assets/<category>/` matching exact dimensions, palette, and audio specs, passing `py tools/validate_assets.py` and rendered into `production/CONTACT_SHEET.png` and `production/previews/*`.
  3. **`engine-validated`:** Assets that pass `pwsh tools/godot_validate.ps1` (Godot `4.7.2.stable --headless --import --quit`) with valid `.import` sidecars, `Nearest` filtering (textures), and 0 console errors/warnings.

---

## 5. Audio Format & Mastering Standard

- **Sound Effects (`SFX_*` — 18 files in `assets/audio/sfx/`):**
  - **Format:** `.wav`, **16-bit PCM**, **`44,100 Hz`**, **mono**.
  - **Mastering:** Normalized to **`-3 dBFS`** peak, zero DC offset, trimmed leading/trailing silence, duration `>= 0.03s`.
- **Music & Ambience (`BGM_*` — 5 tracks in `assets/audio/bgm/`; `AMB_*` — 3 loops in `assets/audio/ambience/`):**
  - **Format:** `.ogg` (**Ogg Vorbis**), **`44,100 Hz`**, **stereo** (2 channels).
  - **Mastering & Looping:** Seamless loop boundaries (`loop = true` enabled via `[importer_defaults]` `ResourceImporterOggVorbis` in `project.godot`), **`-14 LUFS`** integrated loudness target / **`-1.5 dBFS`** peak ceiling, duration `>= 10.0s`.
- **Origin:** 100% original synthesized/composed audio; zero third-party or copyrighted samples.

---

## 6. Milestone 5 Vertical Slice Architecture & Cleanup Locks

**Locked Date:** `2026-12-03`  
**Reference Specification:** `design/VERTICAL_SLICE_SPEC.md`

1. **Representative Vertical Slice Room (`R09` *Sunken Cistern*) & M5/M6 Boundary Reconciliation:**
   - Reconciles `production/PREPRODUCTION_GATE_PACKAGE.md` §9 (earlier Floor 1 `R01`–`R07` multi-room M5 outline) with the Milestone 5 Vertical Slice Design mandate: **Milestone 5 prepares one single representative room (`R09` *Sunken Cistern*)** across all design specs, `.tres` resources, and declarative `.tscn` scene wiring (`scenes/vertical_slice/R09_SunkenCistern.tscn`) while preserving **`0` `.gd` scripts** across the repository.
   - `R09` was selected over `R04` and `R05` because it simultaneously exercises `TS_FLOODED_RELIQUARY` 3/4 oblique tiles, floodwater channels, dynamic lever-bridge terrain, `DOR_WOOD_OPEN` + lantern-reactive `DOR_SECRET_WALL`, `2× ENM_SLIME_OOZE` (Toxin + 2× Fire weakness), `ENM_BONE_ARCHER`, `2× TRP_DART_WALL`, `PRP_CHEST_WOOD` (`CON_ANCIENT_SHARD` #3 + `20` Gold), `2× PRP_URN`, `3× PRP_TORCH_SCONCE`, top `24 px` HUD, and `BGM_FLOOR2_RELIQUARY` + `AMB_CRYPT_DRIP` + `14` `SFX_*` cues. All GDScript gameplay implementation begins in **Milestone 6**.
2. **`R09` Sealed SW Moat Fix (`x = 1..2, y = 9` & `x = 5..6, y = 13`):**
   - Seals row `9` (`#~~~~~~......~~~~..#` at `(1,9)-(2,9)`) and extends `~` cistern floodwater down to row `13` (`#..P.~~.........P..#` at `(5,13)-(6,13)`) across `design/levels/dungeon_data.json`, `design/levels/ROOM_DESIGN.md`, `design/levels/PUZZLE_DESIGN.md`, `design/levels/previews/floor2_map.png`, and `R09_SunkenCistern.tscn`—ensuring 4-neighbor BFS confirms `[x = 1..4, y = 10..13]` is 100% isolated until the `(5,11)-(6,11)` bridge extends via `PRP_LEVER_SWITCH` at `(9,8)`.
3. **`BridgeLayer` / `GroundLayer` Collision Swap Contract:**
   - `BridgeLayer` (`TileMapLayer`, `z = 1`, `0` collision) holds the horizontal timber planks at `(5, 11)` and `(6, 11)` with `visible = false` initially, layered over `GroundLayer` (`TileMapLayer`, `z = 0`, solid `physics_layer_0` `~` water tiles at `(5, 11)` and `(6, 11)`).
   - On M6 `PRP_LEVER_SWITCH` activation, the room script **atomically** sets `BridgeLayer.visible = true` and replaces `(5, 11)` and `(6, 11)` on `GroundLayer` with collision-free submerged water/stone tiles (`physics_layer_0` cleared) so `PLR_HERO` crosses cleanly to `PRP_CHEST_WOOD` while all surrounding moat tiles (`y = 7..10`, `y = 12..13`) remain solid.
4. **`Camera2D` `-24..0` Vertical Scroll Slack & Top `24 px` HUD Framing:**
   - `Camera2D` uses `anchor_mode = 0` (Top-Left), M5 static inspection `position = (0, -24)`, and clamped limits `(0, -24)` to `(320, 240)`.
   - This keeps `WallCapLayer` north cap (`row -1`, `y = -16..-1`) and north `DOR_SECRET_WALL_N` (`y = 0..15`) cleanly framed below the permanent top `24 px` `HUDLayer` (`y = 0..23`), while providing **`24 px` of vertical scroll slack (`y: [-24 .. 0]`)** in M6 so moving south reveals row `13` and `WallCapLayer` south cap (`row 14`, `y = 224..239`).
5. **`DOR_SECRET_WALL_N` `(160, 0)` Alignment & `32 × 16` Collider Offset `(0, 8)`:**
   - `DOR_SECRET_WALL_N` (`StaticBody2D`) is anchored at `(160, 0)` (`[9..10, 0]`, `x = 144..175`), with its `32 × 32` sprite (`DOR_SECRET_WALL.png` Row 0 Col 0) spanning `y = -16..15` across the north wall cap/face and its **`32 × 16 px` `CollisionShape2D` placed at `offset = (0, 8)`** covering world `y = 0..15` cleanly until shattered by a Sword Slash, Charged Spin, or `WPN_CRYPT_LANTERN` Flare.
6. **Audio Bus, Playback & M5 Hygiene Locks:**
   - `resources/audio/default_bus_layout.tres` (`Master` w/ `AudioEffectLimiter` `-1.0 dB`, `BGM` `-6.0 dB`, `Ambience` `-12.0 dB`, `SFX` `0.0 dB`) is wired in `project.godot` `[audio]`.
   - `R09_SunkenCistern.tscn` omits `autoplay = true` on `BGMPlayer` and `AMBPlayer` to prevent a Godot `4.7.2.stable` `AudioStreamPlaybackOggVorbis` ObjectDB leak on immediate `--quit` exit (`0` errors/warnings, `0` leaks); M6 `AudioManager.gd` starts `BGM_FLOOR2_RELIQUARY` and `AMB_CRYPT_DRIP` on room entry (`_ready()`).
   - `UI_FONT_BITMAP.png.import` remains `importer="texture"` (sliced via `Sprite2D` frames in `HUDLayer`).
   - Non-blocking M4 doc/tool items are locked: `PROGRESSION.md` exact fixed `CON_GOLD_COIN` totals (`79` F1 + `122` F2 + `70` F3 = **`271`**), `AUDIO_BIBLE.md` `oggvorbisstr`, `SOUND_INVENTORY.md` `engine-validated`, `validate_assets.py` `get_flattened_data()`, and `render_map_preview.py` ASCII `-` + non-overlapping `world_flow.png`.
