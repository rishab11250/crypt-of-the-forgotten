#!/usr/bin/env python3
"""
Crypt of the Forgotten — Top-Down Dungeon Preview Renderer (M0/M2)
Generates floor1_map.png, floor2_map.png, floor3_map.png, and world_flow.png
from design/levels/dungeon_data.json into design/levels/previews/.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FLOOR_ROOMS = {
    1: ("Floor 1: The Sunken Vestibule", [f"R{i:02d}" for i in range(1, 8)]),
    2: ("Floor 2: The Flooded Reliquary", [f"R{i:02d}" for i in range(8, 15)]),
    3: ("Floor 3: The Forgotten Sanctum", [f"R{i:02d}" for i in range(15, 21)]),
}

TILE_COLORS = {
    "#": (34, 30, 46),     # Solid wall
    "W": (34, 30, 46),
    ".": (86, 78, 96),     # Walkable floor
    "~": (42, 92, 134),    # Flooded water / channel
    " ": (16, 14, 22),     # Void
    "D": (184, 128, 56),   # Doorway
    "L": (214, 72, 72),    # Locked / Boss gate
    "S": (146, 118, 186),  # Stairs
    "T": (196, 94, 48),    # Trap
    "P": (110, 168, 116),  # Puzzle / Shrine / Prop
    "E": (208, 64, 88),    # Enemy / Boss spawn
    "I": (236, 198, 72),   # Item / Key / Chest
}


def load_font(size: int = 12):
    try:
        return ImageFont.load_default()
    except Exception:
        return None


def get_rooms_dict(data: dict) -> dict[str, dict]:
    raw = data.get("rooms", {})
    if isinstance(raw, list):
        return {r["id"]: r for r in raw if isinstance(r, dict) and "id" in r}
    return raw


def render_floor(floor_num: int, title: str, room_ids: list[str], rooms: dict[str, dict], out_path: Path) -> None:
    cell_px = 10
    pad = 24
    cols_layout = 3
    card_w = 340
    card_h = 300
    rows_layout = (len(room_ids) + cols_layout - 1) // cols_layout

    img_w = pad * 2 + cols_layout * card_w
    img_h = 64 + pad + rows_layout * card_h + 44
    img = Image.new("RGB", (img_w, img_h), (18, 16, 24))
    draw = ImageDraw.Draw(img)
    font = load_font()

    draw.text((pad, 18), f"Crypt of the Forgotten — {title}", fill=(235, 226, 210), font=font)

    for idx, rid in enumerate(room_ids):
        room = rooms.get(rid, {})
        gx = idx % cols_layout
        gy = idx // cols_layout
        ox = pad + gx * card_w
        oy = 56 + gy * card_h

        draw.rectangle([ox, oy, ox + card_w - 16, oy + card_h - 16], fill=(26, 24, 34), outline=(72, 66, 92), width=2)
        rname = room.get("name", rid)
        rw = room.get("width") or room.get("width_tiles") or 20
        rh = room.get("height") or room.get("height_tiles") or 15
        draw.text((ox + 10, oy + 8), f"{rid}: {rname} ({rw}x{rh})", fill=(240, 214, 150), font=font)

        grid = room.get("grid") or room.get("ascii_map") or room.get("tiles")
        map_x = ox + 12
        map_y = oy + 30
        if isinstance(grid, list) and grid:
            max_px_w = card_w - 40
            max_px_h = card_h - 90
            scale = max(4, min(cell_px, max_px_w // max(1, rw), max_px_h // max(1, rh)))
            for r_i, row in enumerate(grid):
                for c_i, ch in enumerate(row):
                    color = TILE_COLORS.get(ch, (116, 108, 128))
                    x0 = map_x + c_i * scale
                    y0 = map_y + r_i * scale
                    draw.rectangle([x0, y0, x0 + scale - 1, y0 + scale - 1], fill=color)
        else:
            # Fallback schematic box when ASCII grid not provided
            draw.rectangle([map_x, map_y, map_x + rw * 8, map_y + rh * 8], fill=(86, 78, 96), outline=(140, 130, 160), width=2)

        enemies = len(room.get("enemies", []))
        items = len(room.get("items", [])) + len(room.get("rewards", []))
        draw.text((ox + 10, oy + card_h - 36), f"Enemies: {enemies} | Items/Rewards: {items}", fill=(185, 195, 210), font=font)

    # Legend bar
    ly = img_h - 28
    legend = [("Wall", "#"), ("Floor", "."), ("Water", "~"), ("Door", "D"), ("Locked", "L"), ("Stairs", "S"), ("Trap", "T"), ("Puzzle", "P"), ("Enemy", "E"), ("Item", "I")]
    lx = pad
    for label, key in legend:
        draw.rectangle([lx, ly, lx + 12, ly + 12], fill=TILE_COLORS[key])
        draw.text((lx + 16, ly), label, fill=(210, 210, 220), font=font)
        lx += 92

    img.save(out_path)


def render_world_flow(data: dict, rooms: dict[str, dict], out_path: Path) -> None:
    img_w, img_h = 1200, 760
    img = Image.new("RGB", (img_w, img_h), (16, 14, 22))
    draw = ImageDraw.Draw(img)
    font = load_font()

    draw.text((24, 18), "Crypt of the Forgotten — World Progression & Key-Gate Flow (R01 -> R20)", fill=(240, 226, 200), font=font)

    coords: dict[str, tuple[int, int]] = {}
    for floor_num, (ftitle, rids) in FLOOR_ROOMS.items():
        y = 110 + (floor_num - 1) * 210
        draw.text((24, y - 42), ftitle, fill=(165, 185, 220), font=font)
        step_x = (img_w - 140) // max(1, len(rids) - 1)
        for i, rid in enumerate(rids):
            x = 70 + i * step_x
            coords[rid] = (x, y)

    for conn in data.get("connections", []):
        src = conn.get("from")
        dst = conn.get("to")
        if src in coords and dst in coords:
            x1, y1 = coords[src]
            x2, y2 = coords[dst]
            dtype = conn.get("door_type", "DOR_WOOD_OPEN")
            is_locked = dtype in ("DOR_IRON_LOCKED", "DOR_SILVER_LOCKED", "DOR_SEAL_GATE", "DOR_BOSS_GATE", "DOR_PUZZLE_GATE")
            line_col = (220, 96, 86) if is_locked else (112, 164, 188)
            draw.line([x1, y1, x2, y2], fill=line_col, width=2)

    for rid, (x, y) in coords.items():
        box_col = (146, 52, 64) if rid == "R20" else (46, 54, 78)
        draw.rounded_rectangle([x - 44, y - 22, x + 44, y + 22], radius=6, fill=box_col, outline=(210, 200, 175), width=2)
        draw.text((x - 14, y - 14), rid, fill=(255, 244, 214), font=font)
        short_name = rooms.get(rid, {}).get("name", "")[:12]
        draw.text((x - 36, y + 2), short_name, fill=(195, 205, 220), font=font)

    img.save(out_path)


def main() -> int:
    parser = argparse.ArgumentParser(description="Render top-down level map previews from dungeon_data.json.")
    parser.add_argument("--input", type=Path, default=Path("design/levels/dungeon_data.json"))
    parser.add_argument("--outdir", type=Path, default=Path("design/levels/previews"))
    args = parser.parse_args()

    if not args.input.exists():
        print(f"[ERROR] Input not found: {args.input}", file=sys.stderr)
        return 1

    data = json.loads(args.input.read_text(encoding="utf-8"))
    rooms = get_rooms_dict(data)
    args.outdir.mkdir(parents=True, exist_ok=True)

    for floor_num, (ftitle, rids) in FLOOR_ROOMS.items():
        out_png = args.outdir / f"floor{floor_num}_map.png"
        render_floor(floor_num, ftitle, rids, rooms, out_png)
        print(f"Rendered {out_png}")

    flow_png = args.outdir / "world_flow.png"
    render_world_flow(data, rooms, flow_png)
    print(f"Rendered {flow_png}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
