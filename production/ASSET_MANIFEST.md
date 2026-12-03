# Master Asset Manifest — *Crypt of the Forgotten*

**Milestone:** M4 — Production Asset Package, Audio & Engine Validation  
**Owner:** Technical Director  
**Scope:** All `96` files in `assets/` (`4` concept art sheets + `92` production assets: `66` PNG + `26` Audio)

---

## Owner Summary

This manifest tracks every visual and audio file inside `assets/` using a strict **three-tier status system** so creative reviewers always know what is an early sketch versus what is ready for the game engine:

1. **`concept`** — Exploratory moodboards and concept sheets stored in `assets/concepts/`. These help guide art direction, are excluded from production asset totals, and are ignored by Godot (`assets/concepts/.gdignore`).
2. **`production-ready`** — Final production PNG, WAV, and OGG files verified on disk against `design/art/art_spec.json` and `design/audio/SOUND_INVENTORY.md` via `tools/validate_assets.py`, awaiting Godot engine import.
3. **`engine-validated`** — Production assets that have been imported cleanly by **Godot 4.7.2** headless (`tools/godot_validate.ps1`) with zero console errors and `.import` sidecars generated (`Nearest` canvas filter + lossless PNG compression).

### Inventory Totals (Post-Godot Import)

| Tier / Category | Count | Included in Production Total? | Status Breakdown |
| :--- | :---: | :---: | :--- |
| **Concept Art (`assets/concepts/`)** | `4` | **No** (Excluded) | `4` `concept` (`.gdignore` excludes from Godot import) |
| **Production Visual PNGs** | `66` | **Yes** | `66` `engine-validated`, `0` `production-ready` remaining |
| **Production Audio (`BGM` + `AMB` + `SFX`)** | `26` | **Yes** | `26` `engine-validated` (`5` BGM `.ogg`, `3` Ambience `.ogg`, `18` SFX `.wav`), `0` `production-ready` remaining |
| **Total Production Assets** | **`92`** | **Yes** | **`92` `engine-validated`** / `0` `production-ready` remaining |
| **Grand Total Files Tracked** | **`96`** | — | `92` `engine-validated` + `4` `concept` |

---

## 1. Concept Art (`assets/concepts/` — 4 Files, Excluded from Production Counts)

| Asset ID | File Path | Sheet Size | Grid / Role | Format | Size (Bytes) | Status |
| :--- | :--- | :---: | :--- | :---: | :---: | :--- |
| `CONCEPT_BIOMES` | `assets/concepts/CONCEPT_BIOMES.png` | `800x600` | Concept Sheet | `RGBA` | `22,136` | `concept` |
| `CONCEPT_BOSS_MALAKOR` | `assets/concepts/CONCEPT_BOSS_MALAKOR.png` | `800x560` | Concept Sheet | `RGBA` | `19,674` | `concept` |
| `CONCEPT_ENEMIES` | `assets/concepts/CONCEPT_ENEMIES.png` | `800x600` | Concept Sheet | `RGBA` | `20,752` | `concept` |
| `CONCEPT_HERO` | `assets/concepts/CONCEPT_HERO.png` | `760x520` | Concept Sheet | `RGBA` | `23,454` | `concept` |

---

## 2. Characters (`assets/characters/` — 1 PNG)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `PLR_HERO` | `assets/characters/PLR_HERO.png` | `192x144` | `24x24` (`8x6`) | `binary` | `5,467` | `engine-validated` |

---

