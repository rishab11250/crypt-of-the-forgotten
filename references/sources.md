# Technical & Engine References — *Crypt of the Forgotten*

**Owner:** Technical Director  
**Scope:** Verified Godot 4.7.2 documentation, CLI verification, and local toolchain sources used in Milestone 0 (and subsequent M2/M4 tool pipelines).

---

## 1. Godot Engine `4.7.2.stable` Official Documentation & Architecture

1. **Godot Engine `4.7.2.stable` Local Binary & CLI Reference**
   - Binary: `C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
   - Verified `--version` output: `4.7.2.stable.official.ed1daf0bf`
   - Verified `--help` flags used: `--headless`, `--path <directory>`, `--import`, `--quit`, `--quit-after <int>`, `--export-release <preset> <path>`, `--export-debug <preset> <path>`, `--rendering-method <renderer>`, `--verbose`.
2. **Godot Export Templates `4.7.2.stable`**
   - Directory: `C:\Users\ADMIN\AppData\Roaming\Godot\export_templates\4.7.2.stable\`
   - Verified `version.txt` (`4.7.2.stable`), `windows_release_x86_64.exe` (`109,268,480` bytes), `windows_debug_x86_64.exe` (`103,176,704` bytes), `windows_debug_x86_64_console.exe` (`188,928` bytes).
3. **`TileMapLayer` vs Legacy `TileMap` (Godot 4.3+ / 4.7)**
   - Official Docs (`docs.godotengine.org`): `TileMapLayer` class & 2D tilemaps guide — establishes `TileMapLayer` as the modern per-layer `Node2D` replacement for monolithic `TileMap`, sharing a `TileSet` resource across independent layers for Z-sorting and draw-call efficiency.
4. **Rendering Methods (`gl_compatibility` vs `forward_plus`)**
   - Official Docs (`docs.godotengine.org`): Rendering methods overview — Compatibility (`gl_compatibility`) targets OpenGL 3.3 / ES 3.0 for broad hardware compatibility and low overhead on 2D games; Forward+ targets Vulkan/D3D12 for high-end 3D features. Verified locally on RTX 3050 via `--verbose --quit-after 3`.
5. **Multiple Resolutions, Integer Scaling & Pixel Crispness**
   - Official Docs (`docs.godotengine.org`): Multiple resolutions & CanvasItem texture filtering — recommends `stretch/mode = "viewport"`, `stretch/aspect = "keep"`, `stretch/scale_mode = "integer"`, `default_texture_filter = 0` (`Nearest`), and `snap_2d_transforms_to_pixel` / `snap_2d_vertices_to_pixel` to eliminate sub-pixel shimmering on 2D pixel art.
6. **Audio Import (`ResourceImporterOggVorbis` & `ResourceImporterWAV`)**
   - Official Docs (`docs.godotengine.org`): Importing audio samples — recommends 16-bit PCM `.wav` for short, low-latency sound effects and `.ogg` (`AudioStreamOggVorbis`, `loop = true`) for streaming background music and ambient loops.

---

## 2. Local Validation & Build Toolchain (Verified Installed)

- **Python `3.14.4`** (`py`): Standard library `json`, `wave`, `collections.deque`, `argparse` for level graph validation and WAV header inspection.
- **Pillow `12.2.0`** (`PIL`): Image mode, pixel alpha, 32-color palette validation, dungeon preview rendering (`render_map_preview.py`), and contact-sheet generation (`validate_assets.py`).
- **NumPy `2.4.6`** (`numpy`): Available for audio/image array verification in M4.
- **FFmpeg / FFprobe `9.0.2-full_build` (`gyan.dev`)**: `.ogg` Vorbis stream codec, sample rate (`44100 Hz`), channel count (`2`), and duration (`>= 10.0s`) verification.
- **Git**: Repository version control and milestone tag checkpoints (`M0-tech-verified` through `M4-preproduction-complete`).
