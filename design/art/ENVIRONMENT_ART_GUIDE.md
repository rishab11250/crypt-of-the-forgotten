# Environment Art Guide — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  
**Machine-Readable Targets:** `design/art/art_spec.json` (`TS_CRYPT_STONE`, `TS_FLOODED_RELIQUARY`, `TS_SANCTUM_MARBLE`, `DOR_*`, `PRP_*`, `TRP_*`), `design/levels/dungeon_data.json`  

---

## Owner Summary

When a player enters any room in *Crypt of the Forgotten*, they need to understand the space in half a second: **where you can walk, where the solid walls are, which doorway leads forward, and what might hurt you**. This guide explains how our three floor tilesets (`256 × 256 px` atlases made of `16 × 16 px` tiles), 2-tile (`32 px`) doorways, stairs, pits, water channels, and interactive props work together so every floor feels distinct while keeping gameplay crystal clear.

---

## 1. The `16 × 16` Oblique 3/4 Wall & Floor Architecture

Every room (`R01`–`R20`) is built on a **`16 × 16 px` tile grid** inside a **`320 × 240 px`** viewport (`20 × 15` tiles), with the top `24 px` (`1.5` tiles) reserved for the HUD. To give flat pixel art depth without confusing collision, walls use the classic 16-bit **3/4 oblique split**:

```text
  y = -16 px   ┌──────────────────────────┐
               │   WALL TOP CAP (16 px)   │  <- WallCapLayer (z = 10, renders OVER player heads)
  y =   0 px   ├──────────────────────────┤
               │  WALL FRONT FACE (16 px) │  <- WallDecalLayer (z = 1, solid masonry + torches)
  y = +16 px   ├──────────────────────────┤
               │   WALKABLE FLOOR (16 px) │  <- GroundLayer (z = 0, flat stones, carpets, water)
               └──────────────────────────┘
```

### Layer-by-Layer Construction (Matches `technical/TECHNICAL_SPEC.md`)
1. **Wall Top Cap (`16 px` tall, `WallCapLayer`, `z = 10`)**:
   - Represents the flat ceiling/roof lip of solid rock (`#120E18` outer void fading into `#6D6A7D` stone bevel in Floor 1, `#234B54` mossy lip in Floor 2, `#C9B79C` carved cornice in Floor 3).
   - **Why `z = 10` Matters**: When `PLR_HERO` (`24 × 24 px`) walks along the southern wall of a room, the character's head passes naturally *behind* the southern wall's top cap while their `12 × 12 px` foot collider remains cleanly on the floor tile.
2. **Wall Front Face (`16 px` tall, `WallDecalLayer`, `z = 1`)**:
   - Visible on **North walls**, **pillar faces**, and **raised ledges**.
   - Shows vertical masonry seams, mortar shadows (`#1E1A2B` / `#162C36` / `#5C4E4A`), wall cracks, mounted `PRP_TORCH_SCONCE`, and `TRP_DART_WALL` firing slits.
   - **45° Upper-Left Lighting Rule**: Top horizontal edge of every front face receives a `1–2 px` highlight (`#9694A3` / `#56A39B` / `#F2E8D5`); bottom floor-contact seam casts a `2 px` ambient drop shadow (`#120E18` or `#1E1A2B`) onto the walkable floor tile directly below.
3. **Walkable Floor (`16 × 16 px`, `GroundLayer`, `z = 0`)**:
   - **Low-Contrast Rule**: Floor tiles stay within **2–3 close palette values** with broken/softened mortar lines so they never form harsh high-contrast checkerboards that distract from `VFX_DARK_BOLT` or floor traps.
   - **80/20 Detail Rule**: ~80% of floor tiles are clean, quiet flagstones; ~20% carry subtle chipped corners, moss tufts, fallen dust, or inlaid borders.

---

## 2. `256 × 256 px` Tileset Atlas Map (`16 × 16` Tiles per Atlas)

All three biome atlases (`TS_CRYPT_STONE`, `TS_FLOODED_RELIQUARY`, `TS_SANCTUM_MARBLE`) share the **exact same 16×16 tile coordinate layout** (`256 × 256 px`, binary alpha). That way, Godot `TileMapLayer` autotile bitmasks and room templates transfer cleanly between floors:

