# Items, Equipment, Keys & Relics — *Crypt of the Forgotten*

## Owner Summary
Every piece of gear in *Crypt of the Forgotten* is handcrafted and placed deliberately across the 20 rooms—there is no random loot clutter or confusing stat bloat. You begin the descent with basic starting gear (`WPN_RUSTED_BLADE` and `ARM_LEATHER_MAIL`), quickly acquire your signature utility tool (`WPN_CRYPT_LANTERN`) in `R03` before reaching Floor 2, and steadily upgrade your offense (`WPN_RUNED_LONGSWORD`), defense (`SHD_IRON_BUCKLER`, `ARM_WARDEN_PLATE`), and magical mobility (`REL_HEART_VESSEL`, `REL_SHADOW_CLOAK`, `REL_EMBER_RING`). All **18 canonical item IDs** are locked below.

---

## 1. Canonical Starting Equipment Contract

```text
starting_items = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]
```
- `PLR_HERO` starts inside `R01` (Crypt Entrance Hall) with `WPN_RUSTED_BLADE` equipped in the Weapon slot, `ARM_LEATHER_MAIL` equipped in the Armor slot, `12 HP` (6 Hearts), `60 MP`, and `100 STA`.
- **Zero-Softlock Rule**: `WPN_CRYPT_LANTERN` is guaranteed on a visible pedestal/chest in `R03` (East Rest Alcove, Floor 1) before descending to Floor 2 and long before `R10`'s brazier puzzle.

---

## 2. Weapons & Tools (`WPN_*` — 3 IDs)

| Canonical ID | Name | Where Found | Stats & Mechanics |
| :--- | :--- | :--- | :--- |
| **`WPN_RUSTED_BLADE`** | Rusted Relic-Blade | **Starting Gear** (`R01`) | **Damage**: `2` normal slash / `3` Charged Spin.<br>**Reach**: `20 px` (`90°` sweep), `0.28s` cycle.<br>*Reliable iron shortblade chipped from years on the border road.* |
| **`WPN_CRYPT_LANTERN`** | Brass Crypt-Lantern | **`R03`** (East Rest Alcove — Guaranteed) | **Passive**: Projects a warm `36 px` light radius in dark rooms (`R10`, deep crypt shadows) and gently highlights cracked `DOR_SECRET_WALL` masonry.<br>**Active Skill — Lantern Flare (`15 MP`)**: Emits a `48 px` golden flame wave (`VFX_TORCH_FLAME`) that ignites `PRP_BRAZIER` / `PRP_TORCH_SCONCE`, staggers shielded `ENM_WARDEN_KNIGHT`, and deals **2 Fire Damage** (**4** vs `ENM_SLIME_OOZE` and `ENM_WRAITH`). |
| **`WPN_RUNED_LONGSWORD`** | Runed Longsword | **`R11`** (Cursed Treasury, behind `ENM_GARGOYLE` ambush) | **Damage**: `4` normal slash / `6` Charged Spin (**+1 bonus damage** vs undead on Charged Spin).<br>**Reach**: `26 px` (`110°` sweep), `0.26s` cycle.<br>*Replaces `WPN_RUSTED_BLADE` as a crisp 2x power upgrade for Floor 2–3.* |

---

## 3. Armor & Shield (`ARM_*`, `SHD_*` — 3 IDs)

| Canonical ID | Name | Where Found | Stats & Mechanics |
| :--- | :--- | :--- | :--- |
| **`ARM_LEATHER_MAIL`** | Boiled Leather Mail | **Starting Gear** (`R01`) | **Defense**: `0` flat reduction (baseline `PLR_HERO` durability), full `96 px/s` speed.<br>*Light traveler's brigandine suited for quiet crypt scouting.* |
| **`SHD_IRON_BUCKLER`** | Iron Crypt-Buckler | **`R13`** (Secret Shadow Vault, behind `DOR_SECRET_WALL`) | **Block**: Hold Guard to block **100% of frontal melee & arrow damage** (reduces `BOSS_FORGOTTEN_KING` slam damage by 50%) at **`15 STA`** per blocked hit.<br>**Parry**: Raising guard within `0.18s` of an `ENM_BONE_ARCHER` arrow or `TRP_DART_WALL` dart reflects it back! |
| **`ARM_WARDEN_PLATE`** | Sanctified Warden Plate | **`R17`** (Ash Gallery, Floor 3) | **Defense**: **-1 Damage taken** from every hit (minimum `1` damage taken).<br>**Bonus**: Reduces Toxin / Crypt Poison (`ENM_SLIME_OOZE`, `TRP_POISON_VENT`) to **`1` tick (`1 HP` total)** and prevents knockback from `ENM_SKELETON` / `ENM_SLIME_OOZE` grazes, with zero movement penalty. |

