# Dungeon Layout & Connectivity — *Crypt of the Forgotten*

## Owner Summary (Plain English)
This document is the **blueprint of how all 20 rooms connect**. It lists every doorway, staircase, lock, and secret wall in the crypt, proves that every mandatory key and puzzle tool is reachable *before* the door it unlocks, and demonstrates mathematically that a player can never get permanently stuck ("soft-locked") anywhere in the game. All room IDs, door types, and tile coordinates match `design/levels/dungeon_data.json` and pass automated verification (`tools/validate_levels.py`).

---

## 1. Door Type Contract (`DOR_*` — All 7 Canonical Types)

Every doorway across all 20 rooms spans **exactly 2 tiles (`32 px`)** centered on the border wall so `PLR_HERO`'s `12 × 12 px` collider passes smoothly without catching on corners.

| Canonical Door ID | Grid Symbol | Placement Style | Behavior & Unlock Rule |
| :--- | :---: | :--- | :--- |
| **`DOR_WOOD_OPEN`** | `D` | Unlocked timber archway | Always passable; opens automatically or on approach (`SFX_DOOR_OPEN`). |
| **`DOR_PUZZLE_GATE`** | `L` | Iron rune portcullis | Locked until its linked room puzzle (`PZL_R04_BONE_GATE` or `PZL_R10_FOUR_BRAZIERS`) is solved; opens permanently afterward (`SFX_PUZZLE_SOLVED`). |
| **`DOR_IRON_LOCKED`** | `L` | Heavy iron double-door | Requires `KEY_IRON_CRYPT` (from `R06`) to unlock `R05 <-> R07`. |
| **`DOR_SILVER_LOCKED`** | `L` | Engraved silver gate | Requires `KEY_SILVER_RELIQUARY` (dropped by `ENM_WARDEN_KNIGHT` in `R12`) to unlock `R12 <-> R14`. |
| **`DOR_SEAL_GATE`** | `L` | Pale Sanctum barrier | Requires `KEY_SANCTUM_SEAL` (awarded by `R16` puzzle) to unlock `R15 <-> R18`. |
| **`DOR_BOSS_GATE`** | `L` | Gilded crown archway | Requires `KEY_BOSS_CROWN` (from `R18`) to unlock `R18 <-> R20`. Locks behind `PLR_HERO` during `BOSS_FORGOTTEN_KING` combat until victory or respawn. |
| **`DOR_SECRET_WALL`** | `D` | Cracked brick masonry | Appears as wall masonry until illuminated by `WPN_CRYPT_LANTERN`'s `36 px` passive aura (revealing a subtle shimmer), then shatters open permanently when hit by any Sword Slash, Charged Spin, or Lantern Flare (`R09 <-> R13`, `R18 <-> R19`). |
| **`STAIRS`** *(Tile transition)* | `S` | `2 × 1` staircase tiles | Connects floors (`R07 <-> R08` and `R14 <-> R15`) cleanly inside stairwell rooms. |

---

## 2. Complete Connection & Edge Table (`R01`–`R20`)

All **19 bidirectional connections** in `dungeon_data.json` are listed below with exact door tile coordinates on both sides:

