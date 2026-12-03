# Puzzle & Secret Design — *Crypt of the Forgotten*

## Owner Summary (Plain English)
Puzzles in *Crypt of the Forgotten* are **spatial, visual, and fair**. Players never need to guess obscure riddles or hunt through walls blindly. Every puzzle sits in a safe or cleared chamber with an in-room or nearby stone tablet (`PRP_LORE_TABLET`) giving a plain clue, clear audio/visual feedback (`SFX_PUZZLE_SOLVED`, `VFX_TORCH_FLAME`, `VFX_DUST_PUFF`), and an instant reset rule so mistakes never cause frustration or soft-locks.

---

## 1. Master Puzzle & Secret Ledger

| ID / Location | Name | Room | Type | Prerequisite | Reward / Unlocks | Reset / Anti-Softlock Rule |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **`PZL_R04_BONE_GATE`** | *Twin Bone-Gate Plates* | `R04` | Push-block -> Pressure plate | None | Opens `DOR_PUZZLE_GATE` (`R04 -> R05`) | Pull `PRP_LEVER_SWITCH` at `(3,11)` or exit/re-enter `R04` (only while unsolved). |
| **Bridge Mechanism** | *Sunken Cistern Sluice* | `R09` | Bridge toggle lever | None | Extends stone bridge across SW moat to `CON_ANCIENT_SHARD` #3 | Permanent once pulled; clear click + stone rumble. |
| **`PZL_R10_FOUR_BRAZIERS`** | *Hymn of Four Flames* | `R10` | Ordered brazier lighting | `WPN_CRYPT_LANTERN` (`R03`) | Opens both `DOR_PUZZLE_GATE` exits (`R10 -> R11`, `R10 -> R12`) | Wrong order snuffs lit braziers (`VFX_DUST_PUFF`) for instant retry. |
| **`PZL_R16_THREE_SEALS`** | *Canticle of the Three Seals* | `R16` | Ordered 3-lever sequence | None | Unlocks `PRP_CHEST_ORNATE` at `(9,2)` containing `KEY_SANCTUM_SEAL` | Wrong order resets levers (`VFX_DUST_PUFF`) for instant retry. |
| **Secret Wall #1** | *Cistern Shadow Masonry* | `R09 -> R13` | Cracked `DOR_SECRET_WALL` | `WPN_CRYPT_LANTERN` light + attack | Opens `R13` (`SHD_IRON_BUCKLER`, `REL_SHADOW_CLOAK`, Shard #4) | Shimmers in lantern radius; stays open permanently once shattered. |
| **Secret Wall #2** | *Sanctum Overlook Masonry* | `R18 -> R19` | Cracked `DOR_SECRET_WALL` | `WPN_CRYPT_LANTERN` light + attack | Opens `R19` (`CON_HEAL_VIAL`, `CON_MANA_FLASK`, Shard #5) | Shimmers in lantern radius; stays open permanently once shattered. |

---

## 2. Detailed Puzzle Breakdowns

