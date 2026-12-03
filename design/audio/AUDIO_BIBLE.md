# Audio Bible — *Crypt of the Forgotten*

**Milestone:** M4 — Audio Design & Production  
**Owner:** Audio Designer  
**Audience:** Game Owner & Development Team  

> **Plain-English Summary:** This guide defines how *Crypt of the Forgotten* sounds—from the metallic scrape of a rusty sword and the echo of water dripping in stone halls, to the retro 16-bit dungeon soundtrack. Every sound is 100% original (synthesized mathematically, with zero copyrighted samples) and engineered so gameplay warnings always cut clearly through background music.

---

## 1. Sonic Identity: 16-Bit Dark-Fantasy FM Hybrid

*Crypt of the Forgotten* pairs a **1990s 16-bit console FM synthesizer core** (reminiscent of classic dark-fantasy action-RPGs) with crisp **layered noise percussion and cavern echoes**:

- **Harmonic Palette (Minor & Modal Keys):**
  - Music avoids bright pop chords in favor of **D Minor**, **D Dorian** (ancient, mysterious), **E Phrygian** (tense, submerged), and **C# Minor** (liturgical dread).
  - Lead voices use expressive FM brass/reed tones with subtle vibrato; basslines stay grounded and percussive so they never muddy small speakers.
- **Tactile Combat Foley:**
  - Steel (`SFX_SWORD_SWING`, `SFX_SWORD_HIT`, `SFX_SHIELD_BLOCK`) uses short, crisp metallic partials and sharp transient snaps so every hit feels weighty—matching the game's `0.04s` hitstop freeze.
  - Fire & Magic (`SFX_LANTERN_IGNITE`, `SFX_WRAITH_CAST`) layer warm filtered flame noise or eerie shimmering FM sweeps.
- **100% Original Provenance:**
  - All **26 audio files** (`5` BGM, `3` Ambience, `18` SFX) were synthesized directly from waveform math (`numpy` + `wave`) and mastered with `ffmpeg` (`libvorbis` / PCM). Zero third-party sound packs or copyrighted recordings are used.

---

## 2. Dynamic Mix Hierarchy (Clarity First)

When multiple sounds happen at once—such as a sword clash while poison vents hiss over Floor 3 music—the mix follows a strict **four-tier priority ladder** so critical gameplay cues are never drowned out:

| Priority | Bus / Layer | Target Level | Gameplay Role & Mixing Rule |
| :---: | :--- | :---: | :--- |
| **1 (Highest)** | **Player Feedback & Combat** | `-3.0 dBFS` peak (SFX) | `SFX_PLAYER_HURT`, `SFX_SHIELD_BLOCK`, `SFX_SWORD_HIT`, `SFX_ITEM_PICKUP`, `SFX_PUZZLE_SOLVED`. Must always cut cleanly above music and ambience. |
| **2** | **Enemy Tells & Hazards** | `-3.0 dBFS` peak (SFX) | `SFX_BONE_ARROW`, `SFX_WRAITH_CAST`, `SFX_BOSS_ROAR`, `SFX_TRAP_TRIGGER`. Gives the player immediate audio warning to dodge or raise `SHD_IRON_BUCKLER`. |
| **3** | **Environmental Ambience (`AMB_*`)** | `-14.0 LUFS` source (attenuated `-10` to `-14 dB` in-engine bus) | `AMB_CRYPT_DRIP`, `AMB_WIND_HOLLOW`, `AMB_SANCTUM_HUM`. Provides spatial atmosphere beneath music without masking footsteps or arrows. |
| **4 (Lowest)** | **Background Music (`BGM_*`)** | `-14.0 LUFS` source (attenuated `-6` to `-8 dB` in-engine bus; ducks `-3 dB` on boss roar / tablet read) | `BGM_TITLE`, `BGM_FLOOR1_VESTIBULE`, `BGM_FLOOR2_RELIQUARY`, `BGM_FLOOR3_SANCTUM`, `BGM_BOSS_KING`. Drives emotional pacing while leaving midrange space for combat SFX. |

> **Why Master BGM/AMB at `-14 LUFS`?** Mastering all `.ogg` loops to a consistent `-14.0 LUFS` loudness (with a `-1.5 dBFS` true-peak ceiling) guarantees every floor track plays at the same perceived volume with zero distortion, making Godot bus faders simple and predictable in Milestone 5+.

---

## 3. Technical Format & Godot 4.7.2 Import Rules

Aligned with `technical/ASSET_PIPELINE.md` and `production/DECISIONS.md`:

- **Sound Effects (`assets/audio/sfx/*.wav` — 18 files):**
  - Format: **WAV, 16-bit signed PCM (`sampwidth=2`)**, **`44,100 Hz`**, **Mono (`1` channel)**.
  - Mastering: Peak normalized to **`-3.0 dBFS`**, zero DC offset, trimmed leading/trailing silence (`2 ms` micro-fades to eliminate edge clicks), duration `>= 0.03s`.
  - Why Mono? Mono SFX stay centered and punchy in 2D space and support clean positional panning in Godot `AudioStreamPlayer2D`.
- **Music & Ambience (`assets/audio/bgm/*.ogg`, `assets/audio/ambience/*.ogg` — 8 files):**
  - Format: **Ogg Vorbis (`libvorbis`)**, **`44,100 Hz`**, **Stereo (`2` channels)**.
  - Mastering: **`-14.0 LUFS`** integrated loudness target, **`<= -1.5 dBFS`** peak ceiling, duration **`>= 10.0s`**.
  - Godot Import Lock: `project.godot` sets `[importer_defaults] oggvorbisstr = { "loop": true }` so all `.ogg` assets loop automatically on import.

---

## 4. Seamless Looping Architecture

Game loops break immersion if the player hears a click, volume dip, or tempo hiccup when the track restarts. Every `BGM_*` and `AMB_*` file uses **circular phase-aligned synthesis**:

1. **Exact Bar-Aligned Lengths:**
   - `BGM_TITLE` (`16.00s`): 6 bars at `90 BPM` (4/4).
   - `BGM_FLOOR1_VESTIBULE`, `BGM_FLOOR2_RELIQUARY`, `BGM_FLOOR3_SANCTUM` (`16.00s` each): 8 bars at `120 BPM` (4/4).
   - `BGM_BOSS_KING` (`16.00s`): 10 bars at `150 BPM` (4/4).
   - `AMB_CRYPT_DRIP`, `AMB_WIND_HOLLOW`, `AMB_SANCTUM_HUM` (`12.00s` each): periodic spectral noise and exact integer-cycle harmonic oscillators.
2. **Wrapped Reverb & Note Tails:** Delay echoes and note releases at the end of the loop wrap modulo `duration` back to `0.00s`, ensuring sample `0` connects smoothly to the final sample without fade-in dips or boundary pops.
3. **Uniform Linear Mastering:** Loudness normalization applies a single constant gain factor across the entire loop so start and end amplitudes remain matched.

---

## 5. Floor-by-Floor Audio Direction Map

| Context / Rooms | Music Track (`BGM_*`) | Layered Ambience (`AMB_*`) | Emotional & Gameplay Intent |
| :--- | :--- | :--- | :--- |
| **Title Screen** | `BGM_TITLE` | *(Optional subtle `AMB_WIND_HOLLOW`)* | Solemn D-minor organ & harpsichord establishing ancient tragedy. |
| **Floor 1: Sunken Vestibule** (`R01`–`R07`) | `BGM_FLOOR1_VESTIBULE` | `AMB_WIND_HOLLOW` | Cautious D-Dorian pulse with plucked lute arpeggios; room to hear `ENM_SKELETON` lunges and `TRP_FLOOR_SPIKES`. |
| **Floor 2: Flooded Reliquary** (`R08`–`R14`) | `BGM_FLOOR2_RELIQUARY` | `AMB_CRYPT_DRIP` | E-Phrygian echoing bell/choir motif paired with cavern water drips; highlights `ENM_SLIME_OOZE`, `TRP_DART_WALL`, and `ENM_WARDEN_KNIGHT`. |
| **Floor 3: Forgotten Sanctum** (`R15`–`R19`) | `BGM_FLOOR3_SANCTUM` | `AMB_SANCTUM_HUM` | C#-minor liturgical organ & dark choir over a deep marble resonance drone; builds dread ahead of `R20`. |
| **Boss Arena (`R20`)** | `BGM_BOSS_KING` | `AMB_SANCTUM_HUM` *(ducked during combat)* | Driving `150 BPM` D-harmonic-minor boss theme; drops briefly or ducks under `SFX_BOSS_ROAR` on Phase 2 and Phase 3 transitions. |

---

## 6. Milestone 5+ Godot Bus Implementation Blueprint *(Design Reference Only)*

*(No gameplay/audio-manager scripts are created in Pre-Production M0–M4.)* In Milestone 5, Godot's `default_bus_layout.tres` will route audio cleanly through:
- `Master` (Limiter `-1.0 dBFS`)
  - `BGM` (Crossfade between `BGM_*` streams on floor change; `-6 dB` trim)
  - `Ambience` (Continuous `AMB_*` stream per floor; `-12 dB` trim)
  - `SFX` (`0 dB` unity; sub-routed for UI vs combat `AudioStreamPlayer2D` cues)
