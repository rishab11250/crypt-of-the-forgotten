# World Map & Macro Crypt Overview — *Crypt of the Forgotten*

## Owner Summary (Plain English)
*Crypt of the Forgotten* takes place inside **the Sunken Crypt of King Malakor**, an ancient three-story underground tomb hidden beneath a ruined abbey. Rather than wandering through endless random corridors, the player descends through **exactly 20 handcrafted rooms (`R01`–`R20`)** split across **3 distinct floors**:
1. **Floor 1 — The Sunken Vestibule (`R01`–`R07`)**: Damp stone entrance halls that gently teach combat, award the essential **Brass Crypt-Lantern (`WPN_CRYPT_LANTERN`)**, and introduce block-pushing puzzles.
2. **Floor 2 — The Flooded Reliquary (`R08`–`R14`)**: Submerged cisterns and dark armories guarded by acid slimes, wall dart traps, gargoyles, and the Captain of the Guard (`ENM_WARDEN_KNIGHT`).
3. **Floor 3 — The Forgotten Sanctum (`R15`–`R20`)**: Pale marble ritual chambers haunted by floating wraiths and poison vents, culminating in the grand 3-phase final showdown against **King Malakor (`BOSS_FORGOTTEN_KING`)** in `R20`.

Every floor has a clear visual identity, its own music and ambient soundscape, a guaranteed path forward with zero dead-end traps, and optional secret rooms for curious explorers.

---

## 1. Three-Floor Macro Structure

| Floor | Name | Rooms | Tileset | Audio Identity (`BGM` / `AMB`) | Core Theme & Player Experience | Progression Gate Out |
| :---: | :--- | :---: | :--- | :--- | :--- | :--- |
| **1** | **The Sunken Vestibule** | `R01`–`R07` (7) | `TS_CRYPT_STONE` | `BGM_FLOOR1_VESTIBULE`<br>`AMB_CRYPT_DRIP` | Mossy limestone, crumbling urns, cautious onboarding, obtaining `WPN_CRYPT_LANTERN`, and solving the first push-block gate. | `KEY_IRON_CRYPT` (`R06`) unlocks `DOR_IRON_LOCKED` (`R07` stairs down to `R08`). |
| **2** | **The Flooded Reliquary** | `R08`–`R14` (7) | `TS_FLOODED_RELIQUARY` | `BGM_FLOOR2_RELIQUARY`<br>`AMB_WIND_HOLLOW` | Ankle-deep cistern water, dark unlit braziers, acid slimes, gargoyle ambushes, and the mini-boss Captain duel. | `KEY_SILVER_RELIQUARY` (`R12` mini-boss drop) unlocks `DOR_SILVER_LOCKED` (`R14` stairs down to `R15`). |
| **3** | **The Forgotten Sanctum** | `R15`–`R20` (6) | `TS_SANCTUM_MARBLE` | `BGM_FLOOR3_SANCTUM`<br>`AMB_SANCTUM_HUM`<br>(`BGM_BOSS_KING` in `R20`) | Ash-dusted white marble, bottomless floor chasms, toxic floor vents, rune levers, final shrine prep, and King Malakor's throne room. | `KEY_SANCTUM_SEAL` (`R16`) opens `R18`; `KEY_BOSS_CROWN` (`R18`) unlocks `DOR_BOSS_GATE` (`R20`). |

---

## 2. Macro World Map Diagram

