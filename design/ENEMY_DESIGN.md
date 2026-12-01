# Enemy & Boss Design — *Crypt of the Forgotten*

## Owner Summary
The crypt houses **6 distinct enemy types (`ENM_*`)** plus **1 multi-phase final boss (`BOSS_FORGOTTEN_KING`)**. Every enemy is built around **fair, readable combat**: before any foe swings a blade, fires an arrow, or casts a dark bolt, it pauses for `0.45s`–`0.75s` with a bright visual and audio signal ("telegraph") so attentive players can dodge, block, or counterattack. Enemy Health (HP) is tuned so standard foes fall in **2 to 4 sword strikes** rather than dragging out fights, while mini-boss `ENM_WARDEN_KNIGHT` and `BOSS_FORGOTTEN_KING` test timing, spacing, and resource mastery.

---

## 1. Master Enemy & Boss Roster

| Canonical ID | Role | Sprite Cell | Max HP | Contact / Attack Damage | Primary Rooms | Hits to Kill *(Rusted 2 dmg / Runed 4 dmg)* |
| :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| **`ENM_SKELETON`** | Melee Patrol / Guard | `24 x 24 px` | **6 HP** *(8 HP Elite in `R19`)* | **2 HP** *(1 Heart)* | `R02`, `R05`, `R06`, `R19` (Elite), `R20` (Phase 2 summon) | 3 hits / 2 hits *(R19 Elite: 2 hits Runed / 4 hits Rusted)* |
| **`ENM_BONE_ARCHER`** | Ranged Skirmisher | `24 x 24 px` | **4 HP** | **2 HP** *(Arrow, 1 Heart)* | `R05`, `R09` | 2 hits / 1 hit |
| **`ENM_SLIME_OOZE`** | Acid Lunge / Hazard | `16 x 16 px` | **6 HP** | **2 HP** + Toxin (`1 HP/2.5s` x3) | `R08`, `R09` | 3 hits / 2 hits *(1 Flare `4 dmg` + 1 slash)* |
| **`ENM_GARGOYLE`** | Ambush Bruiser | `24 x 24 px` | **10 HP** | **3 HP** *(1.5 Hearts)* | `R11`, `R17` | 5 hits (`R11`) / 3 hits (`R17`) |
| **`ENM_WARDEN_KNIGHT`** | Floor 2 Mini-Boss | `32 x 32 px` | **24 HP** | **3 HP** (Sweep) / **4 HP** (Slam) | `R12` | 6 hits (Runed) / 12 hits (Rusted) |
| **`ENM_WRAITH`** | Phasing Caster | `24 x 24 px` | **10 HP** | **3 HP** (`VFX_DARK_BOLT`) | `R15`, `R17` | 3 hits / 2 Lantern Flares + 1 hit |
| **`BOSS_FORGOTTEN_KING`** | Final 3-Phase Boss | `48 x 48 px` | **60 HP** | **3–4 HP** *(2–3 HP w/ Warden Plate)* | `R20` | ~12–16 hits across 3 phases |

*(Note: `ENM_SKELETON` in `R19` High Crypt Overlook uses the same `ENM_SKELETON` asset and base moveset tuned as an "Elite Pack" with `8 HP` and slightly brisker `0.38s` windup to keep Floor 3 engaging before `R20`.)*

---

## 2. Standard Enemies (`ENM_*`) — Behaviors, Tells & Counterplay

### `ENM_SKELETON` — Risen Bone-Guard
- **Identity**: King Malakor's rank-and-file tomb sentinels in tattered iron scraps.
- **Stats**: `6 HP` (`8 HP` Elite in `R19`), Speed `48 px/s` patrol / `68 px/s` chase, Damage `2 HP`.
- **Behavior**: Patrols corridors; upon spotting `PLR_HERO` within `112 px` (`84 px` if `REL_SHADOW_CLOAK` equipped), closes to `24 px` melee range and executes a forward sword lunge.
- **Telegraph**: Stops moving, raises rusted blade overhead, and flashes bright bone-white eye glints for **`0.45s`** before lunging `16 px` forward.
- **Recovery / Opening**: `0.50s` pause after swing.
- **Drops**: `CON_GOLD_COIN` (2–4 coins, 70% chance), `CON_HEAL_VIAL` (15% chance).

