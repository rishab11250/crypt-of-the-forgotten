# Room-by-Room Architectural Design (`R01`–`R20`) — *Crypt of the Forgotten*

## Owner Summary (Plain English)
This document is the complete **20-room architectural specification** for *Crypt of the Forgotten*. Every single room (`R01`–`R20`) matches `design/levels/dungeon_data.json` tile-for-tile (`16 × 16 px` per tile). All rooms respect the **top `24 px` (`1.5`-tile) HUD Safe Band** inside the `320 × 240 px` (`20 × 15` tile) internal viewport, use **2-tile (`32 px`) doorways** so movement never catches on walls, and have distinct landmarks, enemy placements, props, and traps.

---

## Viewport, HUD Safe Band & Grid Legend

### Screen & `24 px` Top HUD Framing Contract
- **Internal Viewport**: `320 × 240 px` (`20 × 15` tiles).
- **Top HUD Safe Band**: The top **`24 px` (`1.5` tiles)** is reserved permanently for `UI_HUD_HEART`, `UI_HUD_MANA`, stamina mini-gauge, equipped weapon/lantern/shield icons, key count, and Gold—leaving **`320 × 216 px`** (`20 × 13.5` tiles) of unobstructed playable space below the HUD.
  - **`centered` Rooms (`< 20 × 15` tiles, min `12 × 10`)**: Centered horizontally and vertically inside the `320 × 216 px` playable region below the `24 px` HUD band, surrounded by solid crypt wall/void border tiles so the HUD never overlaps any doorway or puzzle element.
  - **`single_screen` Rooms (`20 × 15` tiles)**: Fits the `320 × 240 px` screen; camera applies `-24 px` vertical offset (`y_offset = -24 px` or upper border cap framing) so row `0` north walls/doors remain cleanly visible below the `24 px` HUD strip.
  - **`scrolling_camera` Room (`R20`, `28 × 22` tiles)**: Smooth `Camera2D` clamped to `x: [0, 448]`, `y: [-24, 352]` so top walls and the northern altar stay clear of the `24 px` HUD band.

### ASCII Tile Legend (Matches `dungeon_data.json`)
- `#` = Solid wall or indestructible stone pillar
- `.` = Walkable floor (`TS_*`)
- `~` = Shallow floodwater / cistern channel (Floor 2)
- ` ` = Bottomless chasm void (Floor 3 `R15`)
- `D` = Open doorway (`DOR_WOOD_OPEN`) or secret wall (`DOR_SECRET_WALL`) (`2`-tile span)
- `L` = Locked / Puzzle / Boss gate (`DOR_PUZZLE_GATE`, `DOR_IRON_LOCKED`, `DOR_SILVER_LOCKED`, `DOR_SEAL_GATE`, `DOR_BOSS_GATE`) (`2`-tile span)
- `S` = Staircase between floors (`2`-tile span)
- `T` = Trap (`TRP_FLOOR_SPIKES`, `TRP_DART_WALL`, `TRP_POISON_VENT`)
- `P` = Interactive prop, shrine, brazier, lever, tablet, push-block, plate, crate, urn, or sarcophagus
- `E` = Enemy or Boss spawn point
- `I` = Chest, key pedestal, weapon, armor, relic, or shard

---

## Floor 1 — The Sunken Vestibule (`R01`–`R07`, `TS_CRYPT_STONE`)

### `R01`: Crypt Entrance Hall
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`16 × 12` tiles** (`256 × 192 px`)
- **Viewport & `24 px` HUD Framing**: `centered` inside `320 × 216 px` below the `24 px` top HUD band (`32 px` side margins, `12 px` bottom/top padding).
- **Player Spawn**: `(7.5, 8.5)` (initial game start with `starting_items = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]`)
- **Doors & Connections**:
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,5], [0,6]`) -> `R02` (*West Ossuary*)
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[15,5], [15,6]`) -> `R03` (*East Rest Alcove*)
- **Enemies**: None (Safe Orientation Hub)
- **Items / Drops**: `3x PRP_URN` at `(3,4)`, `(12,4)` (each drops `4 CON_GOLD_COIN`), `(12,10)` (empty); `1x PRP_CRATE` at `(3,8)` (drops `3 CON_GOLD_COIN`).
- **Props & POIs**: `PRP_LORE_TABLET` at `(7,2)` (*Oath of the Threshold*); `4x PRP_TORCH_SCONCE` at `(3,1)`, `(12,1)`, `(3,10)`, `(12,8)`.
- **Traps**: None.

