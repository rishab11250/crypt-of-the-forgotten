# Story Bible & World Lore — *Crypt of the Forgotten*

## Owner Summary
*Crypt of the Forgotten* tells a lean, atmospheric dark-fantasy story without long cutscenes or walls of text. Three centuries ago, **King Malakor** (`BOSS_FORGOTTEN_KING`) sealed his own subterranean necropolis beneath a borderland abbey to outlast a mortal plague—only to trap his soul and his royal guard in an undying curse. Today, a lone **Relic-Warden** (`PLR_HERO`) descends into the shifting, sunken vaults to break the four seals, put Malakor's remnant to rest, and recover the realm's lost regalia. The story unfolds through short carved stone tablets (`PRP_LORE_TABLET`), room names, and boss encounters.

---

## 1. World History: The Crown Beneath the Abbey

### The Reign of Malakor
Three hundred winters before the present day, **King Malakor the Steadfast** ruled the border kingdom of **Oakhaven** from a limestone citadel overlooking the grey marshes. When a creeping blight withered the harvests and struck down the royal bloodline, Malakor refused to surrender his crown to mortality.

### The Pact of the Sunken Sanctum
Guided by ash-robed court scholars, Malakor hollowed out three deep tiers beneath the borderland abbey:
1. **The Sunken Vestibule** (Floor 1) — built for mourners, Bone-Wardens, and offerings.
2. **The Flooded Reliquary** (Floor 2) — subterranean cisterns that cooled the alchemical kilns and housed the royal armory.
3. **The Forgotten Sanctum** (Floor 3) — pale marble halls where Malakor attempted the **Rite of Unbroken Ash**, binding his crown (`KEY_BOSS_CROWN`) and oath-sworn knights to eternal vigilance.

The rite succeeded in halting death—and failed in every human way. Groundwater seeped through the upper vaults, extinguishing the sacred braziers. Malakor's knights hardened into `ENM_WARDEN_KNIGHT` husks and `ENM_SKELETON` sentinels, while the abbey above collapsed into weeds and silence. The kingdom forgot his name; only the sealed staircase remained.

### The Relic-Warden's Descent (`PLR_HERO`)
You belong to the **Order of the Brass Lantern**, wanderers sworn to recover dangerous relics before tomb-robbers awaken what sleeps beneath them. Carrying only your weathered `WPN_RUSTED_BLADE` and `ARM_LEATHER_MAIL`, you break the moss-choked entrance into `R01`—not to plunder gold for greed, but to silence the crown's waking pulse before the curse spills upward into the borderlands.

---

## 2. Key Characters & Factions

| Entity / Role | Canonical ID | Lore Identity |
| :--- | :--- | :--- |
| **The Relic-Warden** | `PLR_HERO` | Silent, disciplined explorer of the Order of the Brass Lantern; practical, observant, and bound by oath to lay restless crowns to peace. |
| **King Malakor, the Forgotten King** | `BOSS_FORGOTTEN_KING` | Once a fierce protector who feared his kingdom's ruin more than his own soul; now a towering ash-wreathed phantom bound to the `R20` Sanctum Throne. |
| **The Oath-Sworn Wardens** | `ENM_WARDEN_KNIGHT` | Captain of Malakor's inner guard (`R12`). Still clutches `KEY_SILVER_RELIQUARY`, refusing passage to any intruder lacking martial merit. |
| **The Ash Choir** | `ENM_WRAITH` | Former royal scholars dissolved into violet embers (`R15`, `R17`), guarding the ritual pillars of Floor 3. |
| **The Crypt Sentinels** | `ENM_SKELETON`, `ENM_BONE_ARCHER`, `ENM_GARGOYLE` | Animated bones and stone ward-beasts bound by Malakor's seal to patrol the upper crypt and treasury. |
| **Cistern Blight** | `ENM_SLIME_OOZE` | Alchemical residue mixed with stagnant rainwater in Floor 2 (`R08`, `R09`), corrosive to steel yet vulnerable to lantern flame. |

---

## 3. Floor-by-Floor Narrative Arc