| Atlas Rows (`y`) | Tile Count | Purpose & Contents |
| :--- | :---: | :--- |
| **Rows `0–3`** (`64 tiles`) | Walls & Autotile Caps | Solid void fill (`#120E18`), 47-tile corner/edge autotile top caps, straight N/S/E/W wall front faces, inner/outer corner joints, and 2x2 indestructible pillar tops/bases (`R04`, `R11`, `R20`). |
| **Rows `4–7`** (`64 tiles`) | Walkable Floors & Runners | Primary flat flagstones (4 subtle variants), cracked/weathered tiles, doorway threshold sills, carpet/runner trims (Floor 3 crimson `#5E1724`/`#A62436`), and timber/stone bridge planks (Floor 2 `R08`, `R09`). |
| **Rows `8–11`** (`64 tiles`) | Hazards, Water & Stairs | Deep pit chasms (`#120E18` + `16 px` front cliff lip — Floor 3 `R15`), cistern water edges + animated ripple pairs (`#162C36`–`#93DCD0` — Floor 2), `2 × 1` / `2 × 2` Staircases (`UP` and `DOWN` for `R07`, `R08`, `R14`, `R15`), and `R20` Victory Sanctum Dais. |
| **Rows `12–15`** (`64 tiles`) | Architectural Accents | Wall niches, drainage grates, cracked masonry hints (`DOR_SECRET_WALL` surround), carved pillar bases, and edge rubble. |

---

## 3. Two-Tile (`32 px`) Doorways — N/S & E/W Seam Rules

Per `DECISIONS.md` and `SPRITE_SPECIFICATIONS.md`, every doorway (`DOR_*`) spans **2 tiles (`32 px`)** so `PLR_HERO`'s `12 × 12 px` foot collider never snags. All 7 `DOR_*` sheets are `64 × 64 px` (`2 × 2` grid of `32 × 32 px` cells):

- **North / South Doorways (Sheet Row `0`, `32 × 32 px`)**:
  - Top `16 px` (`y = 0..15`): Archway stone/metal lintel aligning seamlessly with neighboring `WallCapLayer` top caps.
  - Bottom `16 px` (`y = 16..31`): Door leaves, bars, or rune barrier aligning with `WallDecalLayer` front wall faces and ending cleanly on a beveled threshold stone (`#4A465C` / `#8F7C6F`).
  - **Open State (`Col 1`)**: Leaves swung inward or iron bars retracted into the upper lintel, revealing a `#120E18` top shadow lip and walkable `16 × 16` floor beneath.
- **East / West Doorways (Sheet Row `1`, `32 × 32 px`)**:
  - Vertical `32 px` (`2`-tile) passage centered horizontally inside the `32 × 32 px` cell so the side jambs overlap left/right wall thickness cleanly (`16 px` thick side walls).
  - Top jamb shows the `3/4` oblique upper arch bevel (`45°` upper-left highlight); bottom jamb meets the floor with a `2 px` cast shadow.
- **`DOR_SECRET_WALL` (`R09`->`R13`, `R18`->`R19`) Seam Rule**:
  - **Closed (`Col 0`)**: Matches the surrounding floor's wall masonry (`TS_FLOODED_RELIQUARY` or `TS_SANCTUM_MARBLE`) almost identically, except for **three subtle hairline cracks** (`#120E18` / `#1E1A2B`) and a `1 px` shifted brick highlight that glints softly when inside `WPN_CRYPT_LANTERN`'s `36 px` light radius.
  - **Shattered (`Col 1`)**: Broken archway revealing jagged stone edges and `2–3 px` rubble chips on the threshold.

---

## 4. Floor 1–3 Biome Transitions & Visual Identity

| Biome / Floor | Tileset ID | Dominant Palette Ramp | Atmosphere & Surface Rules |
| :--- | :--- | :--- | :--- |
| **Floor 1: The Sunken Vestibule** (`R01`–`R07`) | `TS_CRYPT_STONE` | `#120E18` -> `#1E1A2B` -> `#2F2B3F` -> `#4A465C` -> `#6D6A7D` -> `#9694A3` -> `#C5C2C8` | **Dry & Damp Slate**: Cool violet-slate stonework warmed locally by amber `PRP_TORCH_SCONCE` pools (`#F5C742`) and oak props (`#6E3E26`). Mortar lines stay `#1E1A2B` with minimal moss (`#2D8A46` only in damp corners). |
| **Floor 2: The Flooded Reliquary** (`R08`–`R14`) | `TS_FLOODED_RELIQUARY` | `#120E18` -> `#162C36` -> `#234B54` -> `#357376` -> `#56A39B` -> `#93DCD0` | **Submerged Cistern**: Wall bases (`bottom 4–6 px` of North walls) darken into wet waterline moss (`#162C36`/`#2D8A46`). Walkable flagstones shift to `#234B54` with `#357376` puddles and dry `#6E3E26` wooden bridges (`R09`) standing sharply above the water. |
| **Floor 3: The Forgotten Sanctum** (`R15`–`R20`) | `TS_SANCTUM_MARBLE` | `#120E18` -> `#5C4E4A` -> `#8F7C6F` -> `#C9B79C` -> `#F2E8D5` + `#5E1724`/`#A62436` runners | **Bone-Ivory & Royal Ash**: Warm travertine and pale marble floors (`#8F7C6F`/`#C9B79C`) with crisp `#F2E8D5` beveled pillars. Royal crimson carpets (`#5E1724` base, `#A62436` trim, `#D9932B` gold fringe) guide the player's eye toward `R18` and `R20`'s throne dais. |