## 3. Enemies (`assets/enemies/` — 6 PNGs)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `ENM_BONE_ARCHER` | `assets/enemies/ENM_BONE_ARCHER.png` | `144x96` | `24x24` (`6x4`) | `binary` | `1,968` | `engine-validated` |
| `ENM_GARGOYLE` | `assets/enemies/ENM_GARGOYLE.png` | `144x96` | `24x24` (`6x4`) | `binary` | `2,378` | `engine-validated` |
| `ENM_SKELETON` | `assets/enemies/ENM_SKELETON.png` | `144x96` | `24x24` (`6x4`) | `binary` | `2,444` | `engine-validated` |
| `ENM_SLIME_OOZE` | `assets/enemies/ENM_SLIME_OOZE.png` | `96x48` | `16x16` (`6x3`) | `binary` | `1,134` | `engine-validated` |
| `ENM_WARDEN_KNIGHT` | `assets/enemies/ENM_WARDEN_KNIGHT.png` | `192x128` | `32x32` (`6x4`) | `binary` | `3,355` | `engine-validated` |
| `ENM_WRAITH` | `assets/enemies/ENM_WRAITH.png` | `144x96` | `24x24` (`6x4`) | `binary` | `2,111` | `engine-validated` |

---

## 4. Bosses (`assets/bosses/` — 1 PNG)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `BOSS_FORGOTTEN_KING` | `assets/bosses/BOSS_FORGOTTEN_KING.png` | `384x240` | `48x48` (`8x5`) | `binary` | `11,072` | `engine-validated` |

---

## 5. Tilesets (`assets/tilesets/` — 3 PNGs)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `TS_CRYPT_STONE` | `assets/tilesets/TS_CRYPT_STONE.png` | `256x256` | `16x16` (`16x16`) | `binary` | `9,663` | `engine-validated` |
| `TS_FLOODED_RELIQUARY` | `assets/tilesets/TS_FLOODED_RELIQUARY.png` | `256x256` | `16x16` (`16x16`) | `binary` | `9,886` | `engine-validated` |
| `TS_SANCTUM_MARBLE` | `assets/tilesets/TS_SANCTUM_MARBLE.png` | `256x256` | `16x16` (`16x16`) | `binary` | `9,580` | `engine-validated` |

---

## 6. Props, Doors & Traps (`assets/props/` — 22 PNGs: 7 Doors, 12 Props, 3 Traps)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `DOR_BOSS_GATE` | `assets/props/DOR_BOSS_GATE.png` | `64x64` | `32x32` (`2x2`) | `binary` | `549` | `engine-validated` |
| `DOR_IRON_LOCKED` | `assets/props/DOR_IRON_LOCKED.png` | `64x64` | `32x32` (`2x2`) | `binary` | `596` | `engine-validated` |
| `DOR_PUZZLE_GATE` | `assets/props/DOR_PUZZLE_GATE.png` | `64x64` | `32x32` (`2x2`) | `binary` | `666` | `engine-validated` |
| `DOR_SEAL_GATE` | `assets/props/DOR_SEAL_GATE.png` | `64x64` | `32x32` (`2x2`) | `binary` | `668` | `engine-validated` |
| `DOR_SECRET_WALL` | `assets/props/DOR_SECRET_WALL.png` | `64x64` | `32x32` (`2x2`) | `binary` | `689` | `engine-validated` |
| `DOR_SILVER_LOCKED` | `assets/props/DOR_SILVER_LOCKED.png` | `64x64` | `32x32` (`2x2`) | `binary` | `598` | `engine-validated` |
| `DOR_WOOD_OPEN` | `assets/props/DOR_WOOD_OPEN.png` | `64x64` | `32x32` (`2x2`) | `binary` | `696` | `engine-validated` |
| `PRP_BRAZIER` | `assets/props/PRP_BRAZIER.png` | `64x16` | `16x16` (`4x1`) | `binary` | `333` | `engine-validated` |
| `PRP_CHEST_ORNATE` | `assets/props/PRP_CHEST_ORNATE.png` | `32x16` | `16x16` (`2x1`) | `binary` | `227` | `engine-validated` |
| `PRP_CHEST_WOOD` | `assets/props/PRP_CHEST_WOOD.png` | `32x16` | `16x16` (`2x1`) | `binary` | `224` | `engine-validated` |
| `PRP_CRATE` | `assets/props/PRP_CRATE.png` | `32x16` | `16x16` (`2x1`) | `binary` | `266` | `engine-validated` |
| `PRP_LEVER_SWITCH` | `assets/props/PRP_LEVER_SWITCH.png` | `32x16` | `16x16` (`2x1`) | `binary` | `283` | `engine-validated` |
| `PRP_LORE_TABLET` | `assets/props/PRP_LORE_TABLET.png` | `32x32` | `32x32` (`1x1`) | `binary` | `273` | `engine-validated` |
| `PRP_PRESSURE_PLATE` | `assets/props/PRP_PRESSURE_PLATE.png` | `32x16` | `16x16` (`2x1`) | `binary` | `270` | `engine-validated` |
| `PRP_PUSH_BLOCK` | `assets/props/PRP_PUSH_BLOCK.png` | `16x16` | `16x16` (`1x1`) | `binary` | `203` | `engine-validated` |
| `PRP_SARCOPHAGUS` | `assets/props/PRP_SARCOPHAGUS.png` | `64x32` | `32x32` (`2x1`) | `binary` | `364` | `engine-validated` |
| `PRP_SHRINE_HEAL` | `assets/props/PRP_SHRINE_HEAL.png` | `128x32` | `32x32` (`4x1`) | `binary` | `596` | `engine-validated` |
| `PRP_TORCH_SCONCE` | `assets/props/PRP_TORCH_SCONCE.png` | `64x16` | `16x16` (`4x1`) | `binary` | `319` | `engine-validated` |
| `PRP_URN` | `assets/props/PRP_URN.png` | `32x16` | `16x16` (`2x1`) | `binary` | `245` | `engine-validated` |
| `TRP_DART_WALL` | `assets/props/TRP_DART_WALL.png` | `64x16` | `16x16` (`4x1`) | `binary` | `325` | `engine-validated` |
| `TRP_FLOOR_SPIKES` | `assets/props/TRP_FLOOR_SPIKES.png` | `64x16` | `16x16` (`4x1`) | `binary` | `345` | `engine-validated` |
| `TRP_POISON_VENT` | `assets/props/TRP_POISON_VENT.png` | `64x16` | `16x16` (`4x1`) | `binary` | `378` | `engine-validated` |

