# Performance Budget — *Crypt of the Forgotten*

**Milestone:** M0 — Technical Research & Verification  
**Owner:** Technical Director  
**Baseline Hardware Measured:** Windows 11 Pro (10.0.26200, 64-bit), 13th Gen Intel Core i7-13620H (10 cores / 16 threads), 15.64 GiB RAM, NVIDIA GeForce RTX 3050 6GB Laptop GPU  

---

## What This Means for the Game (Plain-English Summary)

- **Locked 60 FPS Smoothness:** Every single frame of gameplay has **16.6 milliseconds** to update logic and draw the screen. Because our 2D pixel art uses tiny textures and simple tile layers, the engine uses only a tiny fraction of that budget—leaving huge headroom for weaker PCs.
- **Low Memory Footprint:** The empty engine baseline uses **~202 MB of RAM**. Even with all 3 dungeon tilesets, 20 rooms, hero/enemy animations, and music loaded, total game RAM will stay well under **350 MB**, easily playable on any 4 GB or 8 GB Windows laptop.
- **Fast Load Times:** Rooms are lightweight data maps (`TileMapLayer` grids + small PNG spritesheets), meaning transitioning between rooms or floors will feel instantaneous (< 50 ms).

---

## 1. Measured M0 Runtime Baseline (Real Executed Data)

Measured on **2026-12-01** using the actual exported builds from `exports/`:

| Measurement | Measured Value | Source / Command |
| :--- | :--- | :--- |
| **Headless Boot Check (`boot_check.tscn`)** | Exit code `0`, 0 errors | `Godot_v4.7.2-stable_win64_console.exe --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --quit` |
| **Debug GUI Smoke Run (`--quit-after 3`)** | Exit code `0`, 0 errors | `CryptOfTheForgotten_debug.console.exe --verbose --quit-after 3` |
| **Release GUI Process RAM (Working Set)** | **201.71 MiB** (at 2s idle) | `Start-Process CryptOfTheForgotten_release.exe` (`WorkingSet64`) |
| **Release GUI Process RAM (Private Bytes)** | **229.38 MiB** (at 2s idle) | `Start-Process CryptOfTheForgotten_release.exe` (`PrivateMemorySize64`) |
| **Audio Latency (WASAPI)** | **10 ms** (`48000 Hz`, 480 frames) | Verbose WASAPI driver log from `CryptOfTheForgotten_debug.console.exe` |
| **Active Graphics Pipeline** | `OpenGL API 3.3.0` (`gl_compatibility`) | Verbose GLES3 shader initialization log (14 built-in shaders) |

---

## 2. Target Production Performance Budgets (Milestones 5+)

| Resource / Metric | Hard Budget Ceiling | Target Typical | Notes |
| :--- | :--- | :--- | :--- |
| **Target Frame Rate** | `60 FPS` (16.67 ms/frame) | `60 FPS` (<= 4 ms CPU+GPU) | VSync enabled by default |
| **CPU Frame Time (GDScript + Physics)** | `<= 6.0 ms` | `<= 2.5 ms` | Only active room nodes simulated; inactive rooms unloaded/paused |
| **GPU Frame Time (`320 × 240` viewport)** | `<= 4.0 ms` | `<= 1.5 ms` | Nearest-neighbor 2D quads + 3 `TileMapLayer`s |
| **Active 2D Draw Calls / Frame** | `<= 150` | `40 – 90` | TileMapLayers batch tiles automatically per atlas |
| **Total System RAM (Process Working Set)** | `<= 350 MiB` | `215 – 260 MiB` | Baseline empty runtime = `201.71 MiB` |
| **Uncompressed Texture VRAM Budget** | `<= 16 MiB` | `~2 – 4 MiB` | `320×240` game with 3× `256×256` tilesets + small sprite sheets is tiny |
| **Audio Memory (Decoded WAV + Streamed OGG)** | `<= 32 MiB` | `~8 – 16 MiB` | 18 short mono `.wav` SFX in RAM; 5 BGM + 3 AMB streamed `.ogg` |
| **Room Transition Load Time** | `<= 100 ms` | `<= 25 ms` | Preloaded `TileSet` + lightweight entity instantiation |

---

## 3. Texture & Entity Scaling Rules to Stay Within Budget

1. **Zero Upscaled Textures:** Every sprite and tileset is authored at exact `1×` pixel scale (`16×16`, `24×24`, `32×32`, `48×48` cells; `256×256` atlases). Uncompressed RGBA VRAM for all M4 art combined is ~1–2 MiB.
2. **Single Active Room Simulation:** Only the current room (`R01`–`R20`) keeps active enemy/trap nodes ticking.
3. **No Heavy Shaders or Real-Time Blur:** Screen-space shadows, bloom, and multi-pass post-processing are prohibited; atmospheric lighting uses simple additive/indexed sprites (`VFX_TORCH_FLAME`, `VFX_HEAL_GLOW`).
