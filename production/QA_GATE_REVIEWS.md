# Independent QA & Critic Gate Reviews — *Crypt of the Forgotten*

**Reviewer:** Independent QA / Critic  
**Workspace:** `D:\Rishab\CRYPT OF THE FORGOTTEN`  
**Audit Authority:** `ORIGINAL_REQUEST.md` & `SPEC.md` (Pre-Production M0–M4, M5 Vertical Slice Design, M6 Vertical Slice Gameplay Implementation, & M7 Full 20-Room Dungeon Production)  
**Last Updated:** 2026-12-05

> **Owner Plain-English Summary:** Independent QA verifies that every milestone's real files, measured numbers, game rules, and IDs match the project plan without shortcuts, guesswork, or contradictions. All pre-production gates (**Pre-M0** through **M4**), **Milestone 5 (`Gate M5`)**, **Milestone 6 (`Gate M6`)**, and **Milestone 7 (`Gate M7` — Full 20-Room Dungeon Production from Title Screen to King Malakor Victory Appraisal)** **PASS** with zero blocking defects. Every room (`R01`–`R20`), puzzle, enemy, relic, boss phase, save/load checkpoint, audio track, and Windows x64 release/debug export runs cleanly with zero errors, zero warnings, and zero leaks.

---

## Gate Summary Table

| Gate | Scope | Verdict | Defects Found |
| :--- | :--- | :---: | :---: |
| **Gate Pre-M0** | Workspace, Godot `4.7.2.stable`, Export Templates, Local Tooling | **PASS** | 0 |
| **Gate M0** | Minimal Project, Windows x64 Exports, Runtime Baselines, `.gdignore`, Technical Docs & Tools | **PASS** | 0 |
| **Gate M1** | Game Design, Lore, Gameplay, Enemy/Item Specs, Progression Math & Cross-Doc Consistency | **PASS** | 0 |
| **Gate M2** | World & Level Design (`R01`–`R20`, `dungeon_data.json`, Map Previews) | **PASS** | 0 |
| **Gate M3** | Visual Development, Palette Lock (`art_spec.json`), & Concept Art | **PASS** | 0 |
| **Gate M4** | Production Assets, Audio Design, Contact Sheet, Manifest & Godot Import Validation | **PASS** | 0 |
| **Gate M5** | Vertical Slice Design (`R09` *Sunken Cistern*), M4 Cleanups, `.tres`/`.tscn` Wiring & Preview | **PASS** | 0 |
| **Gate M6** | Vertical Slice Gameplay Implementation (`R09` *Sunken Cistern*), GDScript Systems, Tests & Windows Exports | **PASS** | 0 |
| **Gate M7** | Full 20-Room Dungeon Production (`R01`–`R20`), Boss, Full UI/Audio/Save Flows, Tests & Windows Exports | **PASS** | 0 |

---

## Gate Pre-M0 — Environment Verification

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Workspace Path (`ORIGINAL_REQUEST.md:38`, `SPEC.md:12`):**
   - Verified `Get-Location` = `D:\Rishab\CRYPT OF THE FORGOTTEN`. All Pre-M0, M0, and M1 deliverables reside directly inside this workspace.
2. **Godot Engine Version (`ORIGINAL_REQUEST.md:39`, `SPEC.md:14,32`):**
   - Executed `C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --version`.
   - Observed verbatim output: `4.7.2.stable.official.ed1daf0bf`. No version substitution occurred.