---

## 4. Keys & Progression Seals (`KEY_*` — 4 IDs)

| Canonical ID | Name | Obtained From | Unlocks |
| :--- | :--- | :--- | :--- |
| **`KEY_IRON_CRYPT`** | Iron Crypt Key | **`R06`** (Crypt-Keeper's Study chest) | **`DOR_IRON_LOCKED`** in `R07` (opens stairs to Floor 2 `R08`). |
| **`KEY_SILVER_RELIQUARY`** | Silver Reliquary Key | **`R12`** (Dropped by `ENM_WARDEN_KNIGHT`) | **`DOR_SILVER_LOCKED`** in `R14` (opens stairs to Floor 3 `R15`). |
| **`KEY_SANCTUM_SEAL`** | Sanctum Seal | **`R16`** (Awarded upon solving 3-Rune Ritual Pillar Puzzle) | **`DOR_SEAL_GATE`** in `R18` (opens Pre-Boss Sanctuary). |
| **`KEY_BOSS_CROWN`** | Crown of the Forgotten | **`R18`** (Altar pedestal beside final lore tablet) | **`DOR_BOSS_GATE`** in `R20` (opens The Forgotten King's Sanctum). |

---

## 5. Consumables & Currencies (`CON_*` — 5 IDs)

| Canonical ID | Name | Stack Cap | Source | Effect & Usage |
| :--- | :--- | :---: | :--- | :--- |
| **`CON_HEAL_VIAL`** | Crimson Heal Vial | `5` | Chests (`R02`, `R19`), drops, `PRP_SHRINE_HEAL` Basin (`25` Gold) | Instantly restores **+6 HP (3 Hearts)** with `VFX_HEAL_GLOW`. Quick-key `1`. |
| **`CON_MANA_FLASK`** | Azure Mana Flask | `5` | Chests (`R11`, `R19`), drops, `PRP_SHRINE_HEAL` Basin (`25` Gold) | Instantly restores **+40 MP** (4 crystal pips). Quick-key `2`. |
| **`CON_ANTIDOTE_HERB`** | Pale Antidote Herb | `5` | `PRP_URN` / `ENM_SLIME_OOZE` drops, Floor 2–3 chests, Basin (`15` Gold) | Immediately cures Toxin / Crypt Poison and grants **15s Poison Immunity**. Quick-key `3`. |
| **`CON_GOLD_COIN`** | Ancient Gold Coin | `999` | Broken `PRP_CRATE` / `PRP_URN`, chests, enemy drops | Spent at `PRP_SHRINE_HEAL` Offering Basin (`R03`, `R18`) for emergency vials/herbs; counted in Final Warden Appraisal. |
| **`CON_ANCIENT_SHARD`** | Ancient Sanctum Shard | `5` | 5 hidden caches across Floors 1–3 (`R02`, `R05`, `R09`, `R13`, `R19`) | Offer **3 Shards** at `PRP_SHRINE_HEAL` (`R03` or `R18`) for **one permanent Shrine Tempering**: choose **+1 Bonus Sword Damage**, **+2 Max HP (+1 Heart)**, or **+20 Max MP**. |

---

## 6. Relics (`REL_*` — 3 IDs)

Relics are passive or active ancient artifacts stored permanently in your Relic Tray—none conflict with your weapon or armor slots.

| Canonical ID | Name | Where Found | Passive / Active Power |
| :--- | :--- | :--- | :--- |
| **`REL_HEART_VESSEL`** | Vessel of Undying Pulse | **`R06`** (Crypt-Keeper's Study, alongside `KEY_IRON_CRYPT`) | Permanently increases Max HP by **+4 HP (+2 Hearts)** (from `12` to `16 HP`) and refills health to full on pickup. |
| **`REL_SHADOW_CLOAK`** | Cloak of the Dusk-Scout | **`R13`** (Secret Shadow Vault) | Extends Dodge Roll invulnerability frames from `0.18s` to **`0.26s`**, lets Dodge Rolls pass harmlessly over `TRP_FLOOR_SPIKES` and `TRP_POISON_VENT`, and shrinks enemy aggro range by **25%**. |
| **`REL_EMBER_RING`** | Ring of Kindled Ash | **`R17`** (Ash Gallery) | Unlocks **Ember Bolt (`20 MP`)**: fires a fast `160 px/s` piercing fire projectile dealing **5 Fire Damage** (**10** vs `ENM_SLIME_OOZE` & `ENM_WRAITH`, ignites `PRP_BRAZIER`), and reduces `WPN_CRYPT_LANTERN` Flare cost from `15` to **`10 MP`**. |
