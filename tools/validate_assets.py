#!/usr/bin/env python3
"""
Crypt of the Forgotten — Asset Spec, Audio & Manifest Validator (M0/M4)
Validates assets/ against design/art/art_spec.json and production/ASSET_MANIFEST.md,
checks WAV/OGG specs, and builds production/CONTACT_SHEET.png + production/previews/*.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import shutil
import subprocess
import sys
import wave
from pathlib import Path

from PIL import Image, ImageDraw

IGNORED_SUFFIXES = {".import", ".md", ".txt", ".gdignore"}


def parse_hex_rgb(hex_str: str) -> tuple[int, int, int]:
    h = hex_str.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def parse_manifest_rows(manifest_path: Path) -> dict[str, dict]:
    """Parses markdown table rows in production/ASSET_MANIFEST.md keyed by normalized relative path."""
    rows: dict[str, dict] = {}
    if not manifest_path.exists():
        return rows
    for line in manifest_path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line.startswith("|") or line.startswith("| ---") or line.startswith("| :---"):
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        if len(cells) < 3:
            continue
        # Find the cell containing an assets/ path
        asset_path = None
        for cell in cells:
            cleaned = cell.strip("`").replace("\\", "/")
            if cleaned.startswith("assets/"):
                asset_path = cleaned
                break
        if not asset_path:
            continue
        status_match = re.search(r"\b(concept|production-ready|engine-validated|wip|placeholder)\b", line, re.IGNORECASE)
        status = status_match.group(1).lower() if status_match else "unknown"
        rows[asset_path] = {"status": status, "raw": line, "cells": cells}
    return rows


def check_wav(path: Path) -> list[str]:
    errs: list[str] = []
    try:
        with wave.open(str(path), "rb") as wf:
            ch = wf.getnchannels()
            sw = wf.getsampwidth()
            sr = wf.getframerate()
            frames = wf.getnframes()
            dur = frames / float(sr) if sr else 0.0
            if sw != 2:
                errs.append(f"{path}: WAV sample width is {sw*8}-bit (expected 16-bit).")
            if sr != 44100:
                errs.append(f"{path}: WAV sample rate is {sr} Hz (expected 44100 Hz).")
            if ch not in (1, 2):
                errs.append(f"{path}: WAV channels={ch} invalid.")
            if dur < 0.03:
                errs.append(f"{path}: WAV duration {dur:.3f}s < 0.03s.")
            raw = wf.readframes(frames)
            if not any(raw):
                errs.append(f"{path}: WAV is completely silent.")
    except Exception as exc:
        errs.append(f"{path}: WAV read failed: {exc}")
    return errs


def check_ogg(path: Path) -> list[str]:
    errs: list[str] = []
    ffprobe = shutil.which("ffprobe")
    if not ffprobe:
        errs.append("ffprobe not found on PATH to validate .ogg audio.")
        return errs
    proc = subprocess.run(
        [ffprobe, "-v", "error", "-show_entries", "stream=codec_name,sample_rate,channels:format=duration", "-of", "json", str(path)],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        errs.append(f"{path}: ffprobe error: {proc.stderr.strip()}")
        return errs
    info = json.loads(proc.stdout)
    streams = info.get("streams", [])
    fmt = info.get("format", {})
    if not streams:
        errs.append(f"{path}: no audio stream found.")
        return errs
    st = streams[0]
    sr = int(st.get("sample_rate", 0))
    ch = int(st.get("channels", 0))
    dur = float(fmt.get("duration", 0.0))
    if sr != 44100:
        errs.append(f"{path}: OGG sample rate is {sr} Hz (expected 44100 Hz).")
    if ch != 2:
        errs.append(f"{path}: OGG channels={ch} (expected 2 stereo).")
    if dur < 10.0:
        errs.append(f"{path}: OGG duration {dur:.2f}s < 10.0s loop minimum.")
    return errs


def build_contact_sheet(png_entries: list[tuple[str, Path]], previews_dir: Path, sheet_path: Path) -> None:
    previews_dir.mkdir(parents=True, exist_ok=True)
    by_cat: dict[str, list[tuple[str, Path]]] = {}
    for rel, path in png_entries:
        parts = rel.split("/")
        cat = parts[1] if len(parts) > 2 else "misc"
        by_cat.setdefault(cat, []).append((rel, path))

    thumbs: list[tuple[str, Image.Image]] = []
    for cat, items in sorted(by_cat.items()):
        cat_imgs: list[tuple[str, Image.Image]] = []
        for rel, p in sorted(items):
            im = Image.open(p).convert("RGBA")
            scale = 2 if im.width <= 96 and im.height <= 96 else 1
            if scale > 1:
                im = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
            cat_imgs.append((Path(rel).stem, im))
            thumbs.append((rel, im))

        # Per-category preview strip
        cols = min(4, max(1, len(cat_imgs)))
        cell_w = max(140, max(im.width for _, im in cat_imgs) + 24)
        cell_h = max(im.height for _, im in cat_imgs) + 32
        rows = math.ceil(len(cat_imgs) / cols)
        strip = Image.new("RGBA", (cols * cell_w + 16, rows * cell_h + 16), (22, 20, 30, 255))
        draw = ImageDraw.Draw(strip)
        for idx, (label, im) in enumerate(cat_imgs):
            cx = 8 + (idx % cols) * cell_w
            cy = 8 + (idx // cols) * cell_h
            strip.paste(im, (cx + 4, cy + 4), im)
            draw.text((cx + 4, cy + cell_h - 22), label[:26], fill=(230, 224, 210, 255))
        strip.save(previews_dir / f"preview_{cat}.png")

    if not thumbs:
        return

    cols = 4
    tile_w = 240
    tile_h = 180
    rows = math.ceil(len(thumbs) / cols)
    sheet = Image.new("RGBA", (cols * tile_w + 24, rows * tile_h + 48), (18, 16, 24, 255))
    draw = ImageDraw.Draw(sheet)
    draw.text((16, 12), f"Crypt of the Forgotten — Production Asset Contact Sheet ({len(thumbs)} PNGs)", fill=(240, 224, 185, 255))
    for idx, (rel, im) in enumerate(thumbs):
        x = 12 + (idx % cols) * tile_w
        y = 40 + (idx // cols) * tile_h
        draw.rectangle([x, y, x + tile_w - 8, y + tile_h - 8], fill=(28, 26, 36, 255), outline=(70, 66, 90, 255))
        fitted = im.copy()
        fitted.thumbnail((tile_w - 20, tile_h - 36), Image.NEAREST)
        sheet.paste(fitted, (x + 8, y + 6), fitted)
        draw.text((x + 8, y + tile_h - 26), Path(rel).name[:30], fill=(210, 215, 225, 255))
    sheet_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(sheet_path)


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate assets/, art_spec.json, and ASSET_MANIFEST.md.")
    parser.add_argument("--assets-dir", type=Path, default=Path("assets"))
    parser.add_argument("--art-spec", type=Path, default=Path("design/art/art_spec.json"))
    parser.add_argument("--manifest", type=Path, default=Path("production/ASSET_MANIFEST.md"))
    parser.add_argument("--contact-sheet", type=Path, default=Path("production/CONTACT_SHEET.png"))
    parser.add_argument("--previews-dir", type=Path, default=Path("production/previews"))
    args = parser.parse_args()

    errors: list[str] = []
    if not args.assets_dir.exists():
        print(f"[ERROR] Assets directory not found: {args.assets_dir}", file=sys.stderr)
        return 1
    if not args.art_spec.exists():
        print(f"[ERROR] art_spec.json not found: {args.art_spec}", file=sys.stderr)
        return 1
    if not args.manifest.exists():
        print(f"[ERROR] ASSET_MANIFEST.md not found: {args.manifest}", file=sys.stderr)
        return 1

    art_spec = json.loads(args.art_spec.read_text(encoding="utf-8"))
    palette_hex = art_spec.get("palette", [])
    palette_rgb = {parse_hex_rgb(h) for h in palette_hex}
    if len(palette_rgb) != 32:
        errors.append(f"art_spec.json palette must have exactly 32 unique colors (found {len(palette_rgb)}).")

    specs_by_id = art_spec.get("assets", {})
    manifest_rows = parse_manifest_rows(args.manifest)

    production_pngs: list[tuple[str, Path]] = []
    concept_count = 0
    prod_count = 0

    for file_path in sorted(args.assets_dir.rglob("*")):
        if not file_path.is_file():
            continue
        if file_path.name == ".gdignore" or file_path.suffix.lower() in IGNORED_SUFFIXES:
            continue
        rel = file_path.as_posix()
        if rel not in manifest_rows:
            errors.append(f"Missing from ASSET_MANIFEST.md: {rel}")
            continue

        row = manifest_rows[rel]
        is_concept = rel.startswith("assets/concepts/")
        if is_concept:
            concept_count += 1
            if row["status"] != "concept":
                errors.append(f"Concept asset '{rel}' must have status 'concept' in ASSET_MANIFEST.md (got '{row['status']}').")
            continue

        if row["status"] not in ("production-ready", "engine-validated"):
            errors.append(f"Production asset '{rel}' has invalid status '{row['status']}'.")
        prod_count += 1

        suffix = file_path.suffix.lower()
        asset_id = file_path.stem
        if suffix == ".png":
            production_pngs.append((rel, file_path))
            spec = specs_by_id.get(asset_id)
            if not spec:
                errors.append(f"No entry in art_spec.json['assets'] for '{asset_id}' ({rel}).")
                continue
            im = Image.open(file_path)
            if im.mode != "RGBA":
                errors.append(f"{rel}: mode is '{im.mode}' (must be 'RGBA').")
                im = im.convert("RGBA")
            cw, ch = int(spec["cell_w"]), int(spec["cell_h"])
            cols, rows = int(spec["cols"]), int(spec["rows"])
            exp_w, exp_h = cw * cols, ch * rows
            if (im.width, im.height) != (exp_w, exp_h):
                errors.append(f"{rel}: size {im.width}x{im.height} != expected {exp_w}x{exp_h} ({cw}x{ch} * {cols}x{rows}).")

            alpha_mode = spec.get("alpha_mode", "binary")
            pixels = im.get_flattened_data()
            non_transparent = 0
            bad_alpha = False
            bad_colors = 0
            for r, g, b, a in pixels:
                if a != 0:
                    non_transparent += 1
                    if alpha_mode == "binary" and a != 255:
                        bad_alpha = True
                    if (r, g, b) not in palette_rgb:
                        bad_colors += 1
            if non_transparent == 0:
                errors.append(f"{rel}: image is completely empty/transparent.")
            if bad_alpha:
                errors.append(f"{rel}: non-binary alpha pixel(s) detected (expected 0 or 255).")
            if bad_colors > 0:
                errors.append(f"{rel}: {bad_colors} pixel(s) outside locked 32-color palette.")
        elif suffix == ".wav":
            errors.extend(check_wav(file_path))
        elif suffix == ".ogg":
            errors.extend(check_ogg(file_path))
        else:
            errors.append(f"Unsupported production asset extension: {rel}")

    if production_pngs:
        build_contact_sheet(production_pngs, args.previews_dir, args.contact_sheet)

    if errors:
        print(f"[FAIL] Asset validation failed with {len(errors)} error(s):")
        for err in errors:
            print(f"  - {err}")
        return 1

    print(f"[PASS] Assets validated: {prod_count} production asset(s), {concept_count} concept asset(s) excluded from production counts.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