3. **Windows x64 Export Templates (`ORIGINAL_REQUEST.md:40,106`, `SPEC.md:15,33`):**
   - Inspected `C:\Users\ADMIN\AppData\Roaming\Godot\export_templates\4.7.2.stable\`:
     - `version.txt` = `4.7.2.stable` (`13` bytes)
     - `windows_release_x86_64.exe` = `109,268,480` bytes
     - `windows_debug_x86_64.exe` = `103,176,704` bytes
     - `windows_debug_x86_64_console.exe` = `188,928` bytes
   - Matches `production/MILESTONE_TRACKER.md:31-32` and `references/sources.md:14-16`.
4. **Media & Validation Toolchain (`SPEC.md:34`):**
   - Verified via CLI: `Python 3.14.4`, `Pillow 12.2.0`, `NumPy 2.4.6`, `ffmpeg version 9.0.2-full_build-www.gyan.dev`, `git version 2.56.0.windows.4`. Matches `production/MILESTONE_TRACKER.md:34`.

---

## Gate M0 — Technical Research & Verification

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Minimal Empty Godot Project & Zero Gameplay Code (`SPEC.md:8,17`, `ORIGINAL_REQUEST.md:7-10,46`):**
   - `project.godot:1-43`: Configures `config/name="Crypt of the Forgotten"`, `run/main_scene="res://scenes/boot_check.tscn"`, `viewport_width=320`, `viewport_height=240`, `window_width_override=1280`, `window_height_override=960`, `stretch/mode="viewport"`, `stretch/aspect="keep"`, `stretch/scale_mode="integer"`, `default_texture_filter=0` (`Nearest`), `renderer/rendering_method="gl_compatibility"`, `snap_2d_transforms_to_pixel=true`, `snap_2d_vertices_to_pixel=true`, and `[importer_defaults]` (`compress/mode: 0`, `mipmaps/generate: false`, `oggvorbis loop: true`).
   - `scenes/boot_check.tscn:1-3`: Contains only `[node name="BootCheck" type="Node2D"]` with zero attached scripts or gameplay logic.
   - Recursive `*.gd` search across `D:\Rishab\CRYPT OF THE FORGOTTEN` returned **0 files**.
   - `export_presets.cfg:1-89`: Configures `Windows Desktop Release` (`preset.0`, `x86_64`, `embed_pck=false`, `export_console_wrapper=0`) and `Windows Desktop Debug` (`preset.1`, `x86_64`, `embed_pck=false`, `export_console_wrapper=1`).
   - Zero prohibited technologies (no Phaser, JS/TS, React, Electron, Node.js, web wrappers, databases, auth, third-party addons, heavy shaders, or 3D systems).
2. **Honest `exports/` Byte Sizes vs `technical/EXPORT_SIZE_REPORT.md` (`SPEC.md:23,208-209`):**
   - Direct `Get-ChildItem` check of `D:\Rishab\CRYPT OF THE FORGOTTEN\exports\` matches `technical/EXPORT_SIZE_REPORT.md:56-65` and `production/MILESTONE_TRACKER.md:43-52` to the exact byte:
     - `CryptOfTheForgotten_release.exe`: `109,268,480` bytes (`104.2065 MiB`)
     - `CryptOfTheForgotten_release.pck`: `2,304` bytes (`0.0022 MiB`)
     - `CryptOfTheForgotten_debug.exe`: `103,176,704` bytes (`98.3970 MiB`)
     - `CryptOfTheForgotten_debug.console.exe`: `188,928` bytes (`0.1802 MiB`)
     - `CryptOfTheForgotten_debug.pck`: `2,304` bytes (`0.0022 MiB`)
   - Combined Release (`109,270,784` bytes) and Debug (`103,367,936` bytes) totals are arithmetically exact.
3. **`.gitignore` & `.gdignore` Isolation (`SPEC.md:44,46`):**
   - `.gitignore:1-5` excludes `.godot/`, `exports/`, `__pycache__/`, `*.tmp`, `*.pyc`.
   - Verified `.gdignore` files present in `assets/concepts/`, `design/`, `exports/`, `production/`, `references/`, `technical/`, `tools/` (plus `.godot/.gdignore`).
4. **Validation & Pipeline Tools (`SPEC.md:53`):**
   - Verified `tools/validate_levels.py`, `tools/render_map_preview.py`, `tools/validate_assets.py`, and `tools/godot_validate.ps1` exist and align with `SPEC.md` Section 4–5 contracts.
5. **Non-Developer Clarity (`SPEC.md:24`):**
   - `technical/TECHNICAL_SPEC.md:10-16`, `technical/PERFORMANCE_BUDGET.md:9-14`, `technical/EXPORT_SIZE_REPORT.md:10-15`, and `technical/ASSET_PIPELINE.md:8-13` each open with a plain-English `What This Means for the Game` summary explaining resolution, OpenGL compatibility, RAM/FPS margins, export size, and asset safeguards without opaque jargon.
   - `references/sources.md:1-34` documents the local binary/templates, official Godot 4.7 docs, and installed validation toolchain.

---

## Gate M1 — Game Design

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Deliverable Completeness (`SPEC.md:54-60,213`):**
   - Verified all 7 M1 documents exist on disk: `design/GAME_DESIGN.md`, `design/STORY_BIBLE.md`, `design/GAMEPLAY.md`, `design/ENEMY_DESIGN.md`, `design/ITEMS_AND_EQUIPMENT.md`, `design/PROGRESSION.md`, `references/research.md`.
2. **Canonical ID Registry Compliance (`SPEC.md:146-172`):**
   - Automated regex audit across all 7 M1 documents confirmed **0 unregistered/unknown IDs** and **100% coverage** of all M1 core canonical IDs:
     - Player (`1`): `PLR_HERO`
     - Enemies & Boss (`7`): `ENM_SKELETON`, `ENM_BONE_ARCHER`, `ENM_SLIME_OOZE`, `ENM_WRAITH`, `ENM_GARGOYLE`, `ENM_WARDEN_KNIGHT`, `BOSS_FORGOTTEN_KING`
     - Items/Equipment/Keys/Consumables/Relics (`18`): `WPN_RUSTED_BLADE`, `WPN_RUNED_LONGSWORD`, `WPN_CRYPT_LANTERN`, `ARM_LEATHER_MAIL`, `ARM_WARDEN_PLATE`, `SHD_IRON_BUCKLER`, `KEY_IRON_CRYPT`, `KEY_SILVER_RELIQUARY`, `KEY_SANCTUM_SEAL`, `KEY_BOSS_CROWN`, `CON_HEAL_VIAL`, `CON_MANA_FLASK`, `CON_ANTIDOTE_HERB`, `CON_GOLD_COIN`, `CON_ANCIENT_SHARD`, `REL_HEART_VESSEL`, `REL_SHADOW_CLOAK`, `REL_EMBER_RING`
     - Doors (`7`): `DOR_WOOD_OPEN`, `DOR_PUZZLE_GATE`, `DOR_IRON_LOCKED`, `DOR_SILVER_LOCKED`, `DOR_SEAL_GATE`, `DOR_BOSS_GATE`, `DOR_SECRET_WALL`
     - Props (`12`): `PRP_TORCH_SCONCE`, `PRP_BRAZIER`, `PRP_CHEST_WOOD`, `PRP_CHEST_ORNATE`, `PRP_CRATE`, `PRP_URN`, `PRP_SARCOPHAGUS`, `PRP_SHRINE_HEAL`, `PRP_LEVER_SWITCH`, `PRP_PRESSURE_PLATE`, `PRP_PUSH_BLOCK`, `PRP_LORE_TABLET`
     - Traps (`3`): `TRP_FLOOR_SPIKES`, `TRP_DART_WALL`, `TRP_POISON_VENT`
     - Tilesets (`3`): `TS_CRYPT_STONE`, `TS_FLOODED_RELIQUARY`, `TS_SANCTUM_MARBLE`
3. **Starting Gear & Zero-Softlock Key/Tool Gates (`SPEC.md:120-144,214`):**
   - `starting_items = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]` explicitly declared in `design/ITEMS_AND_EQUIPMENT.md:11`, echoed in `design/GAME_DESIGN.md:38`, `design/STORY_BIBLE.md:22`, `design/PROGRESSION.md:11`.
   - `WPN_CRYPT_LANTERN` guaranteed in `R03` prior to Floor 2 / `R10` brazier puzzle (`design/ITEMS_AND_EQUIPMENT.md:14,23`, `design/PROGRESSION.md:13`, `design/GAME_DESIGN.md:28,71`, `design/STORY_BIBLE.md:42,57`).
   - `KEY_IRON_CRYPT` (`R06`) precedes `DOR_IRON_LOCKED` (`R07`); `KEY_SILVER_RELIQUARY` (`R12` mini-boss drop) precedes `DOR_SILVER_LOCKED` (`R14`); `KEY_SANCTUM_SEAL` (`R16` puzzle) precedes `DOR_SEAL_GATE` (`R18`); `KEY_BOSS_CROWN` (`R18`) precedes `DOR_BOSS_GATE` (`R20`) (`design/ITEMS_AND_EQUIPMENT.md:40-45`, `design/PROGRESSION.md:18-47`).
   - Optional secret rooms (`R13` via `DOR_SECRET_WALL` off `R09`, `R19` side chamber off `R17`/`R18`) never gate main progression (`design/PROGRESSION.md:50`).
4. **Damage, HP, Stamina, Mana, Gold & Shard Math (`design/GAMEPLAY.md`, `ENEMY_DESIGN.md`, `ITEMS_AND_EQUIPMENT.md`, `PROGRESSION.md`):**
   - **Weapon Math & Hits-to-Kill:** `WPN_RUSTED_BLADE` (`2` slash / `3` spin) and `WPN_RUNED_LONGSWORD` (`4` slash / `6` spin, `+1` vs undead) match every hits-to-kill figure in `design/ENEMY_DESIGN.md:12-18` (e.g., `ENM_SKELETON` `6 HP` = 3/2 hits, `R19` Elite `8 HP` = 4/2 hits; `ENM_GARGOYLE` `10 HP` = 5 hits in `R11` / 3 hits in `R17`; `ENM_WARDEN_KNIGHT` `24 HP` = 6 hits Runed / 12 hits Rusted; `BOSS_FORGOTTEN_KING` `60 HP` = ~12–16 hits).
   - **Elemental & Poison Rules:** `WPN_CRYPT_LANTERN` Flare (`15 MP`, `10 MP` w/ `REL_EMBER_RING`) deals `2` Fire Damage (`4` vs `ENM_SLIME_OOZE` / `ENM_WRAITH`); `REL_EMBER_RING` Ember Bolt (`20 MP`) deals `5` Fire Damage (`10` vs `ENM_SLIME_OOZE` / `ENM_WRAITH`) (`design/GAMEPLAY.md:52-53`, `design/ITEMS_AND_EQUIPMENT.md:23,69`, `design/ENEMY_DESIGN.md:45,61`). Toxin (`ENM_SLIME_OOZE`) and Crypt Poison (`TRP_POISON_VENT`) consistently deal `1 HP / 2.5s` x3 ticks (`3 HP` total, non-lethal stopping at `1 HP`), reduced to `1` tick by `ARM_WARDEN_PLATE` (`design/GAMEPLAY.md:56,96`, `design/ENEMY_DESIGN.md:44`, `design/ITEMS_AND_EQUIPMENT.md:34`).
   - **HP, Mitigation, Gold & Shards:** Starting `12 HP` (6 Hearts) -> `16 HP` with `REL_HEART_VESSEL` (`R06`) -> `18 HP` max with `+2 Max HP` Shrine Tempering (`design/GAMEPLAY.md:32-33`, `design/ITEMS_AND_EQUIPMENT.md:57,67`, `design/PROGRESSION.md:58-63`). `ARM_WARDEN_PLATE` (`-1` dmg taken, min `1`) turns `BOSS_FORGOTTEN_KING`'s `3–4` raw dmg into `2–3` mitigated dmg (`design/ENEMY_DESIGN.md:18`, `design/PROGRESSION.md:63`). `5` total `CON_ANCIENT_SHARD` placements (`R02`, `R05`, `R09`, `R13`, `R19`) with `3`-shard redemption (`design/ITEMS_AND_EQUIPMENT.md:57`, `design/PROGRESSION.md:81-89`) and `~180–235` total Gold vs `15–25` Gold Shrine prices (`design/PROGRESSION.md:70-79`) are consistent across all files.
5. **Non-Developer Clarity & IP Cleanliness (`SPEC.md:20,24`, `ORIGINAL_REQUEST.md:12,43`):**
   - Every M1 document opens with an `## Owner Summary` written in clear, accessible English for non-developer creative sign-off.
   - `references/research.md:1-43` cites classic 1990s comparative design lessons (*A Link to the Past*, *Soul Blazer*, *Landstalker*, *Alundra*, *Secret of Mana*, *Beyond Oasis*) while maintaining 100% original worldbuilding, characters, rooms, and mechanics.