```text
================================================================================
FLOOR 1: THE SUNKEN VESTIBULE (TS_CRYPT_STONE)
================================================================================

  [R07: Vestibule Stairwell]  <===(STAIRS DOWN to R08)
              ^
     (DOR_IRON_LOCKED: needs KEY_IRON_CRYPT)
              |
  [R05: Catacomb Gauntlet] <---(DOR_WOOD_OPEN)---> [R06: Crypt-Keeper's Study]
              ^                                      (KEY_IRON_CRYPT + REL_HEART_VESSEL)
     (DOR_PUZZLE_GATE: PZL_R04_BONE_GATE)
              |
  [R04: Bone-Gate Puzzle Chamber]
              ^
       (DOR_WOOD_OPEN)
              |
  [R02: West Ossuary] <---(DOR_WOOD_OPEN)---> [R01: Crypt Entrance Hall] <---(DOR_WOOD_OPEN)---> [R03: East Rest Alcove]
  (Shard #1 + Heal Vial)                      (START + Checkpoint)                               (PRP_SHRINE_HEAL + WPN_CRYPT_LANTERN)

================================================================================
FLOOR 2: THE FLOODED RELIQUARY (TS_FLOODED_RELIQUARY)
================================================================================

  [R13: Secret Shadow Vault]                  [R11: Cursed Treasury]
  (SHD_IRON_BUCKLER + REL_SHADOW_CLOAK        (WPN_RUNED_LONGSWORD + CON_MANA_FLASK)
   + Shard #4)                                        ^
              ^                                       | (DOR_PUZZLE_GATE: PZL_R10_FOUR_BRAZIERS)
   (DOR_SECRET_WALL: needs WPN_CRYPT_LANTERN)         |
              |                                       v
  [R09: Sunken Cistern] <---(DOR_WOOD_OPEN)---> [R08: Reliquary Landing] <---(DOR_WOOD_OPEN)---> [R10: Torch-Brazier Puzzle Room]
  (Bridge Lever + Shard #3)                      (STAIRS UP to R07)                               (Needs WPN_CRYPT_LANTERN)
                                                                                                         |
                                                                      (DOR_PUZZLE_GATE: PZL_R10_FOUR_BRAZIERS)
                                                                                                         v
                                                 [R14: Reliquary Descent] <---(DOR_SILVER_LOCKED)--- [R12: Warden's Barracks]
                                                 (STAIRS DOWN to R15)       (needs KEY_SILVER_RELIQUARY) (ENM_WARDEN_KNIGHT Mini-Boss)

================================================================================
FLOOR 3: THE FORGOTTEN SANCTUM (TS_SANCTUM_MARBLE)
================================================================================

                                              [R20: The Forgotten King's Sanctum]
                                              (28x22 Boss Arena: BOSS_FORGOTTEN_KING)
                                                      ^
                                             (DOR_BOSS_GATE: needs KEY_BOSS_CROWN)
                                                      |
                                              [R18: Pre-Boss Sanctuary] <---(DOR_SECRET_WALL)---> [R19: High Crypt Overlook]
                                              (PRP_SHRINE_HEAL + KEY_BOSS_CROWN)                  (Optional: 3x Elite ENM_SKELETON + Shard #5)
                                                      ^
                                             (DOR_SEAL_GATE: needs KEY_SANCTUM_SEAL)
                                                      |
  [R16: Ritual Pillar Puzzle] <---(DOR_WOOD_OPEN)---> [R15: Sanctum Antechamber] <---(DOR_WOOD_OPEN)---> [R17: Ash Gallery]
  (Awards KEY_SANCTUM_SEAL)                            (STAIRS UP to R14)                                 (ARM_WARDEN_PLATE + REL_EMBER_RING)
```

---

## 3. Wing Themes & Environmental Storytelling

### Wing 1 — The Sunken Vestibule (`R01`–`R07`)
- **Visual Character**: Weathered grey flagstones, moss cracks, low stone sarcophagi (`PRP_SARCOPHAGUS`), and flickering wall sconces (`PRP_TORCH_SCONCE`).
- **Story Role**: Built for mourners and outer tomb guards. The entrance (`R01`) is peaceful and safe so the player can orient themselves and read *Oath of the Threshold* (`PRP_LORE_TABLET`). The east alcove (`R03`) preserves the camp of an earlier Warden who left behind `WPN_CRYPT_LANTERN` and a still-active healing shrine (`PRP_SHRINE_HEAL`).

### Wing 2 — The Flooded Reliquary (`R08`–`R14`)
- **Visual Character**: Dark slate stonework cut by shallow blue water channels (`~`), stone bridges, dripping wall grates, and extinguished bronze braziers (`PRP_BRAZIER`).
- **Story Role**: Originally housed Malakor's kilns and royal armory before groundwater broke in. Darkness and damp extinguished the ritual flames in `R10`, sealing off the treasury (`R11`) and the Watch Captain's barracks (`R12`). A hidden spy cache (`R13`) sits behind cracked masonry off the cistern (`R09`).

### Wing 3 — The Forgotten Sanctum (`R15`–`R20`)
- **Visual Character**: Dry, pale sanctum marble (`TS_SANCTUM_MARBLE`), deep void chasms (`R15`), bronze poison grates (`TRP_POISON_VENT`), gilded crown gates (`DOR_BOSS_GATE`), and Malakor's towering 4-pillar throne hall (`R20`).
- **Story Role**: The royal inner court where the Ash Choir (`ENM_WRAITH`) tended the three seal pillars (`R16`). Beyond `DOR_SEAL_GATE`, Malakor's final confession in `R18` invites the Warden to claim `KEY_BOSS_CROWN` and end his curse inside `R20`.

---

## 4. Progression Gates, Secret Routes & Shard Map

