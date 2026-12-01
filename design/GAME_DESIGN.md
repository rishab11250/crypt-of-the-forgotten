# Game Design Document — *Crypt of the Forgotten*

## Owner Summary
*Crypt of the Forgotten* is a compact, atmospheric **2D top-down pixel-art action-RPG** built in the spirit of 1990s 16-bit console classics. You play as a lone **Relic-Warden** (`PLR_HERO`) descending into the sealed three-floor tomb of **King Malakor** (`BOSS_FORGOTTEN_KING`) beneath a ruined borderland abbey. Over 20 handcrafted rooms (`R01`–`R20`), the player fights undead guardians, solves mechanical and light-based crypt puzzles, manages stamina, mana, and scarce healing potions, uncovers hidden relics, and ultimately confronts Malakor in a three-phase final duel. Designed for **Windows 10/11 x64 single-player offline play**, the complete experience targets a focused **60–90 minute** first playthrough with strong replayability for secret-hunters.

---

## 1. High Concept & Identity

| Attribute | Definition |
| :--- | :--- |
| **Title** | *Crypt of the Forgotten* |
| **Genre** | 2D Top-Down Action-RPG / Dungeon Crawler |
| **Visual Style** | 16-bit crisp pixel art (`320 x 240` internal resolution, `16 x 16` tile grid, 32-color dark-fantasy palette) |
| **Platform** | Windows 10/11 x64 (100% Offline, Single-Player) |
| **Engine** | Godot 4.7.2 (`gl_compatibility` / 2D GDScript) |
| **Scope** | 3 interconnected floors, **20 handcrafted rooms (`R01`–`R20`)**, 6 enemy types + 1 multi-phase boss |
| **Target Playtime** | 60–90 minutes (standard run); ~45 minutes (experienced replay); ~110 minutes (100% secret/shard run) |
| **Target Audience** | Fans of classic 16-bit action-adventures, tight indie dungeon crawlers, atmospheric pixel art, and fair challenge |

---

## 2. Four Core Design Pillars

1. **Tactile, Telegraph-Driven 16-Bit Combat**
   - Every sword swing, dodge roll, and shield block has clear timing and visual feedback. Enemies never strike blindly on frame one—every attack shows a readable wind-up (`0.45s`–`0.75s`) so skilled players win through observation and positioning, not button-mashing.
2. **Light as Both Tool and Weapon**
   - Obtaining `WPN_CRYPT_LANTERN` early in `R03` changes how the player reads the dungeon. Lantern light illuminates flooded darkness, solves the brazier puzzle in `R10`, reveals cracked secret walls (`DOR_SECRET_WALL`), and burns light-sensitive foes like `ENM_SLIME_OOZE` and `ENM_WRAITH`.
3. **Interconnected Key-and-Puzzle Flow (Zero Dead-End Soft-Locks)**
   - Every locked gate (`DOR_IRON_LOCKED`, `DOR_SILVER_LOCKED`, `DOR_SEAL_GATE`, `DOR_BOSS_GATE`) and puzzle barrier (`DOR_PUZZLE_GATE`) places its solution cleanly ahead of the lock. Optional secrets (`R13`, `R19`) reward curiosity with powerful gear (`SHD_IRON_BUCKLER`, `REL_SHADOW_CLOAK`) without ever trapping unprepared players.
4. **Atmospheric Economy & Earned Power**
   - There are no bloated XP grind bars or random loot tables. You grow stronger by surviving rooms and claiming tangible artifacts: `REL_HEART_VESSEL`, `WPN_RUNED_LONGSWORD`, `ARM_WARDEN_PLATE`, and `REL_EMBER_RING`.

---

## 3. Player Fantasy & Emotional Arc

- **Floor 1 — The Sunken Vestibule (`R01`–`R07`)**: *Cautious Intrusion*. Armed only with `WPN_RUSTED_BLADE` and `ARM_LEATHER_MAIL`, you step into damp mossy stonework, learn melee spacing against `ENM_SKELETON`, claim `WPN_CRYPT_LANTERN` in `R03`, push bone-blocks in `R04`, and earn `KEY_IRON_CRYPT` to descend.
- **Floor 2 — The Flooded Reliquary (`R08`–`R14`)**: *Discovery & Mastery*. Submerged vaults, acid slimes (`ENM_SLIME_OOZE`), and wall dart traps demand your lantern and wits. You light the four braziers (`R10`), claim `WPN_RUNED_LONGSWORD` from a `ENM_GARGOYLE` ambush (`R11`), uncover the hidden `R13` vault, and defeat `ENM_WARDEN_KNIGHT` (`R12`) for `KEY_SILVER_RELIQUARY`.
- **Floor 3 — The Forgotten Sanctum (`R15`–`R20`)**: *Dread & Climax*. Pale marble halls haunted by `ENM_WRAITH` and `TRP_POISON_VENT` test everything you have learned. Solving the three-rune alignment in `R16` yields `KEY_SANCTUM_SEAL`, opening `R18`'s pre-boss shrine and `KEY_BOSS_CROWN`—leading to `R20`, where you shatter King Malakor's curse.

