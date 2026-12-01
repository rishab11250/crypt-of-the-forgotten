# Animation Specifications — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  
**Cross-Check:** Every row/column grid matches `design/art/art_spec.json` and `design/ENEMY_DESIGN.md` telegraph timings.

---

## Owner Summary

Good 16-bit animation isn't about having dozens of smooth frames—it is about **punchy timing and unmistakable anticipation poses**. When the hero swings a sword, frame 1 pulls back, frame 2 snaps cleanly across the arc, and frame 3 settles. When a monster prepares to strike, its wind-up animation locks into a bright, readable warning pose for roughly half a second so the player has time to react fairly. This document defines the exact row, column, speed (FPS), and looping rules for every animated character, monster, prop, and effect.

---

## 1. Player Character: `PLR_HERO` (`24 × 24 px`, `8 cols × 6 rows` = `192 × 144 px`)

*Note: East-facing animations are drawn cleanly facing **Right (`+X`)** and mirrored horizontally (`flip_h = true`) in-engine for **West (`-X`)**, keeping every directional stance crisp and consistent.*

| Row (`y`) | Animation State | Cols Used | Frame Count | FPS | Loop? | Frame-by-Frame Action Breakdown |
| :---: | :--- | :---: | :---: | :---: | :---: | :--- |
| **Row 0** | **Idle (Down / Up / Side)** | `0..5` *(6–7 unused/pad)* | `2` per dir (`0–1` Down, `2–3` Up, `4–5` Side) | `4 FPS` | Yes | Subtle `1 px` breathing bob + lantern sway at hip; Cols `6–7` hold Charged Spin wind-up flash pose. |
| **Row 1** | **Walk — Down (South)** | `0..5` *(6–7 Dodge Roll Down)* | `6` walk + `2` roll | `10 FPS` | Yes | Crisp 6-frame contact/pass stride (`0–5`); Cols `6–7` tucked forward somersault frames for Dodge Roll. |
| **Row 2** | **Walk — Up (North)** | `0..5` *(6–7 Dodge Roll Up)* | `6` walk + `2` roll | `10 FPS` | Yes | Back-view cloak sway and alternating boot heels (`0–5`); Cols `6–7` upward roll frames. |
| **Row 3** | **Walk — Side (East / flip West)** | `0..5` *(6–7 Dodge Roll Side)* | `6` walk + `2` roll | `10 FPS` | Yes | Profile stride with swinging lantern (`0–5`); Cols `6–7` horizontal dash roll frames. |
| **Row 4** | **Attack — Down & Up** | `0..3` Down, `4..7` Up | `4` each | `14 FPS` | No | `0`: Wind-up pull (`0.07s`); `1`: Wide snap slash; `2`: Follow-through; `3`: Recovery. |
| **Row 5** | **Attack Side / Guard / Hurt & Death** | `0..3` Side Slash, `4` Shield Guard, `5` Hurt, `6..7` Collapse | `8` total | `12 FPS` | No | `0–3`: Side slash (`14 FPS`); `4`: Raised `SHD_IRON_BUCKLER` stance; `5`: Knockback recoil; `6–7`: Kneel & fall (`VFX_DEATH_POOF`). |

*(Total grid used = `8 × 6` = `48` cells; zero empty rows!)*

---

## 2. Standard Enemies (`24 × 24 px`, `6 cols × 4 rows` = `144 × 96 px`)

All four `24 × 24` enemies (`ENM_SKELETON`, `ENM_BONE_ARCHER`, `ENM_WRAITH`, `ENM_GARGOYLE`) share an identical 4-row sheet contract so engine animation state machines stay clean and uniform:

