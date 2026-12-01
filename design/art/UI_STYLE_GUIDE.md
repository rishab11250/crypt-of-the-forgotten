# UI & HUD Style Guide — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  
**Machine-Readable Source of Truth:** `design/art/art_spec.json` (`UI_*` entries) & `technical/TECHNICAL_SPEC.md` (`320 × 240` viewport)

---

## Owner Summary

Because *Crypt of the Forgotten* runs at a crisp **`320 × 240` px** internal resolution (`1280 × 960` at `4×` integer scale), screen real estate is precious. Every UI rule here keeps the player's **Health, Mana, Stamina, Equipped Gear, Keys, and Gold** locked permanently inside a clean **top `24 px` HUD bar** so gameplay tiles, traps, and enemy attacks are never hidden behind menus. Panels, inventory boxes, the boss health bar, and our custom `8 × 8` bitmap font all draw strictly from our 32-color palette with crisp, readable drop-shadows.

---

## 1. Master `320 × 240` Viewport & Top `24 px` HUD Safe Band

```text
  x=0                                                                                x=319
y=0 ┌──────────────────────────────────────────────────────────────────────────────────┐
    │ [♥ ♥ ♥ ♥ ♥ ♥ ♥ ♥ ♥]        [♦ ♦ ♦ ♦ ♦ ♦ ♦ ♦]  ┌──┐┌──┐┌──┐  [K:1]                │
    │ [████ STA 100 ████]                           │WP││LN││SH│  [G:045]              │
y=23├───────────────────────────────────────────────┴──┴┴──┴┴──┴───────────────────────┤
y=24│                                                                                  │
    │                                                                                  │
    │                  PLAYABLE DUNGEON VIEWPORT (320 × 216 px)                        │
    │                  (20 × 13.5 tiles visible; Camera2D clamped)                     │
    │                                                                                  │
y=207                 MALAKOR, THE FORGOTTEN KING  (R20 only)                          │
y=216                 ┌─────── UI_BOSS_BAR (192 × 16 px) ───────┐                      │
y=239└────────────────┴─────────────────────────────────────────┴──────────────────────┘
```

### Exact Top `24 px` HUD Layout (`y = 0..23`, `CanvasLayer` `HUDLayer`)
- **Background Strip (`x = 0..319, y = 0..22`)**: Solid **Obsidian Ink (`#120E18`)** backing so bright hearts, mana crystals, and text maintain maximum contrast regardless of floor biome.
- **Bottom Divider Line (`x = 0..319, y = 23`)**: `1 px` **Burnished Bronze (`#A3632C`)** or **Weathered Ash-Stone (`#4A465C`)** border separating the HUD band from the `320 × 216 px` playable floor.

| HUD Zone | X Span (`320 px`) | Y Span (`24 px`) | Asset(s) Used | Layout & Visual Behavior |
| :--- | :---: | :---: | :--- | :--- |
| **Zone A: Hearts & Stamina** | `x = 4..108` | `y = 1..16` (Hearts)<br>`y = 18..22` (STA) | `UI_HUD_HEART` (`16 × 16` cell) | Up to **9 Hearts** (`18 HP` max; `11 px` horizontal step using centered `11×10` heart art inside `16×16` cell). Below sits the **`100 × 4 px` Stamina Gauge** (`1 px` `#4A465C` border, `#1E1A2B` track, `#F5C742` fill with `#FFF08A` leading edge; flashes `#EB4B56` if guard-broken). |
| **Zone B: Mana Crystals** | `x = 114..188` | `y = 3..18` | `UI_HUD_MANA` (`16 × 16` cell) | Up to **8 Mana Crystals** (`60 MP` base = `6` sockets; `80 MP` max = `8` sockets; `9 px` horizontal step). Each full crystal = `10 MP` (`#56A39B` / `#93DCD0`); partial `1–9 MP` displays Col 1 half-charge state. |
| **Zone C: Equipped Gear** | `x = 194..267` | `y = 0..23` | `UI_INVENTORY_SLOT` (`24 × 24` cell) + `16 × 16` items | **3 compact `24 × 24 px` slots** (`1 px` spacing: `x=194`, `x=219`, `x=244`):<br>• Slot 1: Active Weapon (`WPN_RUSTED_BLADE` / `WPN_RUNED_LONGSWORD`)<br>• Slot 2: Lantern / Relic Active (`WPN_CRYPT_LANTERN` / `REL_EMBER_RING`)<br>• Slot 3: Shield (`SHD_IRON_BUCKLER`, empty dark slot until found in `R13`).<br>Each `16 × 16` item icon centers at `(+4, +4)` inside its `24 × 24` frame. |
| **Zone D: Keys & Gold** | `x = 272..316` | `y = 2..21` | `UI_FONT_BITMAP` (`8 × 8`) + `8 × 8` micro-icons | • **Top row (`y = 2..10`)**: Key icon (`#BDD3E0`/`#F5C742`) + key count (`0`–`4`, or active seal color pip).<br>• **Bottom row (`y = 12..20`)**: Gold coin icon (`#D9932B`/`#F5C742`) + 3-digit `CON_GOLD_COIN` counter (`000`–`999`). |