---

## 7. Items, Weapons, Armor, Keys & Relics (`assets/items/` — 18 PNGs)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `ARM_LEATHER_MAIL` | `assets/items/ARM_LEATHER_MAIL.png` | `16x16` | `16x16` (`1x1`) | `binary` | `227` | `engine-validated` |
| `ARM_WARDEN_PLATE` | `assets/items/ARM_WARDEN_PLATE.png` | `16x16` | `16x16` (`1x1`) | `binary` | `263` | `engine-validated` |
| `CON_ANCIENT_SHARD` | `assets/items/CON_ANCIENT_SHARD.png` | `16x16` | `16x16` (`1x1`) | `binary` | `223` | `engine-validated` |
| `CON_ANTIDOTE_HERB` | `assets/items/CON_ANTIDOTE_HERB.png` | `16x16` | `16x16` (`1x1`) | `binary` | `242` | `engine-validated` |
| `CON_GOLD_COIN` | `assets/items/CON_GOLD_COIN.png` | `16x16` | `16x16` (`1x1`) | `binary` | `276` | `engine-validated` |
| `CON_HEAL_VIAL` | `assets/items/CON_HEAL_VIAL.png` | `16x16` | `16x16` (`1x1`) | `binary` | `218` | `engine-validated` |
| `CON_MANA_FLASK` | `assets/items/CON_MANA_FLASK.png` | `16x16` | `16x16` (`1x1`) | `binary` | `256` | `engine-validated` |
| `KEY_BOSS_CROWN` | `assets/items/KEY_BOSS_CROWN.png` | `16x16` | `16x16` (`1x1`) | `binary` | `193` | `engine-validated` |
| `KEY_IRON_CRYPT` | `assets/items/KEY_IRON_CRYPT.png` | `16x16` | `16x16` (`1x1`) | `binary` | `199` | `engine-validated` |
| `KEY_SANCTUM_SEAL` | `assets/items/KEY_SANCTUM_SEAL.png` | `16x16` | `16x16` (`1x1`) | `binary` | `216` | `engine-validated` |
| `KEY_SILVER_RELIQUARY` | `assets/items/KEY_SILVER_RELIQUARY.png` | `16x16` | `16x16` (`1x1`) | `binary` | `215` | `engine-validated` |
| `REL_EMBER_RING` | `assets/items/REL_EMBER_RING.png` | `16x16` | `16x16` (`1x1`) | `binary` | `247` | `engine-validated` |
| `REL_HEART_VESSEL` | `assets/items/REL_HEART_VESSEL.png` | `16x16` | `16x16` (`1x1`) | `binary` | `241` | `engine-validated` |
| `REL_SHADOW_CLOAK` | `assets/items/REL_SHADOW_CLOAK.png` | `16x16` | `16x16` (`1x1`) | `binary` | `227` | `engine-validated` |
| `SHD_IRON_BUCKLER` | `assets/items/SHD_IRON_BUCKLER.png` | `16x16` | `16x16` (`1x1`) | `binary` | `245` | `engine-validated` |
| `WPN_CRYPT_LANTERN` | `assets/items/WPN_CRYPT_LANTERN.png` | `16x16` | `16x16` (`1x1`) | `binary` | `218` | `engine-validated` |
| `WPN_RUNED_LONGSWORD` | `assets/items/WPN_RUNED_LONGSWORD.png` | `16x16` | `16x16` (`1x1`) | `binary` | `189` | `engine-validated` |
| `WPN_RUSTED_BLADE` | `assets/items/WPN_RUSTED_BLADE.png` | `16x16` | `16x16` (`1x1`) | `binary` | `207` | `engine-validated` |