### `ENM_BONE_ARCHER` — Hollow Marksman
- **Identity**: Agile skeletal bowman stationed behind pits, water channels, or spike corridors.
- **Stats**: `4 HP`, Speed `40 px/s`, Damage `2 HP` (`140 px/s` arrow, `SFX_BONE_ARROW`).
- **Behavior**: Maintains `64–120 px` distance; retreats slowly if `PLR_HERO` gets within `40 px`.
- **Telegraph**: Kneels slightly, draws bowstring taut, and flashes a bright white arrowhead glint for **`0.65s`** before firing along the locked aim line (does not track after release).
- **Counterplay**: Sidestep, Dodge Roll, or time a `SHD_IRON_BUCKLER` parry (`0.18s` block window) to reflect the arrow back for `4` instant damage!
- **Drops**: `CON_GOLD_COIN` (3–5 coins, 75% chance).

### `ENM_SLIME_OOZE` — Cistern Acid-Blob
- **Identity**: Corrosive alchemical sludge bred in Floor 2's stagnant floodwaters.
- **Stats**: `6 HP`, Speed `32 px/s` ooze / `110 px/s` lunge, Damage `2 HP` + **Toxin** (`1 HP` every `2.5s` for `3` ticks = `3 HP` total, non-lethal stopping at `1 HP`; reduced to `1` tick by `ARM_WARDEN_PLATE`, cured by `CON_ANTIDOTE_HERB`).
- **Elemental Weakness**: Takes **2x Fire Damage** (`4` dmg from `WPN_CRYPT_LANTERN` Flare; `10` dmg from `REL_EMBER_RING` though acquired later).
- **Behavior**: Slides across shallow water and stone toward `PLR_HERO`.
- **Telegraph**: Squashes flat and bubbles bright emerald-green for **`0.50s`** before hopping `36 px` forward.
- **Drops**: `CON_ANTIDOTE_HERB` (35% chance) or `CON_GOLD_COIN` (2–3 coins).

### `ENM_GARGOYLE` — Stone Vault Sentinel
- **Identity**: Winged slate-carved ward-beasts flanking royal treasuries (`R11`, `R17`).
- **Stats**: `10 HP`, Speed `54 px/s` hover / `150 px/s` swoop, Damage `3 HP`.
- **Special Trait — Statue Ambush**: Begins motionless as a decorative stone statue (`invulnerable` while dormant) until `PLR_HERO` enters the trigger radius (`56 px`) or opens the guarded chest (`R11`). Wakes with a `0.60s` stone-cracking rumble (`VFX_DUST_PUFF`).
- **Attack Pattern**: Alternates a rapid swoop-claw dash (`0.55s` wing-flare + crimson-eye telegraph) with a short hovering reposition.
- **Counterplay**: Bait its swoop into walls/pillars (`0.65s` stun recovery if it clips a wall, or normal `0.55s` pause), then land 2–3 strikes.
- **Drops**: `CON_GOLD_COIN` (6–8 coins), `CON_MANA_FLASK` (25% chance).

### `ENM_WRAITH` — Scholar of the Ash Choir
- **Identity**: Floating violet-cloaked shades guarding Floor 3 (`R15`, `R17`).
- **Stats**: `10 HP`, Speed `44 px/s` float (ignores floor pits/spikes), Damage `3 HP` (`VFX_DARK_BOLT` at `120 px/s`, `SFX_WRAITH_CAST`).
- **Elemental Weakness**: Takes **2x Fire Damage** (`4` dmg from `WPN_CRYPT_LANTERN` Flare, `10` dmg one-shot from `REL_EMBER_RING`).
- **Attack Pattern**: Fires `VFX_DARK_BOLT` toward `PLR_HERO`; after every 2nd cast (or immediately after taking 2 melee hits), phases out and teleports `48–64 px` to an open tile (`0.50s` visible violet shimmer before reappearing).
- **Telegraph**: Tilts hood back and gathers swirling violet sparks for **`0.60s`** before firing.
- **Drops**: `CON_MANA_FLASK` (30% chance), `CON_GOLD_COIN` (5–8 coins).

---