### Puzzle 1: `PZL_R04_BONE_GATE` — Twin Bone-Gate Plates (`R04`)
- **Room Context**: `20 × 15` single-screen room (`R04`), zero enemies, calm pacing breather after `R02`.
- **Player Clues**:
  1. In `R03` (*East Rest Alcove*), `PRP_LORE_TABLET` (*The Fallen Warden's Note*) reads: *"In the West Bone-Gate (`R04`), weight holds the twin stones silent—shift the block where the dust lies thickest."*
  2. Visually, the two `PRP_PRESSURE_PLATE` tiles at **`(5, 2)`** and **`(14, 2)`** glow faintly with carved rune borders, while the two heavy stone `PRP_PUSH_BLOCK` props start symmetrically at **`(6, 7)`** and **`(13, 7)`**.
  3. Two central `2 × 2` pillar clusters at rows `4` and `9` (`x = 7..8` and `11..12`) naturally frame the left and right push lanes.
- **Exact Mechanics & Solution**:
  - Walking steadily against a `PRP_PUSH_BLOCK` for `0.20s` slides it **1 tile (`16 px`)** in that cardinal direction (`SFX_PLAYER_STEP` stone scrape), provided the target tile is walkable (`.` and unoccupied).
  - **Left Block `(6, 7)` -> Plate `(5, 2)`**: Push `1` tile West to `(5, 7)`, then push `5` tiles North along column `5` onto `(5, 2)`. *(Clean straight path!)*
  - **Right Block `(13, 7)` -> Plate `(14, 2)`**: Push `1` tile East to `(14, 7)`, then push `5` tiles North along column `14` onto `(14, 2)`.
  - Once **both** plates are depressed simultaneously, `SFX_PUZZLE_SOLVED` + `SFX_DOOR_OPEN` play and the north `DOR_PUZZLE_GATE` (`[9,0], [10,0]`) opens permanently.
- **Failure & Reset Rules**:
  - If the player pushes a block into a wall or corner, pulling **`PRP_LEVER_SWITCH` at `(3, 11)`** (or leaving south to `R02` and returning) instantly slides both blocks back to `(6, 7)` and `(13, 7)` with `VFX_DUST_PUFF`—zero soft-locks possible.
  - Once solved, the blocks lock onto the plates and the reset lever disables so the gate never re-closes.

---

### Mechanism 2: Sunken Cistern Bridge Lever (`R09`)
- **Room Context**: `20 × 15` Flooded Reliquary room with `2x ENM_SLIME_OOZE`, `1x ENM_BONE_ARCHER`, and two `TRP_DART_WALL` traps.
- **Player Clues**:
  - From the east side of `R09`, the player clearly sees a `PRP_CHEST_WOOD` sitting isolated in the SW quadrant at **`(3, 11)`** behind a sealed flooded moat (`x = 3..6, y = 7..8`, `x = 1..6, y = 9` flush to the west wall, and `x = 5..6, y = 10..13` flush to the south wall—zero bypass around the west or south edge), and a prominent `PRP_LEVER_SWITCH` on the central stone island at **`(9, 8)`**.
- **Exact Mechanics & Solution**:
  1. Clear or evade the cistern slimes and `ENM_BONE_ARCHER`, watching the `0.40s` pinhole flashes on the `TRP_DART_WALL` traps at `(3, 4)` and `(16, 4)`.
  2. Interact (`E`) with `PRP_LEVER_SWITCH` at **`(9, 8)`**.
  3. Stone bridge slabs rise across `(5, 11)` and `(6, 11)` (`SFX_PUZZLE_SOLVED`), linking the central floor directly to the SW chest at `(3, 11)`.
  4. Open `PRP_CHEST_WOOD` to claim **`CON_ANCIENT_SHARD` (#3)** + **`20 CON_GOLD_COIN`**.
- **Failure & Reset Rules**: Cannot fail; bridge remains permanently extended once raised.

---

### Puzzle 3: `PZL_R10_FOUR_BRAZIERS` — Hymn of Four Flames (`R10`)
- **Room Context**: `20 × 15` dark flooded sanctuary chamber (`R10`), zero enemies, 4 unlit `PRP_BRAZIER` pedestals arranged around a shallow water ring (`y = 4..9`) and a central `PRP_LORE_TABLET` at `(9, 7)`.
- **Player Clues**:
  - Entering `R10` triggers a warm subtle glint on `PRP_LORE_TABLET` at **`(9, 7)`** (*Hymn of Four Flames*):
    > *"From coldest north to setting west, wake the hearth in clockwise rest. Only living flame (`WPN_CRYPT_LANTERN`) unlocks the armory and the Captain's hall."*
  - **Geographic Compass Hint**: In top-down crypt orientation, North = top, East = right, South = bottom, West = left. Starting from the top-left ("coldest north" corner) and moving clockwise gives the exact 4-corner loop.
- **Exact Mechanics & Solution**:
  - Equip/trigger `WPN_CRYPT_LANTERN` Flare (`15 MP`, `48 px` flame wave) near each unlit `PRP_BRAZIER` (note: `PRP_URN` at `(3, 13)` holds a `CON_MANA_FLASK` in case the player arrives low on MP, and `R08` enemies restore MP on sword hits).
  - Light the 4 braziers in strict **clockwise order**:
    1. **Order 1 (NW)**: `(5, 2)` — ignites (`SFX_LANTERN_IGNITE`, `VFX_TORCH_FLAME`)
    2. **Order 2 (NE)**: `(14, 2)` — ignites
    3. **Order 3 (SE)**: `(14, 11)` — ignites
    4. **Order 4 (SW)**: `(5, 11)` — ignites
  - On the 4th ignition, `SFX_PUZZLE_SOLVED` + `SFX_DOOR_OPEN` sound and **both** `DOR_PUZZLE_GATE` exits—North `[9,0],[10,0]` to `R11` (Cursed Treasury) and East `[19,6],[19,7]` to `R12` (Warden's Barracks)—open permanently.
- **Failure & Reset Rules**:
  - Lighting any brazier out of sequence plays a low stone thud (`SFX_DOOR_LOCKED`) and harmlessly snuffs all lit braziers (`VFX_DUST_PUFF`), letting the player restart immediately with zero damage or penalty.

---

### Puzzle 4: `PZL_R16_THREE_SEALS` — Canticle of the Three Seals (`R16`)
- **Room Context**: `20 × 15` pale marble chamber (`R16`), zero enemies, containing 3 rune-marked `PRP_LEVER_SWITCH` pillars across row `5`, a `PRP_LORE_TABLET` at `(9, 7)`, and a sealed `PRP_CHEST_ORNATE` on the north dais at `(9, 2)`.
- **Player Clues**:
  - `PRP_LORE_TABLET` at **`(9, 7)`** (*Canticle of the Three Seals*) states explicitly:
    > *"First Ash, then Crown, then Vigil last—turn the three pillars (`PRP_LEVER_SWITCH`) as the King's reign passed."*
  - Each of the 3 pillars (`y = 5`) displays a matching visual rune carving (and inspect tooltip when approached):
    - Left `(4, 5)`: **Ash** (order `1`)
    - Center `(9, 5)`: **Crown** (order `2`)
    - Right `(14, 5)`: **Vigil** (order `3`)
- **Exact Mechanics & Solution**:
  1. Interact (`E`) with the **West pillar ("Ash")** at `(4, 5)` -> locks down with a golden rune glow (`SFX_UI_SELECT`).
  2. Interact (`E`) with the **Center pillar ("Crown")** at `(9, 5)` -> locks down.
  3. Interact (`E`) with the **East pillar ("Vigil")** at `(14, 5)` -> locks down.
  4. `SFX_PUZZLE_SOLVED` + `SFX_CHEST_OPEN` chime as the protective seal on `PRP_CHEST_ORNATE` at **`(9, 2)`** drops, allowing the player to claim **`KEY_SANCTUM_SEAL`**, which unlocks `DOR_SEAL_GATE` in `R15` leading to `R18`.
- **Failure & Reset Rules**:
  - Pulling the levers out of order emits a muted clank (`SFX_DOOR_LOCKED`), releases all previously pulled levers with `VFX_DUST_PUFF`, and resets cleanly for an instant retry.

---

### Secret Walls (`DOR_SECRET_WALL`): `R09 -> R13` and `R18 -> R19`
- **Visual & Audio Clue**:
  - Both walls (`R09` north wall `[9,0],[10,0]` and `R18` east wall `[17,6],[17,7]`) look like normal wall masonry from afar (`TS_FLOODED_RELIQUARY` / `TS_SANCTUM_MARBLE`) with subtle mortar hairline cracks.
  - Whenever `PLR_HERO` approaches within **`WPN_CRYPT_LANTERN`'s `36 px` (`2.25`-tile) passive light radius**, the cracked brick edges catch a faint warm shimmer.
- **How to Open**:
  - Strike the cracked 2-tile wall span with a **Sword Slash**, **Charged Spin**, or **Lantern Flare** (`WPN_CRYPT_LANTERN`).
  - The masonry crumbles (`VFX_DUST_PUFF`, `SFX_PUZZLE_SOLVED`), converting the span into an open `2`-tile archway (`DOR_SECRET_WALL` open state) permanently.
- **Why Optional & Fair**:
  - **`R13` (Secret Shadow Vault)**: Rewards `SHD_IRON_BUCKLER`, `REL_SHADOW_CLOAK`, `CON_ANCIENT_SHARD` #4, and `25 CON_GOLD_COIN`.
  - **`R19` (High Crypt Overlook)**: Rewards `CON_HEAL_VIAL`, `CON_MANA_FLASK`, `CON_ANCIENT_SHARD` #5, and `25 CON_GOLD_COIN` behind 3 Elite `ENM_SKELETON` guards.
  - Neither room blocks any mandatory key or progression door.
