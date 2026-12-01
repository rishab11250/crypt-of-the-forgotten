# Sprite & Asset Specifications — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  
**Machine-Readable Source of Truth:** `design/art/art_spec.json`

---

## Owner Summary

This blueprint locks the **exact pixel dimensions, sheet grid, and collision alignment** for all **66 visual assets** in *Crypt of the Forgotten*. Just like building with precision LEGO bricks, every character, monster, doorway, chest, potion, and menu icon has an exact pixel box (`cell_w × cell_h`) and a fixed sheet layout (`cols × rows`). Because every sprite aligns cleanly to the `16 × 16 px` dungeon tile grid and uses binary transparency (no soft fuzzy edges), the game engine can slice and animate every PNG automatically without clipping swords or snagging on doorways.

---

## 1. Global Technical Rules

- **Format**: 32-bit RGBA PNG, transparent background `RGBA(0, 0, 0, 0)`.
- **Alpha Policy (`alpha_mode: "binary"`)**: Every pixel across all 66 production assets must have alpha `0` (transparent) or `255` (opaque).
- **Palette**: Strictly the 32 `#RRGGBB` colors in `design/art/art_spec.json`.
- **Origin / Anchor**:
  - **Characters, Enemies, Boss, Standing Props (`PRP_SHRINE_HEAL`, `PRP_LORE_TABLET`, `PRP_BRAZIER`)**: Bottom-center foot/base anchor for clean Y-sorting (`YSortEntities`).
  - **Flat Floor Tiles / Traps / Pressure Plates**: Centered on `16 × 16` tile coordinates.
  - **Doors (`DOR_*`)**: Centered on `32 × 32` (`2 × 2` tile) doorway opening.

---

## 2. Player, Enemies & Boss (`8` Assets)

| Asset ID | Folder | Cell (`W×H`) | Grid (`C×R`) | Sheet (`W×H`) | Hitbox / Footprint | Visual & Silhouette Identity |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **`PLR_HERO`** | `assets/characters/` | `24 × 24` | `8 × 6` | `192 × 144` | `12 × 12 px` foot box | Relic-Warden in dark steel helm/hood, `ARM_LEATHER_MAIL` (`#6E3E26`), crimson mantle (`#A62436`), brass lantern at hip (`#F5C742`), iron sword. |
| **`ENM_SKELETON`** | `assets/enemies/` | `24 × 24` | `6 × 4` | `144 × 96` | `14 × 12 px` | Risen bone-guard (`#C9B79C` / `#F2E8D5`), tattered iron pauldrons (`#4B5B6E`), notched rusted blade; bright eye glints on telegraph. |
| **`ENM_BONE_ARCHER`** | `assets/enemies/` | `24 × 24` | `6 × 4` | `144 × 96` | `12 × 12 px` | Lean skeleton wearing tattered claret hood (`#5E1724`/`#A62436`) and curved timber-bone bow (`#6E3E26`); Col 5 of Attack row also includes bone arrow glint. |
| **`ENM_SLIME_OOZE`** | `assets/enemies/` | `16 × 16` | `6 × 3` | `96 × 48` | `12 × 10 px` | Translucent-look dithered acid blob (`#2D8A46` / `#6BE063`) with internal bubbles and dark cistern base (`#162C36`); squashes flat before lunge. |
| **`ENM_GARGOYLE`** | `assets/enemies/` | `24 × 24` | `6 × 4` | `144 × 96` | `16 × 14 px` | Horned chiseled-granite wing-beast (`#4A465C` / `#6D6A7D`). Frame 0 of Idle doubles as dormant **stone statue pose**; eyes ignite `#EB4B56` on wake/swoop. |
| **`ENM_WRAITH`** | `assets/enemies/` | `24 × 24` | `6 × 4` | `144 × 96` | `14 × 12 px` | Floating hooded Ash Choir scholar (`#5A2E7A` / `#A85EE0` / `#1E1A2B`) with hovering hem tatters and swirling amethyst hands (`#A85EE0`). |
| **`ENM_WARDEN_KNIGHT`** | `assets/enemies/` | `32 × 32` | `6 × 4` | `192 × 128` | `20 × 16 px` | Towering Captain Sir Vaelor in heavy Forged Steel armor (`#7B92A8` / `#BDD3E0`), verdigris crest (`#357376`), broad frontal tower shield, and halberd. |
| **`BOSS_FORGOTTEN_KING`** | `assets/bosses/` | `48 × 48` | `8 × 5` | `384 × 240` | `28 × 22 px` | King Malakor: armored giant draped in torn royal crimson cape (`#A62436`), spiked gold crown (`#D9932B` / `#FFF08A`), iron-gold funerary mask, massive runed greatsword. |