---

## 8. User Interface (`assets/ui/` — 8 PNGs)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `UI_BOSS_BAR` | `assets/ui/UI_BOSS_BAR.png` | `192x32` | `192x16` (`1x2`) | `binary` | `406` | `engine-validated` |
| `UI_FONT_BITMAP` | `assets/ui/UI_FONT_BITMAP.png` | `128x48` | `8x8` (`16x6`) | `binary` | `1,632` | `engine-validated` |
| `UI_FRAME_PANEL` | `assets/ui/UI_FRAME_PANEL.png` | `48x48` | `16x16` (`3x3`) | `binary` | `415` | `engine-validated` |
| `UI_HUD_HEART` | `assets/ui/UI_HUD_HEART.png` | `48x16` | `16x16` (`3x1`) | `binary` | `378` | `engine-validated` |
| `UI_HUD_MANA` | `assets/ui/UI_HUD_MANA.png` | `48x16` | `16x16` (`3x1`) | `binary` | `303` | `engine-validated` |
| `UI_INVENTORY_SLOT` | `assets/ui/UI_INVENTORY_SLOT.png` | `48x24` | `24x24` (`2x1`) | `binary` | `258` | `engine-validated` |
| `UI_MINIMAP_TILES` | `assets/ui/UI_MINIMAP_TILES.png` | `32x16` | `8x8` (`4x2`) | `binary` | `412` | `engine-validated` |
| `UI_TITLE_LOGO` | `assets/ui/UI_TITLE_LOGO.png` | `256x64` | `256x64` (`1x1`) | `binary` | `2,403` | `engine-validated` |

---

## 9. Visual Effects (`assets/effects/` — 7 PNGs)

| Asset ID | File Path | Sheet Size | Cell & Grid (`cols x rows`) | Alpha Mode | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `VFX_DARK_BOLT` | `assets/effects/VFX_DARK_BOLT.png` | `64x16` | `16x16` (`4x1`) | `binary` | `457` | `engine-validated` |
| `VFX_DEATH_POOF` | `assets/effects/VFX_DEATH_POOF.png` | `192x32` | `32x32` (`6x1`) | `binary` | `727` | `engine-validated` |
| `VFX_DUST_PUFF` | `assets/effects/VFX_DUST_PUFF.png` | `64x16` | `16x16` (`4x1`) | `binary` | `411` | `engine-validated` |
| `VFX_HEAL_GLOW` | `assets/effects/VFX_HEAL_GLOW.png` | `192x32` | `32x32` (`6x1`) | `binary` | `607` | `engine-validated` |
| `VFX_HIT_SPARK` | `assets/effects/VFX_HIT_SPARK.png` | `64x16` | `16x16` (`4x1`) | `binary` | `330` | `engine-validated` |
| `VFX_SLASH_ARC` | `assets/effects/VFX_SLASH_ARC.png` | `128x32` | `32x32` (`4x1`) | `binary` | `677` | `engine-validated` |
| `VFX_TORCH_FLAME` | `assets/effects/VFX_TORCH_FLAME.png` | `192x32` | `32x32` (`6x1`) | `binary` | `1,265` | `engine-validated` |