```text
################
#..P........P..#
#......PP......#
#..............#
#..P........P..#
D..............D
D..............D
#..............#
#..P........P..#
#..............#
#..P........P..#
################
```

---

### `R02`: West Ossuary
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`18 × 13` tiles** (`288 × 208 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band (`16 px` side margins, `4 px` vertical padding).
- **Doors & Connections**:
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[17,5], [17,6]`) -> `R01` (*Crypt Entrance Hall*)
  - **North (`N`)**: `DOR_WOOD_OPEN` (`2`-tile span `[8,0], [9,0]`) -> `R04` (*Bone-Gate Puzzle Chamber*)
- **Enemies**:
  - `ENM_SKELETON` at `(7,2)`, patrol `[7,2] <-> [11,2]`
  - `ENM_SKELETON` at `(10,6)`, patrol `[8,6] <-> [13,6]`
- **Items**:
  - `PRP_CHEST_WOOD` at `(14,10)` containing `CON_HEAL_VIAL` + `12 CON_GOLD_COIN`
  - `CON_ANCIENT_SHARD` (**Shard #1**) at `(1,1)` tucked behind smashable `PRP_CRATE` cluster
- **Props & POIs**: `5x PRP_CRATE` at `(2,1)`, `(1,2)`, `(2,2)`, `(3,8)` (`3 CON_GOLD_COIN`), `(4,8)`; `2x PRP_SARCOPHAGUS` at `(5,3)`, `(11,3)`; `3x PRP_URN` at `(16,5)` (`3 CON_GOLD_COIN`), `(13,8)`, `(14,8)` (`3 CON_GOLD_COIN`); `2x PRP_TORCH_SCONCE` at `(16,1)`, `(3,10)`.
- **Traps**: None.

```text
########DD########
#IP.............P#
#PP....E.........#
#....PP....PP....#
#....PP....PP....#
#...............PD
#.........E......D
#................#
#..PP........PP..#
#................#
#..P..........I..#
#................#
##################
```

---

### `R03`: East Rest Alcove
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`14 × 12` tiles** (`224 × 192 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band (`48 px` side margins, `12 px` vertical padding).
- **Doors & Connections**:
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,5], [0,6]`) -> `R01` (*Crypt Entrance Hall*)
- **Enemies**: None (Safe Sanctuary)
- **Items**:
  - `PRP_CHEST_ORNATE` at `(6,5)` containing **`WPN_CRYPT_LANTERN`** (`guaranteed: true`, obtained prior to Floor 2)
- **Props & POIs**:
  - `PRP_SHRINE_HEAL` at `(6,2)` (Checkpoint + Offering Basin)
  - `PRP_LORE_TABLET` at `(6,9)` (*The Fallen Warden's Note* — clue for `R04` puzzle & lantern)
  - `2x PRP_TORCH_SCONCE` at `(3,1)`, `(10,1)`; `2x PRP_URN` at `(3,8)`, `(10,8)` (`4 CON_GOLD_COIN` each).
- **Traps**: None.

```text
##############
#..P......P..#
#.....PP.....#
#.....PP.....#
#............#
D.....I......#
D............#
#............#
#..P......P..#
#.....PP.....#
#............#
##############
```

---

### `R04`: Bone-Gate Puzzle Chamber
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen`; camera offset `-24 px` vertically frames row `0` (`DOR_PUZZLE_GATE`) cleanly below the `24 px` top HUD band.
- **Doors & Connections**:
  - **South (`S`)**: `DOR_WOOD_OPEN` (`2`-tile span `[9,14], [10,14]`) -> `R02` (*West Ossuary*)
  - **North (`N`)**: `DOR_PUZZLE_GATE` (`2`-tile span `[9,0], [10,0]`, unlocked by `PZL_R04_BONE_GATE`) -> `R05` (*Catacomb Gauntlet*)
- **Enemies**: None
- **Items**: `CON_GOLD_COIN` (`6`) inside `PRP_URN` at `(16,11)`.
- **Props & POIs (`PZL_R04_BONE_GATE`)**:
  - `2x PRP_PRESSURE_PLATE` at `(5,2)`, `(14,2)`
  - `2x PRP_PUSH_BLOCK` at `(6,7)`, `(13,7)`
  - `PRP_LEVER_SWITCH` at `(3,11)` (resets push blocks if unsolved)
  - `2x PRP_SARCOPHAGUS` at `(3,6)`, `(15,6)`; `3x PRP_TORCH_SCONCE` at `(3,1)`, `(16,1)`, `(16,13)`; `2x PRP_URN` at `(16,11)`, `(3,13)`.
- **Traps**: None.

```text
#########LL#########
#..P............P..#
#....P........P....#
#..................#
#......##..##......#
#..................#
#..PP..........PP..#
#.....P......P.....#
#..................#
#......##..##......#
#..................#
#..P............P..#
#..................#
#..P............P..#
#########DD#########
```

---

### `R05`: Catacomb Gauntlet
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen` with `-24 px` HUD-safe top margin so row `0` `DOR_IRON_LOCKED` remains unobscured.
- **Doors & Connections**:
  - **South (`S`)**: `DOR_PUZZLE_GATE` (`2`-tile span `[9,14], [10,14]`) -> `R04` (*Bone-Gate Puzzle Chamber*)
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[19,6], [19,7]`) -> `R06` (*Crypt-Keeper's Study*)
  - **North (`N`)**: `DOR_IRON_LOCKED` (`2`-tile span `[9,0], [10,0]`, requires `KEY_IRON_CRYPT`) -> `R07` (*Vestibule Stairwell*)
- **Enemies**:
  - `ENM_SKELETON` at `(3,3)`, patrol `[3,3] <-> [6,3]`
  - `ENM_SKELETON` at `(3,8)`, patrol `[3,8] <-> [8,8]`
  - `ENM_BONE_ARCHER` at `(16,3)`, patrol `[14,3] <-> [16,3]`
- **Items**: `PRP_CHEST_WOOD` at `(16,11)` containing `CON_ANCIENT_SHARD` (**Shard #2**) + `15 CON_GOLD_COIN`.
- **Props & POIs**: `2x PRP_CRATE` at `(3,10)` (`4 CON_GOLD_COIN`), `(3,11)`; `4x PRP_TORCH_SCONCE` at `(3,1)`, `(16,1)`, `(3,13)`, `(16,13)`.
- **Traps**: `5x TRP_FLOOR_SPIKES` at `(7,2)`, `(12,2)`, `(12,5)`, `(6,6)`, `(15,9)`.

```text
#########LL#########
#..P............P..#
#......T....T......#
#..E............E..#
#......#....#......#
#...........T......#
#.....T............D
#..................D
#..E........#......#
#...........#..T...#
#..P........#......#
#..P........#...I..#
#..................#
#..P............P..#
#########LL#########
```

---

### `R06`: Crypt-Keeper's Study
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`16 × 12` tiles** (`256 × 192 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,5], [0,6]`) -> `R05` (*Catacomb Gauntlet*)
- **Enemies**:
  - `ENM_SKELETON` at `(4,4)`, patrol `[4,4] <-> [4,7]`
  - `ENM_SKELETON` at `(11,4)`, patrol `[11,4] <-> [11,7]`
- **Items**:
  - `PRP_CHEST_ORNATE` at `(6,2)` containing **`KEY_IRON_CRYPT`**
  - `PRP_CHEST_ORNATE` at `(9,2)` containing **`REL_HEART_VESSEL`** (`+4 Max HP`)
  - `CON_GOLD_COIN` (`8`) inside `PRP_URN` at `(12,8)`
- **Props & POIs**: `PRP_SARCOPHAGUS` at `(7,5)`; `2x PRP_CRATE` at `(3,8)`, `(3,9)`; `2x PRP_URN` at `(12,8)`, `(12,9)`; `2x PRP_TORCH_SCONCE` at `(3,1)`, `(12,1)`.
- **Traps**: None.

```text
################
#..P........P..#
#.....I..I.....#
#..............#
#...E......E...#
D......PP......#
D..............#
#..............#
#..P........P..#
#..P........P..#
#..............#
################
```

---

### `R07`: Vestibule Stairwell
- **Floor / Tileset**: Floor 1 (`TS_CRYPT_STONE`)
- **Dimensions**: **`14 × 11` tiles** (`224 × 176 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band (`48 px` horizontal, `20 px` vertical margin).
- **Doors & Connections**:
  - **South (`S`)**: `DOR_IRON_LOCKED` (`2`-tile span `[6,10], [7,10]`, requires `KEY_IRON_CRYPT`) -> `R05` (*Catacomb Gauntlet*)
  - **Stairs (`DOWN`)**: `2`-tile span `[6,3], [7,3]` -> `R08` (*Reliquary Landing*, Floor 2)
- **Enemies**: None
- **Items**: `CON_GOLD_COIN` (`6`) inside `PRP_URN` at `(3,7)`.
- **Props & POIs**: `2x PRP_TORCH_SCONCE` at `(3,1)`, `(10,1)`; `2x PRP_URN` at `(3,7)`, `(10,7)`.
- **Traps**: None.

```text
##############
#..P......P..#
#............#
#.....SS.....#
#............#
#..#......#..#
#............#
#..P......P..#
#............#
#............#
######LL######
```

---

## Floor 2 — The Flooded Reliquary (`R08`–`R14`, `TS_FLOODED_RELIQUARY`)

### `R08`: Reliquary Landing
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`18 × 13` tiles** (`288 × 208 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **Stairs (`UP`)**: `2`-tile span `[8,2], [9,2]` -> `R07` (*Vestibule Stairwell*, Floor 1)
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,5], [0,6]`) -> `R09` (*Sunken Cistern*)
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[17,5], [17,6]`) -> `R10` (*Torch-Brazier Puzzle Room*)
- **Enemies**:
  - `ENM_SLIME_OOZE` at `(6,5)`, patrol `[5,5] <-> [7,5]`
  - `ENM_SLIME_OOZE` at `(11,5)`, patrol `[10,5] <-> [12,5]`
- **Items**: `CON_ANTIDOTE_HERB` inside `PRP_URN` at `(14,10)`; `CON_GOLD_COIN` (`5`) inside `PRP_CRATE` at `(3,10)`.
- **Props & POIs**: `2x PRP_TORCH_SCONCE` at `(3,1)`, `(14,1)`; `PRP_CRATE` at `(3,10)`; `PRP_URN` at `(14,10)`; 4 shallow floodwater basins (`~`).
- **Traps**: None.

```text
##################
#..P..........P..#
#.......SS.......#
#..~~~~....~~~~..#
#..~~~~....~~~~..#
D.....E....E.....D
D................D
#..~~~~....~~~~..#
#..~~~~....~~~~..#
#................#
#..P..........P..#
#................#
##################
```

---

### `R09`: Sunken Cistern
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen` with `-24 px` HUD-safe top margin keeping row `0` `DOR_SECRET_WALL` clear of HUD.
- **Doors & Connections**:
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[19,6], [19,7]`) -> `R08` (*Reliquary Landing*)
  - **North (`N`)**: `DOR_SECRET_WALL` (`2`-tile span `[9,0], [10,0]`, shimmer revealed by `WPN_CRYPT_LANTERN`) -> `R13` (*Secret Shadow Vault*)
- **Enemies**:
  - `ENM_SLIME_OOZE` at `(5,5)`, patrol `[4,5] <-> [7,5]`
  - `ENM_SLIME_OOZE` at `(9,11)`, patrol `[8,11] <-> [11,11]`
  - `ENM_BONE_ARCHER` at `(14,5)`, patrol `[13,5] <-> [15,5]`
- **Items**: `PRP_CHEST_WOOD` at `(3,11)` containing `CON_ANCIENT_SHARD` (**Shard #3**) + `20 CON_GOLD_COIN`.
- **Props & POIs**: `PRP_LEVER_SWITCH` at `(9,8)` (extends bridge across SW moat to Shard #3); `3x PRP_TORCH_SCONCE` at `(3,1)`, `(16,1)`, `(16,13)`; `2x PRP_URN` at `(16,11)` (`CON_ANTIDOTE_HERB`), `(3,13)` (`5 CON_GOLD_COIN`).
- **Traps**: `2x TRP_DART_WALL` at `(3,4)` (fires East) and `(16,4)` (fires West).

```text
#########DD#########
#..P............P..#
#..~~~~~~..~~~~~~..#
#..~~~~~~..~~~~~~..#
#..T............T..#
#....E........E....#
#..................D
#..~~~~......~~~~..D
#..~~~~..P...~~~~..#
#..~~~~......~~~~..#
#....~~......~~....#
#..I.~~..E...~~.P..#
#....~~......~~....#
#..P............P..#
####################
```

---

### `R10`: Torch-Brazier Puzzle Room
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen` with `-24 px` HUD-safe top margin keeping north `DOR_PUZZLE_GATE` clear of HUD.
- **Doors & Connections**:
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,6], [0,7]`) -> `R08` (*Reliquary Landing*)
  - **North (`N`)**: `DOR_PUZZLE_GATE` (`2`-tile span `[9,0], [10,0]`, unlocked by `PZL_R10_FOUR_BRAZIERS`) -> `R11` (*Cursed Treasury*)
  - **East (`E`)**: `DOR_PUZZLE_GATE` (`2`-tile span `[19,6], [19,7]`, unlocked by `PZL_R10_FOUR_BRAZIERS`) -> `R12` (*Warden's Barracks*)
- **Enemies**: None
- **Items**: `CON_MANA_FLASK` inside `PRP_URN` at `(3,13)`; `CON_GOLD_COIN` (`6`) inside `PRP_URN` at `(16,13)`.
- **Props & POIs (`PZL_R10_FOUR_BRAZIERS`)**:
  - `4x PRP_BRAZIER` at `(5,2)` (NW, order `1`), `(14,2)` (NE, order `2`), `(14,11)` (SE, order `3`), `(5,11)` (SW, order `4`)
  - `PRP_LORE_TABLET` at `(9,7)` (*Hymn of Four Flames*)
  - `2x PRP_URN` at `(3,13)`, `(16,13)`
- **Traps**: None.

```text
#########LL#########
#..................#
#....P........P....#
#..................#
#......~~..~~......#
#......~....~......#
D..................L
D........PP........L
#......~....~......#
#......~~..~~......#
#..................#
#....P........P....#
#..................#
#..P............P..#
####################
```

---

### `R11`: Cursed Treasury
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`16 × 12` tiles** (`256 × 192 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **South (`S`)**: `DOR_PUZZLE_GATE` (`2`-tile span `[7,11], [8,11]`) -> `R10` (*Torch-Brazier Puzzle Room*)
- **Enemies**:
  - `ENM_GARGOYLE` at `(3,4)` (`ambush_trigger: enter_56px_or_chest`)
  - `ENM_GARGOYLE` at `(12,4)` (`ambush_trigger: enter_56px_or_chest`)
