# Boss Arena Design — `R20`: The Forgotten King's Sanctum

## Owner Summary (Plain English)
Room `R20` (**The Forgotten King's Sanctum**) is the climax of *Crypt of the Forgotten*—a dramatic throne chamber larger than a single screen (`28 × 22` tiles) so the player has plenty of room to dodge, take cover behind four massive marble pillars, and duel **King Malakor (`BOSS_FORGOTTEN_KING`)** across three escalating phases. Once the player steps inside with `KEY_BOSS_CROWN`, the heavy gilded gate locks behind them until Malakor falls, after which the northern **Sanctum Ascension Altar** awakens to end the curse and present the player's final score.

---

## 1. Arena Specifications & Camera Clamping

| Parameter | Value | Design & Engine Purpose |
| :--- | :--- | :--- |
| **Room ID & Name** | `R20` — *The Forgotten King's Sanctum* | Final room of Floor 3 (`TS_SANCTUM_MARBLE`) |
| **Dimensions** | **`28 × 22` tiles** (`448 × 352 px`) | Multi-screen arena (`1.4×` width, `1.47×` height of `320 × 240` viewport) |
| **Viewport Mode** | `scrolling_camera` | Smooth `Camera2D` tracking `PLR_HERO` |
| **Camera Bounds (`px`)** | `x: [0, 448]`, `y: [-24, 352]` | Clamps cleanly to room edges; `y_min = -24` reserves the **top `24 px` HUD safe band** so HUD hearts/mana never cover upper walls or the north altar! |
| **Boss UI Bar (`UI_BOSS_BAR`)** | Bottom-center safe overlay (or upper sub-HUD strip) | Displays `BOSS_FORGOTTEN_KING` `60 HP` with visible phase notches at `40 HP` and `20 HP`. |
| **Player Spawn** | `(13.5, 19.0)` | Directly inside `DOR_BOSS_GATE` (`[13,21], [14,21]`), giving a clear `13`-tile sightline north to Malakor at `(13, 6)`. |
| **Audio Cues** | `BGM_BOSS_KING`, `SFX_BOSS_ROAR`, `SFX_DOOR_LOCKED`, `SFX_PUZZLE_SOLVED` | Boss theme starts upon gate lock; victory triggers calm sanctum resolution. |

---

## 2. Top-Down Arena Diagram (`28 × 22` Tiles)

```text
      0         1         2
      0123456789012345678901234567
   00 ############################
   01 #..........................#
   02 #...........PPPP...........#  <-- Sanctum Ascension Altar (13..14,2)
   03 #..P....................P..#  <-- NW/NE PRP_BRAZIER (3,3) & (24,3)
   04 #..........................#
   05 #..........................#
   06 #............E.............#  <-- BOSS_FORGOTTEN_KING Spawn (13,6)
   07 #.....##............##.....#  <-- Pillar NW [6..7,7..8] & Pillar NE [20..21,7..8]
   08 #.....##............##.....#
   09 #..........................#
   10 #.PE....................EP.#  <-- Side Sarcophagi (2,10) & (25,10) + Phase-2 Skeletons (3,10) & (24,10)
   11 #.P......................P.#
   12 #..........................#
   13 #..........................#
   14 #.....##............##.....#  <-- Pillar SW [6..7,14..15] & Pillar SE [20..21,14..15]
   15 #.....##............##.....#
   16 #..........................#
   17 #..........................#
   18 #..P....................P..#  <-- SW/SE PRP_BRAZIER (3,18) & (24,18)
   19 #..........................#  <-- PLR_HERO Entry Spawn (13.5, 19.0)
   20 #..........................#
   21 #############LL#############  <-- DOR_BOSS_GATE [13,21],[14,21] (Locks during fight)
```

---

## 3. Arena Cover Geometry & Props

1. **Four Indestructible `2 × 2` Marble Pillars (`#`)**:
   - **NW Pillar**: `[6..7, 7..8]` (`32 × 32 px` solid)
   - **NE Pillar**: `[20..21, 7..8]` (`32 × 32 px` solid)
   - **SW Pillar**: `[6..7, 14..15]` (`32 × 32 px` solid)
   - **SE Pillar**: `[20..21, 14..15]` (`32 × 32 px` solid)
   - **Spatial Role**:
     - Placed symmetrically `12` tiles apart horizontally (`x = 8..19` open center lane = `192 px` wide) and `5` tiles apart vertically (`y = 9..13` mid-arena lane = `80 px` tall).
     - Completely block `VFX_DARK_BOLT` projectiles from Malakor's Phase 2 *Ash Volley* and Phase 3 *Crown Burst* while leaving `5`-tile-wide outer flanking corridors (`x = 1..5` and `x = 22..26`) so `PLR_HERO` is never cornered.
2. **Four Ritual Braziers (`PRP_BRAZIER`, `ignite_phase: 2`)**:
   - Coordinates: `(3, 3)`, `(24, 3)`, `(3, 18)`, `(24, 18)`.
   - Begin cold in Phase 1; erupt with `VFX_TORCH_FLAME` (`SFX_LANTERN_IGNITE`) at Phase 2 transition (`40 HP`), brightening the corners as combat intensity escalates.
3. **Twin Guard Sarcophagi (`PRP_SARCOPHAGUS`)**:
   - Coordinates: `(2, 10..11)` and `(25, 10..11)`.
   - Serve as visual landmarks and Phase 2 spawn anchors for `2x ENM_SKELETON` at `(3, 10)` and `(24, 10)`.
4. **Sanctum Ascension Altar (`PRP_LORE_TABLET` plinth at `(13, 2)`)**:
   - Dormant behind Malakor during combat; illuminates with golden light (`VFX_HEAL_GLOW`) once `BOSS_FORGOTTEN_KING` is defeated.

---

## 4. Three-Phase Spatial Mechanics (`BOSS_FORGOTTEN_KING`, `60 HP`)

### Phase 1: The Crowned Duelist (`60 -> 41 HP`)
- **Arena State**: Cool marble lighting, braziers unlit, open center duel.
- **Attacks & Space Usage**:
  - **Royal Cleave (`3 HP` raw / `2 HP` w/ `ARM_WARDEN_PLATE`)**: `40 px` wide greatsword arc (`0.55s` gold glint telegraph). Encourages spacing out or rolling behind him.
  - **Sovereign Lunge (`3 HP`)**: Fast `56 px` thrust down the open center lane (`0.60s` back-step crouch). Leaves a **`0.70s` punish window** where `PLR_HERO` can land 2–3 hits of `WPN_RUNED_LONGSWORD`.
- **Player Goal**: Learn his melee range in the wide central lane (`x = 8..19`) without taking avoidable chip damage before Phase 2.

### Phase 2: Sovereign of Ashes (`40 -> 21 HP`)
- **Phase Transition (`40 HP`)**:
  - Malakor glides toward the arena center, lets out **`SFX_BOSS_ROAR`** (`0.80s` invulnerable burst), and ignites all 4 corner `PRP_BRAZIER` pedestals (`VFX_TORCH_FLAME`).
  - **Summon Guard (Once)**: Two `ENM_SKELETON` sentinels (`6 HP` each) rise from the side sarcophagi at **`(3, 10)`** and **`(24, 10)`**.
- **Spatial Dynamics**:
  - **Ash Volley (`3 HP`)**: Fires a 3-bolt fan of `VFX_DARK_BOLT`. Ducking behind any of the **4 marble pillars** cleanly absorbs the volley, or timed `SHD_IRON_BUCKLER` blocks mitigate it.
  - **Leaping Crown Slam (`4 HP` raw / `3 HP` w/ Plate)**: Malakor leaps skyward and slams onto the player's position after a **`0.75s` expanding dark shadow ring**, creating a `40 px` shockwave followed by a **`0.85s` stagger recovery**. Baiting the slam away from the summoned skeletons gives clean space to eliminate the skeletons first (`2` Runed hits each or `1` Charged Spin), then punish Malakor.

### Phase 3: Unchained Remnant (`20 -> 0 HP`)
- **Phase Transition (`20 HP`)**:
  - Malakor's crown shatters into orbiting embers (`SFX_BOSS_ROAR`); movement speed rises to `76 px/s`.
- **Spatial Dynamics**:
  - **Phantom Blink**: Teleports (`0.50s` violet shimmer) behind one of the 4 pillars or to the opposite half of the `28 × 22` arena to reset sightlines.
  - **Double Cleave Combo (`3 HP × 2`)**: Twin left-to-right arc that demands rolling away or through his flank rather than standing still.
  - **Crown Burst (`3 HP`)**: Fires 6 radial `VFX_DARK_BOLT` orbs from his current spot—the 4 pillars break radial lanes cleanly so positioning behind a pillar or between spokes keeps the player safe.
  - **Exhaustion Window**: Every **3rd attack cycle**, Malakor drops to one knee for **`1.10s`**, creating a clear high-reward burst window for Charged Spins (`WPN_RUNED_LONGSWORD`: `6`–`7` dmg) or `REL_EMBER_RING` Ember Bolts (`5` dmg).

---

## 5. Victory & Exit Trigger
- At `0 HP`, `BOSS_FORGOTTEN_KING` dissolves in golden ash (`VFX_DEATH_POOF`), any remaining summoned skeletons crumble, `DOR_BOSS_GATE` (`[13,21],[14,21]`) unlocks, and the **Sanctum Ascension Altar** (`(13,2)`) illuminates.
- Interacting with the Altar triggers the **Warden's Final Appraisal** screen (Completion Time, Secrets `R13`/`R19`, `CON_ANCIENT_SHARD` count `x/5`, `CON_GOLD_COIN` total, Death count, and Rank S/A/B).
