# Core Gameplay Mechanics — *Crypt of the Forgotten*

## Owner Summary
This document defines **how the game feels minute-to-minute** in the player's hands. Movement is snappy 8-directional walking on a `16 x 16 px` pixel grid; combat balances quick three-frame sword slashes, deliberate Dodge Rolls, optional Shield Blocks, and a Charge Spin attack governed by a fast-recharging Stamina bar (`100 STA`). Magic and light abilities draw from a Mana bar (`60 MP`) that refills whenever you land sword blows—encouraging bold melee play rather than passive waiting. All doors, keys, switches, traps, and Rest Shrines follow crystal-clear, predictable rules with zero hidden timers or unfair "gotcha" traps.

---

## 1. Controls & Feel (`PLR_HERO`)

| Action | Keyboard / Mouse Default | Gamepad Default | Mechanical Effect |
| :--- | :--- | :--- | :--- |
| **Move (8-Way)** | `WASD` or Arrow Keys | Left Stick / D-Pad | Moves `PLR_HERO` at `96 px/sec` (`6 tiles/sec`). Diagonal speed is normalized (`~67.9 px/sec` per axis) so diagonal movement isn't faster. |
| **Primary Attack / Charge** | `J` / `Z` / Left Click | `X` / `Square` | **Tap**: Fast slash (`WPN_RUSTED_BLADE` or `WPN_RUNED_LONGSWORD`). **Hold `0.45s` + Release**: Charged Spin (`1.5x` damage, costs `30 STA`). |
| **Lantern / Relic Skill** | `K` / `X` / Right Click | `Y` / `Triangle` | **Default (`WPN_CRYPT_LANTERN`)**: Casts *Lantern Flare* (`15 MP`). **Toggle/Secondary (`REL_EMBER_RING`)**: Fires *Ember Bolt* (`20 MP`). |
| **Dodge Roll** | `Space` / `Shift` | `A` / `Cross` | Quick `44 px` dash over `0.28s` (`0.18s` invulnerability frames; `0.26s` with `REL_SHADOW_CLOAK`). Costs `25 STA`. |
| **Guard (`SHD_IRON_BUCKLER`)** | `L` / `C` | `LB` / `L1` | Raises shield (moves at `48 px/sec`). Blocks frontal attacks (`15 STA` per block). Timed block within `0.18s` parries arrows! |
| **Interact / Push** | `E` / `Enter` | `B` / `Circle` | Opens chests (`PRP_CHEST_*`), flips levers (`PRP_LEVER_SWITCH`), reads tablets (`PRP_LORE_TABLET`), rests at `PRP_SHRINE_HEAL`. Pushing `PRP_PUSH_BLOCK` happens by walking steadily against it for `0.20s`. |
| **Quick Heal / Flask** | `1` / `2` / `3` | `D-Pad Up/Left/Right` | Uses `CON_HEAL_VIAL` (`1`), `CON_MANA_FLASK` (`2`), or `CON_ANTIDOTE_HERB` (`3`). |
| **Inventory / Map** | `Tab` / `I` / `Esc` | `Select` / `Start` | Pauses action and opens clean `UI_FRAME_PANEL` overlay showing gear, keys, relics, and room minimap (`UI_MINIMAP_TILES`). |

### Combat "Juice" & Crispness Rules
- **Hitstop**: Every landed player slash or boss hit freezes entity animation for `0.04s` (`2–3 frames` at 60 FPS) with `VFX_HIT_SPARK` so steel feels solid.
- **Knockback & Invulnerability**: When `PLR_HERO` takes damage, a `0.75s` flicker grace window prevents multi-hit instant deaths, paired with a gentle `12 px` knockback away from the strike.
- **2-Tile Doorway Clearance**: Because `PLR_HERO` has a `12 x 12 px` physics collider inside a `24 x 24 px` sprite and every doorway (`DOR_*`) is `32 px` (`2 tiles`) wide, moving between rooms never snags on doorposts.

---

## 2. Core Resource Systems

