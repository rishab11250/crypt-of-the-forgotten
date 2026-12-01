# Sound Inventory & Technical Measurements — *Crypt of the Forgotten*

**Milestone:** M4 — Audio Design & Production  
**Owner:** Audio Designer  
**Canonical Scope:** **26 Audio Assets** (`5` BGM `.ogg` + `3` Ambience `.ogg` + `18` SFX `.wav`)  
**Verification Method:** Directly measured via Python `wave` / `numpy` (`.wav`) and `ffprobe` / `ffmpeg -af ebur128=peak=true` (`.ogg`) on `2026-12-01`.

> **Plain-English Summary:** Every sound and music file listed below exists on disk, is 100% original synthesized audio, and meets all technical rules (`44,100 Hz`, `-3.0 dBFS` mono WAVs for crisp SFX; `-14.0 LUFS` stereo OGG loops for seamless music and ambience).

---

## 1. Summary Totals

| Category | Count | Folder | Format & Specs | Status |
| :--- | :---: | :--- | :--- | :--- |
| **Background Music (`BGM_*`)** | `5` | `assets/audio/bgm/` | Ogg Vorbis (`.ogg`), `44,100 Hz`, Stereo (`2` ch), `16.000s` seamless loop, `-14.0` to `-13.9 LUFS` | `production-ready` *(pending TD Godot import)* |
| **Ambience Loops (`AMB_*`)** | `3` | `assets/audio/ambience/` | Ogg Vorbis (`.ogg`), `44,100 Hz`, Stereo (`2` ch), `12.000s` seamless loop, `-14.1` to `-13.9 LUFS` | `production-ready` *(pending TD Godot import)* |
| **Sound Effects (`SFX_*`)** | `18` | `assets/audio/sfx/` | WAV 16-bit PCM (`.wav`), `44,100 Hz`, Mono (`1` ch), `-3.00 dBFS` peak, `0.000000` DC offset | `production-ready` *(pending TD Godot import)* |
| **Total Canonical Audio** | **`26`** | `assets/audio/` | **26 / 26 Verified** | **Ready for `ASSET_MANIFEST.md` & `godot_validate.ps1`** |

---

## 2. Background Music (`BGM_*` — 5 Tracks)

All BGM tracks loop seamlessly (`loop = true` via `project.godot`) and target `-14.0 LUFS` integrated loudness with `<= -1.5 dBFS` true-peak headroom.

