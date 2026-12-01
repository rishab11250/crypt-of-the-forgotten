# Visual & Art-Direction References — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  
**IP Policy:** Strictly original designs and studies. Zero sprites, tiles, palettes, or layouts are copied from any commercial title.

---

## Owner Summary

Great 16-bit pixel art looks effortless because every color, shadow, and wall angle follows disciplined craft rules developed during the early-to-mid 1990s SNES and Sega Genesis era. This document records the **art-direction principles** we studied—pixel density at `320 × 240`, hue-shifted shadow ramps, and warm-vs-cool contrast—and explains exactly how *Crypt of the Forgotten* applies those principles to create its own 100% original subterranean look.

---

## 1. 1990s 16-Bit Dark-Fantasy Art-Direction Inspirations

| Inspiration & Era | Visual Craft Principle Studied | How *Crypt of the Forgotten* Applies It (100% Original) |
| :--- | :--- | :--- |
| ***The Legend of Zelda: A Link to the Past*** (SNES, 1991) | **3/4 Oblique Wall Readability & 2-Tile Doorways**: Separating solid wall top caps from vertical front faces lets players tell walkable floor from solid boundary instantly without 3D perspective distortion. | `TS_CRYPT_STONE`, `TS_FLOODED_RELIQUARY`, and `TS_SANCTUM_MARBLE` use a strict `16 px` wall top cap (`WallCapLayer`) + `16 px` wall front face (`WallDecalLayer`), paired with `32 px` (`2-tile`) `DOR_*` gates. |
| ***Soul Blazer* & *Illusion of Gaia*** (Quintet / SNES, 1992–1993) | **Calm Low-Contrast Floors vs. High-Contrast Actors**: Floor flagstones avoid noisy high-contrast outlines so small characters, projectiles, and treasure chests stand out clearly. | Floors stay inside 2–3 muted mid-dark values (`#1E1A2B`–`#4A465C` or `#234B54`) with subtle broken mortar, while `PLR_HERO`, `ENM_*`, and pickups carry full `1 px` `#120E18` outlines and bright upper-left highlights. |
| ***Beyond Oasis* / *Light Crusader*** (Sega Genesis, 1994–1995) | **Warm Torchlight Against Cool Shadows**: Cool slate/blue/teal dungeon stone makes warm amber braziers, brass lanterns, and crimson banners feel rich and atmospheric without needing true dynamic lighting shaders. | Our 32-color palette pairs cool violet-slate (`#1E1A2B`–`#9694A3`) and deep cistern teal (`#162C36`–`#93DCD0`) against warm brass/amber (`#A3632C`–`#FFF08A`) and crimson (`#5E1724`–`#EB4B56`). |
| ***Alundra*** (PS1 2D Pixel Art, 1997) | **Expressive Silhouette & Telegraph Poses**: Even compact sprites read heroically when weapons, cloaks, and wind-up stances exaggerate silhouette changes between Idle, Wind-up, and Strike. | `PLR_HERO` (`24×24`), `ENM_WARDEN_KNIGHT` (`32×32`), and `BOSS_FORGOTTEN_KING` (`48×48`) use distinct proportions, contrasting capes/crests, and bright `0.45s–0.75s` telegraph glints (`#FFF08A`, `#EB4B56`, `#6BE063`). |

---

## 2. Pixel Density & Silhouette Scale Study (`320 × 240` Canvas)

At `320 × 240` px (`20 × 15` tiles of `16 × 16 px`), pixel density determines how much detail fits without turning into unreadable noise:
- **Tile Unit (`16 × 16 px`)**: Holds 2–3 carved stone courses or 4–6 individual flagstones with `1 px` mortar lines. Too many tiny bricks per tile creates visual shimmer during scrolling (`R20`).
- **Standard Actor (`24 × 24 px` = `1.5 × 1.5` tiles)**: Gives `PLR_HERO` and `ENM_SKELETON` / `ENM_BONE_ARCHER` / `ENM_WRAITH` / `ENM_GARGOYLE` a clear `~5–6 px` head, `~7–8 px` torso/cloak, and `~4–5 px` legs/hover hem inside a `12 × 12` to `16 × 14 px` foot collider—enough room for expressive hoods, bows, and swinging lanterns while preserving 16-bit chunkiness.
- **Hierarchy by Cell Size**:
  - `16 × 16 px`: Swarm hazard (`ENM_SLIME_OOZE`) and collectibles (`WPN_*`, `KEY_*`, `CON_*`, `REL_*`).
  - `24 × 24 px`: Player (`PLR_HERO`) and core dungeon foes.
  - `32 × 32 px`: Mini-boss (`ENM_WARDEN_KNIGHT`) — visually `1.33×` wider/taller than `PLR_HERO` with a broad tower shield silhouette.
  - `48 × 48 px`: Final boss (`BOSS_FORGOTTEN_KING`) — `2×` height and `4×` area of `PLR_HERO`, ensuring immediate boss authority in `R20`.

---

## 3. Hue-Shifting & Palette Contrast Studies (`32` Locked Colors)

Rather than darkening a color by simply sliding toward pure gray or `#000000` (which creates muddy, lifeless pixel art), our 32-color master palette (`design/art/COLOR_PALETTE.md` & `design/art/art_spec.json`) applies **classic 16-bit hue-shifting**:
- **Shadows Shift Cool (Toward Violet-Indigo `#120E18` / `#1E1A2B` or Deep Teal `#162C36`)**:
  - Wood (`#A3632C` -> `#6E3E26` -> `#42241B` -> `#120E18`) cools and deepens cleanly.
  - Steel (`#BDD3E0` -> `#7B92A8` -> `#4B5B6E` -> `#1E1A2B`) shifts toward icy slate-blue in shadow.
  - Crimson (`#EB4B56` -> `#A62436` -> `#5E1724` -> `#120E18`) shifts toward deep burgundy-violet rather than muddy brown.
- **Highlights Shift Warm (Toward Parchment `#F2E8D5` or Sun-Spark `#FFF08A`)**:
  - Bone & Marble (`#5C4E4A` -> `#8F7C6F` -> `#C9B79C` -> `#F2E8D5`) glow softly warm where top-left torchlight hits.
  - Gold & Flame (`#A3632C` -> `#D9932B` -> `#F5C742` -> `#FFF08A`) climb smoothly from rich bronze to luminous yellow-white.
- **Luminance Separation Between Layers**:
  - **Background Void & Recesses**: `#120E18`, `#1E1A2B` (lowest luminance).
  - **Walkable Floors**: `#2F2B3F`, `#234B54`, `#8F7C6F` (low-to-medium luminance, low saturation).
  - **Interactive Entities, UI & Hazards**: `#F5C742`, `#FFF08A`, `#EB4B56`, `#6BE063`, `#A85EE0`, `#93DCD0`, `#BDD3E0` (highest luminance and saturation).

---

## 4. Zero-Anti-Aliasing & Binary-Alpha Dithering Study

- All production spritesheets and tilesets use **`alpha_mode: "binary"`** (`0` or `255` alpha only) with Godot `Nearest` texture filtering (`default_texture_filter = 0`).
- Soft gradients—such as `ENM_SLIME_OOZE`'s translucent-looking jelly body, `VFX_SLASH_ARC`'s trailing swing fade, and Floor 2 water transitions—are achieved with **checkerboard (`50%`) and `2×2` Bayer stipple dithering** inside the locked 32 colors, keeping every pixel razor-sharp at `1280 × 960` (`4×` scale).