> **Projectile Note (`ENM_BONE_ARCHER` & `TRP_DART_WALL`)**: Arrow and dart projectiles use crisp `8 × 8` / `16 × 16` horizontal/vertical sprites built directly into Frame `5` of `ENM_BONE_ARCHER` Row 2 (or dedicated tile/frame `3` of `TRP_DART_WALL`) so zero extra unapproved PNG files are needed.

---

## 3. Tilesets (`3` Atlases)

| Asset ID | Folder | Cell (`W×H`) | Grid (`C×R`) | Sheet (`W×H`) | Atlas Zone Breakdown (`16 × 16` tile grid = `256` tiles) |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **`TS_CRYPT_STONE`** | `assets/tilesets/` | `16 × 16` | `16 × 16` | `256 × 256` | Floor 1 (`R01`–`R07`) + shared base: Rows `0–3` auto-tile walls & top caps; Rows `4–7` stone floor variants, cracks, carpets; Rows `8–11` pits, ledges, stairways down (`R07`); Rows `12–15` alcoves, pillar bases, cobble trim. |
| **`TS_FLOODED_RELIQUARY`** | `assets/tilesets/` | `16 × 16` | `16 × 16` | `256 × 256` | Floor 2 (`R08`–`R14`): Rows `0–3` mossy damp walls; Rows `4–7` wet flagstone & timber bridges; Rows `8–11` deep cistern water (`#162C36`–`#56A39B`), animated ripple pairs, stairways up/down; Rows `12–15` mossy pillars & drains. |
| **`TS_SANCTUM_MARBLE`** | `assets/tilesets/` | `16 × 16` | `16 × 16` | `256 × 256` | Floor 3 (`R15`–`R20`): Rows `0–3` carved ivory-marble walls (`#C9B79C` / `#F2E8D5`); Rows `4–7` inlaid marble floor, royal crimson runner (`#5E1724`/`#A62436`); Rows `8–11` ash chasms, dais steps, stairs up, Sanctum Victory Altar; Rows `12–15` ornate boss-sanctum columns. |

---

## 4. Doors, Props & Traps (`22` Assets in `assets/props/`)

### Doors (`7` IDs — N/S & E/W 2-Tile Doorways)
All `7` doors use a unified **`32 × 32 px` cell** in a **`2 × 2` grid (`64 × 64 px` sheet)**:
- **Row 0 (`y = 0..31`)**: **North / South Doorway** (`32 px` wide × `32 px` tall, matching 2-tile wall thickness: `16 px` cap + `16 px` front arch).
  - **Col 0**: Closed / Locked / Intact state.
  - **Col 1**: Open / Passable / Shattered state.
- **Row 1 (`y = 32..63`)**: **East / West Doorway** (`32 px` tall vertical passage inside `32 × 32 px` cell, centered on the vertical wall seam).
  - **Col 0**: Closed / Locked / Intact state.
  - **Col 1**: Open / Passable / Shattered state.