| Enemy ID | Row 0 (`Cols 0..5`): Idle | Row 1 (`Cols 0..5`): Move | Row 2 (`Cols 0..5`): Telegraph & Attack | Row 3 (`Cols 0..5`): Hurt & Defeat |
| :--- | :--- | :--- | :--- | :--- |
| **`ENM_SKELETON`** | `0–3` (`4 FPS`, loop): Jaw rattle & blade sway (`4–5` match `0–1` or Elite glow stance) | `0–5` (`9 FPS`, loop): Brisk marching bone stride | `0–1` (`0.45s` Telegraph): Blade raised overhead + bright `#F2E8D5` eye glints.<br>`2–4` (`14 FPS`): Forward lunge slash.<br>`5`: `0.50s` recovery crouch. | `0–1`: Hit recoil.<br>`2–5` (`10 FPS`, no loop): Bone clatter collapse into pile. |
| **`ENM_BONE_ARCHER`** | `0–3` (`4 FPS`, loop): Scanning stance, bow lowered | `0–5` (`8 FPS`, loop): Sidestep / cautious retreat | `0–2` (`0.65s` Telegraph): Kneels, draws string taut, `#FFF08A` arrowhead glint.<br>`3–4` (`14 FPS`): Release snap.<br>`5`: **Standalone Arrow Projectile sprite** (`8–12 px` bone arrow). | `0–1`: Hit recoil.<br>`2–5` (`10 FPS`, no loop): Cloak/bone collapse. |
| **`ENM_WRAITH`** | `0–5` (`6 FPS`, loop): Hovering `2 px` sine float + billowing violet hem | `0–5` (`8 FPS`, loop): Forward glide tilt + trailing `#A85EE0` wisps | `0–2` (`0.60s` Telegraph): Hood tilts back, gathering swirling amethyst sparks.<br>`3–4` (`12 FPS`): Double-hand cast.<br>`5`: `0.50s` Teleport shimmer dissolve pose. | `0–1`: Phase flicker.<br>`2–5` (`10 FPS`, no loop): Violet ash unraveling. |
| **`ENM_GARGOYLE`** | `0`: **Dormant Stone Statue pose** (invulnerable).<br>`1–3` (`10 FPS`, no loop): Stone-cracking wake-up.<br>`4–5`: Hover idle (`6 FPS`, loop). | `0–5` (`10 FPS`, loop): Heavy leathery stone wingbeats | `0–2` (`0.55s` Telegraph): Wings flare wide + `#EB4B56` crimson eyes ignite.<br>`3–4` (`15 FPS`): Claw swoop dash.<br>`5`: Wall-stun / recovery daze pose (`0.65s`). | `0–1`: Chip/spark recoil.<br>`2–5` (`10 FPS`, no loop): Wing fold & stone shatter. |

---

## 3. Special-Size Enemies & Boss

### `ENM_SLIME_OOZE` (`16 × 16 px`, `6 cols × 3 rows` = `96 × 48 px`)
| Row | Animation State | Cols | FPS | Loop? | Action & Telegraph |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **Row 0** | **Idle / Ooze Slide** | `0..5` | `8 FPS` | Yes | Squishy rhythmic bounce with rising `#6BE063` internal acid bubble. |
| **Row 1** | **Telegraph & Lunge** | `0..5` | `12 FPS` | No | `0–1` (`0.50s` Telegraph): Squashes flat + bright `#6BE063`/`#FFF08A` fizz; `2–4`: Stretched diagonal leap; `5`: Wet landing splat. |
| **Row 2** | **Hurt & Dissolve** | `0..5` | `10 FPS` | No | `0–1`: Hit wobble; `2–5`: Bursting puddle melt. |

### `ENM_WARDEN_KNIGHT` (`32 × 32 px`, `6 cols × 4 rows` = `192 × 128 px`)
| Row | Animation State | Cols | FPS | Loop? | Action & Telegraph |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **Row 0** | **Shield Guard Idle** | `0..5` | `5 FPS` | Yes | `0–3`: Heavy breathing behind raised tower shield (`0` frontal damage stance); `4–5`: Shield block clang spark pose. |
| **Row 1** | **Heavy March** | `0..5` | `8 FPS` | Yes | Armored tread with halberd poised and cape sway. |
| **Row 2** | **Sweep & Slam Attacks** | `0..5` | `12 FPS` | No | `0–1` (`0.55s` Sweep Wind-up): Halberd pulled right with steel glint.<br>`2`: Wide `140°` Halberd Sweep.<br>`3–4` (`0.70s` Slam Wind-up): Shield + halberd raised high.<br>`5`: Oath-Breaker Slam impact (shield dropped for `0.80s` punish). |
| **Row 3** | **Fire Stagger & Defeat** | `0..5` | `9 FPS` | No | `0–1`: `1.0s` Lantern-Flare fire stagger (shield lowered, open back/front); `2–5`: Armored kneel and collapse (`KEY_SILVER_RELIQUARY` drop). |