1. **Floor 1 — The Sunken Vestibule (`R01`–`R07`)**: *Threshold of Memory*.
   - Broken urns (`PRP_URN`) and dusty sarcophagi (`PRP_SARCOPHAGUS`) show a tomb abandoned mid-burial. In `R03`, a fallen predecessor left behind `WPN_CRYPT_LANTERN` beside a still-warm `PRP_SHRINE_HEAL`.
2. **Floor 2 — The Flooded Reliquary (`R08`–`R14`)**: *The Broken Safeguards*.
   - Rainwater flooded the armory centuries ago. The four braziers (`PRP_BRAZIER`) in `R10` went cold, locking away `WPN_RUNED_LONGSWORD` (`R11`) and the Captain's quarters (`R12`). Behind a damp cracked wall (`DOR_SECRET_WALL` to `R13`) rests the forbidden spy's gear (`REL_SHADOW_CLOAK`, `SHD_IRON_BUCKLER`).
3. **Floor 3 — The Forgotten Sanctum (`R15`–`R20`)**: *The King's Regret*.
   - Dry, ash-scented marble replaces wet stone. Malakor's scholars still tend the three rune pillars (`R16`) that forge `KEY_SANCTUM_SEAL`. Beyond `DOR_SEAL_GATE` in `R18`, the final tablet confesses Malakor's true fear—and offers `KEY_BOSS_CROWN` to whoever has the strength to end his vigil in `R20`.

---

## 4. Canonical `PRP_LORE_TABLET` Inscriptions

Each `PRP_LORE_TABLET` keeps dialogue crisp (2–4 short lines fitting neatly inside `UI_FRAME_PANEL` with `UI_FONT_BITMAP`):

| Room | Tablet Title | Exact In-Game Text | Gameplay Purpose |
| :--- | :--- | :--- | :--- |
| **`R01`** *(Crypt Entrance Hall)* | *Oath of the Threshold* | *"Here sleeps a crown the world struck from its ledger. Tread softly, Warden—iron rusts, yet oaths endure in stone."* | Establishes premise, tone, and safe starting orientation. |
| **`R03`** *(East Rest Alcove)* | *The Fallen Warden's Note* | *"Take my lantern (`WPN_CRYPT_LANTERN`). In the West Bone-Gate (`R04`), weight holds the twin stones silent—shift the block where the dust lies thickest."* | Hints clearly at `R04`'s `PRP_PUSH_BLOCK` + `PRP_PRESSURE_PLATE` solution and flags `WPN_CRYPT_LANTERN` before Floor 2. |
| **`R10`** *(Torch-Brazier Puzzle Room)* *(wall inscription/tablet)* | *Hymn of Four Flames* | *"From coldest north to setting west, wake the hearth in clockwise rest. Only living flame (`WPN_CRYPT_LANTERN`) unlocks the armory and the Captain's hall."* | Gives non-cryptic, fair puzzle guidance for the 4-brazier sequence opening `DOR_PUZZLE_GATE` to `R11` and `R12`. |
| **`R16`** *(Ritual Pillar Puzzle)* | *Canticle of the Three Seals* | *"First Ash, then Crown, then Vigil last—turn the three pillars (`PRP_LEVER_SWITCH`) as the King's reign passed."* | Clues the 3-rune pillar order that awards `KEY_SANCTUM_SEAL`. |
| **`R18`** *(Pre-Boss Sanctuary)* | *Malakor's Confession* | *"I locked the sun outside to save my house from rot. Now I am ash wearing gold. Take the Crown (`KEY_BOSS_CROWN`)—open `R20` and grant me the mercy of an ending."* | Emotional payoff right beside `PRP_SHRINE_HEAL` and `KEY_BOSS_CROWN` before `DOR_BOSS_GATE`. |

---

## 5. Ending & Post-Victory Trigger (`R20`)
When `BOSS_FORGOTTEN_KING` falls in `R20`, his iron-gold mask splits into drifting embers (`VFX_DEATH_POOF`). The Sanctum Altar at the north dais illuminates, revealing an **Ascension Stair / Relic Tally Screen**:
- The curse lifts; stagnant water in the crypt clears.
- The player receives a concise **Warden's Appraisal** showing completion time, secrets found (`R13`, `R19`), `CON_GOLD_COIN` collected, and `CON_ANCIENT_SHARD` recovered, followed by a clean return-to-title option.
