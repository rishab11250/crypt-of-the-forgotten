# Progression, Pacing & Economy — *Crypt of the Forgotten*

## Owner Summary
A great 20-room dungeon feels neither overwhelming at the start nor trivial at the end. This document maps out **how challenge, player strength, and rewards rise smoothly across all three floors**. Every mandatory lock has its key or tool placed cleanly ahead of it so players can never get permanently stuck ("soft-locked"). Meanwhile, optional secret rooms (`R13`, `R19`) and hidden `CON_ANCIENT_SHARD` fragments reward thorough explorers with extra survivability and power for the final duel against King Malakor (`BOSS_FORGOTTEN_KING`) in `R20`.

---

## 1. Golden-Path Dependency Chain (Zero Soft-Locks)

```
[R01 Start: WPN_RUSTED_BLADE + ARM_LEATHER_MAIL]
   │
   ├──► [R03 East Rest Alcove]: PRP_SHRINE_HEAL + WPN_CRYPT_LANTERN (Guaranteed pre-Floor 2!)
   │
   └──► [R02 West Ossuary] ──► [R04 Bone-Gate Puzzle] (DOR_PUZZLE_GATE)
                                      │
                                      ▼
                               [R05 Catacomb Gauntlet] ──► [R06 Crypt-Keeper's Study: KEY_IRON_CRYPT + REL_HEART_VESSEL]
                                                                  │
                                                                  ▼
                               [R07 Vestibule Stairwell (DOR_IRON_LOCKED)] ══► Descend to Floor 2
                                                                                  │
   ┌──────────────────────────────────────────────────────────────────────────────┘
   ▼
[R08 Reliquary Landing] ──┬──► [R09 Sunken Cistern] ──(DOR_SECRET_WALL)──► [R13 Secret Vault: SHD_IRON_BUCKLER + REL_SHADOW_CLOAK]
                          │
                          └──► [R10 Torch-Brazier Puzzle (needs WPN_CRYPT_LANTERN -> opens 2x DOR_PUZZLE_GATE)]
                                      │
                                      ├──► [R11 Cursed Treasury: WPN_RUNED_LONGSWORD + CON_MANA_FLASK]
                                      │
                                      └──► [R12 Warden's Barracks: ENM_WARDEN_KNIGHT -> drops KEY_SILVER_RELIQUARY]
                                                  │
                                                  ▼
                               [R14 Reliquary Descent (DOR_SILVER_LOCKED)] ══► Descend to Floor 3
                                                                                  │
   ┌──────────────────────────────────────────────────────────────────────────────┘
   ▼
[R15 Sanctum Antechamber] ──┬──► [R17 Ash Gallery: ARM_WARDEN_PLATE + REL_EMBER_RING]
                            │
                            └──► [R16 Ritual Pillar Puzzle -> awards KEY_SANCTUM_SEAL]
                                        │
                                        ▼
[R18 Pre-Boss Sanctuary (DOR_SEAL_GATE): PRP_SHRINE_HEAL + KEY_BOSS_CROWN]
   │
   ├──(Optional Side Chamber)──► [R19 High Crypt Overlook: Flasks + Shard + Elite ENM_SKELETON pack]
   │
   └──► [R20 The Forgotten King's Sanctum (DOR_BOSS_GATE): BOSS_FORGOTTEN_KING -> Victory!]
```

*(Note: `R13` is accessible via `DOR_SECRET_WALL` off `R09` once spotted/struck, and `R19` is an optional side chamber off `R18` or `R17`—neither blocks main progression.)*

---

## 2. Floor-by-Floor Pacing & Power Curve

| Floor / Stage | Player Expected Stats | Dominant Enemies & Hazards | Combat Feel & Pacing Goal |
| :--- | :--- | :--- | :--- |
| **Floor 1 Early** (`R01`–`R04`) | `12 HP` (6 Hearts), `2 Dmg` (`WPN_RUSTED_BLADE`), `0 DR` (`ARM_LEATHER_MAIL`) | `ENM_SKELETON` (6 HP, 2 dmg) | **Onboarding**: Learn slash spacing and Dodge Roll in `R02`; rest and claim `WPN_CRYPT_LANTERN` in `R03`; solve spatial block puzzle in `R04`. |
| **Floor 1 Late** (`R05`–`R07`) | `12 -> 16 HP` (`REL_HEART_VESSEL` in `R06`), `2 Dmg` + Lantern Flare | `ENM_SKELETON` + `ENM_BONE_ARCHER` + `TRP_FLOOR_SPIKES` | **First Pressure Test**: Combine melee and ranged dodging around spikes (`R05`), then earn `REL_HEART_VESSEL` (+4 Max HP) and `KEY_IRON_CRYPT` in `R06`. |
| **Floor 2 Early** (`R08`–`R10`) | `16 HP` (8 Hearts), `2 Dmg` + `WPN_CRYPT_LANTERN` (4 Fire dmg vs Slime) | `ENM_SLIME_OOZE` + `ENM_BONE_ARCHER` + `TRP_DART_WALL` | **Tool Mastery**: `WPN_CRYPT_LANTERN` shines against `ENM_SLIME_OOZE`, reveals `R13` (`DOR_SECRET_WALL`) off `R09`, and solves the 4-brazier puzzle in `R10`. |
| **Floor 2 Late** (`R11`–`R14`) | `16 HP`, `2 -> 4 Dmg` (`WPN_RUNED_LONGSWORD` in `R11`), optional `SHD_IRON_BUCKLER` & `REL_SHADOW_CLOAK` (`R13`) | `ENM_GARGOYLE` (10 HP, 3 dmg), `ENM_WARDEN_KNIGHT` (24 HP, 3–4 dmg) | **Major Power Spike**: Surviving the `R11` Gargoyle ambush doubles weapon damage (`2 -> 4`), equipping `PLR_HERO` cleanly for the `R12` Captain duel. |
| **Floor 3 Main** (`R15`–`R19`) | `16–18 HP`, `4–5 Dmg`, `1 DR` (`ARM_WARDEN_PLATE` in `R17`), `REL_EMBER_RING` | `ENM_WRAITH`, `ENM_GARGOYLE`, Elite `ENM_SKELETON`, `TRP_POISON_VENT` | **Endgame Synthesis**: `R17` grants `-1` incoming damage and ranged `Ember Bolt` (`5` dmg / `10` vs Wraiths), preparing players for `R19` and `R20`. |
| **Climax** (`R20`) | `16–18 HP` (8–9 Hearts), `4–5 Dmg`, `1 DR`, `60–80 MP`, 2–5 `CON_HEAL_VIAL` | `BOSS_FORGOTTEN_KING` (60 HP, 3 Phases, 3–4 raw / 2–3 mitigated dmg) | **Fair Climax**: With `ARM_WARDEN_PLATE`, player survives 6–8 boss hits before healing, creating a tense, skill-rewarding 3-phase showdown. |

