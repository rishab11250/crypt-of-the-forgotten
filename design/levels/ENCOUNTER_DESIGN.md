# Encounter Design & Difficulty Tuning — *Crypt of the Forgotten*

## Owner Summary (Plain English)
Combat across the 20 rooms is paced like a classic 16-bit action-RPG: **never frantic button-mashing, never empty filler**. Of the 20 rooms, **9 are calm hubs, puzzle chambers, or stairwells**, while **11 contain deliberate combat encounters** (including the `R12` Mini-Boss and `R20` Final Boss). Every enemy announces its attack with a `0.45s`–`0.75s` visual/audio signal, patrol paths never trap the player at doorways, and weapon/armor upgrades arrive right before difficulty steps up.

---

## 1. Canonical Enemy Stat Reference (Aligned with `ENEMY_DESIGN.md`)

| Canonical ID | Role | Max HP | Damage | Speed | Telegraph Window | Hits to Kill *(Rusted 2 dmg / Runed 4 dmg)* |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| **`ENM_SKELETON`** | Melee Guard (`8 HP` Elite in `R19`) | `6` (`8` Elite) | `2 HP` | `48` patrol / `68` chase | `0.45s` (`0.38s` Elite) | `3` / `2` (`R19`: `2` Runed / `4` Rusted) |
| **`ENM_BONE_ARCHER`** | Ranged Bowman | `4` | `2 HP` | `40 px/s` | `0.65s` arrow glint | `2` / `1` (or `1` `SHD_IRON_BUCKLER` parry!) |
| **`ENM_SLIME_OOZE`** | Acid Lunge + Toxin | `6` | `2 HP` + Toxin (`3` ticks) | `32` ooze / `110` lunge | `0.50s` green squash | `3` / `2` (**2x Fire**: `1` Flare `4` + `1` slash) |
| **`ENM_GARGOYLE`** | Ambush Bruiser | `10` | `3 HP` | `54` hover / `150` swoop | `0.60s` wake + `0.55s` swoop | `5` (`R11`) / `3` (`R17`) |
| **`ENM_WARDEN_KNIGHT`** | Floor 2 Mini-Boss (`R12`) | `24` | `3` Sweep / `4` Slam | `52 px/s` | `0.55s` Sweep / `0.70s` Slam | `6` (Runed) / `12` (Rusted); Flare staggers `1.0s` |
| **`ENM_WRAITH`** | Phasing Caster | `10` | `3 HP` (`VFX_DARK_BOLT`) | `44 px/s` float | `0.60s` violet sparks | `3` Runed / **2x Fire**: `2` Flares + `1` slash or `1` Ember Bolt! |
| **`BOSS_FORGOTTEN_KING`** | Final 3-Phase Boss (`R20`) | `60` | `3–4 HP` (`2–3` w/ Plate) | `52–76 px/s` | `0.55s`–`0.75s` | ~`12–16` hits across 3 phases |

---

## 2. Safe, Puzzle & Hub Rooms (0 Enemies)

- **Floor 1**: `R01` (Crypt Entrance Hall — tutorial safe zone), `R03` (East Rest Alcove — `PRP_SHRINE_HEAL` + `WPN_CRYPT_LANTERN`), `R04` (Bone-Gate Puzzle Chamber), `R07` (Vestibule Stairwell).
- **Floor 2**: `R10` (Torch-Brazier Puzzle Room), `R13` (Secret Shadow Vault — reward sanctuary), `R14` (Reliquary Descent).
- **Floor 3**: `R16` (Ritual Pillar Puzzle), `R18` (Pre-Boss Sanctuary — `PRP_SHRINE_HEAL` + `KEY_BOSS_CROWN`).

---

## 3. Room-by-Room Combat Encounters (`11` Combat Rooms)

### Floor 1 — The Sunken Vestibule (`WPN_RUSTED_BLADE` = 2 dmg, `12 HP` -> `16 HP` in `R06`)

#### `R02` — West Ossuary (`18 × 13`)
- **Roster**: `2x ENM_SKELETON`
  - Skeleton A at **`(7, 2)`**, horizontal patrol **`[7, 2] <-> [11, 2]`** (northern aisle above the sarcophagi).
  - Skeleton B at **`(10, 6)`**, horizontal patrol **`[8, 6] <-> [13, 6]`** (central floor, clear of the East entrance at `(17,5)-(17,6)`).