| Asset ID | Cell | Grid | Sheet | Visual Distinction |
| :--- | :---: | :---: | :---: | :--- |
| **`DOR_WOOD_OPEN`** | `32 × 32` | `2 × 2` | `64 × 64` | Heavy banded oak threshold (`#6E3E26`) with iron studs (`#4B5B6E`); open frame shows swung-back timber leaves. |
| **`DOR_PUZZLE_GATE`** | `32 × 32` | `2 × 2` | `64 × 64` | Heavy iron portcullis bars (`#4B5B6E`) crowned with glowing amber/violet puzzle sigil (`#F5C742`); open frame retracts bars into top lintel. |
| **`DOR_IRON_LOCKED`** | `32 × 32` | `2 × 2` | `64 × 64` | Thick riveted iron double-door (`#4B5B6E` / `#7B92A8`) with prominent center keyhole emblem (`KEY_IRON_CRYPT`). |
| **`DOR_SILVER_LOCKED`** | `32 × 32` | `2 × 2` | `64 × 64` | Engraved Moon-Steel reliquary gate (`#7B92A8` / `#BDD3E0`) with diamond silver lockplate (`KEY_SILVER_RELIQUARY`). |
| **`DOR_SEAL_GATE`** | `32 × 32` | `2 × 2` | `64 × 64` | Pale Sanctum ivory archway (`#C9B79C`) sealed by shimmering arcane violet rune barrier (`#5A2E7A` / `#A85EE0`). |
| **`DOR_BOSS_GATE`** | `32 × 32` | `2 × 2` | `64 × 64` | Towering gilded obsidian-and-gold double doors (`#D9932B` / `#FFF08A`) bearing King Malakor's horned crown crest. |
| **`DOR_SECRET_WALL`** | `32 × 32` | `2 × 2` | `64 × 64` | Col 0: weathered crypt masonry with subtle hairline mortar cracks (highlighted subtly in lantern light); Col 1: shattered stone archway rubble. |

### Props (`12` IDs) & Traps (`3` IDs)

| Asset ID | Cell (`W×H`) | Grid (`C×R`) | Sheet (`W×H`) | Frame / State Layout |
| :--- | :---: | :---: | :---: | :--- |
| **`PRP_TORCH_SCONCE`** | `16 × 16` | `4 × 1` | `64 × 16` | Wall-mounted iron bracket; 4-frame flickering flame (`#D9932B` -> `#F5C742` -> `#FFF08A`). |
| **`PRP_BRAZIER`** | `16 × 16` | `4 × 1` | `64 × 16` | Frame 0: cold unlit iron bowl (`#2F2B3F`); Frames 1–3: roaring golden fire loop. |
| **`PRP_CHEST_WOOD`** | `16 × 16` | `2 × 1` | `32 × 16` | Frame 0: closed oak chest (`#6E3E26`) with iron clasp; Frame 1: open lid revealing dark interior. |
| **`PRP_CHEST_ORNATE`** | `16 × 16` | `2 × 1` | `32 × 16` | Frame 0: crimson-and-gold royal chest (`#A62436` / `#D9932B`); Frame 1: open with gilded rim. |
| **`PRP_CRATE`** | `16 × 16` | `2 × 1` | `32 × 16` | Frame 0: reinforced timber supply crate; Frame 1: splintered flat plank debris. |
| **`PRP_URN`** | `16 × 16` | `2 × 1` | `32 × 16` | Frame 0: clay/stone burial amphora (`#8F7C6F` / `#C9B79C`); Frame 1: shattered pottery shards. |
| **`PRP_SARCOPHAGUS`** | `32 × 32` | `2 × 1` | `64 × 32` | Frame 0: carved stone lid with relief effigy; Frame 1: heavy lid pushed aside revealing dark vault. |
| **`PRP_SHRINE_HEAL`** | `32 × 32` | `4 × 1` | `128 × 32` | Carved stone Offering Basin & healing font; 4-frame gentle emerald/aqua water shimmer (`#56A39B` / `#6BE063`). |
| **`PRP_LEVER_SWITCH`** | `16 × 16` | `2 × 1` | `32 × 16` | Frame 0: stone plinth lever tilted left (Off); Frame 1: lever pulled right (On) with subtle brass glint. |
| **`PRP_PRESSURE_PLATE`** | `16 × 16` | `2 × 1` | `32 × 16` | Frame 0: raised carved floor slab (`+2 px` bevel); Frame 1: flush depressed slab with glowing amber rim. |
| **`PRP_PUSH_BLOCK`** | `16 × 16` | `1 × 1` | `16 × 16` | Heavy skull-and-rune carved limestone cube (`#6D6A7D` / `#C5C2C8`), distinct beveled corners. |
| **`PRP_LORE_TABLET`** | `32 × 32` | `1 × 1` | `32 × 32` | Standing engraved stone stele (`#4A465C` / `#C9B79C`) with carved glowing text lines (`#93DCD0`). |
| **`TRP_FLOOR_SPIKES`** | `16 × 16` | `4 × 1` | `64 × 16` | Frame 0: safe floor holes; Frame 1: steel spike tips peeking (`0.50s` warning); Frames 2–3: extended gleaming spikes. |
| **`TRP_DART_WALL`** | `16 × 16` | `4 × 1` | `64 × 16` | Frame 0: dark carved wall slit; Frame 1: crimson/amber pinhole telegraph; Frame 2: muzzle spark; Frame 3: flying bone dart projectile. |
| **`TRP_POISON_VENT`** | `16 × 16` | `4 × 1` | `64 × 16` | Frame 0: rusted iron floor grate; Frame 1: bubbling green warning rim; Frames 2–3: billowing `#2D8A46`/`#6BE063` vapor cloud. |