---

## 3. Resource & Upgrade Economy (`CON_GOLD_COIN`, `CON_ANCIENT_SHARD`)

### Gold (`CON_GOLD_COIN`) Flow
Players earn Gold purely inside the crypt—no farming loops required:
- **Floor 1 Fixed Gold**: **`79` `CON_GOLD_COIN`** (crates, urns, and `R02`/`R05` chests; plus optional random enemy drops).
- **Floor 2 Fixed Gold**: **`122` `CON_GOLD_COIN`** (urns, crates, `R09`/`R11`/`R12`/`R13` chests, and `R12` mini-boss drop; plus optional random enemy drops).
- **Floor 3 Fixed Gold**: **`70` `CON_GOLD_COIN`** (urns in `R15`–`R18` and `R19` side-chamber chest; plus optional random enemy drops).
- **Total Run Gold**: **`271` `CON_GOLD_COIN`** fixed across all 3 floors (plus optional random enemy drops).
- **Shrine Basin Prices** (at `PRP_SHRINE_HEAL` in `R03` and `R18`):
  - `CON_HEAL_VIAL`: **25 Gold** (max stack 5)
  - `CON_MANA_FLASK`: **25 Gold** (max stack 5)
  - `CON_ANTIDOTE_HERB`: **15 Gold** (max stack 5)
  - *Design Intent*: Even a player who explores casually can afford **4–6 extra vials/herbs** before `R20`, while careful players finish rich for a higher Appraisal Rank.

### Ancient Shards (`CON_ANCIENT_SHARD` — 5 Total)
Exactly **5 `CON_ANCIENT_SHARD`** items are tucked into optional corners across the 3 floors:
1. **Shard #1**: `R02` (West Ossuary — hidden behind smashable `PRP_CRATE` cluster)
2. **Shard #2**: `R05` (Catacomb Gauntlet — risky side alcove past `TRP_FLOOR_SPIKES`)
3. **Shard #3**: `R09` (Sunken Cistern — unlocked by `PRP_LEVER_SWITCH` bridge)
4. **Shard #4**: `R13` (Secret Shadow Vault — bonus reward behind `DOR_SECRET_WALL`)
5. **Shard #5**: `R19` (High Crypt Overlook — guarded by Elite `ENM_SKELETON` pack)

- **Redemption Rule**: Offering **3 `CON_ANCIENT_SHARD`** at `PRP_SHRINE_HEAL` (`R03` or `R18`) grants **one permanent Shrine Tempering** (choose `+1 Bonus Sword Damage`, `+2 Max HP`, or `+20 Max MP`). Because only 3 of 5 are needed, players don't need a guide to benefit—yet finding all 5 earns top completion rank!

---

## 4. Win, Loss & Checkpoint Rules

- **Checkpoints (`PRP_SHRINE_HEAL`)**:
  - Default start checkpoint: `R01` Entrance Hall.
  - Activating `PRP_SHRINE_HEAL` in `R03` (Floor 1) or `R18` (Floor 3) updates the active respawn shrine and writes a local offline save slot.
  - Floor transitions (`R08` Landing, `R15` Antechamber) also register a soft floor-entry autosave so players never lose an entire floor of progress upon quitting.
- **Loss State (`0 HP`)**:
  - `PLR_HERO` respawns at the last shrine/floor checkpoint with **100% HP & Mana**, keeping all permanent keys (`KEY_*`), equipment (`WPN_*`, `ARM_*`, `SHD_*`), relics (`REL_*`), and solved puzzle gates (`DOR_PUZZLE_GATE`, `DOR_SECRET_WALL`).
  - Only un-cleared combat rooms respawn their standard enemies (`ENM_*`), preventing attrition soft-locks while preserving tension.
- **Win State (`R20` Victory)**:
  - Defeating `BOSS_FORGOTTEN_KING` unlocks the Sanctum Altar, presenting the **Warden's Final Appraisal**:
    - **Rank S (Grand Relic-Warden)**: Cleared all 20 rooms (`R13` + `R19` discovered), 5/5 `CON_ANCIENT_SHARD`, `<= 2` deaths.
    - **Rank A (Oath-Keeper)**: Cleared `R20` with at least 1 secret room (`R13` or `R19`) and `>= 3` shards.
    - **Rank B (Crypt-Breaker)**: Cleared `R20` main path.