- **Items**:
  - `PRP_CHEST_ORNATE` at `(5,2)` containing **`WPN_RUNED_LONGSWORD`**
  - `PRP_CHEST_ORNATE` at `(10,2)` containing `CON_MANA_FLASK` + `20 CON_GOLD_COIN`
- **Props & POIs**: `2x PRP_TORCH_SCONCE` at `(3,1)`, `(12,1)`; `2x PRP_URN` at `(3,9)`, `(12,9)` (`5 CON_GOLD_COIN`); central `2×1` stone pillar `(7..8,5)` + side columns `(3,7)`, `(12,7)`.
- **Traps**: None.

```text
################
#..P........P..#
#....I....I....#
#..............#
#..E........E..#
#......##......#
#..............#
#..#........#..#
#..............#
#..P........P..#
#..............#
#######LL#######
```

---

### `R12`: Warden's Barracks
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen` with `-24 px` HUD-safe top margin so the mini-boss arena and north chest stay clear of the HUD.
- **Doors & Connections**:
  - **West (`W`)**: `DOR_PUZZLE_GATE` (`2`-tile span `[0,6], [0,7]`) -> `R10` (*Torch-Brazier Puzzle Room*)
  - **South (`S`)**: `DOR_SILVER_LOCKED` (`2`-tile span `[9,14], [10,14]`, requires `KEY_SILVER_RELIQUARY`) -> `R14` (*Reliquary Descent*)
- **Enemies**:
  - `ENM_WARDEN_KNIGHT` (*Sir Vaelor*, Mini-Boss, `24 HP`) at `(9,6)`, drops **`KEY_SILVER_RELIQUARY`** + `15 CON_GOLD_COIN`
- **Items**: `PRP_CHEST_WOOD` at `(8,2)` containing `CON_HEAL_VIAL` + `15 CON_GOLD_COIN`.
- **Props & POIs**: `2x PRP_SARCOPHAGUS` at `(5,4)`, `(13,4)`; `2x PRP_CRATE` at `(3,11)` (`CON_ANTIDOTE_HERB`), `(16,11)`; `4x PRP_TORCH_SCONCE` at `(3,1)`, `(16,1)`, `(3,13)`, `(16,13)`.
- **Traps**: None.

```text
####################
#..P............P..#
#.......I..........#
#..................#
#....PP......PP....#
#..................#
L........E.........#
L..................#
#..................#
#....#........#....#
#..................#
#..P............P..#
#..................#
#..P............P..#
#########LL#########
```

---

### `R13`: Secret Shadow Vault *(Optional Secret Room)*
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`14 × 11` tiles** (`224 × 176 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **South (`S`)**: `DOR_SECRET_WALL` (`2`-tile span `[6,10], [7,10]`) -> `R09` (*Sunken Cistern*)
- **Enemies**: None (Reward Sanctuary)
- **Items**:
  - `PRP_CHEST_ORNATE` at `(4,2)` containing **`REL_SHADOW_CLOAK`**
  - `PRP_CHEST_ORNATE` at `(9,2)` containing **`SHD_IRON_BUCKLER`**
  - `PRP_CHEST_WOOD` at `(6,4)` containing `CON_ANCIENT_SHARD` (**Shard #4**) + `25 CON_GOLD_COIN`
- **Props & POIs**: `2x PRP_BRAZIER` at `(3,1)`, `(10,1)`; `2x PRP_URN` at `(3,8)`, `(10,8)`.
- **Traps**: None.

```text
##############
#..P......P..#
#...I....I...#
#............#
#.....I......#
#............#
#..#......#..#
#............#
#..P......P..#
#............#
######DD######
```

---

### `R14`: Reliquary Descent
- **Floor / Tileset**: Floor 2 (`TS_FLOODED_RELIQUARY`)
- **Dimensions**: **`14 × 11` tiles** (`224 × 176 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **North (`N`)**: `DOR_SILVER_LOCKED` (`2`-tile span `[6,0], [7,0]`, requires `KEY_SILVER_RELIQUARY`) -> `R12` (*Warden's Barracks*)
  - **Stairs (`DOWN`)**: `2`-tile span `[6,6], [7,6]` -> `R15` (*Sanctum Antechamber*, Floor 3)
- **Enemies**: None
- **Items**: `CON_ANTIDOTE_HERB` inside `PRP_URN` at `(3,8)`; `CON_GOLD_COIN` (`6`) inside `PRP_URN` at `(10,8)`.
- **Props & POIs**: `2x PRP_TORCH_SCONCE` at `(3,2)`, `(10,2)`; `2x PRP_URN` at `(3,8)`, `(10,8)`.
- **Traps**: None.

```text
######LL######
#............#
#..P......P..#
#............#
#..#......#..#
#............#
#.....SS.....#
#............#
#..P......P..#
#............#
##############
```

---

## Floor 3 — The Forgotten Sanctum (`R15`–`R20`, `TS_SANCTUM_MARBLE`)

### `R15`: Sanctum Antechamber
- **Floor / Tileset**: Floor 3 (`TS_SANCTUM_MARBLE`)
- **Dimensions**: **`18 × 13` tiles** (`288 × 208 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **Stairs (`UP`)**: `2`-tile span `[8,9], [9,9]` -> `R14` (*Reliquary Descent*, Floor 2)
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,5], [0,6]`) -> `R16` (*Ritual Pillar Puzzle*)
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[17,5], [17,6]`) -> `R17` (*Ash Gallery*)
  - **North (`N`)**: `DOR_SEAL_GATE` (`2`-tile span `[8,0], [9,0]`, requires `KEY_SANCTUM_SEAL`) -> `R18` (*Pre-Boss Sanctuary*)