> **Room Camera Alignment**: Single-screen `20 × 15` rooms (`R04`, `R05`, `R09`, `R10`, `R12`, `R16`, `R17`) and multi-screen `R20` offset `Camera2D` upward by `-24 px` (`y_min = -24` in `dungeon_data.json`) so the top wall of every room sits cleanly **below** `y = 24`, never buried under the HUD.

---

## 2. Locked UI Asset Specifications (`8` Canonical IDs)

All 8 UI PNGs reside in `assets/ui/` with `32-bit RGBA` binary alpha (`0` or `255`) and strictly follow the 32-color palette:

### 2.1 `UI_HUD_HEART` (`48 × 16 px` = `3 × 1` grid of `16 × 16 px`)
- **Col 0 (`x = 0..15`) — Full Heart (`2 HP`)**: `#120E18` `1 px` outline, `#5E1724` bottom-right shadow, `#A62436` crimson body, `#EB4B56` upper-left shine, `#F2E8D5` `2 px` specular glint.
- **Col 1 (`x = 16..31`) — Half Heart (`1 HP`)**: Left lobe filled crimson/ruby; right half hollowed to `#1E1A2B` with `#4A465C` inner rim.
- **Col 2 (`x = 32..47`) — Empty Heart Vessel (`0 HP`)**: `#120E18` outline, `#1E1A2B` dark hollow, `#4A465C` upper-left bevel.

### 2.2 `UI_HUD_MANA` (`48 × 16 px` = `3 × 1` grid of `16 × 16 px`)
- **Col 0 — Full Mana Crystal (`10 MP`)**: Faceted diamond crystal (`#120E18` outline, `#357376` base, `#56A39B` midtone, `#93DCD0` bright core, `#F2E8D5` top-left tip glint).
- **Col 1 — Charging / Half Crystal (`1–9 MP`)**: Lower half `#357376`/`#56A39B`, upper half `#1E1A2B`.
- **Col 2 — Empty Crystal Socket**: `#1E1A2B` recessed facet with `#4A465C` bezel.

### 2.3 `UI_FRAME_PANEL` (`48 × 48 px` = `3 × 3` 9-slice grid of `16 × 16 px`)
Used for the Pause/Inventory screen, `PRP_LORE_TABLET` dialogue popups, `PRP_SHRINE_HEAL` Offering Basin shop, and Victory Appraisal card:
- **Corners (`0,0`, `2,0`, `0,2`, `2,2`)**: Chiseled granite brackets (`#6D6A7D` / `#9694A3`) studded with Royal Gold corner rivets (`#D9932B` / `#F5C742`) and `#120E18` outer edge.
- **Edges (`1,0`, `0,1`, `2,1`, `1,2`)**: Seamless `16 px` tiling double-bevel stone border (`#4A465C` outer, `#A3632C` inner bronze trim).
- **Center Fill (`1,1`)**: Solid **Abyssal Slate (`#1E1A2B`)** with subtle `#2F2B3F` corner vignette/texture—never noisy, so `UI_FONT_BITMAP` text pops cleanly.

### 2.4 `UI_INVENTORY_SLOT` (`48 × 24 px` = `2 × 1` grid of `24 × 24 px`)
- **Col 0 (`x = 0..23`) — Unselected / Recessed Slot**: `#120E18` outer border, `#1E1A2B` recessed well, `#4A465C` bottom/right inner bevel (gives carved-stone depth).
- **Col 1 (`x = 24..47`) — Selected / Active Slot**: Bright **Royal Gold (`#D9932B`)** and **Lantern Amber (`#F5C742`)** border with `2 px` **Sun-Spark Core (`#FFF08A`)** corner ticks so keyboard/gamepad cursor focus is unmistakable.