---

## 5. Items, Equipment, Keys & Relics (`18` Assets in `assets/items/`)

Every item is an individual **`16 × 16 px`** (`1 × 1` grid, `alpha_mode: "binary"`) icon with a clean **`1 px` Obsidian Ink (`#120E18`)** outline and upper-left specular highlight so it reads crisply both on dungeon pedestals and inside `24 × 24` `UI_INVENTORY_SLOT` boxes:

| Category | Asset IDs (`16 × 16`, `1 × 1`) | Key Visual Identifiers |
| :--- | :--- | :--- |
| **Weapons / Tool (`3`)** | `WPN_RUSTED_BLADE`, `WPN_RUNED_LONGSWORD`, `WPN_CRYPT_LANTERN` | Notched dark iron shortsword; gleaming runed steel longsword (`#BDD3E0` + `#93DCD0` rune); brass lantern glowing `#F5C742`. |
| **Armor / Shield (`3`)** | `ARM_LEATHER_MAIL`, `ARM_WARDEN_PLATE`, `SHD_IRON_BUCKLER` | Studded brown leather brigandine; polished steel-and-gold breastplate; round iron buckler with central boss. |
| **Keys (`4`)** | `KEY_IRON_CRYPT`, `KEY_SILVER_RELIQUARY`, `KEY_SANCTUM_SEAL`, `KEY_BOSS_CROWN` | Heavy iron skeleton key; ornate silver filigree key; glowing violet-ivory triangular rune seal; miniature spiked Royal Gold Crown (`#D9932B` / `#FFF08A`). |
| **Consumables (`5`)** | `CON_HEAL_VIAL`, `CON_MANA_FLASK`, `CON_ANTIDOTE_HERB`, `CON_GOLD_COIN`, `CON_ANCIENT_SHARD` | Round crimson glass vial; faceted aqua mana flask; bundled bright green medicinal herb; stamped gold coin; glowing crystalline stone fragment (`#93DCD0` / `#BDD3E0`). |
| **Relics (`3`)** | `REL_HEART_VESSEL`, `REL_SHADOW_CLOAK`, `REL_EMBER_RING` | Gold-bound crimson heart chalice; dark violet hooded mantle; gold ring cradling a burning `#F5C742` ember gem. |

---

## 6. UI (`8` Assets) & VFX (`7` Assets)