---

## Gate M2 — World & Level Design

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Deliverable Completeness (`SPEC.md:61-68,217`):**
   - Verified all 6 M2 markdown specs (`design/levels/WORLD_MAP.md`, `DUNGEON_LAYOUT.md`, `ROOM_DESIGN.md`, `ENCOUNTER_DESIGN.md`, `PUZZLE_DESIGN.md`, `BOSS_ARENA.md`), `design/levels/dungeon_data.json`, and all 4 rendered preview PNGs (`design/levels/previews/floor1_map.png`, `floor2_map.png`, `floor3_map.png`, `world_flow.png`).
2. **Automated Level & Graph Validation (`SPEC.md:218-222`):**
   - Executed `py "D:\Rishab\CRYPT OF THE FORGOTTEN\tools\validate_levels.py" --input "D:\Rishab\CRYPT OF THE FORGOTTEN\design\levels\dungeon_data.json"`.
   - Observed exit code `0` and verbatim output: `[PASS] D:\Rishab\CRYPT OF THE FORGOTTEN\design\levels\dungeon_data.json validated: all 20 rooms (R01-R20), canonical IDs, and item-gated BFS from R01 to R20 passed.`
3. **Dimensions, HUD Safe Band, Doorways & Cross-File Grid Parity (`SPEC.md:103-111,219`):**
   - All 20 rooms (`R01`–`R20`) are `>= 14 × 11` tiles (well above the `12 × 10` minimum), spanning `centered` (`14×11` to `18×14`), `single_screen` (`20×15`), and `scrolling_camera` (`R20` `28×22`, clamped `x: [0, 448], y: [-24, 352]` per `BOSS_ARENA.md:15`, `dungeon_data.json:988`).
   - All 20 rooms explicitly document `24 px` top HUD safe framing (`ROOM_DESIGN.md:10-15`, `dungeon_data.json:10-11`).
   - Independent Python cross-check confirmed all 20 ASCII diagrams in `design/levels/ROOM_DESIGN.md` (and `R20` in `design/levels/BOSS_ARENA.md:25-48`) match `design/levels/dungeon_data.json` `grid` arrays character-for-character, and every door, stair, enemy, boss, trap, prop, and item coordinate matches its grid symbol (`D`/`L`/`S`/`E`/`T`/`P`/`I`).
   - All doorways (`DOR_*`) and staircases (`STAIRS`) span exactly `2` adjacent tiles (`span_tiles = 2`) with matching reciprocal exits on both sides across all 19 connections (`DUNGEON_LAYOUT.md:29-49`).
