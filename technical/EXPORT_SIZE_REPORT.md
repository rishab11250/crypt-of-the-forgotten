# Export Size & Runtime Verification Report — *Crypt of the Forgotten*

**Milestone:** M0 — Technical Research & Verification  
**Measured Timestamp:** `2026-12-01T17:37:59+05:30` (`2026-12-01T12:07:59Z`)  
**Engine:** `Godot Engine v4.7.2.stable.official.ed1daf0bf`  
**Export Templates:** `C:\Users\ADMIN\AppData\Roaming\Godot\export_templates\4.7.2.stable\` (`version.txt` = `4.7.2.stable`)  

---

## What This Means for the Game (Plain-English Summary)

- **Baseline Windows Download Size is ~104 MB:** An empty Godot 4.7.2 Windows game executable (`CryptOfTheForgotten_release.exe`) is **104.21 MiB** (`109,268,480 bytes`), and the empty game-data pack (`CryptOfTheForgotten_release.pck`) is just **2.25 KiB** (`2,304 bytes`).
- **Assets Will Add Only ~15–35 MB:** Pixel-art PNGs are very small, and compressed `.ogg` music + `.wav` sound effects typically add 15–35 MB total—so the finished game will comfortably fit in a **~120–145 MB** single folder or ZIP download.
- **Verified Working Windows Exe:** We did not guess these numbers—we actually exported both Release and Debug `.exe` + `.pck` builds and launched them on Windows 11 to prove they boot cleanly without crashing.

---

## 1. Test Environment

- **OS:** Microsoft Windows 11 Pro (`10.0.26200`, 64-bit)
- **CPU:** 13th Gen Intel(R) Core(TM) i7-13620H (10 cores, 16 logical processors)
- **System RAM:** 15.64 GiB
- **GPU:** NVIDIA GeForce RTX 3050 6GB Laptop GPU (`OpenGL API 3.3.0 NVIDIA 610.62`)
- **Python / Media Tooling:** Python `3.14.4`, Pillow `12.2.0`, NumPy `2.4.6`, FFmpeg `9.0.2-full_build`

---

## 2. Export Configuration (`export_presets.cfg`)

- **Preset 0 (`Windows Desktop Release`):** `x86_64`, `embed_pck=false`, `debug/export_console_wrapper=0`, `s3tc_bptc=true`, `etc2_astc=false`
- **Preset 1 (`Windows Desktop Debug`):** `x86_64`, `embed_pck=false`, `debug/export_console_wrapper=1`, `s3tc_bptc=true`, `etc2_astc=false`

*(Note: `embed_pck=false` was deliberately configured so the Godot engine executable and game `.pck` data pack can be measured separately and transparently on disk.)*

---

## 3. Verbatim Export Commands & Measured File Sizes

### Commands Executed
```powershell
& "C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --import --quit
# EXIT_IMPORT=0

& "C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --quit
# EXIT_BOOT=0

& "C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --export-release "Windows Desktop Release" "D:\Rishab\CRYPT OF THE FORGOTTEN\exports\CryptOfTheForgotten_release.exe"
# EXIT_REL=0

& "C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\Rishab\CRYPT OF THE FORGOTTEN" --export-debug "Windows Desktop Debug" "D:\Rishab\CRYPT OF THE FORGOTTEN\exports\CryptOfTheForgotten_debug.exe"
# EXIT_DBG=0
```

### Measured Disk Sizes (`D:\Rishab\CRYPT OF THE FORGOTTEN\exports\`)

| File Name | Exact Bytes | Size (MiB) | Purpose |
| :--- | ---: | ---: | :--- |
| `CryptOfTheForgotten_release.exe` | `109,268,480` | `104.2065 MiB` | Windows x64 Release engine runtime |
| `CryptOfTheForgotten_release.pck` | `2,304` | `0.0022 MiB` | Empty project + `boot_check.tscn` pack |
| `CryptOfTheForgotten_debug.exe` | `103,176,704` | `98.3970 MiB` | Windows x64 Debug engine runtime |
| `CryptOfTheForgotten_debug.console.exe` | `188,928` | `0.1802 MiB` | Debug stdout console wrapper |
| `CryptOfTheForgotten_debug.pck` | `2,304` | `0.0022 MiB` | Empty project + `boot_check.tscn` pack (Debug) |

**Release Total (`.exe` + `.pck`):** `109,270,784` bytes (**104.2087 MiB**)  
**Debug Total (`.exe` + `.console.exe` + `.pck`):** `103,367,936` bytes (**98.5794 MiB**)

---

## 4. Runtime Launch & Smoke Test Logs

1. **Exported Debug GUI Run (`--verbose --quit-after 3`):**
   - Command: `& "D:\Rishab\CRYPT OF THE FORGOTTEN\exports\CryptOfTheForgotten_debug.console.exe" --verbose --quit-after 3`
   - Exit Code: `0`
   - Key Verified Output:
     - `OpenGL API 3.3.0 NVIDIA 610.62 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3050 6GB Laptop GPU`
     - `WASAPI: Activated output_device using IAudioClient3 interface ... mix_rate = 48000 ... calculated latency: 10ms`
     - `Completed load for: 'res://scenes/boot_check.tscn' remapped 'res://.godot/exported/133200997/export-9126a54b705199fbb66ab1d355db8519-boot_check.scn'`
2. **Exported Release GUI Process Smoke Test:**
   - Command: `Start-Process CryptOfTheForgotten_release.exe` (2-second run check before clean termination)
   - Result: `RUNNING_PID=1636 WS_MB=201.71 PM_MB=229.38` (no early crash, clean window creation)
3. **Renderer Comparison (`--rendering-method forward_plus --verbose --quit-after 3`):**
   - Exit Code: `0`, initialized `Vulkan 1.4.341 - Forward+`, emitted Vulkan registry loader warning (`windows_read_data_files_in_registry`). Confirms `gl_compatibility` is cleaner and leaner for this 2D project.