- **Design Intent**: Gentle 1-v-1 onboarding. Entering from `R01`, the player engages Skeleton B first (`3` hits), then circles the sarcophagi (`(5,3)`, `(11,3)`) to defeat Skeleton A before smashing crates in the NW corner for `CON_ANCIENT_SHARD` #1.

#### `R05` — Catacomb Gauntlet (`20 × 15`)
- **Roster**: `2x ENM_SKELETON` + `1x ENM_BONE_ARCHER` + `5x TRP_FLOOR_SPIKES`
  - Skeleton A at **`(3, 3)`**, patrol **`[3, 3] <-> [6, 3]`** (NW quadrant).
  - Skeleton B at **`(3, 8)`**, patrol **`[3, 8] <-> [8, 8]`** (SW corridor).
  - Bone Archer at **`(16, 3)`**, patrol **`[14, 3] <-> [16, 3]`** (NE alcove behind stone pillars at `(7,4)`, `(12,4)` and spikes at `(7,2)`, `(12,2)`, `(12,5)`).
- **Design Intent**: Teaches reading ranged arrow glints (`0.65s`) and timing `TRP_FLOOR_SPIKES` (`1.5s` down / `1.2s` up). The central vertical wall `(12, 8..11)` shields the south chest (`CON_ANCIENT_SHARD` #2 at `(16,11)`) while forcing a tactical approach past `(15,9)` spikes.

#### `R06` — Crypt-Keeper's Study (`16 × 12`)
- **Roster**: `2x ENM_SKELETON`
  - Skeleton A at **`(4, 4)`**, vertical patrol **`[4, 4] <-> [4, 7]`** (west guard).
  - Skeleton B at **`(11, 4)`**, vertical patrol **`[11, 4] <-> [11, 7]`** (east guard).
- **Design Intent**: Symmetrical twin-guard fight flanking the central `PRP_SARCOPHAGUS` at `(7,5)`. Rewards `KEY_IRON_CRYPT` + `REL_HEART_VESSEL` (`+4 Max HP` to `16 HP` full heal).

---

### Floor 2 — The Flooded Reliquary (`WPN_CRYPT_LANTERN` active, `WPN_RUNED_LONGSWORD` earned in `R11`)

#### `R08` — Reliquary Landing (`18 × 13`)
- **Roster**: `2x ENM_SLIME_OOZE`
  - Slime A at **`(6, 5)`**, patrol **`[5, 5] <-> [7, 5]`**.
  - Slime B at **`(11, 5)`**, patrol **`[10, 5] <-> [12, 5]`**.
- **Design Intent**: Introduces acid slimes across a safe central causeway between four flooded basins (`~`). Encourages testing `WPN_CRYPT_LANTERN` Flare (`4` Fire Damage -> 1 Flare + 1 slash kills a slime!). `PRP_URN` at `(14,10)` drops `CON_ANTIDOTE_HERB`.

#### `R09` — Sunken Cistern (`20 × 15`)
- **Roster**: `2x ENM_SLIME_OOZE` + `1x ENM_BONE_ARCHER` + `2x TRP_DART_WALL`
  - Slime A at **`(5, 5)`**, patrol **`[4, 5] <-> [7, 5]`** (NW walkway).
  - Slime B at **`(9, 11)`**, patrol **`[8, 11] <-> [11, 11]`** (south causeway).
  - Bone Archer at **`(14, 5)`**, patrol **`[13, 5] <-> [15, 5]`** (NE perch).
  - Wall Dart Traps: `(3, 4)` firing East; `(16, 4)` firing West (`2.2s` cadence, `0.40s` pinhole flash).
- **Design Intent**: Multi-threat spatial puzzle-combat room. Players weave past dart lanes, clear slimes, pull the bridge lever at `(9,8)` for `CON_ANCIENT_SHARD` #3, and spot the north `DOR_SECRET_WALL` to `R13`.

#### `R11` — Cursed Treasury (`16 × 12`) — *Ambush Encounter*
- **Roster**: `2x ENM_GARGOYLE` (Statue Ambush)
  - Gargoyle A at **`(3, 4)`**, Gargoyle B at **`(12, 4)`**.
  - **Ambush Trigger (`enter_56px_or_chest`)**: Both begin dormant and invulnerable as carved stone statues flanking the ornate chests (`(5,2)`, `(10,2)`). The moment `PLR_HERO` steps within **`56 px` (`3.5` tiles)** of either statue OR interacts with a chest, both awaken simultaneously (`0.60s` stone-cracking rumble + `VFX_DUST_PUFF`).
- **Design Intent**: High-tension twin bruiser fight where baiting swoops (`150 px/s`) into the center pillar `(7..8, 5)` or side pillars `(3,7)`, `(12,7)` creates clean `0.65s` stun windows. Victory grants **`WPN_RUNED_LONGSWORD`** (`4` dmg), doubling melee power right before `R12`.

#### `R12` — Warden's Barracks (`20 × 15`) — *Mini-Boss Encounter*
- **Roster**: `1x ENM_WARDEN_KNIGHT` (*Sir Vaelor, Captain of the Flooded Watch*, `24 HP`) at **`(9, 6)`**.
- **Arena Layout**: Spacious `20 × 15` hall with twin `PRP_SARCOPHAGUS` cover blocks at `(5,4)` and `(13,4)` and two lower columns at `(5,9)` and `(14,9)`.
- **Design Intent & Tuning**:
  - `WPN_RUNED_LONGSWORD` (`4` dmg, `6` Charged Spin) reduces this `24 HP` duel to `4–6` clean punishes; `WPN_CRYPT_LANTERN` Flare (`15 MP`) pierces his frontal shield for `2` Fire Damage + `1.0s` stagger.
  - Defeating Sir Vaelor drops **`KEY_SILVER_RELIQUARY`** and `15 CON_GOLD_COIN`, unlocking `DOR_SILVER_LOCKED` south to `R14`.

---

### Floor 3 — The Forgotten Sanctum (`WPN_RUNED_LONGSWORD` = 4 dmg, `16–18 HP`)

#### `R15` — Sanctum Antechamber (`18 × 13`)
- **Roster**: `2x ENM_WRAITH`
  - Wraith A at **`(5, 3)`**, Wraith B at **`(12, 3)`**.
- **Design Intent**: Two floating Wraiths hover over twin `2 × 2` void chasms (`[4..5, 5..6]` and `[12..13, 5..6]`) while `PLR_HERO` arrives from stairs `(8..9, 9)`. Players dodge `VFX_DARK_BOLT` shots (`0.60s` cast tell) and punish with `WPN_CRYPT_LANTERN` Flares (`4` dmg each) or Runed Longsword slashes when they phase onto walkable marble.

#### `R17` — Ash Gallery (`20 × 15`)
- **Roster**: `2x ENM_WRAITH` + `1x ENM_GARGOYLE` + `4x TRP_POISON_VENT`
  - Wraith A at **`(4, 6)`**, Wraith B at **`(15, 6)`**.
  - Gargoyle at **`(9, 5)`** (`ambush_trigger: enter_56px` — awakens once player advances past the entry lane).
  - Poison Vents at `(5,4)`, `(14,4)`, `(5,10)`, `(14,10)` (`1.8s` dormant -> `0.6s` hiss -> `1.5s` `24 px` poison cloud).
- **Design Intent**: Floor 3's signature gauntlet guarding **`ARM_WARDEN_PLATE`** (`(6,2)`) and **`REL_EMBER_RING`** (`(13,2)`). Clearing the Gargoyle near the south pillars `(5,8)`/`(14,8)` before engaging the Wraiths prevents poison-cloud crossfire.

#### `R19` — High Crypt Overlook (`18 × 13`) — *Optional Elite Ambush*
- **Roster**: `3x ENM_SKELETON` (Elite Variant, `8 HP` each, `0.38s` windup)
  - Elite A at **`(4, 4)`**, Elite B at **`(13, 4)`**, Elite C at **`(8, 5)`**.
- **Trigger & Layout**: Located behind `DOR_SECRET_WALL` east of `R18`. Entering reveals three elite skeletal royal guards forming a triangle formation in front of three chests (`CON_HEAL_VIAL`, `CON_ANCIENT_SHARD` #5, `CON_MANA_FLASK` + `25 CON_GOLD_COIN`).
- **Design Intent**: Rewards `REL_EMBER_RING` (`5` Fire Damage piercing bolts!) and `WPN_RUNED_LONGSWORD` Charged Spins (`6+1 = 7` dmg vs undead) while stocking the player with extra flasks before `R20`.

#### `R20` — The Forgotten King's Sanctum (`28 × 22`) — *Final Boss Encounter*
- **Roster**: `1x BOSS_FORGOTTEN_KING` (`60 HP`, 3 phases) at **`(13, 6)`** + `2x ENM_SKELETON` (`spawn_trigger: phase_2_summon`) emerging from sarcophagi at **`(3, 10)`** and **`(24, 10)`** when Malakor drops to `40 HP`.
- Full spatial breakdown in `design/levels/BOSS_ARENA.md`.