| Canonical ID | File Path | Format | Sample Rate / Ch | Measured Duration | Integrated LUFS / True Peak | Size (Bytes) | Gameplay Context & Trigger |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **`BGM_TITLE`** | `assets/audio/bgm/BGM_TITLE.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `16.000s` | `-14.00 LUFS` / `-4.50 dBFS` | `301,508` | Title screen & Warden's Appraisal victory screen (`90 BPM`, D Minor organ & harp). |
| **`BGM_FLOOR1_VESTIBULE`** | `assets/audio/bgm/BGM_FLOOR1_VESTIBULE.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `16.000s` | `-13.90 LUFS` / `-2.10 dBFS` | `304,044` | Floor 1 — *The Sunken Vestibule* (`R01`–`R07`; `120 BPM`, D Dorian cautious crypt exploration). |
| **`BGM_FLOOR2_RELIQUARY`** | `assets/audio/bgm/BGM_FLOOR2_RELIQUARY.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `16.000s` | `-14.00 LUFS` / `-3.70 dBFS` | `224,743` | Floor 2 — *The Flooded Reliquary* (`R08`–`R14`; `120 BPM`, E Phrygian echoing cistern motif). |
| **`BGM_FLOOR3_SANCTUM`** | `assets/audio/bgm/BGM_FLOOR3_SANCTUM.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `16.000s` | `-14.00 LUFS` / `-4.90 dBFS` | `307,975` | Floor 3 — *The Forgotten Sanctum* (`R15`–`R19`; `120 BPM`, C# Minor solemn organ & choir). |
| **`BGM_BOSS_KING`** | `assets/audio/bgm/BGM_BOSS_KING.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `16.000s` | `-13.90 LUFS` / `-3.60 dBFS` | `317,686` | `R20` *The Forgotten King's Sanctum* — active 3-phase battle vs `BOSS_FORGOTTEN_KING` (`150 BPM`, D Harmonic Minor). |

---

## 3. Environmental Ambience Loops (`AMB_*` — 3 Loops)

All ambience loops use periodic spectral synthesis and integer-cycle modulation for click-free infinite playback beneath BGM.

| Canonical ID | File Path | Format | Sample Rate / Ch | Measured Duration | Integrated LUFS / True Peak | Size (Bytes) | Gameplay Context & Trigger |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **`AMB_CRYPT_DRIP`** | `assets/audio/ambience/AMB_CRYPT_DRIP.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `12.000s` | `-14.10 LUFS` / `-1.70 dBFS` | `111,759` | Floor 2 (`R08`–`R14`) & damp alcoves (`R03`, `R13`); echoing water droplets over cavern air bed. |
| **`AMB_WIND_HOLLOW`** | `assets/audio/ambience/AMB_WIND_HOLLOW.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `12.000s` | `-14.00 LUFS` / `-1.90 dBFS` | `127,917` | Floor 1 (`R01`–`R07`) & Title background; low modulating stone-corridor draft gusts. |
| **`AMB_SANCTUM_HUM`** | `assets/audio/ambience/AMB_SANCTUM_HUM.ogg` | Ogg Vorbis | `44,100 Hz` / Stereo (`2`) | `12.000s` | `-13.90 LUFS` / `-4.80 dBFS` | `90,891` | Floor 3 (`R15`–`R20`); deep resonant marble chamber drone (`~69.3 Hz` C#2 harmonic bed). |

---

## 4. Sound Effects (`SFX_*` — 18 Cues)

All SFX files are 16-bit PCM mono `.wav` at `44,100 Hz`, normalized to `-3.00 dBFS` peak, `0.000000` DC offset, and trimmed of leading/trailing silence (`>= 0.03s`).

| Canonical ID | File Path | Format | Sample Rate / Ch | Measured Duration | Peak / RMS (dBFS) | Size (Bytes) | Gameplay Trigger |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **`SFX_PLAYER_STEP`** | `assets/audio/sfx/SFX_PLAYER_STEP.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.110s` | `-3.00` / `-17.52` | `9,746` | `PLR_HERO` footstep cycle on stone/marble; also plays softly during `PRP_PUSH_BLOCK` slide (`R04`). |
| **`SFX_SWORD_SWING`** | `assets/audio/sfx/SFX_SWORD_SWING.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.190s` | `-3.00` / `-16.37` | `16,802` | `PLR_HERO` normal slash (`WPN_RUSTED_BLADE` / `WPN_RUNED_LONGSWORD`) or Charged Spin release. |
| **`SFX_SWORD_HIT`** | `assets/audio/sfx/SFX_SWORD_HIT.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.220s` | `-3.00` / `-20.34` | `19,448` | Player blade connects with enemy, `PRP_CRATE`, `PRP_URN`, or cracked `DOR_SECRET_WALL` (paired with `0.04s` hitstop & `VFX_HIT_SPARK`). |
| **`SFX_PLAYER_HURT`** | `assets/audio/sfx/SFX_PLAYER_HURT.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.280s` | `-3.00` / `-17.11` | `24,740` | `PLR_HERO` takes damage from enemy attack, projectile, trap, or poison tick. |
| **`SFX_SHIELD_BLOCK`** | `assets/audio/sfx/SFX_SHIELD_BLOCK.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.360s` | `-3.00` / `-20.16` | `31,796` | `SHD_IRON_BUCKLER` blocks/parries attack or dart; also plays when frontal strike clangs off `ENM_WARDEN_KNIGHT`'s tower shield (`R12`). |
| **`SFX_LANTERN_IGNITE`** | `assets/audio/sfx/SFX_LANTERN_IGNITE.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.460s` | `-3.00` / `-19.86` | `40,616` | `WPN_CRYPT_LANTERN` Flare (`15 MP`), `REL_EMBER_RING` Ember Bolt ignition, or lighting `PRP_BRAZIER` / `PRP_TORCH_SCONCE` (`R10`). |
| **`SFX_ENEMY_HIT`** | `assets/audio/sfx/SFX_ENEMY_HIT.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.170s` | `-3.00` / `-17.59` | `15,038` | Non-lethal hit reaction on `ENM_*` or `BOSS_FORGOTTEN_KING` (distinct crisp bone/stone/armor impact feedback). |
| **`SFX_ENEMY_DIE`** | `assets/audio/sfx/SFX_ENEMY_DIE.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.480s` | `-3.00` / `-18.03` | `42,380` | Any `ENM_*` reaches `0 HP` and dissolves into `VFX_DEATH_POOF`. |
| **`SFX_BONE_ARROW`** | `assets/audio/sfx/SFX_BONE_ARROW.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.240s` | `-3.00` / `-21.10` | `21,212` | `ENM_BONE_ARCHER` releases arrow (`R05`, `R09`) after `0.65s` bow-glint telegraph. |
| **`SFX_WRAITH_CAST`** | `assets/audio/sfx/SFX_WRAITH_CAST.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.520s` | `-3.00` / `-12.25` | `45,908` | `ENM_WRAITH` (`R15`, `R17`) fires `VFX_DARK_BOLT` or `BOSS_FORGOTTEN_KING` casts Ash Volley / Crown Burst (`R20`). |
| **`SFX_BOSS_ROAR`** | `assets/audio/sfx/SFX_BOSS_ROAR.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.950s` | `-3.00` / `-17.06` | `83,834` | `BOSS_FORGOTTEN_KING` arena intro (`R20`), Phase 2 (`40 HP`) ignition roar, and Phase 3 (`20 HP`) crown-shatter roar. |
| **`SFX_DOOR_OPEN`** | `assets/audio/sfx/SFX_DOOR_OPEN.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.450s` | `-3.00` / `-17.32` | `39,734` | Opening `DOR_WOOD_OPEN`, unlocking `DOR_IRON_LOCKED` / `DOR_SILVER_LOCKED` / `DOR_SEAL_GATE` / `DOR_BOSS_GATE`, or `DOR_PUZZLE_GATE` sliding open. |
| **`SFX_DOOR_LOCKED`** | `assets/audio/sfx/SFX_DOOR_LOCKED.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.280s` | `-3.00` / `-17.59` | `24,740` | Interacting with a locked gate (`DOR_IRON_LOCKED`, `DOR_SILVER_LOCKED`, `DOR_SEAL_GATE`, `DOR_BOSS_GATE`) without its required `KEY_*`. |
| **`SFX_CHEST_OPEN`** | `assets/audio/sfx/SFX_CHEST_OPEN.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.550s` | `-3.00` / `-13.15` | `48,554` | Opening `PRP_CHEST_WOOD` or `PRP_CHEST_ORNATE` across any room. |
| **`SFX_ITEM_PICKUP`** | `assets/audio/sfx/SFX_ITEM_PICKUP.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.420s` | `-3.00` / `-10.98` | `37,088` | Collecting `WPN_*`, `ARM_*`, `SHD_*`, `KEY_*`, `REL_*`, or `CON_*` consumables/shards/coins. |
| **`SFX_PUZZLE_SOLVED`** | `assets/audio/sfx/SFX_PUZZLE_SOLVED.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.850s` | `-3.00` / `-14.32` | `75,014` | Solving `R04` Bone-Gate plates, `R10` 4-Brazier sequence, `R16` 3-Rune Pillar alignment, or shattering `DOR_SECRET_WALL` (`R09`->`R13`, `R18`->`R19`). |
| **`SFX_TRAP_TRIGGER`** | `assets/audio/sfx/SFX_TRAP_TRIGGER.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.250s` | `-3.00` / `-22.12` | `22,094` | `TRP_FLOOR_SPIKES` extension (`R05`), `TRP_DART_WALL` firing (`R09`), or `TRP_POISON_VENT` burst (`R17`). |
| **`SFX_UI_SELECT`** | `assets/audio/sfx/SFX_UI_SELECT.wav` | WAV 16-bit PCM | `44,100 Hz` / Mono (`1`) | `0.090s` | `-3.00` / `-11.98` | `7,982` | Title menu navigation, Inventory/Map (`Tab`/`Esc`) confirm, `PRP_SHRINE_HEAL` Basin choice, and `PRP_LORE_TABLET` advance. |