### 2.5 `UI_MINIMAP_TILES` (`32 × 16 px` = `4 × 2` grid of `8 × 8 px`)
Compact dungeon map displayed inside the `Tab` / `Esc` Pause Overlay (`UI_FRAME_PANEL`), showing visited rooms on the current floor:
- `(0, 0)` **Unexplored / Fog**: `#1E1A2B` faint dotted square (`#2F2B3F`).
- `(1, 0)` **Explored Room**: `#4A465C` fill with `#9694A3` border and `#C5C2C8` doorway notches.
- `(2, 0)` **Current Room (`PLR_HERO`)**: Bright `#F5C742` / `#FFF08A` pulsing highlight square.
- `(3, 0)` **Rest Shrine (`PRP_SHRINE_HEAL`)**: `#2D8A46` / `#6BE063` emerald cross badge (`R03`, `R18`).
- `(0, 1)` **Locked / Sealed Gate**: `#A3632C` / `#D9932B` keyhole pip.
- `(1, 1)` **Puzzle Chamber**: `#56A39B` / `#93DCD0` rune pip (`R04`, `R10`, `R16`).
- `(2, 1)` **Boss Room (`R20`)**: `#A62436` / `#EB4B56` horned crown skull pip.
- `(3, 1)` **Discovered Secret Room (`R13`, `R19`)**: `#5A2E7A` / `#A85EE0` violet diamond (only revealed once entered!).

### 2.6 `UI_BOSS_BAR` (`192 × 32 px` = `1 × 2` grid of `192 × 16 px`) — `R20` Placement & Phase Notches
Visible **only** during the `BOSS_FORGOTTEN_KING` encounter in `R20`:
- **Screen Position**: Centered horizontally at **`x = 64 px`** (`(320 - 192) / 2`), anchored near the bottom safe margin at **`y = 216..231 px`** (`8 px` above screen bottom), keeping the top `24 px` HUD unobstructed.
- **Boss Title**: Centered at `y = 207..214` in `UI_FONT_BITMAP`: `"MALAKOR, THE FORGOTTEN KING"` (`#F2E8D5` with `#120E18` shadow).
- **Row 0 (`y = 0..15` on sheet) — Ornate Frame**: `#120E18` outline, `#1E1A2B` empty trough, gilded `#D9932B`/`#F5C742` end-caps, plus **two vertical gold phase dividers at `1/3` (`64 px` = `20 HP`) and `2/3` (`128 px` = `40 HP`)** corresponding directly to Phase 2 (*Sovereign of Ashes*) and Phase 3 (*Unchained Remnant*).
- **Row 1 (`y = 16..31` on sheet) — HP Fill Bar**: Rich `#5E1724` bottom shadow -> `#A62436` crimson body -> `#EB4B56` top highlight -> `1 px` `#FFF08A` trailing damage flash edge.

### 2.7 `UI_TITLE_LOGO` (`256 × 64 px` = `1 × 1`)
- Centered at `x = 32, y = 24` on the Title Screen above a `UI_FRAME_PANEL` menu (`NEW DESCENT`, `CONTINUE` *(if checkpoint)*, `CONTROLS`, `QUIT`).
- Hand-pixelled gothic serif lettering: `"CRYPT"` and `"FORGOTTEN"` in chiseled **Crypt Chalk (`#C5C2C8`)** and **Pale Limestone (`#9694A3`)** with cracks and `#120E18` `2 px` deep drop shadow; `"OF THE"` flanked by brass lantern filigree (`#D9932B` / `#F5C742` / `#FFF08A`).

### 2.8 `UI_FONT_BITMAP` (`128 × 48 px` = `16 × 6` grid of `8 × 8 px` glyphs)
- Covers **96 printable ASCII characters (`0x20` Space to `0x7F`)**, row-major (`16` columns × `6` rows).
- **Glyph Footprint**: `5 × 6 px` crisp uppercase/lowercase letterforms + `1 px` right/bottom **Obsidian Ink (`#120E18`) drop-shadow** inside each `8 × 8 px` cell, drawn in **Pure Parchment (`#F2E8D5`)**.
- **Color Tinting Rules**: Because the font uses pure `#F2E8D5` foreground + `#120E18` shadow, Godot `LabelSettings` / modulate or palette swaps keep text ultra-legible:
  - Normal Lore / Menu Text: `#F2E8D5`
  - Selected Menu Option / Key Pickup: `#F5C742` / `#FFF08A`
  - Warning / Locked Door Prompt: `#EB4B56`
  - Disabled / Greyed Option: `#6D6A7D`
- **Lore Tablet Wrapping (`PRP_LORE_TABLET`)**: At `8 × 8` per glyph inside a `256 × 64` `UI_FRAME_PANEL` popup (`16 px` margins = `224 px` inner width), each line fits up to **`28` characters** across `3–4` lines cleanly without scrolling or cramping.