### `BOSS_FORGOTTEN_KING` (`48 × 48 px`, `8 cols × 5 rows` = `384 × 240 px`)
| Row | Animation State | Cols | FPS | Loop? | Action & Telegraph (Matches `ENEMY_DESIGN.md` Phases 1–3) |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **Row 0** | **Idle / Glide** | `0..7` | `6 FPS` | Yes | `0–5`: Regal floating cape & glowing crown aura; `6–7`: Phase-3 shattered-crown orbiting-ember idle variant. |
| **Row 1** | **Royal Cleave & Double Cleave** | `0..7` | `14 FPS` | No | `0–2` (`0.55s` Telegraph): Golden-blade glint wind-up; `3–4`: Wide `40 px` greatsword cleave; `5–7`: Reverse backhand cleave (Phase 3 Double Cleave). |
| **Row 2** | **Sovereign Lunge & Blink** | `0..7` | `14 FPS` | No | `0–2` (`0.60s` Telegraph): Crouched back-step crouch; `3–5`: `56 px` forward greatsword thrust; `6–7`: Phase-3 Phantom Blink shimmer dissolve/reform. |
| **Row 3** | **Ash Volley, Roar & Crown Slam** | `0..7` | `12 FPS` | No | `0–1`: Phase-transition Roar (`0.80s`, arms wide, crown flare); `2–3`: Staff-sword point firing 3/6 `VFX_DARK_BOLT` orbs; `4–5`: Airborne leap; `6–7`: Crown Slam shockwave impact (`0.85s` punish). |
| **Row 4** | **Exhaustion & Defeat** | `0..7` | `10 FPS` | No | `0–2`: Phase-3 **1.10s exhaustion kneel** (vulnerable punish state); `3–7`: Crown cracks, armor splits into golden ash (`VFX_DEATH_POOF`). |

---

## 4. Animated Props, Traps & VFX Strips

| Asset ID | Frames | FPS | Loop? | Timing & Behavior Notes |
| :--- | :---: | :---: | :---: | :--- |
| `PRP_TORCH_SCONCE` | `4` (`0..3`) | `8 FPS` | Yes | Continuous cozy dungeon flicker. |
| `PRP_BRAZIER` | `1` unlit + `3` lit (`1..3`) | `8 FPS` | Yes (`1..3`) | Frame `0` static unlit; ignites into looping Frames `1–3` on `WPN_CRYPT_LANTERN` Flare. |
| `PRP_SHRINE_HEAL` | `4` (`0..3`) | `6 FPS` | Yes | Gentle emerald/aqua water shimmer. |
| `TRP_FLOOR_SPIKES` | `4` (`0..3`) | Event-driven | No | `0` (`1.5s` safe) -> `1` (`0.5s` warning) -> `2–3` (`1.2s` extended at `8 FPS` glint). |
| `TRP_DART_WALL` | `4` (`0..3`) | Event-driven | No | `0` idle -> `1` (`0.40s` pinhole glow) -> `2` (`0.10s` flash) -> `3` projectile sprite. |
| `TRP_POISON_VENT` | `4` (`0..3`) | Event-driven | Loop `2..3` | `0` (`1.8s` safe) -> `1` (`0.6s` bubble warning) -> `2–3` (`1.5s` toxic cloud at `8 FPS`). |
| `VFX_SLASH_ARC` | `4` (`0..3`) | `18 FPS` | No | Snappy `0.22s` sword swing arc synced to `PLR_HERO` attack frames. |
| `VFX_HIT_SPARK` | `4` (`0..3`) | `20 FPS` | No | Crisp `0.20s` impact burst during `0.04s` hitstop. |
| `VFX_DUST_PUFF` | `4` (`0..3`) | `12 FPS` | No | `0.33s` puff for Dodge Roll start, push-blocks, and `ENM_GARGOYLE` wake. |
| `VFX_TORCH_FLAME` | `6` (`0..5`) | `14 FPS` | No | `0.43s` Lantern Flare radial wave / Ember Bolt burst. |
| `VFX_DARK_BOLT` | `4` (`0..3`) | `12 FPS` | Yes | Spinning violet bolt (`120 px/s`). |
| `VFX_HEAL_GLOW` | `6` (`0..5`) | `10 FPS` | No | `0.60s` rising emerald/ivory shrine & potion aura. |
| `VFX_DEATH_POOF` | `6` (`0..5`) | `12 FPS` | No | `0.50s` ash-and-ember dissipation on enemy/boss death. |
