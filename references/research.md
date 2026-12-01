# 1990s 16-Bit Action-RPG & Dungeon Crawler Design Research

## Owner Summary
Before finalizing the mechanics of *Crypt of the Forgotten*, we studied five landmark 1990s action-RPGs and dungeon crawlers—*The Legend of Zelda: A Link to the Past*, *Soul Blazer*, *Landstalker*, *Secret of Mana*, and *Beyond Oasis* (plus its direct successor *Alundra*). Rather than copying any existing game's story, art, or code, this research isolates **why those classics still feel responsive and memorable thirty years later**: crisp tile-grid readability, deliberate stamina/charge pacing instead of mindless button-mashing, key-and-tool dungeon loops that turn backtracking into discovery, and unmistakable visual cues before enemies strike. Every mechanic in *Crypt of the Forgotten* is 100% original and tailored to a compact, 20-room subterranean adventure.

---

## 1. Comparative Mechanics Matrix

| Reference Title | Year & Platform | Core Design Lesson | How *Crypt of the Forgotten* Adapts the Lesson (100% Original) |
| :--- | :--- | :--- | :--- |
| ***The Legend of Zelda: A Link to the Past*** (Nintendo) | 1991 JP / 1992 NA — SNES | **Tool-Gated Exploration & Single-Screen Rhythm**: Dungeons introduce a signature utility tool midway through that unlocks both puzzles and hidden secrets. Rooms fit cleanly to screen grids with clear 2-tile doorways. | `WPN_CRYPT_LANTERN` is placed early in `R03` (East Rest Alcove) so players master light and brazier ignition before reaching `R10` (Torch-Brazier Puzzle Room) and `R13` (`DOR_SECRET_WALL`). Rooms align to our `320 x 240` (`20 x 15` tile) viewport with a `24 px` top HUD band. |
| ***Soul Blazer*** (Quintet / Enix) | 1992 JP/NA — SNES | **Contained Crypt Momentum**: Clear combat arenas reward immediate forward progress, environmental storytelling, and steady gear upgrades without bloated RPG menus. | Each of the 20 rooms (`R01`–`R20`) has a tight purpose—intro skirmish, puzzle lock, secret vault, or mini-boss—keeping gameplay brisk (~60–90 minutes for a full run) with zero town bloat. |
| ***Landstalker*** (Climax Entertainment / Sega) & ***Alundra*** (Matrix Software) | 1992 (Genesis) / 1997 (PS1) | **Spatial Puzzle Boxes & Trap Respect**: Push-blocks, pressure plates, lever sequences, and lethal floor hazards transform dungeons from mere corridors into thinking spaces. | `R04` (Bone-Gate Puzzle Chamber), `R10` (4-brazier sequence), and `R16` (3-rune pillar puzzle) blend spatial logic with dungeon atmosphere, while `TRP_FLOOR_SPIKES`, `TRP_DART_WALL`, and `TRP_POISON_VENT` reward careful observation. |
| ***Secret of Mana*** (Square) | 1993 — SNES | **Anti-Mash Combat Cadence**: Attack pacing meters prevent wild button-mashing from trivializing combat and make charged strikes feel weighty. | Instead of a slow cooldown meter that stalls movement, `PLR_HERO` uses a responsive **Stamina bar (`100 STA`)** for Dodge Rolls (`25 STA`), Shield Blocks (`15 STA`), and Charged Spins (`30 STA`), keeping basic slashes snappy while rewarding deliberate timing. |
| ***Beyond Oasis* / *The Story of Thor*** (Ancient / Sega) | 1994 JP / 1995 NA — Genesis | **Tactile Elemental Interaction**: Fire and elemental tools interact directly with environmental props as well as enemy weaknesses. | `WPN_CRYPT_LANTERN` Flare and `REL_EMBER_RING` both ignite `PRP_BRAZIER` / `PRP_TORCH_SCONCE` props and deal **2x Fire Damage** to `ENM_SLIME_OOZE` and `ENM_WRAITH`. |

---

## 2. Key Takeaways Applied to *Crypt of the Forgotten*

### 2.1 Why "16-Bit Oblique" Top-Down Works Best
Classic SNES and Genesis top-down action-RPGs show both the **top cap** and the **front face** of dungeon walls (an "oblique 3/4" view). This lets players immediately tell solid stone walls apart from walkable floors, pits, and doorways without needing 3D camera rotation.
- **Our Rule**: All doorways (`DOR_*`) span **2 tiles (`32 px`)** so the player's `12 x 12 px` foot collider (centered inside the `16 x 16 px` floor footprint) squeezes cleanly through doors without snagging on corners during frantic combat.

### 2.2 Pacing Combat vs. Puzzles ("Tension and Release")
Studying *Alundra* and *A Link to the Past* reveals that two puzzle rooms back-to-back feel exhausting, while five combat rooms in a row feel repetitive.
- **Our Pattern**: Alternate **Explore/Story -> Skirmish -> Shrine/Tool -> Puzzle -> Gauntlet -> Reward/Key -> Lock**. Across Floors 1–3, every combat spike (`R05`, `R11`, `R12`, `R17`, `R19`, `R20`) sits adjacent to a breather room, rest shrine (`PRP_SHRINE_HEAL`), or puzzle chamber.

### 2.3 Readable Enemy Telegraphs Over Unfair Speed
Early 1990s action games occasionally suffered from instant "contact damage" where enemies bumped the player without warning. Modern indie successors to the 16-bit style (and the best 16-bit bosses) fix this with **pre-attack telegraphs** (`0.45s`–`0.75s` wind-up animations and bright color flashes).
- **Our Rule**: Every enemy (`ENM_*` and `BOSS_FORGOTTEN_KING`) telegraphs its strike clearly before active hitboxes turn on, giving the player a fair window to Dodge Roll or raise `SHD_IRON_BUCKLER`.

### 2.4 Compact Economy Without Grinding
Rather than forcing players to kill hundreds of monsters for XP levels, 16-bit action-adventures tie strength directly to **exploring the dungeon**:
- Finding `REL_HEART_VESSEL` (`R06`), `WPN_RUNED_LONGSWORD` (`R11`), `SHD_IRON_BUCKLER` & `REL_SHADOW_CLOAK` (`R13`), and `ARM_WARDEN_PLATE` & `REL_EMBER_RING` (`R17`) creates tangible power leaps that feel earned by curiosity and bravery.
- `CON_GOLD_COIN` and `CON_ANCIENT_SHARD` serve as optional bonus rewards redeemed at `PRP_SHRINE_HEAL` basins (`R03`, `R18`) rather than mandatory grind gates.

---

## 3. IP Cleanliness Guarantee
- All worldbuilding, character names (King Malakor, the Relic-Warden order, the Sunken Crypt), room layouts (`R01`–`R20`), enemy rosters, item designs, and audio/art directions are **100% original creations** for *Crypt of the Forgotten*.
- No copyrighted names, lore terms, sprites, tile patterns, or melodies from any commercial 1990s title are reused.