### Mandatory Progression Gates
1. **East Alcove Lantern Pickup (`R03`)**: Must be accessible immediately from `R01` with zero enemies in between, ensuring `PLR_HERO` owns `WPN_CRYPT_LANTERN` before descending to Floor 2.
2. **Bone-Gate Barrier (`R04 -> R05`)**: `DOR_PUZZLE_GATE` opens when both `PRP_PUSH_BLOCK` stones rest on the twin `PRP_PRESSURE_PLATE` tiles.
3. **Iron Crypt Gate (`R05 -> R07`)**: `DOR_IRON_LOCKED` opens with `KEY_IRON_CRYPT` guarded by 2 `ENM_SKELETON` sentinels in `R06`.
4. **Four-Brazier Barrier (`R10 -> R11` & `R10 -> R12`)**: `DOR_PUZZLE_GATE` doors open when `WPN_CRYPT_LANTERN` lights the 4 `PRP_BRAZIER` pedestals in clockwise order.
5. **Silver Reliquary Gate (`R12 -> R14`)**: `DOR_SILVER_LOCKED` opens with `KEY_SILVER_RELIQUARY` dropped by mini-boss `ENM_WARDEN_KNIGHT` in `R12`.
6. **Sanctum Seal Gate (`R15 -> R18`)**: `DOR_SEAL_GATE` opens with `KEY_SANCTUM_SEAL` awarded in `R16` after aligning the 3 `PRP_LEVER_SWITCH` pillars.
7. **Boss Crown Gate (`R18 -> R20`)**: `DOR_BOSS_GATE` opens with `KEY_BOSS_CROWN` resting on the altar chest in `R18`.

### Optional Secret & Explorer Routes
- **Secret Route 1 — `R09 -> R13` (`Secret Shadow Vault`)**: Shimmering cracked masonry (`DOR_SECRET_WALL`) along the north wall of `R09` reveals a hidden vault holding `SHD_IRON_BUCKLER`, `REL_SHADOW_CLOAK`, `CON_ANCIENT_SHARD` #4, and `25 CON_GOLD_COIN`.
- **Secret Route 2 — `R18 -> R19` (`High Crypt Overlook`)**: Cracked east wall (`DOR_SECRET_WALL`) inside the Pre-Boss Sanctuary leads to an elite 3-skeleton ambush guarding `CON_HEAL_VIAL`, `CON_MANA_FLASK`, `CON_ANCIENT_SHARD` #5, and `25 CON_GOLD_COIN`.
- **Optional Power Detour — `R15 -> R17` (`Ash Gallery`)**: Not strictly required to open `R18`, but strongly encouraged—grants `ARM_WARDEN_PLATE` (`-1` damage taken) and `REL_EMBER_RING` (`Ember Bolt`) before entering `R20`.

### Five `CON_ANCIENT_SHARD` Locations (3 Needed for Tempering)
1. **Shard #1 (`R02`)**: NW corner behind breakable `PRP_CRATE` cluster.
2. **Shard #2 (`R05`)**: SE alcove inside `PRP_CHEST_WOOD` behind `TRP_FLOOR_SPIKES`.
3. **Shard #3 (`R09`)**: SW island inside `PRP_CHEST_WOOD`, reached after pulling the center `PRP_LEVER_SWITCH` bridge.
4. **Shard #4 (`R13`)**: Center `PRP_CHEST_WOOD` inside the secret vault off `R09`.
5. **Shard #5 (`R19`)**: Center `PRP_CHEST_ORNATE` behind the elite `ENM_SKELETON` pack off `R18`.

---

## 5. Pacing Map & Checkpoint Rhythm

| Segment | Rooms | Target Duration | Combat / Puzzle Mix | Checkpoint / Recovery Anchor |
| :--- | :---: | :---: | :--- | :--- |
| **Opening & Orientation** | `R01`–`R03` | ~8–10 min | Safe exploration + first `ENM_SKELETON` duel + guaranteed `WPN_CRYPT_LANTERN` | `R01` initial spawn; `R03` `PRP_SHRINE_HEAL` checkpoint |
| **Floor 1 Climax** | `R04`–`R07` | ~10–14 min | Spatial block puzzle (`R04`), spike/archer gauntlet (`R05`), guarded key (`R06`) | `R06` awards `REL_HEART_VESSEL` (+4 Max HP) before descent |
| **Floor 2 Exploration** | `R08`–`R10`, `R13` | ~12–16 min | Flooded slimes (`R08`–`R09`), dart-trap cistern + secret vault (`R13`), 4-brazier puzzle (`R10`) | `R08` floor-entry autosave + `CON_ANTIDOTE_HERB` drops |
| **Floor 2 Climax** | `R11`–`R12`, `R14` | ~10–14 min | Gargoyle ambush for `WPN_RUNED_LONGSWORD` (`R11`), `ENM_WARDEN_KNIGHT` duel (`R12`) | `R12` chest holds `CON_HEAL_VIAL` |
| **Floor 3 Trials** | `R15`–`R17` | ~12–16 min | Wraith intro (`R15`), 3-lever puzzle (`R16`), poison/wraith gallery for `ARM_WARDEN_PLATE` (`R17`) | `R15` floor-entry autosave |
| **Sanctum Finale** | `R18`–`R20` | ~10–18 min | Final rest & Shard Tempering (`R18`), optional elite room (`R19`), 3-phase `BOSS_FORGOTTEN_KING` (`R20`) | `R18` `PRP_SHRINE_HEAL` right outside `DOR_BOSS_GATE` |
| **Total First Run** | `R01`–`R20` | **~62–88 min** | Balanced alternating waves of fight -> puzzle -> reward -> shrine | Zero permanent loss; keys/gear/puzzles persist on death |
