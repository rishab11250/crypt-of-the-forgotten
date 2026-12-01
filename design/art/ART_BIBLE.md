# Art Bible — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  

---

## Owner Summary

Every visual rule in this document exists to make *Crypt of the Forgotten* look like an authentic, cohesive 1990s 16-bit dark-fantasy cartridge—not a random mix of mismatched sprites. By locking a **320 × 240** screen grid, a single **45° top-left light source**, a strict **32-color palette**, and **crisp hard-edged pixels** (no blurry gradients or soft brush strokes), players can immediately tell walkable floors from solid walls, spot traps and enemy attack wind-ups in a fraction of a second, and feel immersed in a handcrafted subterranean crypt.

---

## 1. Visual Pillars

1. **Tactile 16-Bit Clarity Over Clutter**
   - At `320 × 240` internal resolution (`20 × 15` tiles of `16 × 16 px`), every single pixel carries weight. Floors stay low-contrast and calm (`#1E1A2B`–`#4A465C`) so characters, pickups, traps, and enemy attacks pop off the screen immediately.
2. **Unified 45° Top-Left Lighting & Warm-vs-Cool Contrast**
   - Every stone block, helmet, sword, chest, and pillar receives directional sunlight/torchlight from the **upper-left (45°)** and casts its darkest shadow toward the **lower-right**. Cool slate/teal/violet shadows make warm brass lantern flames (`#F5C742`) and crimson hearts (`#EB4B56`) feel alive.
3. **Readable Silhouettes & Fair Combat Tells**
   - No two enemies share a silhouette or primary color. `ENM_SKELETON` (ivory bone), `ENM_BONE_ARCHER` (crimson hood + bow), `ENM_SLIME_OOZE` (emerald blob), `ENM_GARGOYLE` (horned slate stone), `ENM_WRAITH` (floating violet robe), `ENM_WARDEN_KNIGHT` (broad steel tower-shield), and `BOSS_FORGOTTEN_KING` (towering gold-crowned phantom) are identifiable even in peripheral vision.
4. **Authentic Pixel Discipline (Zero Smudging)**
   - Every production sprite, tile, prop, UI element, and VFX sheet uses **binary alpha** (`0` completely transparent or `255` completely solid) and strictly belongs to the **32-color master palette** locked in `design/art/art_spec.json`. Smooth color blends use classic **16-bit dithering** (checkerboard or stipple patterns), never soft opacity fades.

---

## 2. Perspective & Spatial Projection (`3/4 Oblique Top-Down`)

*Crypt of the Forgotten* uses the classic 16-bit **3/4 oblique top-down** projection:

- **Floor Tiles (`16 × 16 px`)**: Viewed nearly top-down (`1:1` footprint). Floor seams, puddles, and carpets lie flat.
- **Walls (`TS_*`)**: Divided vertically into two distinct zones so players instantly read depth:
  - **Wall Top Cap (`16 px` tall)** — flat dark/midtone stone surface sitting above the room's playable boundary (`WallCapLayer` renders above heads when entities walk behind south walls).
  - **Wall Front Face (`16 px` tall)** — vertical masonry face visible on North walls, showing mortar lines, cracks, sconce mounts (`PRP_TORCH_SCONCE`), and `TRP_DART_WALL` pinholes.
- **Characters & Props (`16×16`, `24×24`, `32×32`, `48×48`)**:
  - Drawn at a slight `~35°–45°` front-three-quarter tilt: you see the top of a hero's hood/helmet, chest/cloak, and grounded feet inside the bottom third of the cell.
  - **Feet Anchor Rule**: Entity collision footprints sit at the **bottom-center** of the sprite cell so Y-sorting (`YSortEntities`) cleanly layers characters walking in front of or behind pillars, chests, and each other.

---

## 3. Outline, Shading & Detail Hierarchy

| Surface Type | Outline Color | Shading Rule | Why It Works |
| :--- | :--- | :--- | :--- |
| **Characters, Enemies & Boss** | **Obsidian Ink (`#120E18`)** full `1 px` outer silhouette | 3-step ramp minimum (shadow -> midtone -> upper-left highlight); internal creases use midtone shadow rather than heavy black lines ("sel-out" / selective outlining). | Keeps `24×24` sprites crisp against every floor biome without turning muddy. |
| **Interactive Props & Items** | **Obsidian Ink (`#120E18`)** outer contour | High-contrast specular rim (`#FFF08A`, `#BDD3E0`, or `#F2E8D5`) on upper-left edge so pickups/levers stand out from static masonry. | Players never mistake a push-block, chest, or key for background brick. |
| **Static Floors & Background Walls** | **No `#120E18` outer box**; mortar lines use **`#1E1A2B`** or **`#2F2B3F`** (or `#162C36` in Flooded Reliquary) | Low contrast (`1–2` value steps across a tile) with subtle weathering cracks/moss; avoids repetitive checkerboard noise. | Keeps the ground calm so fast projectiles (`VFX_DARK_BOLT`, bone arrows) are 100% readable. |
| **VFX & Projectiles** | High-value bright core (`#FFF08A` / `#F2E8D5` / `#A85EE0`) with darker saturated rim or `#120E18` edge on solid projectiles | 1-bit pixel dithering at trail ends instead of semi-transparent blur. | Authentic SNES/Genesis energy feel with zero Godot alpha-bleed artifacts. |

---

## 4. Visual Progression Across Floors 1–3

1. **Floor 1 — The Sunken Vestibule (`TS_CRYPT_STONE`)**:
   - Cool slate grays (`#2F2B3F`–`#9694A3`) warmed by flickering amber torch sconces (`#F5C742`) and aged wood props (`#6E3E26`). Mood: *damp, ancient, approachable*.
2. **Floor 2 — The Flooded Reliquary (`TS_FLOODED_RELIQUARY`)**:
   - Shifts into deep cistern teal and verdigris moss (`#162C36`–`#93DCD0`) with wet stone reflections and corrosive lime slimes (`#6BE063`). Mood: *submerged, mysterious, hazardous*.
3. **Floor 3 — The Forgotten Sanctum (`TS_SANCTUM_MARBLE`)**:
   - Dry, eerie bone-ivory marble (`#5C4E4A`–`#F2E8D5`) contrasted against deep obsidian voids (`#120E18`), crimson banners (`#A62436`), and arcane violet wraith glow (`#A85EE0`). Mood: *solemn, regal, final reckoning*.

---

## 5. Strict Quality-Control Checklist (For M4 Asset Artist & QA)

Before any production PNG enters `assets/<category>/`, verify:
1. Exact `cell_w × cols` by `cell_h × rows` pixel dimensions matching `design/art/art_spec.json`.
2. Pure 32-bit RGBA PNG with `0` or `255` alpha only (`alpha_mode: "binary"`).
3. Zero pixels outside the 32 `#RRGGBB` hex colors in `art_spec.json`.
4. Zero orphan stray pixels, zero clipped weapon arcs at cell edges, and consistent `45°` upper-left highlights across every frame.
5. Zero copyrighted/external pixel rips—100% original work.