### Health (`UI_HUD_HEART`)
- **Scale**: Displayed as Hearts where **1 Full Heart = 2 HP** (Half-Heart = 1 HP).
- **Starting Max**: **12 HP (6 Hearts)**.
- **Max Potential**: **16 HP (8 Hearts)** with `REL_HEART_VESSEL` (`R06`), up to **18 HP (9 Hearts)** with `CON_ANCIENT_SHARD` Shrine Tempering.
- **Zero HP (Defeat)**: `PLR_HERO` collapses (`VFX_DEATH_POOF`), brief "THE WARDEN FELL" screen appears, and the player respawns at the last activated `PRP_SHRINE_HEAL` (`R01` entrance fallback if `R03` hasn't been touched yet) with **full HP/Mana**, keeping all collected permanent keys, weapons, armor, and relics!

### Stamina (`STA` — Fast-Refill Action Gauge)
- **Pool**: **100 STA** (displayed as a compact gold/amber bar below Mana in the HUD or near `PLR_HERO` during exertion).
- **Recovery**: Automatically refills at **35 STA/sec** after a `0.40s` pause following any stamina-spending action.
- **Costs**:
  - Normal Sword Slash: **0 STA** (players are never locked out of basic defense!).
  - Dodge Roll: **25 STA**.
  - Shield Block (on hit absorbed): **15 STA** (if hit with `< 15 STA`, shield breaks for `0.50s` stagger and takes half damage).
  - Charged Spin Attack: **30 STA**.

### Mana (`UI_HUD_MANA` — Active-Play Magic Gauge)
- **Pool**: **60 MP** (6 crystal pips of `10 MP` each; expandable to **80 MP** via Shard Tempering).
- **Recovery**:
  - **Melee Synergy**: Every connected sword strike restores **+2 MP** (`+4 MP` on Charged Spin).
  - `CON_MANA_FLASK`: Instantly restores **+40 MP**.
  - `PRP_SHRINE_HEAL`: Restores **100% MP**.
- **Spenders**:
  - `WPN_CRYPT_LANTERN` Flare: **15 MP** (`48 px` holy flame wave, lights braziers, reveals `DOR_SECRET_WALL`, deals `2` Fire Damage / `4` vs `ENM_SLIME_OOZE` & `ENM_WRAITH`).
  - `REL_EMBER_RING` Ember Bolt: **20 MP** (`160 px/s` piercing fire bolt, deals `5` Fire Damage).

### Status Effects
- **Toxin / Crypt Poison** (from `ENM_SLIME_OOZE` contact or `TRP_POISON_VENT`): Deals **1 HP** damage every `2.5s` (up to `3` ticks = `3 HP` total, cannot reduce player below `1 HP` directly unless already at `1 HP`? Better: stops at `1 HP` for Slime Toxin, lethal only from `TRP_POISON_VENT` if ignored, or curable anytime with `CON_ANTIDOTE_HERB` or `PRP_SHRINE_HEAL`). Let's make `CON_ANTIDOTE_HERB` immediately cure poison AND grant **15s Poison Immunity**, making it super tactical before `R17`!

---

## 3. Doors, Keys & Progression Locks

| Door ID | Visual & Audio Cue | Unlock Condition |
| :--- | :--- | :--- |
| `DOR_WOOD_OPEN` | Heavy timber crypt archway | Always open or opens freely on approach (`SFX_DOOR_OPEN`). |
| `DOR_PUZZLE_GATE` | Heavy rune-etched iron portcullis | Opens automatically (`SFX_PUZZLE_SOLVED` + `SFX_DOOR_OPEN`) when the room's linked puzzle (`R04` plates/blocks, `R10` 4 braziers) is solved. Stays permanently open afterward. |
| `DOR_IRON_LOCKED` | Thick rusted iron double-door (`R07`) | Consumes/checks `KEY_IRON_CRYPT` (found in `R06`) on interact (`SFX_DOOR_OPEN`; plays `SFX_DOOR_LOCKED` if missing). |
| `DOR_SILVER_LOCKED` | Engraved silver reliquary gate (`R14`) | Consumes/checks `KEY_SILVER_RELIQUARY` (dropped by `ENM_WARDEN_KNIGHT` in `R12`). |
| `DOR_SEAL_GATE` | Pale Sanctum barrier (`R18`) | Consumes/checks `KEY_SANCTUM_SEAL` (awarded by `R16` Ritual Pillar Puzzle). |
| `DOR_BOSS_GATE` | Tall gilded crown archway (`R20`) | Consumes/checks `KEY_BOSS_CROWN` (claimed inside `R18`). Locks behind `PLR_HERO` during `BOSS_FORGOTTEN_KING` encounter until victory or defeat. |
| `DOR_SECRET_WALL` | Cracked brick masonry (`R09`->`R13`, optional `R18`->`R19`) | Shimmers subtly inside `WPN_CRYPT_LANTERN` light radius; shatters open (`SFX_PUZZLE_SOLVED`) when struck by a Sword Slash, Charged Spin, or Lantern Flare! |

---

## 4. Interactive Props & Traps (`PRP_*`, `TRP_*`)

### Interactive Props
- **`PRP_SHRINE_HEAL`** (`R03`, `R18`):
  1. Touching/interacting triggers `VFX_HEAL_GLOW`, restores **100% HP, MP, STA**, clears Poison, and sets your **Checkpoint Respawn Room**.
  2. Opens a compact **Warden's Basin** prompt allowing optional spending of `CON_GOLD_COIN` (buy emergency flasks/herbs) and `CON_ANCIENT_SHARD` (permanent tempering once 3 shards are held).
- **`PRP_PUSH_BLOCK` & `PRP_PRESSURE_PLATE`** (`R04`):
  - Pushing moves the block smoothly **1 tile (`16 px`)** per push (`0.25s` slide, `SFX_PLAYER_STEP` scrape). Leaving and re-entering `R04` resets block positions *only if the puzzle is not yet solved*, preventing accidental corner soft-locks! (A reset lever or room re-entry guarantees zero deadlocks.)
- **`PRP_BRAZIER` & `PRP_TORCH_SCONCE`** (`R01`, `R10`, etc.):
  - Unlit `PRP_BRAZIER` ignites (`SFX_LANTERN_IGNITE`, `VFX_TORCH_FLAME`) when hit by `WPN_CRYPT_LANTERN` Flare (or `REL_EMBER_RING`). In `R10`, lighting the 4 braziers in the hinted clockwise order opens both `DOR_PUZZLE_GATE` exits; wrong order snuffs them harmlessly (`VFX_DUST_PUFF`) for an instant retry.
- **`PRP_LEVER_SWITCH`** (`R09`, `R16`):
  - Toggles bridges/water gates (`R09`) or rotates rune pillars (`R16`). Clear click + stone rumble feedback.
- **`PRP_CRATE`, `PRP_URN`, `PRP_SARCOPHAGUS`**:
  - Breakable (`PRP_CRATE`, `PRP_URN`) on one sword slash, dropping small amounts of `CON_GOLD_COIN`, occasional `CON_HEAL_VIAL` / `CON_ANTIDOTE_HERB`, or hidden `CON_ANCIENT_SHARD`. `PRP_SARCOPHAGUS` serves as atmospheric cover or scripted `ENM_SKELETON` wake-up coffins.
- **`PRP_CHEST_WOOD` & `PRP_CHEST_ORNATE`**:
  - `PRP_CHEST_WOOD` holds consumables/gold; `PRP_CHEST_ORNATE` holds major keys, weapons, armor, or relics. Opened chests remain open permanently.

### Traps (`TRP_*`)
| Trap ID | Behavior & Telegraph | Damage & Counterplay |
| :--- | :--- | :--- |
| **`TRP_FLOOR_SPIKES`** (`R05`) | Cycles predictably: `1.5s` retracted -> `0.5s` metal rattle/tip-peek warning -> `1.2s` extended (`SFX_TRAP_TRIGGER`). | **2 HP** on contact. Walk past during retracted phase, or Dodge Roll cleanly over active spikes with `REL_SHADOW_CLOAK`. |
| **`TRP_DART_WALL`** (`R09`) | Fires bone darts across corridors every `2.2s` (or when floor line is crossed), preceded by a `0.40s` glowing pinhole flash. | **2 HP** (`140 px/s` dart). Can be blocked by `SHD_IRON_BUCKLER` or timed between volleys. |
| **`TRP_POISON_VENT`** (`R17`) | Floor grate emits green vapor puffs: `1.8s` dormant -> `0.6s` bubbling hiss warning -> `1.5s` toxic cloud (`24 px` radius). | **1 HP** initial + **Crypt Poison** (`1 HP` every `2s` for `6s`). Countered by `CON_ANTIDOTE_HERB`, `ARM_WARDEN_PLATE` (halves poison duration), or rolling clear. |