| # | From | Dir | From Tiles | To | Dir | To Tiles | Door / Transition Type | Prerequisite to Pass |
| :---: | :---: | :---: | :--- | :---: | :---: | :--- | :--- | :--- |
| 1 | `R01` | W | `[0,5], [0,6]` | `R02` | E | `[17,5], [17,6]` | `DOR_WOOD_OPEN` | None |
| 2 | `R01` | E | `[15,5], [15,6]` | `R03` | W | `[0,5], [0,6]` | `DOR_WOOD_OPEN` | None |
| 3 | `R02` | N | `[8,0], [9,0]` | `R04` | S | `[9,14], [10,14]` | `DOR_WOOD_OPEN` | None |
| 4 | `R04` | N | `[9,0], [10,0]` | `R05` | S | `[9,14], [10,14]` | `DOR_PUZZLE_GATE` | Solve `PZL_R04_BONE_GATE` |
| 5 | `R05` | E | `[19,6], [19,7]` | `R06` | W | `[0,5], [0,6]` | `DOR_WOOD_OPEN` | None |
| 6 | `R05` | N | `[9,0], [10,0]` | `R07` | S | `[6,10], [7,10]` | `DOR_IRON_LOCKED` | `KEY_IRON_CRYPT` (`R06`) |
| 7 | `R07` | DOWN | `[6,3], [7,3]` | `R08` | UP | `[8,2], [9,2]` | `STAIRS` | None (Floor 1 -> Floor 2) |
| 8 | `R08` | W | `[0,5], [0,6]` | `R09` | E | `[19,6], [19,7]` | `DOR_WOOD_OPEN` | None |
| 9 | `R08` | E | `[17,5], [17,6]` | `R10` | W | `[0,6], [0,7]` | `DOR_WOOD_OPEN` | None |
| 10 | `R09` | N | `[9,0], [10,0]` | `R13` | S | `[6,10], [7,10]` | `DOR_SECRET_WALL` | `WPN_CRYPT_LANTERN` (`R03`) + strike wall |
| 11 | `R10` | N | `[9,0], [10,0]` | `R11` | S | `[7,11], [8,11]` | `DOR_PUZZLE_GATE` | Solve `PZL_R10_FOUR_BRAZIERS` |
| 12 | `R10` | E | `[19,6], [19,7]` | `R12` | W | `[0,6], [0,7]` | `DOR_PUZZLE_GATE` | Solve `PZL_R10_FOUR_BRAZIERS` |
| 13 | `R12` | S | `[9,14], [10,14]` | `R14` | N | `[6,0], [7,0]` | `DOR_SILVER_LOCKED` | `KEY_SILVER_RELIQUARY` (`R12`) |
| 14 | `R14` | DOWN | `[6,6], [7,6]` | `R15` | UP | `[8,9], [9,9]` | `STAIRS` | None (Floor 2 -> Floor 3) |
| 15 | `R15` | W | `[0,5], [0,6]` | `R16` | E | `[19,6], [19,7]` | `DOR_WOOD_OPEN` | None |
| 16 | `R15` | E | `[17,5], [17,6]` | `R17` | W | `[0,6], [0,7]` | `DOR_WOOD_OPEN` | None |
| 17 | `R15` | N | `[8,0], [9,0]` | `R18` | S | `[8,13], [9,13]` | `DOR_SEAL_GATE` | `KEY_SANCTUM_SEAL` (`R16`) |
| 18 | `R18` | E | `[17,6], [17,7]` | `R19` | W | `[0,5], [0,6]` | `DOR_SECRET_WALL` | `WPN_CRYPT_LANTERN` (`R03`) + strike wall |
| 19 | `R18` | N | `[8,0], [9,0]` | `R20` | S | `[13,21], [14,21]` | `DOR_BOSS_GATE` | `KEY_BOSS_CROWN` (`R18`) |

---

## 3. Room-to-Room Adjacency Matrix (`R01`–`R20`)

Legend:
- `O` = `DOR_WOOD_OPEN`
- `P` = `DOR_PUZZLE_GATE`
- `I` = `DOR_IRON_LOCKED`
- `V` = `DOR_SILVER_LOCKED`
- `G` = `DOR_SEAL_GATE`
- `B` = `DOR_BOSS_GATE`
- `X` = `DOR_SECRET_WALL`
- `S` = `STAIRS`
- `.` = No direct connection

```text
     R01 R02 R03 R04 R05 R06 R07 R08 R09 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20
R01 | .   O   O   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .
R02 | O   .   .   O   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .
R03 | O   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .
R04 | .   O   .   .   P   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .
R05 | .   .   .   P   .   O   I   .   .   .   .   .   .   .   .   .   .   .   .   .
R06 | .   .   .   .   O   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .
R07 | .   .   .   .   I   .   .   S   .   .   .   .   .   .   .   .   .   .   .   .
R08 | .   .   .   .   .   .   S   .   O   O   .   .   .   .   .   .   .   .   .   .
R09 | .   .   .   .   .   .   .   O   .   .   .   .   X   .   .   .   .   .   .   .
R10 | .   .   .   .   .   .   .   O   .   .   P   P   .   .   .   .   .   .   .   .
R11 | .   .   .   .   .   .   .   .   .   P   .   .   .   .   .   .   .   .   .   .
R12 | .   .   .   .   .   .   .   .   .   P   .   .   .   V   .   .   .   .   .   .
R13 | .   .   .   .   .   .   .   .   X   .   .   .   .   .   .   .   .   .   .   .
R14 | .   .   .   .   .   .   .   .   .   .   .   V   .   .   S   .   .   .   .   .
R15 | .   .   .   .   .   .   .   .   .   .   .   .   .   S   .   O   O   G   .   .
R16 | .   .   .   .   .   .   .   .   .   .   .   .   .   .   O   .   .   .   .   .
R17 | .   .   .   .   .   .   .   .   .   .   .   .   .   .   O   .   .   .   .   .
R18 | .   .   .   .   .   .   .   .   .   .   .   .   .   .   G   .   .   .   X   B
R19 | .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   X   .   .
R20 | .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   .   B   .   .
```

---

## 4. Key & Lock Dependency Flow