- **Enemies**: `2x ENM_WRAITH` at `(5,3)` and `(12,3)`.
- **Items**: `CON_MANA_FLASK` inside `PRP_URN` at `(3,10)`; `CON_GOLD_COIN` (`10`) inside `PRP_URN` at `(14,10)`.
- **Props & POIs**: `4x PRP_TORCH_SCONCE` at `(3,1)`, `(14,1)`, `(3,8)`, `(14,8)`; `2x PRP_URN` at `(3,10)`, `(14,10)`; twin `2×2` chasm voids (` `) at `[4..5,5..6]` and `[12..13,5..6]`.
- **Traps**: None.

```text
########LL########
#..P..........P..#
#................#
#....E......E....#
#................#
D...  ......  ...D
D...  ......  ...D
#................#
#..P..........P..#
#.......SS.......#
#..P..........P..#
#................#
##################
```

---

### `R16`: Ritual Pillar Puzzle
- **Floor / Tileset**: Floor 3 (`TS_SANCTUM_MARBLE`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen` with `-24 px` HUD-safe top margin keeping the north `KEY_SANCTUM_SEAL` dais clear of HUD.
- **Doors & Connections**:
  - **East (`E`)**: `DOR_WOOD_OPEN` (`2`-tile span `[19,6], [19,7]`) -> `R15` (*Sanctum Antechamber*)
- **Enemies**: None
- **Items**:
  - `PRP_CHEST_ORNATE` at `(9,2)` containing **`KEY_SANCTUM_SEAL`** (`requires_puzzle: PZL_R16_THREE_SEALS`)
  - `CON_GOLD_COIN` (`10`) inside `PRP_URN` at `(16,11)`
- **Props & POIs (`PZL_R16_THREE_SEALS`)**:
  - `3x PRP_LEVER_SWITCH` at `(4,5)` (*Ash*, order `1`), `(9,5)` (*Crown*, order `2`), `(14,5)` (*Vigil*, order `3`)
  - `PRP_LORE_TABLET` at `(9,7)` (*Canticle of the Three Seals*)
  - `4x PRP_BRAZIER` at `(3,1)`, `(16,1)`, `(3,11)`, `(16,13)`; `2x PRP_URN` at `(16,11)`, `(3,13)`.
- **Traps**: None.

```text
####################
#..P............P..#
#........I.........#
#..................#
#..................#
#...P....P....P....#
#..................D
#........PP........D
#..................#
#...#....#....#....#
#..................#
#..P............P..#
#..................#
#..P............P..#
####################
```

---

### `R17`: Ash Gallery
- **Floor / Tileset**: Floor 3 (`TS_SANCTUM_MARBLE`)
- **Dimensions**: **`20 × 15` tiles** (`320 × 240 px`)
- **Viewport & `24 px` HUD Framing**: `single_screen` with `-24 px` HUD-safe top margin keeping north treasure chests clear of HUD.
- **Doors & Connections**:
  - **West (`W`)**: `DOR_WOOD_OPEN` (`2`-tile span `[0,6], [0,7]`) -> `R15` (*Sanctum Antechamber*)
- **Enemies**:
  - `2x ENM_WRAITH` at `(4,6)` and `(15,6)`
  - `1x ENM_GARGOYLE` at `(9,5)` (`ambush_trigger: enter_56px`)
- **Items**:
  - `PRP_CHEST_ORNATE` at `(6,2)` containing **`ARM_WARDEN_PLATE`**
  - `PRP_CHEST_ORNATE` at `(13,2)` containing **`REL_EMBER_RING`**
  - `CON_ANTIDOTE_HERB` inside `PRP_URN` at `(3,12)`; `CON_GOLD_COIN` (`20`) inside `PRP_URN` at `(16,12)`
- **Props & POIs**: `2x PRP_TORCH_SCONCE` at `(3,1)`, `(16,1)`; `2x PRP_URN` at `(3,12)`, `(16,12)`.
- **Traps**: `4x TRP_POISON_VENT` at `(5,4)`, `(14,4)`, `(5,10)`, `(14,10)`.

```text
####################
#..P............P..#
#.....I......I.....#
#..................#
#....T........T....#
#........E.........#
D...E..........E...#
D..................#
#....#........#....#
#..................#
#....T........T....#
#..................#
#..P............P..#
#..................#
####################
```

---

### `R18`: Pre-Boss Sanctuary
- **Floor / Tileset**: Floor 3 (`TS_SANCTUM_MARBLE`)
- **Dimensions**: **`18 × 14` tiles** (`288 × 224 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band (`16 px` side margins, `0–8 px` vertical frame keeping `DOR_BOSS_GATE` visible).
- **Doors & Connections**:
  - **South (`S`)**: `DOR_SEAL_GATE` (`2`-tile span `[8,13], [9,13]`, requires `KEY_SANCTUM_SEAL`) -> `R15` (*Sanctum Antechamber*)
  - **East (`E`)**: `DOR_SECRET_WALL` (`2`-tile span `[17,6], [17,7]`, revealed by `WPN_CRYPT_LANTERN`) -> `R19` (*High Crypt Overlook*)
  - **North (`N`)**: `DOR_BOSS_GATE` (`2`-tile span `[8,0], [9,0]`, requires `KEY_BOSS_CROWN`) -> `R20` (*The Forgotten King's Sanctum*)
- **Enemies**: None (Final Safe Preparation Sanctuary)
- **Items**: `PRP_CHEST_ORNATE` at `(8,2)` containing **`KEY_BOSS_CROWN`**.
- **Props & POIs**: `PRP_LORE_TABLET` at `(8,4)` (*Malakor's Confession*); `PRP_SHRINE_HEAL` at `(8,6)` (Final Checkpoint + Shard Tempering + Shop Basin); `2x PRP_BRAZIER` at `(3,1)`, `(14,1)`; `2x PRP_URN` at `(3,10)` (`5 CON_GOLD_COIN`), `(14,10)`.
- **Traps**: None.

```text
########LL########
#..P..........P..#
#.......I........#
#................#
#.......PP.......#
#................#
#.......PP.......D
#.......PP.......D
#................#
#..#..........#..#
#..P..........P..#
#................#
#................#
########LL########
```

---

### `R19`: High Crypt Overlook *(Optional Secret Room)*
- **Floor / Tileset**: Floor 3 (`TS_SANCTUM_MARBLE`)
- **Dimensions**: **`18 × 13` tiles** (`288 × 208 px`)
- **Viewport & `24 px` HUD Framing**: `centered` below the `24 px` top HUD band.
- **Doors & Connections**:
  - **West (`W`)**: `DOR_SECRET_WALL` (`2`-tile span `[0,5], [0,6]`) -> `R18` (*Pre-Boss Sanctuary*)
- **Enemies**: `3x ENM_SKELETON` (Elite Variant, `8 HP` each) at `(4,4)`, `(13,4)`, `(8,5)`.
- **Items**:
  - `PRP_CHEST_WOOD` at `(4,2)` containing `CON_HEAL_VIAL`
  - `PRP_CHEST_ORNATE` at `(8,2)` containing `CON_ANCIENT_SHARD` (**Shard #5**)
  - `PRP_CHEST_WOOD` at `(13,2)` containing `CON_MANA_FLASK` + `25 CON_GOLD_COIN`
- **Props & POIs**: `2x PRP_SARCOPHAGUS` at `(5,7)`, `(11,7)`; `2x PRP_TORCH_SCONCE` at `(3,1)`, `(14,1)`; `2x PRP_URN` at `(3,9)`, `(14,9)`.
- **Traps**: None.

```text
##################
#..P..........P..#
#...I...I....I...#
#................#
#...E........E...#
D.......E........#
D................#
#....PP....PP....#
#................#
#..P..........P..#
#................#
#................#
##################
```

---

### `R20`: The Forgotten King's Sanctum *(Final Boss Arena)*
- **Floor / Tileset**: Floor 3 (`TS_SANCTUM_MARBLE`)
- **Dimensions**: **`28 × 22` tiles** (`448 × 352 px`)
- **Viewport & `24 px` HUD Framing**: `scrolling_camera` clamped to `x: [0, 448]`, `y: [-24, 352]` so the top `24 px` HUD band never obscures the northern Sanctum Ascension Altar or top walls.
- **Player Spawn**: `(13.5, 19.0)`
- **Doors & Connections**:
  - **South (`S`)**: `DOR_BOSS_GATE` (`2`-tile span `[13,21], [14,21]`, requires `KEY_BOSS_CROWN`, locks behind `PLR_HERO` during combat) -> `R18` (*Pre-Boss Sanctuary*)
- **Boss & Enemies**:
  - **`BOSS_FORGOTTEN_KING`** (`60 HP`, 3 phases) at `(13,6)`
  - `2x ENM_SKELETON` (`spawn_trigger: phase_2_summon`) at `(3,10)` and `(24,10)`
- **Items**: None (post-victory Sanctuary Altar appraisal trigger)
- **Props & POIs**:
  - `PRP_LORE_TABLET` at `(13,2)` (*Sanctum Ascension Altar*, post-victory trigger)
  - `4x PRP_BRAZIER` (`ignite_phase: 2`) at `(3,3)`, `(24,3)`, `(3,18)`, `(24,18)`
  - `2x PRP_SARCOPHAGUS` at `(2,10)`, `(25,10)`
  - `4` indestructible `2 × 2` cover pillars (`#`) at `[6..7,7..8]`, `[20..21,7..8]`, `[6..7,14..15]`, `[20..21,14..15]`
- **Traps**: None.

```text
############################
#..........................#
#...........PPPP...........#
#..P....................P..#
#..........................#
#..........................#
#............E.............#
#.....##............##.....#
#.....##............##.....#
#..........................#
#.PE....................EP.#
#.P......................P.#
#..........................#
#..........................#
#.....##............##.....#
#.....##............##.....#
#..........................#
#..........................#
#..P....................P..#
#..........................#
#..........................#
#############LL#############
```