### Biome Transition Rooms (Stairwells)
- **`R07` -> `R08` (Vestibule to Reliquary)**: `R07`'s downward stairs feature damp `#234B54` algae creeping up the bottom two steps; `R08`'s upward stairs reuse cool `#4A465C` granite steps at the top before meeting flooded cistern water.
- **`R14` -> `R15` (Reliquary to Sanctum)**: `R14`'s downward stairs show dry ivory-marble trim (`#8F7C6F`) on the lowest step; `R15`'s upward stairs anchor into dry `TS_SANCTUM_MARBLE` flanked by twin `PRP_TORCH_SCONCE` braziers.

---

## 5. Water, Chasm Pits & Staircase Readability Rules

1. **Shallow Floodwater vs. Deep Cistern Channels (`Floor 2`)**:
   - **Water Channels (`~` in `R08`, `R09`, `R10`)**: Rendered with deep `#162C36` interior, `#357376` midtone body, a crisp **`1 px` `#93DCD0` / `#56A39B` shoreline foam lip** around every stone edge, and animated 2-frame horizontal ripple flecks (`#56A39B`).
   - **Walkable Bridges (`R09`)**: Raised `2 px` visually via `#6E3E26`/`#A3632C` timber planks + `#120E18` drop shadow over the water below, making safe crossings impossible to miss.
2. **Chasm Pits (` ` in `R15`)**:
   - **Never flat black**: The top edge of every chasm displays a **`16 px` deep rocky cliff lip** (`#5C4E4A` -> `#1E1A2B` -> `#120E18`) using the same 3/4 oblique perspective as walls, so players immediately perceive a lethal drop rather than a black rug.
3. **Staircases (`S` — `2 × 1` or `2 × 2` tiles)**:
   - **Stairs Down (`R07`, `R14`)**: Steps narrow and darken rapidly from `#C5C2C8` / `#56A39B` at the top rim down into `#120E18` at the bottom threshold, framed by `4 px` stone banisters.
   - **Stairs Up (`R08`, `R15`)**: Steps brighten upward toward warm `#C5C2C8` / `#F2E8D5` daylight/torch rim at the top edge, clearly signaling direction at a glance.

---

## 6. Prop & Trap Contrast Rules (Gameplay First)

To guarantee zero confusion between scenery and hazards:

1. **Interactive Props (`PRP_*`)**:
   - Every interactable (`PRP_CHEST_*`, `PRP_LEVER_SWITCH`, `PRP_PUSH_BLOCK`, `PRP_SHRINE_HEAL`, `PRP_LORE_TABLET`) carries a full **`1 px` `#120E18` outer outline** and an upper-left specular highlight (`#F2E8D5`, `#FFF08A`, or `#93DCD0`).
   - **`PRP_PUSH_BLOCK` (`R04`)** uses brighter `#6D6A7D` / `#C5C2C8` carved skull relief than the surrounding `#2F2B3F` floor, and **`PRP_PRESSURE_PLATE`** uses a `#D9932B` / `#F5C742` rim when depressed so puzzle state is instant.
   - **Breakables (`PRP_CRATE`, `PRP_URN`)** use warm `#6E3E26` oak or `#8F7C6F` clay so they pop against cool Floor 1/2 stone.
2. **Traps (`TRP_*`) — High-Visibility Warning States**:
   - **`TRP_FLOOR_SPIKES`**: Dormant frame (`0`) shows dark `#120E18` holes with `#4B5B6E` collars; `0.50s` warning frame (`1`) flashes `#BDD3E0` tips before extending full `#BDD3E0`/`#F2E8D5` steel blades.
   - **`TRP_DART_WALL` (`R09`)**: Recessed `#120E18` wall mouth framed by carved stone skull/slit; `0.40s` warning frame flashes bright **`#EB4B56` / `#F5C742`** pinhole spark before firing a `#F2E8D5` bone dart.
   - **`TRP_POISON_VENT` (`R17`)**: Heavy `#4B5B6E` iron floor grate; `0.60s` warning frame bubbles bright **`#6BE063`** acid flecks before billowing a dense `#2D8A46`/`#6BE063` cloud.
3. **Statue Ambush Readability (`ENM_GARGOYLE` in `R11`, `R17`)**:
   - Dormant `ENM_GARGOYLE` (Idle Frame `0`) uses `#4A465C` / `#6D6A7D` granite colors matching crypt stone, *but* retains the **`1 px` `#120E18` entity outline** and rests off-grid from wall masonry—giving observant players a fair visual hint before its eyes ignite `#EB4B56`.