```text
START (R01): starting_items = [WPN_RUSTED_BLADE, ARM_LEATHER_MAIL]
  │
  ├──► R03 (via DOR_WOOD_OPEN) ──► Obtain [WPN_CRYPT_LANTERN] + PRP_SHRINE_HEAL
  │
  └──► R02 ──► R04 (Solve PZL_R04_BONE_GATE) ──[DOR_PUZZLE_GATE]──► R05
                                                                     │
                                                                     ▼
                                                 R06 ──► Obtain [KEY_IRON_CRYPT] + [REL_HEART_VESSEL]
                                                  │
                                                  ▼ (back via R05)
                                             [DOR_IRON_LOCKED] ──► R07 ══(STAIRS)══► R08
                                                                                      │
        ┌─────────────────────────────────────────────────────────────────────────────┘
        ├──► R09 ──[DOR_SECRET_WALL + WPN_CRYPT_LANTERN]──► R13 (Optional: SHD_IRON_BUCKLER, REL_SHADOW_CLOAK)
        │
        └──► R10 (Requires WPN_CRYPT_LANTERN -> Solve PZL_R10_FOUR_BRAZIERS)
              │
              ├──[DOR_PUZZLE_GATE]──► R11 (Optional Upgrade: WPN_RUNED_LONGSWORD)
              │
              └──[DOR_PUZZLE_GATE]──► R12 (Defeat ENM_WARDEN_KNIGHT -> Drop [KEY_SILVER_RELIQUARY])
                                       │
                                       ▼
                                  [DOR_SILVER_LOCKED] ──► R14 ══(STAIRS)══► R15
                                                                             │
        ┌────────────────────────────────────────────────────────────────────┘
        ├──► R17 (Optional Upgrade: ARM_WARDEN_PLATE, REL_EMBER_RING)
        │
        └──► R16 (Solve PZL_R16_THREE_SEALS) ──► Obtain [KEY_SANCTUM_SEAL]
                                                   │
                                                   ▼ (back via R15)
                                              [DOR_SEAL_GATE] ──► R18 (PRP_SHRINE_HEAL + [KEY_BOSS_CROWN])
                                                                   │
                                                                   ├──[DOR_SECRET_WALL]──► R19 (Optional Elite Pack + Shard #5)
                                                                   │
                                                                   └──[DOR_BOSS_GATE]────► R20 (BOSS_FORGOTTEN_KING -> VICTORY)
```

---

## 5. Soft-Lock Safety Proof

Using an item-and-puzzle-gated Breadth-First Search (BFS) starting from `R01` with `starting_items = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]` (verified programmatically by `tools/validate_levels.py`):

1. **Wave 0 (Immediate Access)**: From `R01`, unlocked `DOR_WOOD_OPEN` doors reach `R02`, `R03`, and `R04`.
   - `R03` grants **`WPN_CRYPT_LANTERN`** before Floor 2 (`R10`) or any secret wall (`R13`, `R19`) is ever encountered.
   - `R04` (`PZL_R04_BONE_GATE`) requires zero items and includes `PRP_LEVER_SWITCH` at `(3,11)` plus room-reentry reset, guaranteeing the push-blocks can never become wedged.
2. **Wave 1 (Floor 1 Completion)**: Solving `PZL_R04_BONE_GATE` unlocks `DOR_PUZZLE_GATE` to `R05` and open-door neighbor `R06`.
   - `R06` grants **`KEY_IRON_CRYPT`** (and `REL_HEART_VESSEL`), unlocking `DOR_IRON_LOCKED` (`R05 -> R07`), which descends via `STAIRS` to `R08`.
3. **Wave 2 (Floor 2 Completion & Secret)**: From `R08`, open doors reach `R09` and `R10`.
   - Having `WPN_CRYPT_LANTERN` from `R03` allows discovering `DOR_SECRET_WALL` (`R09 -> R13`, optional) AND solving `PZL_R10_FOUR_BRAZIERS` in `R10`.
   - Solving `R10` opens both `DOR_PUZZLE_GATE` exits to `R11` (`WPN_RUNED_LONGSWORD`) and `R12` (`ENM_WARDEN_KNIGHT`).
   - Defeating `ENM_WARDEN_KNIGHT` in `R12` drops **`KEY_SILVER_RELIQUARY`**, unlocking `DOR_SILVER_LOCKED` (`R12 -> R14`), descending via `STAIRS` to `R15`.
4. **Wave 3 (Floor 3 & Boss Sanctum)**: From `R15`, open doors reach `R16` and `R17`.
   - `R16` (`PZL_R16_THREE_SEALS`) requires zero extra items and awards **`KEY_SANCTUM_SEAL`**, unlocking `DOR_SEAL_GATE` (`R15 -> R18`).
   - `R18` holds `PRP_SHRINE_HEAL` and **`KEY_BOSS_CROWN`**, plus optional `DOR_SECRET_WALL` to `R19` (gated only by `WPN_CRYPT_LANTERN` from `R03`).
   - `KEY_BOSS_CROWN` unlocks `DOR_BOSS_GATE` (`R18 -> R20`), reaching `BOSS_FORGOTTEN_KING`.
5. **Death / Respawn Safety**: If `PLR_HERO` falls (`0 HP`), all permanent keys (`KEY_*`), equipment (`WPN_*`, `ARM_*`, `SHD_*`), relics (`REL_*`), and solved gates (`DOR_PUZZLE_GATE`, `DOR_SECRET_WALL`) are retained upon respawning at the active `PRP_SHRINE_HEAL` (`R01`, `R03`, or `R18`), and consumables can be replenished with `CON_GOLD_COIN` at the Offering Basin.

**Conclusion**: All **20/20 rooms (`R01`–`R20`)** are reachable, every lock has its prerequisite strictly upstream, and **zero soft-lock states exist**.
