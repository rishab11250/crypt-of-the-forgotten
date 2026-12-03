# Vertical Slice Design Specification (`R09`: *Sunken Cistern*) — *Crypt of the Forgotten*

**Milestone:** M5 — Vertical Slice Design & Engine-Ready Blueprint  
**Author:** Creative Director  
**Engine Lock:** Godot `4.7.2.stable` (`4.7.2.stable.official.ed1daf0bf`), 2D only, `gl_compatibility`, `320 × 240` px (`16 × 16` tile grid)  
**Scope Rule:** **Zero `.gd` scripts in Milestone 5** (`0` recursive `*.gd` files). All runtime behaviors below define the locked **Milestone 6 (M6) GDScript Implementation Contract**.

---

## Owner Summary

For Milestone 5, instead of jumping straight into coding all 20 rooms at once, the studio selected **one single representative dungeon room—`R09` (*Sunken Cistern*)—to serve as our complete Vertical Slice blueprint**. Think of `R09` as a fully dressed, wired-up scale model of the entire game: inside this single `20 × 15` tile chamber (`320 × 240 px`), we prove almost every core system of *Crypt of the Forgotten* at the same time:

- **Explore & Unlock:** A wet Flooded Reliquary biome (`TS_FLOODED_RELIQUARY`), water channels, a lever-raised timber bridge (`PRP_LEVER_SWITCH`), a reward chest (`CON_ANCIENT_SHARD` #3 + `20` Gold), smashable urns, and a lantern-reactive **secret wall (`DOR_SECRET_WALL`)** hiding an optional vault (`R13`).
- **Combat & Hazards:** Melee + Toxin status + Fire weakness (`2× ENM_SLIME_OOZE`), ranged bow combat with projectile parrying (`ENM_BONE_ARCHER`), and timed wall dart traps (`2× TRP_DART_WALL`).
- **HUD, Camera & Sound:** The locked **top `24 px` HUD bar**, a `-24 px` camera offset with smooth vertical scroll slack so top walls never hide behind hearts/mana, and the full 3-bus audio mix (`BGM_FLOOR2_RELIQUARY` + `AMB_CRYPT_DRIP` + `14` combat/puzzle/trap `SFX_*` cues).
- **Zero-Defect M4 Cleanup:** Choosing `R09` also directly fixes and verifies the M4 `R09` southwest moat bypass bug (`y = 13`).

In Milestone 5, all `.tres` resources (`default_bus_layout.tres`, `TS_FLOODED_RELIQUARY.tres`, `10` `SpriteFrames` animations), the declarative Godot scene (`scenes/vertical_slice/R09_SunkenCistern.tscn`), and `production/VERTICAL_SLICE_PREVIEW.png` are prepared and validated with **zero gameplay `.gd` scripts**. Milestone 6 will then implement the GDScript controllers directly against the blueprints in Section 4.

---

## 1. Representative Room Selection & Reconciliation (`R09` vs `R04` / `R05`)

### Pre-Production Gate Reconciliation (`PREPRODUCTION_GATE_PACKAGE.md` §9)
`production/PREPRODUCTION_GATE_PACKAGE.md` §9 originally outlined a multi-room Floor 1 (`R01`–`R07`) Milestone 5 prototype. Following Pre-Production Gate approval, Milestone 5 was scoped to **Vertical Slice Design & Engine Preparation for one representative dungeon room**—proving the richest possible combination of biome tiles, dynamic terrain, combat, hazards, secrets, HUD framing, and audio mixing in a single declarative `.tscn` + `.tres` package before writing GDScript in Milestone 6.

### Candidate Comparison (`R04` vs `R05` vs `R09`)

| Dimension Exercised | `R04` (*Bone-Gate Puzzle*) | `R05` (*Catacomb Gauntlet*) | **`R09` (*Sunken Cistern*) — SELECTED** |
| :--- | :--- | :--- | :--- |
| **Dimensions & Framing** | `20 × 15` (`320 × 240`), `TS_CRYPT_STONE` | `20 × 15` (`320 × 240`), `TS_CRYPT_STONE` | **`20 × 15` (`320 × 240`), `single_screen`, `TS_FLOODED_RELIQUARY`** (`-24 px` HUD offset) |
| **Environment & Water/Bridge** | Static stone + pillars | Static stone + pillars | **3/4 mossy walls + floodwater channels (`~`) + lever-raised wooden bridge** |
| **Door Types** | `DOR_WOOD_OPEN`, `DOR_PUZZLE_GATE` | `DOR_WOOD_OPEN`, `DOR_PUZZLE_GATE`, `DOR_IRON_LOCKED` | **`DOR_WOOD_OPEN` (E -> `R08`) + lantern-reactive `DOR_SECRET_WALL` (N -> `R13`)** |
| **Props & Mechanism** | Push blocks, plates, reset lever, sarcophagi, urns, torches | Wood chest, crates, torches | **`PRP_LEVER_SWITCH` (bridge), `PRP_CHEST_WOOD` (`CON_ANCIENT_SHARD` #3 + `20` Gold), `2× PRP_URN` (`CON_ANTIDOTE_HERB`, `5` Gold), `3× PRP_TORCH_SCONCE`** |
| **Traps** | None (`0`) | `5× TRP_FLOOR_SPIKES` | **`2× TRP_DART_WALL`** (`(3,4)` E, `(16,4)` W — `0.40s` telegraph + `140 px/s` projectile + shield parry) |
| **Combat & Status** | None (`0` enemies) | Melee + Ranged (`ENM_SKELETON`, `ENM_BONE_ARCHER`) | **Melee / Toxin / 2× Fire Weakness + Ranged (`2× ENM_SLIME_OOZE` + `1× ENM_BONE_ARCHER`)** |
| **UI & Audio** | Top `24 px` HUD, `BGM_FLOOR1_VESTIBULE` | Top `24 px` HUD, `BGM_FLOOR1_VESTIBULE` | **Top `24 px` HUD + `BGM_FLOOR2_RELIQUARY` + `AMB_CRYPT_DRIP` + `14` `SFX_*` cues** |
| **M4 Defect Resolution** | None | None | **Directly fixes & verifies M4 `R09` SW moat bypass (`y = 13`)** |

**Locked Selection:** **`R09` (*Sunken Cistern*)** is the canonical vertical-slice room. It exercises the widest orthogonal cross-section of *Crypt of the Forgotten*'s mechanics in a single `320 × 240` screen and resolves the sole level-geometry defect logged during M4 QA.

---

## 2. Final `R09` Layout, Sealed SW Moat Fix & `TS_FLOODED_RELIQUARY` Mapping

### 2.1 Final `20 × 15` Tile Grid (`320 × 240 px`) & Sealed SW Moat Fix

The M4 non-blocking defect (`R09` row `13` previously `#..P............P..#`, plus row `9` columns `1..2` walkable) is resolved across `design/levels/dungeon_data.json`, `design/levels/ROOM_DESIGN.md`, `design/levels/PUZZLE_DESIGN.md`, `design/levels/previews/floor2_map.png`, and `scenes/vertical_slice/R09_SunkenCistern.tscn`:

- **Row `9` & Row `13` Sealed:** Row `9` (`y = 9`) is `#~~~~~~......~~~~..#` (`x = 1..2, y = 9` set to `~`) and Row `13` (`y = 13`) is `#..P.~~.........P..#` (`x = 5..6, y = 13` set to `~`).
- **Resulting SW Moat Enclosure:** `(1..2, 9)` + `(5..6, 7..13)` forms a 100% sealed floodwater barrier isolating the SW island `[x = 1..4, y = 10..13]` (`PRP_CHEST_WOOD` at `(3, 11)` and `PRP_URN_Gold` at `(3, 13)`) under 4-neighbor BFS until `PRP_LEVER_SWITCH` at `(9, 8)` extends the bridge across `(5, 11)` and `(6, 11)`.

```text
      01234567890123456789  (x: 0..19)
y= 0  #########DD#########   DD = DOR_SECRET_WALL_N [9..10, 0] -> R13
y= 1  #..P............P..#   P = PRP_TORCH_SCONCE (3,1), (16,1)
y= 2  #..~~~~~~..~~~~~~..#   ~ = Solid-edge cistern floodwater
y= 3  #..~~~~~~..~~~~~~..#
y= 4  #..T............T..#   T = TRP_DART_WALL (3,4)->E, (16,4)->W
y= 5  #....E........E....#   E = ENM_SLIME_OOZE_A (5,5), ENM_BONE_ARCHER (14,5)
y= 6  #..................D   D = DOR_WOOD_OPEN_E [19, 6..7] -> R08 (Spawn 18,6.5)
y= 7  #..~~~~......~~~~..D
y= 8  #..~~~~..P...~~~~..#   P = PRP_LEVER_SWITCH (9,8)
y= 9  #~~~~~~......~~~~..#   ~~ = Sealed NW-to-SW moat edge (1..2, 9)
y=10  #....~~......~~....#
y=11  #..I.~~..E...~~.P..#   I = PRP_CHEST_WOOD (3,11); ~~ = Bridge (5..6,11); E = Slime_B (9,11); P = URN_Herb (16,11)
y=12  #....~~......~~....#
y=13  #..P.~~.........P..#   P = URN_Gold (3,13), TORCH_SCONCE_SE (16,13); ~~ = SEALED SW MOAT (5..6,13)
y=14  ####################   Perimeter south wall cap (y = 224..239)
```

### 2.2 Godot `4.7.2` Scene & Layer Stack (`scenes/vertical_slice/R09_SunkenCistern.tscn`)

Strictly conforms to `technical/TECHNICAL_SPEC.md` §3 (`TileMapLayer` stack) with an explicit `BridgeLayer` inserted for the dynamic lever bridge:

| Node Path (under `WorldRoot/ActiveRoom`) | Godot Node Type | `z_index` | Purpose & Tile Contents |
| :--- | :--- | :---: | :--- |
| **`GroundLayer`** | `TileMapLayer` | `0` | Wet flagstones (`.`, collision-free) and cistern floodwater (`~`, including sealed `(5..6, 13)` and initial `(5..6, 11)` with `physics_layer_0` solid water-edge collider). |
| **`BridgeLayer`** | `TileMapLayer` | `1` | Horizontal timber bridge planks at `(5, 11)` and `(6, 11)` (`0` collision). Starts **`visible = false`** in M5; toggled `visible = true` by `PRP_LEVER_SWITCH` in M6. |
| **`WallDecalLayer`** | `TileMapLayer` | `1` | North wall front faces (row `0`, `y = 0..15`), mossy waterline masonry, sluice grates `(8,12)..(11,12)`, and secret-wall crack framing. |
| **`YSortEntities`** | `Node2D` (`y_sort_enabled = true`) | `2` | `PLR_HERO`, `2× ENM_SLIME_OOZE`, `ENM_BONE_ARCHER`, `DOR_WOOD_OPEN_E`, `DOR_SECRET_WALL_N`, `7` props (`PRP_*`), `2` traps (`TRP_*`), plus runtime projectiles/drops in M6. |
| **`WallCapLayer`** | `TileMapLayer` | `10` | Perimeter wall top caps (`physics_layer_0` `16 × 16` solid polygon): north cap **`row -1` (`y = -16..-1`)**, east/west borders (`col 0`, `col 19`, excluding `[19, 6..7]`), and south cap **`row 14` (`y = 224..239`)**. |
| **`LightingVFXLayer`** | `Node2D` | `15` | Pre-wired lantern `36 px` passive aura preview, torch warm glow nodes (`(56,24)`, `(264,24)`, `(264,216)`), and M6 transient `VFX_*` spawn container. |

### 2.3 `TS_FLOODED_RELIQUARY.tres` Tile Atlas Mapping

- **Resource:** `resources/tilesets/TS_FLOODED_RELIQUARY.tres` (`[gd_resource type="TileSet" format=3]`)
- **Texture:** `res://assets/tilesets/TS_FLOODED_RELIQUARY.png` (`256 × 256 px`, `16 × 16` atlas cells, `tile_size = Vector2i(16, 16)`)
- **Physics Layer:** `physics_layer_0/collision_layer = 1` (`world_solid`), `physics_layer_0/collision_mask = 0`

| Atlas Zone | Atlas Cell Coords `(col, row)` | Target Layer(s) | `physics_layer_0` Collision | Gameplay & Visual Role |
| :--- | :--- | :--- | :---: | :--- |
| **Void & Wall Top Caps** | `(15,0)` obsidian void fill; `(0,0)..(14,0)` & `(0,1)..(15,1)` oblique caps & corners | `WallCapLayer` | Full `16×16` polygon `(-8,-8, 8,-8, 8,8, -8,8)` | Occludes upper head pixels at `z=10` and bounds room perimeter (`row -1`, `row 14`, `col 0`, `col 19`). |
| **North Wall Front Faces** | `(0,2)..(7,2)`, `(12,2)..(15,2)`, `(8,3)..(15,3)`, `(0,13)..(3,13)`, `(8,13)..(11,13)` *(excludes `(10,2)..(11,2)` dark doorway recesses & `(4,13)..(7,13)` plaques)* | `WallDecalLayer` | Full `16×16` polygon | 3/4 oblique mossy waterline masonry along row `0` (`y=0..15`) and cracked secret-wall surround. |
| **Walkable Flagstones** | `(0,4)..(15,4)`, `(0,5)..(15,5)` | `GroundLayer` | None (`0`) | Wet Floor 2 stone floor tiles (`.`) and collision-free under-bridge submerged stone/water replacement tiles. |
| **Wooden Bridge Planks** | `(0,6)..(11,6)` horizontal planks; `(12,6)..(15,6)` vertical planks | `BridgeLayer` | None (`0`) | Placed at `(5,11)` & `(6,11)`; `visible = false` initially, revealed when `PRP_LEVER_SWITCH` is pulled. |
| **Cistern Floodwater (`~`)** | `(0,8)..(15,8)` & `(0,9)..(15,9)` shoreline foam & deep water | `GroundLayer` | Full `16×16` polygon | Blocks `PLR_HERO` across all `~` channels (including sealed `x=5..6, y=13`) until `(5,11)` & `(6,11)` are swapped on lever pull. |
| **Sluice & Puddle Accents** | `(8,12)..(11,12)` drainage spouts; `(8,7)..(11,7)` puddle/basin accents | `WallDecalLayer` / `GroundLayer` | None (`0`) | Environmental storytelling along cistern walls and damp floor basins. |

---

## 3. Complete `R09` Entity, Door, Prop, Trap & Collider Table

All entities reside under `WorldRoot/ActiveRoom/YSortEntities` (`z_index = 2`, `y_sort_enabled = true`). Tile `(tx, ty)` maps to pixel center `(tx * 16 + 8, ty * 16 + 8)`.

| Node Name | Node Type | Tile `(tx, ty)` | Pixel Pos `(x, y)` | Visual Resource / Frame | `CollisionShape2D` Size & Offset | Role / Contents / Patrol |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| **`PLR_HERO`** | `CharacterBody2D` | `(18, 6.5)` | `(296, 112)` | `PLR_HERO.tres` (`24×24`, `idle_side`, `flip_h=true`) | `12 × 12 px` foot box (`offset (0, 0)`) | Player spawn facing West inside `DOR_WOOD_OPEN_E` threshold; `16 HP`, `60 MP`, `100 STA`, `WPN_RUSTED_BLADE` + `WPN_CRYPT_LANTERN`. |
| **`ENM_SLIME_OOZE_A`** | `CharacterBody2D` | `(5, 5)` | `(88, 88)` | `ENM_SLIME_OOZE.tres` (`16×16`, `idle`) | `12 × 10 px` (`offset (0, 2)`) | NW walkway acid slime; `6 HP`; patrol `[4,5] <-> [7,5]` (`(72,88) <-> (120,88)`). |
| **`ENM_SLIME_OOZE_B`** | `CharacterBody2D` | `(9, 11)` | `(152, 184)` | `ENM_SLIME_OOZE.tres` (`16×16`, `idle`) | `12 × 10 px` (`offset (0, 2)`) | South causeway acid slime; `6 HP`; patrol `[8,11] <-> [11,11]` (`(136,184) <-> (184,184)`). |
| **`ENM_BONE_ARCHER`** | `CharacterBody2D` | `(14, 5)` | `(232, 88)` | `ENM_BONE_ARCHER.tres` (`24×24`, `idle`, `flip_h=true`) | `12 × 12 px` (`offset (0, 2)`) | NE cistern perch marksman; `4 HP`; patrol `[13,5] <-> [15,5]` (`(216,88) <-> (248,88)`). |
| **`DOR_WOOD_OPEN_E`** | `Area2D` | `[19, 6..7]` | `(312, 112)` | `DOR_WOOD_OPEN.png` Row 1 Col 1 (`Rect2(32, 32, 32, 32)`) | `16 × 32 px` transition trigger (`offset (0, 0)`) | Open E/W timber doorway linking back to `R08` (*Reliquary Landing*). |
| **`DOR_SECRET_WALL_N`** | `StaticBody2D` | `[9..10, 0]` | `(160, 0)` | `DOR_SECRET_WALL.png` Row 0 Col 0 (`Rect2(0, 0, 32, 32)`) | **`32 × 16 px`** at **`offset (0, 8)`** (covers `y=0..15`) | Intact cracked wall hiding `R13`; `Sprite2D` spans `y=-16..15`; shimmers in `36 px` lantern radius; shatters to Row 0 Col 1 (`Rect2(32, 0, 32, 32)`). |
| **`PRP_LEVER_SWITCH`** | `Area2D` | `(9, 8)` | `(152, 136)` | `PRP_LEVER_SWITCH.png` frame `0` (`Rect2(0, 0, 16, 16)`) | `16 × 16 px` interact `Area2D` (`offset (0, 0)`) | Central island sluice lever; raises bridge `(5,11)-(6,11)` on `E` interact. |
| **`PRP_CHEST_WOOD`** | `StaticBody2D` | `(3, 11)` | `(56, 184)` | `PRP_CHEST_WOOD.png` frame `0` (`Rect2(0, 0, 16, 16)`) | `16 × 14 px` body (`offset (0, 1)`) + `20 × 20 px` interact `Area2D` | SW island reward chest; contains **`CON_ANCIENT_SHARD` (#3)** + **`20 CON_GOLD_COIN`**. |
| **`PRP_URN_Herb`** | `StaticBody2D` | `(16, 11)` | `(264, 184)` | `PRP_URN.png` frame `0` (`Rect2(0, 0, 16, 16)`) | `12 × 12 px` body (`offset (0, 1)`) + `16 × 16 px` hurtbox | SE alcove breakable amphora; drops **`CON_ANTIDOTE_HERB`**. |
| **`PRP_URN_Gold`** | `StaticBody2D` | `(3, 13)` | `(56, 216)` | `PRP_URN.png` frame `0` (`Rect2(0, 0, 16, 16)`) | `12 × 12 px` body (`offset (0, 1)`) + `16 × 16 px` hurtbox | SW island breakable amphora; drops **`5 CON_GOLD_COIN`**. |
| **`PRP_TORCH_SCONCE_NW`** | `Node2D` | `(3, 1)` | `(56, 24)` | `PRP_TORCH_SCONCE.tres` (`16×16`, `flicker` @ 8 FPS) | Non-blocking (`0` collider) | NW wall torch sconce + warm lighting glow. |
| **`PRP_TORCH_SCONCE_NE`** | `Node2D` | `(16, 1)` | `(264, 24)` | `PRP_TORCH_SCONCE.tres` (`16×16`, `flicker` @ 8 FPS) | Non-blocking (`0` collider) | NE wall torch sconce + warm lighting glow. |
| **`PRP_TORCH_SCONCE_SE`** | `Node2D` | `(16, 13)` | `(264, 216)` | `PRP_TORCH_SCONCE.tres` (`16×16`, `flicker` @ 8 FPS) | Non-blocking (`0` collider) | SE corner torch sconce + warm lighting glow. |
| **`TRP_DART_WALL_W`** | `StaticBody2D` | `(3, 4)` | `(56, 72)` | `TRP_DART_WALL.tres` (`16×16`, `idle`) | `14 × 14 px` (`offset (0, 0)`) | West dart emitter; fires `140 px/s` bone dart **East (`+X`)** across row `4` every `2.2s`. |
| **`TRP_DART_WALL_E`** | `StaticBody2D` | `(16, 4)` | `(264, 72)` | `TRP_DART_WALL.tres` (`16×16`, `idle`, `flip_h=true`) | `14 × 14 px` (`offset (0, 0)`) | East dart emitter; fires `140 px/s` bone dart **West (`-X`)** across row `4` every `2.2s`. |

> **Entity Count Parity:** `1` Player + `3` Enemies + `2` Doors + `7` Props + `2` Traps = **`15` nodes** under `YSortEntities`, matching `design/levels/dungeon_data.json` (`R09`) 1-for-1.

---

## 4. Complete M6 GDScript Implementation Blueprint

> **IMPORTANT SCOPE BOUNDARY:** **Zero `.gd` files exist in Milestone 5.** Every state machine, collision bitmask, tile-swap contract, and signal signature below is the locked engineering specification to be implemented in **Milestone 6**.

### 4.1 2D Physics Layers & Masks (`project.godot` Layer Naming in M6)

| Bit / Layer | Name | Assigned Nodes | Collides / Detects With (`mask`) |
| :---: | :--- | :--- | :--- |
| **1** | `world_solid` | `WallCapLayer`, `WallDecalLayer`, `GroundLayer` (`~`), `DOR_SECRET_WALL_N` (while intact), `PRP_CHEST_WOOD`, `PRP_URN_*`, `TRP_DART_WALL_*` | `0` (static environment) |
| **2** | `player_body` | `PLR_HERO` (`CharacterBody2D`) | Layer `1` (`world_solid`) |
| **3** | `enemy_body` | `ENM_SLIME_OOZE_*`, `ENM_BONE_ARCHER` (`CharacterBody2D`) | Layer `1` (`world_solid`) |
| **4** | `player_hitbox` | `PLR_HERO` Sword Slash (`20 px`, `90°`), Charged Spin (`24 px`, `360°`), Lantern Flare (`48 px` radius) `Area2D` | Layer `7` (`enemy_hurtbox` / `destructible`) |
| **5** | `player_hurtbox` | `PLR_HERO` hurtbox `Area2D` (disabled during `0.18s` Dodge Roll i-frames & `0.75s` hurt grace) | Layer `6` (`enemy_hitbox` / `hazard`) |
| **6** | `enemy_hitbox` | `ENM_SLIME_OOZE` lunge/body hitbox, `ENM_BONE_ARCHER` arrow (`140 px/s`), `TRP_DART_WALL` dart (`140 px/s`) | Layer `5` (`player_hurtbox`) + Layer `1` (projectiles stop on walls) + Layer `8` (shield parry check) |
| **7** | `enemy_hurtbox` | Enemy hurtboxes, `PRP_URN_*` break detector, `DOR_SECRET_WALL_N` shatter detector | Layer `4` (`player_hitbox`) |
| **8** | `interactable` | `PRP_LEVER_SWITCH`, `PRP_CHEST_WOOD` interact zone, `DOR_WOOD_OPEN_E` transition, `DOR_SECRET_WALL_N` `36 px` lantern shimmer detector, `PLR_HERO` active Guard/Parry arc | Triggered by `PLR_HERO` interact / proximity / guard |

---

### 4.2 `PLR_HERO` State Machine & Mechanics (M6)

- **Baseline Stats in `R09` (Floor 2 arrival state):** `16 / 16 HP` (8 Hearts via `REL_HEART_VESSEL`), `60 / 60 MP`, `100 / 100 STA` (`35 STA/s` recovery after `0.40s` delay), `WPN_RUSTED_BLADE` + `WPN_CRYPT_LANTERN` + `ARM_LEATHER_MAIL` equipped (`SHD_IRON_BUCKLER` empty until `R13`).
- **States:**
  1. `IDLE` / `MOVE`: `96 px/s` 8-way velocity (diagonal normalized to `~67.9 px/s`); plays `idle_{down,up,side}` (`4 FPS`) or `walk_{down,up,side}` (`10 FPS`) with `SFX_PLAYER_STEP`.
  2. `ATTACK`: Tap `J`/`Z`/LMB -> `attack_{down,up,side}` (`14 FPS`, `0.28s` cycle, `0 STA`); activates `20 px` (`90°`) `player_hitbox` + `VFX_SLASH_ARC` + `SFX_SWORD_SWING`. Deals `2` dmg; on hit: `0.04s` hitstop freeze, `VFX_HIT_SPARK`, `SFX_SWORD_HIT`, and **`+2 MP`** recovery.
  3. `CHARGE_HOLD` -> `SPIN_ATTACK`: Hold attack `0.45s` (`spin_charge` @ `8 FPS`) -> release for `30 STA` (`3` dmg, `360°` sweep, **`+4 MP`** on hit).
  4. `LANTERN_FLARE`: Press `K`/`X`/RMB (`15 MP`) -> spawns `48 px` `VFX_TORCH_FLAME` wave + `SFX_LANTERN_IGNITE`; deals `2` Fire Damage (**`4` Fire Damage** vs `ENM_SLIME_OOZE`) and shatters `DOR_SECRET_WALL_N` if within `48 px`.
  5. `DODGE_ROLL`: `Space`/`Shift` (`25 STA`) -> `roll_{down,up,side}` (`10 FPS`); `44 px` dash over `0.28s` with `0.18s` i-frames (`0.26s` if `REL_SHADOW_CLOAK` equipped) and `VFX_DUST_PUFF`.
  6. `GUARD` *(active once `SHD_IRON_BUCKLER` is claimed from `R13`)*: `L`/`C` -> `guard` stance (`48 px/s`); blocks frontal hits for `15 STA`. Raising guard within **`0.18s`** of an `ENM_BONE_ARCHER` arrow or `TRP_DART_WALL` dart parries (`SFX_SHIELD_BLOCK`) and reflects the projectile at `140 px/s` for `4` instant damage!
  7. `HURT`: `12 px` knockback away from hit source, `SFX_PLAYER_HURT`, **`0.75s`** flicker invulnerability window.
  8. `DEAD`: At `0 HP`, plays `death` (`8 FPS`) + `VFX_DEATH_POOF` and triggers checkpoint respawn (`R08` Floor 2 entry / `R03` shrine).

### 4.3 Status Effect Contract: Toxin & `CON_ANTIDOTE_HERB` (M6)

- **Infliction:** Any unblocked hit from `ENM_SLIME_OOZE` deals `2 HP` immediate damage and applies `Toxin` (unless `poison_immune_timer > 0`).
- **Tick Cadence:** Deals **`1 HP` every `2.5s` for `3` ticks** (`3 HP` total over `7.5s`), **non-lethal** (each tick clamps `hp = max(1, hp - 1)` when `hp > 1`; if already at `1 HP`, toxin ticks harmlessly without killing `PLR_HERO`).
- **Counterplay:**
  - `ARM_WARDEN_PLATE` *(later game)* reduces Toxin to `1` tick (`1 HP`).
  - Pressing `3` to consume **`CON_ANTIDOTE_HERB`** (dropped by `PRP_URN_Herb` at `(16,11)` or 35% from `ENM_SLIME_OOZE`) immediately clears active `Toxin`, spawns `VFX_HEAL_GLOW`, and sets `poison_immune_timer = 15.0s`.

### 4.4 Enemy State Machines (`ENM_SLIME_OOZE` & `ENM_BONE_ARCHER`)

| Enemy | States & Timings | Damage / Weakness / Drops |
| :--- | :--- | :--- |
| **`ENM_SLIME_OOZE`** (`6 HP`, `12×10` collider) | `PATROL` (`32 px/s` across `[4,5]<->[7,5]` or `[8,11]<->[11,11]`; enters chase when `PLR_HERO` within `96 px` [`72 px` w/ Shadow Cloak]) -> `TELEGRAPH` (`0.50s` `telegraph_lunge` frames `0..1` squash + green fizz) -> `LUNGE` (`110 px/s` hop `36 px` forward) -> `RECOVER` (`0.45s`) -> `HURT` / `DEAD` (`hurt_die` @ `10 FPS`, `VFX_DEATH_POOF`, `SFX_ENEMY_DIE`). | `2 HP` + Toxin (`3` ticks). **2× Fire Weakness:** `WPN_CRYPT_LANTERN` Flare deals **`4` Fire Damage** (1 Flare + 1 `WPN_RUSTED_BLADE` slash kills cleanly). Drops: `CON_ANTIDOTE_HERB` (`35%`) or `2–3 CON_GOLD_COIN`. |
| **`ENM_BONE_ARCHER`** (`4 HP`, `12×12` collider) | `IDLE` (`4 FPS`) / `REPOSITION` (`40 px/s` maintaining `64–120 px` distance; **retreats at `40 px/s` if `PLR_HERO` `< 40 px`**) -> `TELEGRAPH` (`0.65s` `telegraph_shoot` frames `0..2` kneel + `#FFF08A` arrowhead glint locking target aim vector) -> `SHOOT` (spawns `Area2D` bone arrow using `arrow_projectile` frame `2:5` at **`140 px/s`**, `SFX_BONE_ARROW`; non-tracking) -> `RECOVER` (`0.60s`) -> `HURT` / `DEAD` (`VFX_DEATH_POOF`, `SFX_ENEMY_DIE`). | `2 HP` arrow (parryable via `SHD_IRON_BUCKLER` `0.18s` timing for `4` reflected dmg). Falls in `2` `WPN_RUSTED_BLADE` hits (`1` Runed hit). Drops: `3–5 CON_GOLD_COIN` (`75%`). |

### 4.5 Wall Dart Trap Contract (`TRP_DART_WALL_W` & `TRP_DART_WALL_E`)

- **Positions:** `(3, 4)` (`(56, 72)`, fires East `+X`) and `(16, 4)` (`(264, 72)`, `flip_h = true`, fires West `-X`).
- **Fixed `2.20s` Cycle:**
  1. `IDLE` (`1.70s`): Frame `0` dark wall slit.
  2. `WARNING` (`0.40s`): Frame `1` crimson/amber pinhole flash telegraph.
  3. `FIRE` (`0.10s`): Frame `2` muzzle spark + `SFX_TRAP_TRIGGER` + spawns bone dart (`Area2D`, frame `3`, **`140 px/s`** horizontal velocity, **`2 HP`** damage).
- **Projectile Lifetime:** Destroys on Layer `1` (`world_solid`) collision (`VFX_HIT_SPARK`), or damages `PLR_HERO` (`player_hurtbox`), or reflects cleanly on `0.18s` `SHD_IRON_BUCKLER` parry.

### 4.6 Dynamic Bridge Lever Swap Contract (`PRP_LEVER_SWITCH` -> `BridgeLayer` + `GroundLayer`)

- **Trigger:** `PLR_HERO` enters `PRP_LEVER_SWITCH` `(9,8)` `Area2D` and presses `E` / `Enter`.
- **Atomic M6 Tile-Swap Sequence:**
  1. Guard: if `bridge_extended == true`, ignore (permanent once pulled).
  2. Set `bridge_extended = true`; swap `PRP_LEVER_SWITCH/Sprite2D` region to frame `1` (`Rect2(16, 0, 16, 16)` tilted right).
  3. Reveal visual planks: set **`BridgeLayer.visible = true`** (displays horizontal timber planks at `Vector2i(5, 11)` and `Vector2i(6, 11)`).
  4. Clear water collision on `GroundLayer`: replace `Vector2i(5, 11)` and `Vector2i(6, 11)` on `GroundLayer` with collision-free submerged water/stone tiles (`ground_layer.set_cell(cell, 0, SUBMERGED_NO_COLLISION_COORDS)`) so `physics_layer_0` no longer blocks `PLR_HERO` across `(5, 11)` and `(6, 11)`, while keeping all surrounding floodwater (`x=5..6, y=7..10` and `y=12..13`) solid.
  5. Play `SFX_PUZZLE_SOLVED` + spawn `VFX_DUST_PUFF` at bridge edges; persist `room_flags["R09_bridge_extended"] = true`.

### 4.7 Secret Wall Shimmer & Shatter Contract (`DOR_SECRET_WALL_N` at `(160, 0)`)

- **Passive Lantern Shimmer:** Each physics frame (or `Area2D` proximity body enter/exit), when `GameState.has_item("WPN_CRYPT_LANTERN")` and `PLR_HERO.global_position.distance_to(Vector2(160, 8)) <= 36.0`, `DOR_SECRET_WALL_N` gently pulses a `#F5C742` / `#FFF08A` highlight (`alpha`/`modulate` sine pulse on an overlay or shimmer tint) along the hairline cracks.
- **Shatter Trigger:** When `DOR_SECRET_WALL_N`'s `Area2D` detector (`Layer 7`) is hit by `player_hitbox` (`Sword Slash`, `Charged Spin`, or `Lantern Flare`):
  1. Swap `DOR_SECRET_WALL_N/Sprite2D` from Row 0 Col 0 (`Rect2(0, 0, 32, 32)`) to Row 0 Col 1 (`Rect2(32, 0, 32, 32)` shattered archway).
  2. Disable `DOR_SECRET_WALL_N/CollisionShape2D` (`disabled = true`, removing the `32 × 16` `offset (0, 8)` wall blocker).
  3. Enable `DOR_SECRET_WALL_N/TransitionTrigger` (`Area2D` -> `R13` *Secret Shadow Vault*).
  4. Spawn `VFX_DUST_PUFF` at `(152, 8)` & `(168, 8)` and play `SFX_SWORD_HIT` + `SFX_PUZZLE_SOLVED`.
  5. Persist `room_flags["R09_secret_wall_open"] = true`.

### 4.8 M6 Signal Contracts

| Emitter | Signal Signature | Listener(s) | Effect |
| :--- | :--- | :--- | :--- |
| `PLR_HERO` | `health_changed(current_hp: int, max_hp: int)` | `HUDLayer/ZoneA_HealthStamina` | Updates `UI_HUD_HEART` Full/Half/Empty frames. |
| `PLR_HERO` | `stamina_changed(current_sta: float, max_sta: float)` | `HUDLayer/ZoneA_HealthStamina` | Resizes `100 × 4 px` Stamina bar; flashes `#EB4B56` on guard break. |
| `PLR_HERO` | `mana_changed(current_mp: int, max_mp: int)` | `HUDLayer/ZoneB_Mana` | Updates `UI_HUD_MANA` Full/Half/Empty crystal frames. |
| `PLR_HERO` | `toxin_state_changed(active: bool, immune_remaining: float)` | `HUDLayer`, `AudioManager` | Tints heart rim / status feedback on Toxin ticks & cure. |
| `GameState` | `inventory_changed(keys: int, gold: int, equipped: Dictionary)` | `HUDLayer/ZoneC_Equipment`, `ZoneD_KeysGold` | Updates `UI_INVENTORY_SLOT` icons and `"K:X"` / `"G:XXX"` glyphs. |
| `PRP_LEVER_SWITCH` | `lever_pulled(lever_id: StringName)` | `R09_SunkenCistern` controller, `AudioManager` | Executes `BridgeLayer.visible = true` + `GroundLayer` tile swap + `SFX_PUZZLE_SOLVED`. |
| `PRP_CHEST_WOOD` | `chest_opened(chest_id: StringName, contents: Array)` | `GameState`, `AudioManager` | Awards `CON_ANCIENT_SHARD` #3 + `20 CON_GOLD_COIN`, `SFX_CHEST_OPEN` + `SFX_ITEM_PICKUP`. |
| `DOR_SECRET_WALL_N` | `secret_wall_shattered(target_room: StringName)` | `GameState`, `AudioManager` | Disables `32×16` collider, enables `R13` transition, plays `SFX_PUZZLE_SOLVED`. |
| `DOR_WOOD_OPEN_E` / `DOR_SECRET_WALL_N` | `room_transition_requested(target_room: StringName, spawn_marker: StringName)` | `WorldRoot` / `SceneManager` | Transitions cleanly to `R08` or `R13` (`SFX_DOOR_OPEN`). |
| `ENM_*` | `enemy_defeated(enemy_id: StringName, drop_pos: Vector2)` | `YSortEntities`, `AudioManager` | Spawns `VFX_DEATH_POOF` + rolled drop (`CON_ANTIDOTE_HERB` / `CON_GOLD_COIN`), plays `SFX_ENEMY_DIE`. |

---

## 5. Top `24 px` HUD, `Camera2D` Framing & Audio Bus Hierarchy

### 5.1 Top `24 px` HUD (`HUDLayer`, `CanvasLayer`, `layer = 10`)

Matches `design/art/UI_STYLE_GUIDE.md` §1 (`320 × 24 px` bar across `y = 0..23`):
- **Backdrop:** `ColorRect` `(0, 0, 320, 23)` in Obsidian Ink (`#120E18`) + `1 px` divider line at `y = 23` in Burnished Bronze (`#A3632C`).
- **`ZoneA_HealthStamina` (`x = 4..108`):**
  - `8× UI_HUD_HEART` (`16 × 16` cell, `11 px` horizontal step, `y = 1..16`) representing `16 HP` (Floor 2 state after `R06` `REL_HEART_VESSEL`).
  - `100 × 4 px` Stamina gauge (`y = 18..22`, `#4A465C` `1 px` border, `#1E1A2B` track, `#F5C742` fill + `#FFF08A` leading edge).
- **`ZoneB_Mana` (`x = 114..188`):** `6× UI_HUD_MANA` (`16 × 16` cell, `9 px` horizontal step, `y = 3..18`) representing `60 MP`.
- **`ZoneC_Equipment` (`x = 194..267`):** `3× UI_INVENTORY_SLOT` (`24 × 24` cell at `x = 194`, `219`, `244`, `y = 0..23`), displaying `WPN_RUSTED_BLADE` (`+4, +4`), `WPN_CRYPT_LANTERN` (`+4, +4`), and an empty Slot 3 until `SHD_IRON_BUCKLER` is found in `R13`.
- **`ZoneD_KeysGold` (`x = 272..316`):** `UI_FONT_BITMAP` `Sprite2D` glyph grid (`8 × 8 px` cells, preserving `UI_FONT_BITMAP.png.import` as `importer="texture"`) showing `"K:0"` (`y = 2..10`) and `"G:079"` (`y = 12..20`, Floor 1 fixed gold baseline).

### 5.2 `Camera2D` Offset & `24 px` Vertical Scroll Slack Contract

- **`anchor_mode`:** `0` (`CAMERA2D_ANCHOR_MODE_FIXED_TOP_LEFT`)
- **M5 Static Framing Position:** `Vector2(0, -24)` — renders world `y = -24 .. 215` into screen `y = 0 .. 239`.
  - Screen `y = 0..23` is covered by `HUDLayer`.
  - Screen `y = 24..239` (`216 px` = `13.5` tiles) cleanly frames world `y = 0..215`:
    - North `DOR_SECRET_WALL_N` (`y = 0..15`) and `WallCapLayer` row `-1` (`y = -16..-1` sits under HUD / top frame) remain **100% unobscured below `y = 24`**, with `R09` rows `0..13.5` visible in the vertical slice snapshot (`production/VERTICAL_SLICE_PREVIEW.png`).
- **Limits & M6 Scroll Slack:**
  - `limit_left = 0`, `limit_top = -24`, `limit_right = 320`, `limit_bottom = 240`.
  - In M6, attaching smooth vertical follow to `PLR_HERO` gives **`24 px` of vertical scroll slack (`Camera2D.y` smoothly clamping in `[-24 .. 0]`)** so moving south toward `PRP_URN_Gold` `(3, 13)` and `PRP_TORCH_SCONCE_SE` `(16, 13)` cleanly reveals row `13` and `WallCapLayer` south cap row `14` (`y = 224..239`).

### 5.3 Audio Bus Hierarchy & Complete `R09` Cue Map

- **Bus Layout (`resources/audio/default_bus_layout.tres`, wired in `project.godot` `[audio]`):**
  - Bus `0`: **`Master`** (`0.0 dB`) + `AudioEffectLimiter` (`ceiling_db = -1.0`, `enabled = true`).
  - Bus `1`: **`BGM`** (`volume_db = -6.0`, `send = &"Master"`).
  - Bus `2`: **`Ambience`** (`volume_db = -12.0`, `send = &"Master"`).
  - Bus `3`: **`SFX`** (`volume_db = 0.0`, `send = &"Master"`).
- **Continuous Room Streams (`AudioManager` in `R09_SunkenCistern.tscn`):**
  - `BGMPlayer` (`bus = &"BGM"`, `autoplay` omitted in `.tscn`): `res://assets/audio/bgm/BGM_FLOOR2_RELIQUARY.ogg` (`16.000s` seamless loop, `-14.0 LUFS`).
  - `AMBPlayer` (`bus = &"Ambience"`, `autoplay` omitted in `.tscn`): `res://assets/audio/ambience/AMB_CRYPT_DRIP.ogg` (`12.000s` seamless loop, `-14.1 LUFS`).
  - **Godot `4.7.2.stable` Playback Contract:** `R09_SunkenCistern.tscn` intentionally omits `autoplay = true` on `BGMPlayer` and `AMBPlayer` (avoiding a Godot `4.7.2.stable` `AudioStreamPlaybackOggVorbis` ObjectDB leak on immediate headless `--quit` exit, yielding `0` errors/warnings and `0` ObjectDB leaks). In M6, `AudioManager.gd` calls `BGMPlayer.play()` and `AMBPlayer.play()` on room entry (`_ready()`).
- **All `14` `SFX_*` Cues Exercised in `R09` (Bus `SFX`, `0.0 dB`):**

| # | Canonical SFX ID | Trigger Inside `R09` (*Sunken Cistern*) |
| :-: | :--- | :--- |
| 1 | `SFX_PLAYER_STEP` | `PLR_HERO` movement across flagstones and extended wooden bridge |
| 2 | `SFX_SWORD_SWING` | `PLR_HERO` normal slash or Charged Spin release |
| 3 | `SFX_SWORD_HIT` | Blade impact on `ENM_SLIME_OOZE`, `ENM_BONE_ARCHER`, `PRP_URN_*`, or `DOR_SECRET_WALL_N` |
| 4 | `SFX_PLAYER_HURT` | Damage from slime lunge, Toxin tick, bone arrow, or wall dart |
| 5 | `SFX_SHIELD_BLOCK` | Returning with `SHD_IRON_BUCKLER` (`R13`) to block/parry bone arrows or wall darts |
| 6 | `SFX_LANTERN_IGNITE` | Casting `WPN_CRYPT_LANTERN` Flare (`15 MP`) against `ENM_SLIME_OOZE` or `DOR_SECRET_WALL_N` |
| 7 | `SFX_ENEMY_HIT` | Non-lethal hit reaction on `ENM_SLIME_OOZE` or `ENM_BONE_ARCHER` |
| 8 | `SFX_ENEMY_DIE` | Defeating `ENM_SLIME_OOZE` or `ENM_BONE_ARCHER` (`VFX_DEATH_POOF`) |
| 9 | `SFX_BONE_ARROW` | `ENM_BONE_ARCHER` releasing `140 px/s` bone arrow after `0.65s` glint |
| 10 | `SFX_DOOR_OPEN` | Traversing `DOR_WOOD_OPEN_E` (`R08 <-> R09`) |
| 11 | `SFX_CHEST_OPEN` | Opening `PRP_CHEST_WOOD` at `(3, 11)` |
| 12 | `SFX_ITEM_PICKUP` | Collecting `CON_ANCIENT_SHARD` #3, `CON_GOLD_COIN`, or `CON_ANTIDOTE_HERB` |
| 13 | `SFX_PUZZLE_SOLVED` | Pulling `PRP_LEVER_SWITCH` bridge lever OR shattering `DOR_SECRET_WALL_N` |
| 14 | `SFX_TRAP_TRIGGER` | `TRP_DART_WALL_W` / `TRP_DART_WALL_E` firing `140 px/s` dart every `2.2s` |

*(Remaining 4 of 18 SFX—`SFX_WRAITH_CAST`, `SFX_BOSS_ROAR`, `SFX_DOOR_LOCKED`, and `SFX_UI_SELECT`—belong to Floor 3/Boss, locked key gates, and pause/menu overlays.)*

---

## 6. Performance Budget Alignment & M6 Execution Checklist

### 6.1 Performance Budget Alignment (`technical/PERFORMANCE_BUDGET.md`)

| Budget Metric | Hard Ceiling (`PERFORMANCE_BUDGET.md`) | `R09` Vertical Slice Allocation | Compliance Strategy |
| :--- | :---: | :---: | :--- |
| **Frame Time (60 FPS)** | `<= 16.67 ms` (`<= 6.0 ms` CPU, `<= 4.0 ms` GPU) | `~1.5 – 3.0 ms` projected | Single active room (`R09` only); lightweight 2D physics & timers. |
| **Active Draw Calls** | `<= 150` (`40–90` typical full game) | **`< 15` draw calls** | `4` `TileMapLayer`s batch cleanly against 1 `TS_FLOODED_RELIQUARY` atlas; `15` `YSort` entities + `1` HUD layer. |
| **Texture VRAM** | `<= 16 MiB` | `~0.5 MiB` in `R09` | `1×` native pixel sheets (`256×256` tileset, `16×16`–`192×144` sprites), `Nearest` filter, no mipmaps. |
| **System RAM** | `<= 350 MiB` (`201.71 MiB` idle baseline) | `~210 – 225 MiB` | Streamed `.ogg` BGM/AMB + small mono `.wav` SFX. |
| **Shaders / Lighting** | Zero heavy post-processing | `0` custom shaders | Standard `gl_compatibility` OpenGL 3.3 + sprite-based `VFX_TORCH_FLAME` / `LightingVFXLayer` nodes. |

### 6.2 M6 Vertical-Slice Execution Checklist (Post-M5)

1. **Core Autoloads & Save Flags:** Implement `GameState` (HP/MP/STA, inventory, Toxin/Immunity timers, `room_flags["R09_bridge_extended"]`, `room_flags["R09_secret_wall_open"]`) and `AudioManager.gd` (starts `BGMPlayer` `BGM_FLOOR2_RELIQUARY` + `AMBPlayer` `AMB_CRYPT_DRIP` on room entry `_ready()`, manages `SFX` `AudioStreamPlayer2D` / UI pool + bus ducking).
2. **`PLR_HERO.gd`:** Implement 8-way `96 px/s` movement, `WPN_RUSTED_BLADE` (`2` dmg, `0.04s` hitstop, `+2 MP`), Charged Spin (`3` dmg, `30 STA`), `WPN_CRYPT_LANTERN` Flare (`15 MP`, `4` Fire vs Slime), Dodge Roll (`44 px / 0.28s`, `0.18s` i-frames), `SHD_IRON_BUCKLER` parry (`0.18s`), and Toxin/Antidote quick-key `3`.
3. **Enemy & Trap Scripts:** Implement `ENM_SLIME_OOZE` (`0.50s` telegraph / `110 px/s` lunge / Toxin / `2×` Fire weakness), `ENM_BONE_ARCHER` (`< 40 px` retreat / `0.65s` glint / `140 px/s` arrow), and `TRP_DART_WALL` (`2.20s` cadence, `0.40s` pinhole flash, `140 px/s` dart).
4. **Interactive Mechanisms:** Wire `PRP_LEVER_SWITCH` -> `BridgeLayer.visible = true` + `GroundLayer` `(5,11)` & `(6,11)` collision-free swap; wire `DOR_SECRET_WALL_N` `36 px` lantern shimmer + shatter (`SFX_PUZZLE_SOLVED`, `VFX_DUST_PUFF`, `32×16` collider disable); wire `PRP_CHEST_WOOD` (`CON_ANCIENT_SHARD` #3 + `20` Gold) and `2× PRP_URN` drops.
5. **HUD & Camera Polish:** Connect `PLR_HERO` / `GameState` signals to `HUDLayer` zones A–D and enable clamped `Camera2D` vertical scroll slack (`y: [-24 .. 0]`).
6. **Playable Verification:** Run automated headless scene/logic tests + Windows x64 playable vertical-slice verification (`<= 16.6 ms` frame time, `< 15` draw calls, zero soft-locks across sealed SW moat `y=13`).