---

## 10. Audio — Background Music (`assets/audio/bgm/` — 5 OGG Loops)

| Asset ID | File Path | Format | Sample Rate / Ch | Duration | Playback | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `BGM_BOSS_KING` | `assets/audio/bgm/BGM_BOSS_KING.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `16.000s` | Loop (`loop=true`) | `317,686` | `engine-validated` |
| `BGM_FLOOR1_VESTIBULE` | `assets/audio/bgm/BGM_FLOOR1_VESTIBULE.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `16.000s` | Loop (`loop=true`) | `304,044` | `engine-validated` |
| `BGM_FLOOR2_RELIQUARY` | `assets/audio/bgm/BGM_FLOOR2_RELIQUARY.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `16.000s` | Loop (`loop=true`) | `224,743` | `engine-validated` |
| `BGM_FLOOR3_SANCTUM` | `assets/audio/bgm/BGM_FLOOR3_SANCTUM.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `16.000s` | Loop (`loop=true`) | `307,975` | `engine-validated` |
| `BGM_TITLE` | `assets/audio/bgm/BGM_TITLE.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `16.000s` | Loop (`loop=true`) | `301,508` | `engine-validated` |

---

## 11. Audio — Ambience Loops (`assets/audio/ambience/` — 3 OGG Loops)

| Asset ID | File Path | Format | Sample Rate / Ch | Duration | Playback | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `AMB_CRYPT_DRIP` | `assets/audio/ambience/AMB_CRYPT_DRIP.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `12.000s` | Loop (`loop=true`) | `111,759` | `engine-validated` |
| `AMB_SANCTUM_HUM` | `assets/audio/ambience/AMB_SANCTUM_HUM.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `12.000s` | Loop (`loop=true`) | `90,891` | `engine-validated` |
| `AMB_WIND_HOLLOW` | `assets/audio/ambience/AMB_WIND_HOLLOW.ogg` | Ogg Vorbis | `44100 Hz` / Stereo (`2`) | `12.000s` | Loop (`loop=true`) | `127,917` | `engine-validated` |

---

## 12. Audio — Sound Effects (`assets/audio/sfx/` — 18 WAV Cues)

| Asset ID | File Path | Format | Sample Rate / Ch | Duration | Playback | Size (Bytes) | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `SFX_BONE_ARROW` | `assets/audio/sfx/SFX_BONE_ARROW.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.240s` | One-shot | `21,212` | `engine-validated` |
| `SFX_BOSS_ROAR` | `assets/audio/sfx/SFX_BOSS_ROAR.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.950s` | One-shot | `83,834` | `engine-validated` |
| `SFX_CHEST_OPEN` | `assets/audio/sfx/SFX_CHEST_OPEN.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.550s` | One-shot | `48,554` | `engine-validated` |
| `SFX_DOOR_LOCKED` | `assets/audio/sfx/SFX_DOOR_LOCKED.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.280s` | One-shot | `24,740` | `engine-validated` |
| `SFX_DOOR_OPEN` | `assets/audio/sfx/SFX_DOOR_OPEN.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.450s` | One-shot | `39,734` | `engine-validated` |
| `SFX_ENEMY_DIE` | `assets/audio/sfx/SFX_ENEMY_DIE.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.480s` | One-shot | `42,380` | `engine-validated` |
| `SFX_ENEMY_HIT` | `assets/audio/sfx/SFX_ENEMY_HIT.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.170s` | One-shot | `15,038` | `engine-validated` |
| `SFX_ITEM_PICKUP` | `assets/audio/sfx/SFX_ITEM_PICKUP.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.420s` | One-shot | `37,088` | `engine-validated` |
| `SFX_LANTERN_IGNITE` | `assets/audio/sfx/SFX_LANTERN_IGNITE.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.460s` | One-shot | `40,616` | `engine-validated` |
| `SFX_PLAYER_HURT` | `assets/audio/sfx/SFX_PLAYER_HURT.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.280s` | One-shot | `24,740` | `engine-validated` |
| `SFX_PLAYER_STEP` | `assets/audio/sfx/SFX_PLAYER_STEP.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.110s` | One-shot | `9,746` | `engine-validated` |
| `SFX_PUZZLE_SOLVED` | `assets/audio/sfx/SFX_PUZZLE_SOLVED.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.850s` | One-shot | `75,014` | `engine-validated` |
| `SFX_SHIELD_BLOCK` | `assets/audio/sfx/SFX_SHIELD_BLOCK.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.360s` | One-shot | `31,796` | `engine-validated` |
| `SFX_SWORD_HIT` | `assets/audio/sfx/SFX_SWORD_HIT.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.220s` | One-shot | `19,448` | `engine-validated` |
| `SFX_SWORD_SWING` | `assets/audio/sfx/SFX_SWORD_SWING.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.190s` | One-shot | `16,802` | `engine-validated` |
| `SFX_TRAP_TRIGGER` | `assets/audio/sfx/SFX_TRAP_TRIGGER.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.250s` | One-shot | `22,094` | `engine-validated` |
| `SFX_UI_SELECT` | `assets/audio/sfx/SFX_UI_SELECT.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.090s` | One-shot | `7,982` | `engine-validated` |
| `SFX_WRAITH_CAST` | `assets/audio/sfx/SFX_WRAITH_CAST.wav` | WAV 16-bit PCM | `44100 Hz` / Mono (`1`) | `0.520s` | One-shot | `45,908` | `engine-validated` |

---

## Validation Log

- **Manifest Registration (`96` Assets):** Registered `4` `concept` sheets (`assets/concepts/*.png`) and `92` production assets (`66` PNGs + `18` `.wav` + `8` `.ogg`).
- **Asset & Contact Sheet Generation (`py tools/validate_assets.py`):** Exited `0` with `[PASS] Assets validated: 92 production asset(s), 4 concept asset(s) excluded from production counts.` Verified all `66` production PNGs (RGBA, exact `art_spec.json` cell/sheet grid, binary alpha, 100% locked 32-color palette, non-empty frames) and all `26` audio files (`44,100 Hz`, 16-bit mono `.wav` >= `0.03s`, stereo `.ogg` >= `10.0s`), and generated `production/CONTACT_SHEET.png` plus `8` category strips in `production/previews/`.
- **Godot 4.7.2 Headless Import & Boot (`tools/godot_validate.ps1` & `--headless --quit`):** Exited `0` with `0` Godot errors, verified `92` `.import` sidecars (`0` in `assets/concepts/`), promoted all `92` production rows to `engine-validated` (`92` `engine-validated`, `4` `concept`, `0` `production-ready` remaining), and confirmed clean `--headless --quit` boot (`exit 0`).
- **Sample `.import` Inspection:**
  - `PLR_HERO.png.import` & `TS_CRYPT_STONE.png.import`: `compress/mode=0` (lossless), `mipmaps/generate=false` (paired with `default_texture_filter=0` `Nearest` in `project.godot`).
  - `BGM_TITLE.ogg.import` & `AMB_CRYPT_DRIP.ogg.import`: `importer="oggvorbisstr"`, `loop=true` (via `oggvorbisstr={"loop": true}` in `project.godot`).
  - `SFX_SWORD_SWING.wav.import`: `importer="wav"`, `force/8_bit=false`, `force/mono=false`, `max_rate_hz=44100`, `edit/loop_mode=0`, `compress/mode=2` (Godot 4.7 default QOA).