## 3. Mini-Boss: `ENM_WARDEN_KNIGHT` (`R12` — Warden's Barracks)

- **Title**: *Sir Vaelor, Captain of the Flooded Watch*
- **Stats**: **24 HP**, Speed `52 px/s`, `32 x 32 px` heavy armored frame.
- **Guaranteed Drop**: **`KEY_SILVER_RELIQUARY`** (plus `15 CON_GOLD_COIN`).
- **Signature Mechanic — Directional Tower Shield**:
  - While facing `PLR_HERO` in neutral stance, frontal sword hits clang harmlessly (`SFX_SHIELD_BLOCK`, `0` damage).
  - **How to Break / Bypass Defense**:
    1. Dodge-roll past his attack to strike his exposed back/flank.
    2. Counterattack during his **`0.80s` post-slam recovery** when his shield drops.
    3. Use **`WPN_CRYPT_LANTERN` Flare (`15 MP`)**—fire bypasses his shield, deals **2 Fire Damage**, and staggers him open for `1.0s`!
- **Attacks & Telegraphs**:
  1. **Halberd Sweep (`3 HP`)**: Pulls halberd right for `0.55s` (steel glint), swings a wide `140°` arc (`32 px` reach).
  2. **Oath-Breaker Slam (`4 HP`)**: Raises shield and halberd high for `0.70s` (floor dust ring warning), lunges `28 px` and slams down, leaving himself open for `0.80s`.

---

## 4. Final Boss: `BOSS_FORGOTTEN_KING` (`R20` — The Forgotten King's Sanctum)

- **Lore & Presence**: King Malakor (`48 x 48 px` towering armored shade), displaying `UI_BOSS_BAR` across the bottom/top-edge safe frame with **60 HP** divided into three clear 20-HP phase notches.
- **Sanctum Arena (`R20`)**: Features 4 solid, indestructible stone pillars that provide reliable line-of-sight cover against `VFX_DARK_BOLT` volleys.

| Phase | HP Threshold | New Attacks & Mechanics | Telegraph & Punish Window |
| :--- | :---: | :--- | :--- |
| **Phase 1: The Crowned Duelist** | `60 -> 41 HP` (`100%–67%`) | 1. **Royal Cleave (`3 HP`)**: `40 px` wide greatsword arc.<br>2. **Sovereign Lunge (`3 HP`)**: Fast `56 px` thrust across the marble floor. | `0.55s` golden-blade glint before Cleave; `0.60s` crouched back-step before Lunge. `0.70s` punish window after Lunge. |
| **Phase 2: Sovereign of Ashes** | `40 -> 21 HP` (`66%–34%`) | Transition roar (`SFX_BOSS_ROAR`, `0.80s` invulnerable burst) lights arena braziers.<br>1. Retains Royal Cleave & Lunge.<br>2. **Ash Volley (`3 HP`)**: Fires a 3-bolt fan of `VFX_DARK_BOLT`.<br>3. **Leaping Crown Slam (`4 HP`)**: Jumps high and crashes down with a `40 px` shockwave.<br>4. **Summon Guard (Once)**: Calls `2x ENM_SKELETON` from side alcoves. | `0.75s` dark shadow ring expands on the floor beneath target spot before Slam lands; `0.85s` stagger recovery after Slam. |
| **Phase 3: Unchained Remnant** | `20 -> 0 HP` (`33%–0%`) | Crown shatters into orbiting embers (`SFX_BOSS_ROAR`). Faster `76 px/s` glide.<br>1. **Phantom Blink**: Teleports behind pillars or opposite side of arena (`0.50s` shimmer).<br>2. **Double Cleave Combo (`3 HP` x2)**: Left-to-right twin slash.<br>3. **Crown Burst (`3 HP`)**: Fires 6 radial `VFX_DARK_BOLT` orbs. | Every **3rd attack cycle**, Malakor kneels in exhaustion for **`1.10s`**, allowing players to unload Charged Spins (`WPN_RUNED_LONGSWORD`) or `REL_EMBER_RING` bolts! |

- **Victory Reward**: `BOSS_FORGOTTEN_KING` dissolves in golden ash (`VFX_DEATH_POOF`), unlocking the Sanctum Ascension Altar and triggering the victory appraisal screen.