---

## 4. Core Gameplay Loop

```
  [1. Enter New Room]
           │
           ▼
  [2. Read Threats & Environment] ──► Spot telegraphs, traps (TRP_*),
           │                          dark corners, or cracked walls (DOR_SECRET_WALL)
           ▼
  [3. Act: Fight / Solve / Evade] ──► Slash (WPN_*), Flare (WPN_CRYPT_LANTERN),
           │                          Dodge Roll (STA), Block (SHD_*), Push/Pull (PRP_*)
           ▼
  [4. Claim Reward / Open Gate] ───► Keys (KEY_*), Relics (REL_*), Gear,
           │                          Gold (CON_GOLD_COIN), Shards (CON_ANCIENT_SHARD)
           ▼
  [5. Consolidate at Shrine] ──────► Touch PRP_SHRINE_HEAL (R03 / R18) to heal,
           │                          save checkpoint, and spend Gold/Shards
           ▼
  [Descend to Deeper Floor -> Confront BOSS_FORGOTTEN_KING in R20]
```

---

## 5. Dungeon Scope & Three-Floor Overview

| Floor | Name | Rooms | Tileset | Primary Threats | Major Milestones |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Floor 1** | **The Sunken Vestibule** | `R01`–`R07` (7) | `TS_CRYPT_STONE` | `ENM_SKELETON`, `ENM_BONE_ARCHER`, `TRP_FLOOR_SPIKES` | Find `WPN_CRYPT_LANTERN` (`R03`), solve `R04` block puzzle, win `KEY_IRON_CRYPT` + `REL_HEART_VESSEL` (`R06`), unlock `R07` `DOR_IRON_LOCKED`. |
| **Floor 2** | **The Flooded Reliquary** | `R08`–`R14` (7) | `TS_FLOODED_RELIQUARY` | `ENM_SLIME_OOZE`, `ENM_BONE_ARCHER`, `ENM_GARGOYLE`, `ENM_WARDEN_KNIGHT`, `TRP_DART_WALL` | Solve `R10` 4-brazier puzzle, claim `WPN_RUNED_LONGSWORD` (`R11`), find secret `R13` (`SHD_IRON_BUCKLER`, `REL_SHADOW_CLOAK`), defeat `ENM_WARDEN_KNIGHT` (`R12`) for `KEY_SILVER_RELIQUARY`. |
| **Floor 3** | **The Forgotten Sanctum** | `R15`–`R20` (6) | `TS_SANCTUM_MARBLE` | `ENM_WRAITH`, `ENM_GARGOYLE`, `ENM_SKELETON` (elite pack), `TRP_POISON_VENT`, `BOSS_FORGOTTEN_KING` | Solve `R16` 3-rune puzzle for `KEY_SANCTUM_SEAL`, claim `ARM_WARDEN_PLATE` + `REL_EMBER_RING` (`R17`), unlock `R18` `DOR_SEAL_GATE` for `KEY_BOSS_CROWN`, optional `R19`, defeat `BOSS_FORGOTTEN_KING` (`R20`). |

---

## 6. Presentation & Scope Boundaries (Pre-Production Lock)
- **Fixed Internal Resolution**: `320 x 240 px` (`20 x 15` tiles), scaled cleanly by `4x` to `1280 x 960` with crisp pixel snapping and zero blurry filtering.
- **Top HUD Safe Band**: The top `24 px` (`1.5` tiles) of the screen permanently hosts Hearts (`UI_HUD_HEART`), Mana (`UI_HUD_MANA`), Stamina mini-gauge, equipped weapon/lantern/shield icons, key count, and Gold (`CON_GOLD_COIN`), keeping the playfield clean and unobstructed.
- **Self-Contained Experience**: No external servers, no microtransactions, no procedural filler rooms—every single tile of all 20 rooms is intentional.