4. **Canonical ID & M1 Cross-Check (`SPEC.md:120-172,220-221`):**
   - Verified 0 unknown IDs across all 7 M2 files and 100% coverage of all 18 item IDs (`starting_items = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]` + 16 placed/dropped items), all 6 `ENM_*` + `BOSS_FORGOTTEN_KING`, 7 `DOR_*`, 12 `PRP_*`, 3 `TRP_*`, and 3 `TS_*`.
   - Verified `WPN_CRYPT_LANTERN` guaranteed in `R03` (`PRP_CHEST_ORNATE` at `(6,5)`) prior to Floor 2 / `R10`; `KEY_IRON_CRYPT` (`R06`) before `DOR_IRON_LOCKED` (`R07`); `KEY_SILVER_RELIQUARY` (`R12` mini-boss drop) before `DOR_SILVER_LOCKED` (`R14`); `KEY_SANCTUM_SEAL` (`R16` `PZL_R16_THREE_SEALS`) before `R18`'s `DOR_SEAL_GATE`; `KEY_BOSS_CROWN` (`R18`) before `R20`'s `DOR_BOSS_GATE`.
   - Optional secret chambers `R13` (`DOR_SECRET_WALL` off `R09`, holding `SHD_IRON_BUCKLER`, `REL_SHADOW_CLOAK`, Shard #4) and `R19` (`DOR_SECRET_WALL` off `R18`, holding 3x Elite `ENM_SKELETON`, flasks, Shard #5) never block main progression. All 5 `CON_ANCIENT_SHARD` placements (`R02`, `R05`, `R09`, `R13`, `R19`) match `design/PROGRESSION.md:81-88`.
   - Note (non-blocking observation): Fixed Gold coins placed in `dungeon_data.json` total `271` (`79` F1, `122` F2, `70` F3) vs `PROGRESSION.md:71-74`'s approximate `~180–235` estimate; economy remains balanced (~10 Shrine consumables vs ~7–9) with zero progression breakage.
5. **Visual Inspection of Preview PNGs & Non-Developer Clarity (`SPEC.md:24,222`):**
   - Inspected `floor1_map.png`, `floor2_map.png`, `floor3_map.png`, and `world_flow.png` via `read_file`: all 20 room layouts, water channels, doors, locked gates, stairs, traps, puzzles, enemies, and item markers render legibly and match `ROOM_DESIGN.md` / `dungeon_data.json`. *(Minor M0 renderer cosmetic note: `render_map_preview.py`'s default Pillow bitmap font renders the `—` em-dash in the header as a box glyph, and `world_flow.png` places `R01`–`R07` on a single horizontal line so horizontal edges overlap intermediate boxes; neither affects room accuracy or level data.)*
   - All 6 M2 markdown files begin with a plain-English `## Owner Summary (Plain English)` tailored for non-developer creative sign-off.

---

## Gate M3 — Visual Development & Quality Control

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Deliverable Completeness (`SPEC.md:69-77,226`):**
   - Verified all 6 art specification documents (`design/art/ART_BIBLE.md`, `COLOR_PALETTE.md`, `SPRITE_SPECIFICATIONS.md`, `ANIMATION_SPECIFICATIONS.md`, `ENVIRONMENT_ART_GUIDE.md`, `UI_STYLE_GUIDE.md`), `design/art/art_spec.json`, `references/visual_references.md`, and all 4 concept sheets (`assets/concepts/CONCEPT_HERO.png`, `CONCEPT_ENEMIES.png`, `CONCEPT_BOSS_MALAKOR.png`, `CONCEPT_BIOMES.png`).
2. **32-Color Palette Lock & 66-Asset `art_spec.json` Integrity (`SPEC.md:175,227`):**
   - Verified `design/art/art_spec.json` contains exactly **32 unique `#RRGGBB` colors** matching `design/art/COLOR_PALETTE.md:17-50` 1-to-1 in exact order (`#120E18` Obsidian Ink through `#6BE063` Alchemical Lime).
   - Verified `art_spec.json["assets"]` covers all **66 canonical visual asset IDs** (`1` player + `6` enemies + `1` boss + `3` tilesets + `7` doors + `12` props + `3` traps + `18` items + `8` UI + `7` VFX), every entry specifying positive integer `cell_w`, `cell_h`, `cols`, `rows`, valid `category`, and `alpha_mode: "binary"`.
   - Verified 100% dimension parity between `art_spec.json` and `design/art/SPRITE_SPECIFICATIONS.md:29-134`, `ANIMATION_SPECIFICATIONS.md`, and `UI_STYLE_GUIDE.md` (`DOR_*` cleanly locked at `32×32` cell, `2×2` = `64×64` for N/S Row 0 and E/W Row 1 per `SPEC.md:190`).
3. **Cross-Doc Consistency (`SPEC.md`, `DECISIONS.md`, M1/M2):**
   - **Display & Layout:** Locks `320 × 240` viewport, `16 × 16` tiles, `24 px` top HUD safe band (`y = 0..23`, camera `y_min = -24 px` per `UI_STYLE_GUIDE.md:15-44`), `32 × 32` 2-tile doorways (`ENVIRONMENT_ART_GUIDE.md:56-69`), `3/4` oblique wall cap + front face split (`WallCapLayer` z=10 / `WallDecalLayer` z=1 / `GroundLayer` z=0), and `45°` upper-left key lighting (`ART_BIBLE.md:18-19`).
   - **Telegraph & Timing Parity:** Verified all enemy, boss, and trap animation timings in `design/art/ANIMATION_SPECIFICATIONS.md:19-89` match `design/ENEMY_DESIGN.md` and `design/GAMEPLAY.md` (`0.45s`–`0.75s` telegraphs, `ENM_GARGOYLE` `0.60s` wake & `0.65s` stun, `ENM_WARDEN_KNIGHT` `0.80s` slam punish & `1.0s` Flare stagger, `BOSS_FORGOTTEN_KING` `1.10s` Phase-3 kneel).
   - **Canonical IDs:** 0 unknown IDs across all 7 M3 markdown documents.
4. **Concept Art Visual Inspection & Anti-Placeholder Isolation (`SPEC.md:21,193,227`):**
   - Visually inspected all 4 concept PNGs via `read_file`:
     - `CONCEPT_HERO.png` (`760 × 520`): Crisp turnaround/combat poses (`1x` + `3x`), `1 px` `#120E18` outline, `45°` top-left highlight, `24 × 24` cell / `12 × 12` foot collider / `32 × 32` doorway clearance check.
     - `CONCEPT_ENEMIES.png` (`800 × 600`): All 6 canonical `ENM_*` silhouettes (`16×16` slime, `24×24` skeleton/archer/gargoyle/wraith, `32×32` warden knight) clearly distinct with dormant statue comparison.
     - `CONCEPT_BOSS_MALAKOR.png` (`800 × 560`): `48 × 48` Phase 1/2/3 visual evolution, `16 px` / `24 px` / `48 px` scale check, and `UI_BOSS_BAR` (`y = 216..231`) with `33%` (`20 HP`) and `67%` (`40 HP`) notches.
     - `CONCEPT_BIOMES.png` (`800 × 600`): Distinct Floor 1/2/3 biome mockups, `24 px` top HUD safe band mockup, and full 32-color palette swatch strip.
   - Read-only Pillow check confirmed **0 off-palette colors** across all 4 concept PNGs.
   - Every concept image displays an explicit red banner **`STATUS: CONCEPT ART | NOT FOR PRODUCTION`**, and `assets/concepts/.gdignore` is confirmed present on disk so concept sheets are excluded from Godot imports and production counts.
5. **Non-Developer Clarity & IP Policy (`SPEC.md:20,24`):**
   - All 7 M3 documents begin with a plain-English `## Owner Summary` explaining palette unity, sprite grid precision, animation timing, biome readability, and HUD layout clearly for creative approval. `references/visual_references.md` documents 1990s inspirations with strict 100% original asset creation.

---

## Gate M4 — Production Assets, Audio Design & Manifest

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Independent Validation Commands (`SPEC.md:235-237`):**
   - Executed `Set-Location 'D:\Rishab\CRYPT OF THE FORGOTTEN'; py tools\validate_assets.py` -> **exit code `0`**, output: `[PASS] Assets validated: 92 production asset(s), 4 concept asset(s) excluded from production counts.` *(Non-blocking Pillow 14 `DeprecationWarning` on `Image.Image.getdata` at `tools/validate_assets.py:245`.)*
   - Executed `Set-Location 'D:\Rishab\CRYPT OF THE FORGOTTEN'; & '.\tools\godot_validate.ps1'` (without `-UpdateManifest`) -> **exit code `0`**, Godot `4.7.2.stable.official.ed1daf0bf` headless import reported `0` errors/warnings, output: `[PASS] Godot headless import succeeded (exit 0). Verified 92 production asset(s) with .import sidecars.`
2. **Manifest & Disk Parity (`production/ASSET_MANIFEST.md`, `SPEC.md:192-195`):**
   - Verified `production/ASSET_MANIFEST.md` registers all **96** non-sidecar/non-ignore asset files on disk with **0 byte-size mismatches**:
     - **Concept (`4` files in `assets/concepts/`):** `CONCEPT_BIOMES.png`, `CONCEPT_BOSS_MALAKOR.png`, `CONCEPT_ENEMIES.png`, `CONCEPT_HERO.png` — all marked `concept`, excluded from production totals, protected by `assets/concepts/.gdignore`, with **`0` `.import` sidecars** in `assets/concepts/`.
     - **Engine-Validated Production (`92` files):** `66` PNGs (`1` character, `6` enemies, `1` boss, `3` tilesets, `22` props/doors/traps, `18` items, `8` UI, `7` VFX) + `18` `.wav` SFX + `8` `.ogg` (`5` BGM + `3` Ambience). All `92` rows in `ASSET_MANIFEST.md` are `engine-validated` (`0` `production-ready` remaining) and all `92` `.import` sidecars exist on disk.
   - Recursive `*.gd` check confirmed **0 GDScript files** in the workspace (zero premature gameplay code).
3. **`.import` Sidecar & `project.godot` Audit (`SPEC.md:98,112-114`):**
   - `project.godot:29-39`: Locks `default_texture_filter=0` (`Nearest`), `texture={"compress/mode": 0, "mipmaps/generate": false}`, and `oggvorbisstr={"loop": true}`.
   - Sampled `.import` sidecars + automated sweep across all `92` `.import` files confirmed:
     - `PLR_HERO.png.import` & `TS_CRYPT_STONE.png.import` (and all `66` PNGs): `importer="texture"`, `compress/mode=0`, `mipmaps/generate=false`.
     - `BGM_TITLE.ogg.import` & `AMB_CRYPT_DRIP.ogg.import` (and all `8` OGGs): `importer="oggvorbisstr"`, `loop=true`.
     - `SFX_SWORD_SWING.wav.import` (and all `18` WAVs): `importer="wav"`, `force/8_bit=false`, `max_rate_hz=44100`, `edit/loop_mode=0`, `compress/mode=2`.
4. **Visual Inspection (`CONTACT_SHEET.png` & All 8 `production/previews/preview_*.png`):**
   - Directly inspected `production/CONTACT_SHEET.png` and all 8 category strips (`preview_characters.png`, `preview_enemies.png`, `preview_bosses.png`, `preview_tilesets.png`, `preview_props.png`, `preview_items.png`, `preview_ui.png`, `preview_effects.png`) via `read_file`:
     - Crisp pixel alignment, binary alpha transparency, consistent `1 px` `#120E18` tinted dark outlines, and `45°` top-left key lighting across characters, enemies, boss, items, props, and tilesets.
     - Zero broken/empty animation frames (only `(0, 0)` of `UI_FONT_BITMAP` is blank, matching ASCII `0x20` Space), zero clipped weapons/arcs, zero label overlaps, and cohesive 16-bit dark-fantasy dungeon RPG aesthetic across Floors 1–3.
5. **Audio Canonical IDs & Non-Developer Clarity (`SPEC.md:24,169-172`):**
   - Verified all **26 canonical audio IDs** (`5` `BGM_*`, `3` `AMB_*`, `18` `SFX_*`) match `SPEC.md` Section 4.3 1-to-1 across `design/audio/AUDIO_BIBLE.md`, `design/audio/SOUND_INVENTORY.md`, `assets/audio/`, and `production/ASSET_MANIFEST.md` with exact byte-size parity.
   - `AUDIO_BIBLE.md`, `SOUND_INVENTORY.md`, and `ASSET_MANIFEST.md` each open with a clear plain-English summary suitable for non-developer owner review.
   - *Non-blocking observations (0 functional defects):* `design/audio/AUDIO_BIBLE.md:52` abbreviates `[importer_defaults]` key `oggvorbisstr` as `oggvorbis` in prose (`project.godot:33` uses exact `oggvorbisstr`); `design/audio/SOUND_INVENTORY.md:16-19` reflects pre-import `production-ready` snapshot notes while `production/ASSET_MANIFEST.md` carries the authoritative post-import `engine-validated` status.

---

## Gate M5 — Vertical Slice Design (`R09` *Sunken Cistern*)

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Automated Validation & Godot `4.7.2.stable` Headless Scene Checks (`SPEC.md` §6):**
   - `py tools/validate_levels.py --input design/levels/dungeon_data.json` -> exit `0` (`20/20` rooms `R01`–`R20`, canonical IDs, item-gated BFS passed).
   - `py -W error::DeprecationWarning tools/validate_assets.py` -> exit `0` (`92` production assets, `4` concept sheets excluded, zero `DeprecationWarning` via `im.get_flattened_data()` at line `245`).
   - `py tools/validate_vertical_slice.py` -> exit `0` (`12` check groups passed, `0` errors; confirms `0` `.gd` scripts across workspace, `31` `ExtResource` paths across `14` `.tres`/`.tscn` files, `R09` 4-neighbor BFS moat isolation & bridge traversal, `PLR_HERO` `idle_side`/`flip_h=true`, and `MILESTONE_TRACKER.md` M5 entry).
   - `pwsh tools/godot_validate.ps1` -> exit `0` (`92` `.import` sidecars, `0` Godot errors).
   - `Godot_v4.7.2-stable_win64_console.exe --headless --quit` and `--scene res://scenes/vertical_slice/R09_SunkenCistern.tscn --quit` -> both exit `0` with `0` errors/warnings.
2. **Scope Guardrails & Entrypoint Preservation (`SPEC.md` §1):**
   - Recursive `*.gd` count across `D:\Rishab\CRYPT OF THE FORGOTTEN` is **`0`** (strictly zero premature gameplay GDScript).
   - `project.godot:14` preserves `run/main_scene="res://scenes/boot_check.tscn"` and wires `[audio] buses/default_bus_layout="res://resources/audio/default_bus_layout.tres"` (`line 47`).
   - `assets/ui/UI_FONT_BITMAP.png.import:3` preserves `importer="texture"`.
3. **M4 Cleanup Verification (`ORIGINAL_REQUEST.md` #4, `SPEC.md` §3):**
   - **`R09` Sealed SW Moat:** `(1,9)-(2,9)` (`#~~~~~~......~~~~..#`) and `(5,13)-(6,13)` (`#..P.~~.........P..#`) sealed across `design/levels/dungeon_data.json:498,502`, `ROOM_DESIGN.md:323,327`, `PUZZLE_DESIGN.md:43`, `VERTICAL_SLICE_SPEC.md:51-70`, `DECISIONS.md:97-98`, and `R09_SunkenCistern.tscn` `GroundLayer` `tile_map_data` (`(1,9)->(0,8)`, `(2,9)->(2,8)`, `(5,13)->(1,9)`, `(6,13)->(6,9)`, `0` mismatches vs `R09.grid`).
   - **`AUDIO_BIBLE.md:52` & `SOUND_INVENTORY.md:16-19`:** Fixed `oggvorbisstr = { "loop": true }` and updated status to `26 / 26 engine-validated`.
   - **`PROGRESSION.md:71-74`:** Exact fixed `CON_GOLD_COIN` totals (`79` F1 + `122` F2 + `70` F3 = **`271`** total) independently verified against `dungeon_data.json`.
   - **`render_map_preview.py`:** ASCII `-` headers (`0` box glyphs in `draw.text()`) and staggered non-overlapping `world_flow.png` layout.
4. **Godot Resources, Declarative Scene & Design Spec Parity (`SPEC.md` §4):**
   - `resources/audio/default_bus_layout.tres`: `Master` (`AudioEffectLimiter`, `ceiling_db = -1.0`), `BGM` (`-6.0 dB`), `Ambience` (`-12.0 dB`), `SFX` (`0.0 dB`).
   - `resources/tilesets/TS_FLOODED_RELIQUARY.tres`: `tile_size = Vector2i(16, 16)`, `physics_layer_0`, `TS_FLOODED_RELIQUARY.png` atlas.
   - All `10` `resources/animations/*.tres` (`PLR_HERO`, `ENM_SLIME_OOZE`, `ENM_BONE_ARCHER`, `PRP_TORCH_SCONCE`, `TRP_DART_WALL`, `VFX_SLASH_ARC`, `VFX_HIT_SPARK`, `VFX_DUST_PUFF`, `VFX_TORCH_FLAME`, `VFX_DEATH_POOF`) match `art_spec.json`, `ANIMATION_SPECIFICATIONS.md`, and `SPEC.md` §4.3 1-to-1.
   - `scenes/vertical_slice/R09_SunkenCistern.tscn`: `0` `.gd` scripts, exact node hierarchy, `PLR_HERO/AnimatedSprite2D` (`idle_side`, `flip_h=true`), `DOR_SECRET_WALL_N` `(160, 0)` with `32×16` collider at `(0, 8)`, `DOR_WOOD_OPEN_E` `(312, 112)`, `Camera2D` at `(0, -24)` with limits `(0, -24)`–`(320, 240)`, top `24 px` `HUDLayer` (`UI_FONT_BITMAP` `"K:0"` / `"G:079"`), and `AudioManager` omitting `autoplay` per `DECISIONS.md:109`.
   - `design/VERTICAL_SLICE_SPEC.md`, `production/DECISIONS.md` §6, and `production/MILESTONE_TRACKER.md` reconcile `R09` vs `PREPRODUCTION_GATE_PACKAGE.md` §9 and open with plain-English `## Owner Summary` clarity.
5. **Visual Inspection (`read_file`):**
   - `production/VERTICAL_SLICE_PREVIEW.png` (`640×480`): accurately depicts `R09` at `Camera2D` `(0, -24)`, top `24 px` HUD, unobscured north `DOR_SECRET_WALL_N`, West-facing `PLR_HERO`, sealed SW moat at `(1..2,9)` + `(5..6,13)`, and `"BRIDGE"` lever callout.
   - `design/levels/previews/floor1_map.png`, `floor2_map.png`, `floor3_map.png`, `world_flow.png`: clean ASCII headers (`0` box glyphs), sealed `R09` SW moat visible in `floor2_map.png`, and zero box/edge overlaps in `world_flow.png`.

---

## Gate M6 — Vertical Slice Gameplay Implementation (R09 Sunken Cistern)

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Regression & M6 Structural Validators:**
   - `py tools/validate_levels.py --input design/levels/dungeon_data.json` -> exit `0` (`20/20` rooms `R01`–`R20`, canonical IDs, item-gated BFS passed).
   - `py tools/validate_assets.py` -> exit `0` (`92` production assets, `4` concept sheets excluded).
   - `py tools/validate_vertical_slice.py` -> exit `0` (`13` check groups passed, `0` errors; confirms `18` expected M6 `.gd` scripts, no colliding autoload `class_name` declarations, `project.godot` main scene / `GameState` & `AudioManager` autoloads / 8 physics layers / 12 input actions / `default_bus_layout.tres`, `25` required scene nodes, `15` attached scene scripts, `Camera2D` limits, `PLR_HERO` facing, `R09` SW moat isolation & bridge BFS, and all `43` `ExtResource` paths across `14` `.tres`/`.tscn` files).
   - `git diff README.md` -> empty (`README.md` preserved untouched).
2. **Godot `4.7.2.stable` Headless Runtime, Test Suite & Live Export Launch:**
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --quit` -> exit `0` (`0` errors, `0` warnings, `0` ObjectDB leaks).
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --script res://tests/run_m6_tests.gd` -> exit `0` (`[M6_TEST] Passed assertions: 125 | Failed assertions: 0`, `[PASS] All 8 Milestone 6 test groups passed cleanly.`, `0` errors/warnings/ObjectDB leaks).
   - `exports\CryptOfTheForgotten_debug.console.exe --quit-after 3` -> exit `0` (`OpenGL API 3.3.0 NVIDIA 610.62 - Compatibility`, clean startup and exit).
   - Measured `exports/` artifacts on disk (`04-12-2026 15:29`):
     - `CryptOfTheForgotten_release.exe`: `109,268,480` bytes
     - `CryptOfTheForgotten_release.pck`: `2,272,812` bytes
     - `CryptOfTheForgotten_debug.exe`: `103,176,704` bytes
     - `CryptOfTheForgotten_debug.console.exe`: `188,928` bytes
     - `CryptOfTheForgotten_debug.pck`: `2,272,812` bytes
3. **Cold-Start Review & Empirical Challenger Fixes Verified in Final Tree:**
   - **`scripts/player/player_hero.gd` (`1041-1067`, `532-533`, `633`, `648`):** `_sync_from_gamestate()` and `_sync_gamestate_stats()` use `GameState`'s `sta`/`max_sta` and sync `toxin_active` / `poison_immune_timer`; `try_parry_or_block()` sets `_block_cooldown = 0.25` when `proj == null` on melee parry, preventing double `SFX_SHIELD_BLOCK`/`VFX_HIT_SPARK` triggers on `ENM_SLIME_OOZE` contact.
   - **Gate 2 Empirical Challenger (`5B6`) Fix — `scripts/player/player_hero.gd` (`514-525`, `587-595`):** `try_parry_or_block()` evaluates the directional guard arc (`facing_dir.normalized().dot(to_src.normalized()) < 0.0`) before checking `_block_cooldown > 0.0`, and `take_damage()` delegates directly to `try_parry_or_block()` without bypassing the directional check during `_block_cooldown`, ensuring rear melee attacks (`dot < 0`) during a frontal block cooldown apply normal damage and Toxin instead of being silently absorbed.
   - **`scripts/combat/projectile.gd` (`8`, `13`, `121-125`):** `MASK_UNREFLECTED = 145` (`1 | 16 | 128`) includes `GuardArc` (`128`), and `is_instance_of(player, PLAYER_HERO_SCRIPT)` restricts `GuardArc`/`Hurtbox` resolution strictly to `PlayerHero`.
   - **`scripts/audio/room_audio_controller.gd` (`4`, `19-26`, `44-57`):** `STARTUP_DELAY_PROCESS_FRAMES = 4` defers `BGMPlayer.play()` / `AMBPlayer.play()` cleanly past immediate `--quit` exit while `_stop_playback()` clears streams on `_exit_tree()` and `NOTIFICATION_WM_CLOSE_REQUEST`.
   - **`tests/run_m6_tests.gd` (`141`, `208-209`, `522-650`, `733-764`, `820-860`):** Uses canonical `&"KEY_IRON_CRYPT"`, waits 6 process frames for room audio startup, and verifies `125` real physics/scene assertions including `DODGE_ROLL`, `CHARGE_HOLD`->`SPIN_ATTACK` (`< 30 STA` slash fallback), `GUARD` block, `GUARD_BREAK` (`#EB4B56` flash), `5B6` rear melee regression during frontal `_block_cooldown`, `GuardArc` live `TRP_DART_WALL_W` parry, `DOR_WOOD_OPEN_E`, `DEAD` respawn, `KEY_ESCAPE` pause, and `KEY_R` restart.
4. **Scope & Prohibited Technology Check:**
   - Strictly scoped to `R09` (*Sunken Cistern*) vertical slice (`17` scripts under `scripts/` + `tests/run_m6_tests.gd`), pure GDScript, 2D only, `gl_compatibility`, zero prohibited technologies.

---

## Gate M7 — Full 20-Room Dungeon Production (`R01`–`R20`)

**Verdict:** **PASS**

### Verification Checklist & Direct Evidence
1. **Deliverable Inventory & Exact Disk Counts (`SPEC.md` §1–§5):**
   - `project.godot` (`1–157`): Sets `run/main_scene="res://scenes/ui/TitleScreen.tscn"`, preserves `GameState` and `AudioManager` autoloads, `320×240` viewport (`1280×960` integer `4×`), `gl_compatibility`, `Nearest` filter, `default_bus_layout.tres`, 8 physics layers (`world_solid`..`interactable`), and all 16 `[input]` actions (12 M6 + 4 additive M7: `inventory`, `use_heal_vial`, `use_mana_flask`, `toggle_skill`).
   - `resources/tilesets/*.tres` (`3` files): `TS_CRYPT_STONE.tres`, `TS_FLOODED_RELIQUARY.tres` (preserved), and `TS_SANCTUM_MARBLE.tres` (`16×16`, 256 cells, exact `physics_layer_0` solid/non-solid parity).
   - `resources/animations/*.tres` (`21` files): All `10` M5 `SpriteFrames` preserved plus all `11` M7 `SpriteFrames` (`ENM_SKELETON`, `ENM_GARGOYLE`, `ENM_WRAITH`, `ENM_WARDEN_KNIGHT`, `BOSS_FORGOTTEN_KING`, `PRP_BRAZIER`, `PRP_SHRINE_HEAL`, `TRP_FLOOR_SPIKES`, `TRP_POISON_VENT`, `VFX_DARK_BOLT`, `VFX_HEAL_GLOW`).
   - `scripts/data/dungeon_data.gd`: Export-safe GDScript mirror with 100% parity against `design/levels/dungeon_data.json` (`20` rooms `R01`–`R20`, grids, `19` bidirectional connections, `3` puzzles, `4` door lock flags, `6` lore tablets, and `18` canonical items).
   - `scripts/**/*.gd` (`43` files): Complete coverage across autoloads (`game_state.gd`, `audio_manager.gd`), `room_audio_controller.gd`, `projectile.gd`, `dungeon_data.gd`, `player_hero.gd`, `7` enemy/boss scripts (`enemy_slime_ooze.gd`, `enemy_bone_archer.gd`, `enemy_skeleton.gd`, `enemy_gargoyle.gd`, `enemy_wraith.gd`, `enemy_warden_knight.gd`, `boss_forgotten_king.gd`), `16` props/doors, `3` rooms (`room_builder.gd`, `dungeon_controller.gd`, `r09_sunken_cistern.gd`), `3` traps, `7` UI controllers (`title_screen.gd`, `hud_controller.gd`, `pause_menu.gd`, `lore_popup.gd`, `shrine_menu.gd`, `game_over_overlay.gd`, `victory_screen.gd`), and `vfx_oneshot.gd`.
   - `scenes/**/*.tscn` (`5` files): `TitleScreen.tscn`, `DungeonGame.tscn`, `VictoryScreen.tscn`, plus preserved `R09_SunkenCistern.tscn` and `boot_check.tscn`.
   - `tools/` & `tests/`: `tools/validate_m7.py`, `tests/run_m7_tests.gd`, `tests/run_m7_challenger_probes.gd`, and preserved `tests/run_m6_tests.gd`.
2. **Automated Structural, Level, Asset & Regression Validators:**
   - `py tools/validate_m7.py` -> exit `0` (`11/11` check groups passed, `0` errors; confirms `project.godot`, `3` TileSets, `21` `SpriteFrames` vs `art_spec.json`, `dungeon_data.gd` 100% parity with `dungeon_data.json`, `43` scripts, no colliding autoload `class_name` declarations, `4` core scenes, `26` audio assets preloaded in `AudioManager` with `.import` sidecars, all `71` `ExtResource` `res://` paths across `30` `.tres`/`.tscn` files, zero prohibited tech, and clean `README.md`).
   - `py tools/validate_levels.py --input design/levels/dungeon_data.json` -> exit `0` (`20/20` rooms `R01`–`R20`, canonical IDs, item-gated BFS passed).
   - `py tools/validate_assets.py` -> exit `0` (`92` production assets validated, `4` concept assets excluded, zero broken assets).
   - `py tools/validate_vertical_slice.py` -> exit `0` (`13/13` check groups passed).
   - `pwsh -NoProfile -File tools/godot_validate.ps1` -> exit `0` (`92` `.import` sidecars verified, `0` Godot errors).
3. **Headless Godot `4.7.2.stable` Runtime Tests & Empirical Challenger Probes:**
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --quit` -> exit `0` (`0` errors, `0` warnings, `0` leaks).
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --script res://tests/run_m6_tests.gd` -> exit `0` (`125/125` assertions across `8/8` groups, `0` errors/warnings/leaks).
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --script res://tests/run_m7_tests.gd` -> exit `0` (`213/213` assertions across `6/6` groups, `0` errors/warnings/leaks).
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_m7_challenger_probes.gd` -> exit `0` (`72/72` challenger probes passed, `0` failed, `0` errors/warnings/leaks).
4. **Windows x64 Exports & Live Binary Smoke Test (`SPEC.md` §6.4):**
   - `exports\CryptOfTheForgotten_debug.console.exe --quit-after 3` -> exit `0` (`OpenGL API 3.3.0 NVIDIA 610.62 - Compatibility`, clean 3s exit, `0` errors/warnings/leaks).
   - Exact `exports/` artifacts verified on disk (`05-12-2026`):
     - `CryptOfTheForgotten_release.exe`: `109,268,480` bytes (`05-12-2026 14:39:35`)
     - `CryptOfTheForgotten_release.pck`: `2,719,280` bytes (`05-12-2026 14:39:36`)
     - `CryptOfTheForgotten_debug.exe`: `103,176,704` bytes (`05-12-2026 14:40:04`)
     - `CryptOfTheForgotten_debug.console.exe`: `188,928` bytes (`05-12-2026 14:40:05`)
     - `CryptOfTheForgotten_debug.pck`: `2,719,280` bytes (`05-12-2026 14:40:05`)
     - `.gdignore`: `0` bytes (`01-12-2026 17:35:02`)
5. **Cross-Module Coherence, Challenger Probes & Gate 2 Review Audit (Verified Against Code on Disk):**
   - **Puzzle Gates, Key Recovery & Boss Death Reset (`door_locked.gd:109-123,182-194`, `room_builder.gd`, `dungeon_controller.gd:269-270`, `run_m7_challenger_probes.gd:110-200`):** `DoorLocked._ready()` applies `_apply_state_immediate()` so pre-solved `DOR_PUZZLE_GATE`s and unlocked key doors disable `CollisionShape2D` and enable `TransitionTrigger.monitoring` from both sides (`R04<->R05`, `R05<->R07`, `R18<->R20`); `R12` re-spawns `KEY_SILVER_RELIQUARY` if `R12_warden_defeated` is true while `R12_silver_key_collected` is false; `R20` death hides `UI_BOSS_BAR` (`hide_boss_bar()`), keeps `R18` `DOR_BOSS_GATE` passable, and cleanly resets `BOSS_FORGOTTEN_KING` to `60 HP` Phase 1 without leftover Phase-2 skeletons.
   - **Combat Mitigation, Piercing Ember Bolt & Cloak Immunity (`player_hero.gd:511-561,600-745`, `projectile.gd:50-200`, `boss_forgotten_king.gd:740-746`, `run_m7_challenger_probes.gd:228-486`):** Frontal active `SHD_IRON_BUCKLER` blocks halve `BOSS_FORGOTTEN_KING` Leaping Crown Slam (`4 -> 2 HP`, `15 STA`, no guard break), stacking with `ARM_WARDEN_PLATE` (`2 -> 1 HP`), while rear slams (`dot < 0`) are never halved (`4` or `4 - 1 = 3 HP`) and normal cleaves block for `0 HP`; `REL_SHADOW_CLOAK` prevents damage and poison across the full `DODGE_ROLL` against `TRP_FLOOR_SPIKES` and `TRP_POISON_VENT`; piercing `REL_EMBER_RING` Ember Bolt (`20 MP`) deduplicates `_hit_targets` across multiple enemies and ignites `PRP_BRAZIER`s in the same cast.
   - **Wraith Teleport Bounds, Wrong-Order Resets, Save Roundtrip, Rank & Audio (`enemy_wraith.gd:74-90,270-305`, `dungeon_controller.gd:543-610`, `game_state.gd:287-452`, `audio_manager.gd:112-261`, `title_screen.gd:106-110`, `victory_screen.gd:100-104`, `run_m7_challenger_probes.gd:489-720`):** `ENM_WRAITH` selects strictly walkable `.` tiles (`200` stress picks + live teleport); `R10` braziers and `R16` 3-seal levers cleanly reset on wrong order and stay locked until solved; `user://savegame.json` preserves tempered HP (`18/18`), shards (`2 held + 3 tempered = 5`), puzzle flags, and Appraisal Rank `S`/`A`/`B` thresholds across `VictoryScreen.tscn`; `AudioManager` handles `24` rapid floor/boss switches and returns cleanly to `BGM_TITLE` with `0` ObjectDB leaks; `TitleScreen.gd` and `VictoryScreen.gd` invoke `set_input_as_handled()` prior to scene changes.
6. **Preservation & Prohibited Technology Check:**
   - `git diff README.md` is empty (`README.md` preserved untouched).
   - `git status --short -- scenes/vertical_slice/R09_SunkenCistern.tscn tests/run_m6_tests.gd README.md assets/ design/` is empty (all M0–M6 preserved assets, `design/*`, `R09_SunkenCistern.tscn`, and `tests/run_m6_tests.gd` remain untouched).
   - Pure Godot `4.7.2.stable` GDScript, 2D only, `gl_compatibility`, zero prohibited technologies (no JS/TS/React/Electron/C#/addons/3D nodes/network/databases).