### UI (`assets/ui/`) — All `alpha_mode: "binary"`
| Asset ID | Cell (`W×H`) | Grid (`C×R`) | Sheet (`W×H`) | Contents |
| :--- | :---: | :---: | :---: | :--- |
| **`UI_HUD_HEART`** | `16 × 16` | `3 × 1` | `48 × 16` | Col 0: Full Heart (`#A62436`/`#EB4B56`); Col 1: Half Heart; Col 2: Empty Vessel (`#1E1A2B`/`#4A465C`). |
| **`UI_HUD_MANA`** | `16 × 16` | `3 × 1` | `48 × 16` | Col 0: Full Mana Crystal (`#56A39B`/`#93DCD0`); Col 1: Half/Charging Crystal; Col 2: Empty Socket (`#1E1A2B`). |
| **`UI_FRAME_PANEL`** | `16 × 16` | `3 × 3` | `48 × 48` | 9-slice medieval stone-and-bronze border (`#1E1A2B` fill, `#6D6A7D` stone bevel, `#D9932B` corner rivets). |
| **`UI_INVENTORY_SLOT`** | `24 × 24` | `2 × 1` | `48 × 24` | Col 0: Recessed dark slate slot; Col 1: Selected/equipped Royal Gold (`#D9932B` / `#FFF08A`) highlighted slot. |
| **`UI_MINIMAP_TILES`** | `8 × 8` | `4 × 2` | `32 × 16` | 8 icons: `(0,0)` Fog, `(1,0)` Explored Room, `(2,0)` Current Room (`#FFF08A`), `(3,0)` Shrine (`#6BE063`), `(0,1)` Locked Gate, `(1,1)` Puzzle Room, `(2,1)` Boss Room (`#EB4B56`), `(3,1)` Secret Room (`#A85EE0`). |
| **`UI_BOSS_BAR`** | `192 × 16` | `1 × 2` | `192 × 32` | Row 0: Ornate gilded boss frame with phase dividers at 33% & 67%; Row 1: Crimson-to-ruby HP fill bar (`#A62436`/`#EB4B56`). |
| **`UI_TITLE_LOGO`** | `256 × 64` | `1 × 1` | `256 × 64` | Hand-pixelled gothic emblem *"CRYPT OF THE FORGOTTEN"* in chiseled limestone (`#C5C2C8`), royal gold (`#D9932B`), and lantern glow. |
| **`UI_FONT_BITMAP`** | `8 × 8` | `16 × 6` | `128 × 48` | 96 ASCII characters (`0x20` Space through `0x7F`, row-major 16 chars/row) in crisp `#F2E8D5` with `#120E18` 1 px drop-shadow. |

### VFX (`assets/effects/`) — All `alpha_mode: "binary"` (Dithered 16-Bit Effects)
| Asset ID | Cell (`W×H`) | Grid (`C×R`) | Sheet (`W×H`) | Strip Purpose |
| :--- | :---: | :---: | :---: | :--- |
| **`VFX_SLASH_ARC`** | `32 × 32` | `4 × 1` | `128 × 32` | 4-frame sweeping crescent sword trail (`#F2E8D5` / `#BDD3E0` -> dithered fade). |
| **`VFX_HIT_SPARK`** | `16 × 16` | `4 × 1` | `64 × 16` | 4-frame steel/gold impact burst (`#FFF08A` / `#F5C742`). |
| **`VFX_DUST_PUFF`** | `16 × 16` | `4 × 1` | `64 × 16` | 4-frame expanding stone dust puff (`#9694A3` / `#6D6A7D`) for dodge rolls, gargoyle wake, push-blocks. |
| **`VFX_TORCH_FLAME`** | `32 × 32` | `6 × 1` | `192 × 32` | 6-frame *Lantern Flare* / *Ember Bolt* radial flame wave (`#D9932B` / `#F5C742` / `#FFF08A`). |
| **`VFX_DARK_BOLT`** | `16 × 16` | `4 × 1` | `64 × 16` | 4-frame swirling necrotic orb (`#5A2E7A` / `#A85EE0` / `#F2E8D5`) fired by `ENM_WRAITH` & `BOSS_FORGOTTEN_KING`. |
| **`VFX_HEAL_GLOW`** | `32 × 32` | `6 × 1` | `192 × 32` | 6-frame ascending emerald/aqua restorative sparkles (`#6BE063` / `#93DCD0` / `#F2E8D5`). |
| **`VFX_DEATH_POOF`** | `32 × 32` | `6 × 1` | `192 × 32` | 6-frame curling ash-and-ember dissipation (`#6D6A7D` / `#C5C2C8` / `#F5C742`) on defeat. |
