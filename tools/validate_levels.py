#!/usr/bin/env python3
"""
Crypt of the Forgotten — Level Graph & Layout Validator (M0/M2)
Validates design/levels/dungeon_data.json against SPEC.md Section 4.1–4.3.
"""

from __future__ import annotations

import argparse
import json
import sys
from collections import deque
from pathlib import Path

CANONICAL_ROOMS = {f"R{i:02d}" for i in range(1, 21)}

CANONICAL_IDS = {
    # Player
    "PLR_HERO",
    # Enemies & Boss
    "ENM_SKELETON",
    "ENM_BONE_ARCHER",
    "ENM_SLIME_OOZE",
    "ENM_WRAITH",
    "ENM_GARGOYLE",
    "ENM_WARDEN_KNIGHT",
    "BOSS_FORGOTTEN_KING",
    # Items, Weapons, Armor, Keys, Relics
    "WPN_RUSTED_BLADE",
    "WPN_RUNED_LONGSWORD",
    "WPN_CRYPT_LANTERN",
    "ARM_LEATHER_MAIL",
    "ARM_WARDEN_PLATE",
    "SHD_IRON_BUCKLER",
    "KEY_IRON_CRYPT",
    "KEY_SILVER_RELIQUARY",
    "KEY_SANCTUM_SEAL",
    "KEY_BOSS_CROWN",
    "CON_HEAL_VIAL",
    "CON_MANA_FLASK",
    "CON_ANTIDOTE_HERB",
    "CON_GOLD_COIN",
    "CON_ANCIENT_SHARD",
    "REL_HEART_VESSEL",
    "REL_SHADOW_CLOAK",
    "REL_EMBER_RING",
    # Tilesets
    "TS_CRYPT_STONE",
    "TS_FLOODED_RELIQUARY",
    "TS_SANCTUM_MARBLE",
    # Doors
    "DOR_WOOD_OPEN",
    "DOR_PUZZLE_GATE",
    "DOR_IRON_LOCKED",
    "DOR_SILVER_LOCKED",
    "DOR_SEAL_GATE",
    "DOR_BOSS_GATE",
    "DOR_SECRET_WALL",
    # Props
    "PRP_TORCH_SCONCE",
    "PRP_BRAZIER",
    "PRP_CHEST_WOOD",
    "PRP_CHEST_ORNATE",
    "PRP_CRATE",
    "PRP_URN",
    "PRP_SARCOPHAGUS",
    "PRP_SHRINE_HEAL",
    "PRP_LEVER_SWITCH",
    "PRP_PRESSURE_PLATE",
    "PRP_PUSH_BLOCK",
    "PRP_LORE_TABLET",
    # Traps
    "TRP_FLOOR_SPIKES",
    "TRP_DART_WALL",
    "TRP_POISON_VENT",
}

DEFAULT_DOOR_KEYS = {
    "DOR_IRON_LOCKED": "KEY_IRON_CRYPT",
    "DOR_SILVER_LOCKED": "KEY_SILVER_RELIQUARY",
    "DOR_SEAL_GATE": "KEY_SANCTUM_SEAL",
    "DOR_BOSS_GATE": "KEY_BOSS_CROWN",
}


def extract_id(entry) -> str | None:
    if isinstance(entry, str):
        return entry
    if isinstance(entry, dict):
        for key in ("id", "type", "item_id", "enemy_id", "prop_id", "trap_id", "door_type"):
            if key in entry and isinstance(entry[key], str):
                return entry[key]
    return None


def validate_dungeon(data: dict) -> list[str]:
    errors: list[str] = []

    # 1. Starting items check
    starting_items = data.get("starting_items", [])
    if not isinstance(starting_items, list):
        errors.append("starting_items must be a list.")
        starting_items = []
    for req in ("WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"):
        if req not in starting_items:
            errors.append(f"starting_items missing required item: {req}")
    for item in starting_items:
        if item not in CANONICAL_IDS:
            errors.append(f"Non-canonical ID in starting_items: {item}")

    # 2. Rooms check (R01-R20)
    raw_rooms = data.get("rooms", {})
    if isinstance(raw_rooms, list):
        rooms = {r["id"]: r for r in raw_rooms if isinstance(r, dict) and "id" in r}
    elif isinstance(raw_rooms, dict):
        rooms = raw_rooms
    else:
        errors.append("rooms must be a dict or list of room objects.")
        return errors

    missing_rooms = sorted(CANONICAL_ROOMS - set(rooms.keys()))
    extra_rooms = sorted(set(rooms.keys()) - CANONICAL_ROOMS)
    if missing_rooms:
        errors.append(f"Missing canonical rooms: {', '.join(missing_rooms)}")
    if extra_rooms:
        errors.append(f"Unexpected non-canonical room IDs: {', '.join(extra_rooms)}")

    for rid in sorted(set(rooms.keys()) & CANONICAL_ROOMS):
        room = rooms[rid]
        w = room.get("width") or room.get("width_tiles")
        h = room.get("height") or room.get("height_tiles")
        if not isinstance(w, int) or not isinstance(h, int):
            errors.append(f"{rid}: width and height must be integers (got {w!r}, {h!r}).")
            continue
        if w < 12 or h < 10:
            errors.append(f"{rid}: dimensions {w}x{h} below minimum 12x10 tiles.")

        # Validate grid dimensions if provided
        grid = room.get("grid") or room.get("ascii_map") or room.get("tiles")
        if grid is not None:
            if not isinstance(grid, list) or len(grid) != h:
                errors.append(f"{rid}: grid row count ({len(grid) if isinstance(grid, list) else type(grid).__name__}) != height ({h}).")
            else:
                for row_idx, row in enumerate(grid):
                    if isinstance(row, str):
                        row_len = len(row)
                    elif isinstance(row, list):
                        row_len = len(row)
                    else:
                        errors.append(f"{rid}: grid row {row_idx} invalid type.")
                        continue
                    if row_len != w:
                        errors.append(f"{rid}: grid row {row_idx} length ({row_len}) != width ({w}).")

        # Validate tileset reference
        tileset = room.get("tileset")
        if tileset and tileset not in CANONICAL_IDS:
            errors.append(f"{rid}: non-canonical tileset ID '{tileset}'.")

        # Validate entity IDs in room
        for field in ("enemies", "items", "rewards", "loot", "props", "traps", "bosses"):
            entries = room.get(field, [])
            if not isinstance(entries, list):
                errors.append(f"{rid}.{field} must be a list.")
                continue
            for entry in entries:
                eid = extract_id(entry)
                if eid is None:
                    errors.append(f"{rid}.{field} contains entry without valid ID: {entry!r}")
                elif eid not in CANONICAL_IDS:
                    errors.append(f"{rid}.{field} references non-canonical ID: {eid}")

        # Validate doorways footprint metadata if present
        for d in room.get("doors", []):
            if isinstance(d, dict):
                dtype = extract_id(d)
                if dtype and dtype not in CANONICAL_IDS:
                    errors.append(f"{rid}.doors references non-canonical door ID: {dtype}")
                span = d.get("span_tiles", 2)
                if span != 2:
                    errors.append(f"{rid}.doors '{dtype}' span_tiles={span} (must be 2 tiles).")

    # 3. Build adjacency graph & validate connections
    connections = data.get("connections", [])
    if not isinstance(connections, list) or not connections:
        # Fallback: derive connections from per-room doors if connections list absent
        connections = []
        for rid, room in rooms.items():
            for d in room.get("doors", []):
                if isinstance(d, dict) and "target" in d:
                    connections.append({
                        "from": rid,
                        "to": d["target"],
                        "door_type": d.get("door_type", d.get("id", "DOR_WOOD_OPEN")),
                        "requires_items": d.get("requires_items", []),
                        "requires_puzzles": d.get("requires_puzzles", []),
                        "bidirectional": d.get("bidirectional", True),
                    })

    if not connections:
        errors.append("No room connections found (expected 'connections' list or per-room 'doors' targets).")
        return errors

    adj: dict[str, list[dict]] = {rid: [] for rid in rooms}
    for idx, conn in enumerate(connections):
        src = conn.get("from")
        dst = conn.get("to")
        dtype = conn.get("door_type", "DOR_WOOD_OPEN")
        if src not in rooms or dst not in rooms:
            errors.append(f"Connection #{idx} references unknown room: {src} -> {dst}")
            continue
        if dtype not in CANONICAL_IDS and dtype != "STAIRS":
            errors.append(f"Connection #{idx} ({src}->{dst}) non-canonical door_type: {dtype}")

        req_items = list(conn.get("requires_items", []))
        if conn.get("requires_item"):
            req_items.append(conn["requires_item"])
        if dtype in DEFAULT_DOOR_KEYS and DEFAULT_DOOR_KEYS[dtype] not in req_items:
            req_items.append(DEFAULT_DOOR_KEYS[dtype])

        req_puzzles = list(conn.get("requires_puzzles", []))
        if conn.get("requires_puzzle"):
            req_puzzles.append(conn["requires_puzzle"])

        for item in req_items:
            if item not in CANONICAL_IDS:
                errors.append(f"Connection #{idx} ({src}->{dst}) references unknown item: {item}")

        adj[src].append({"to": dst, "door_type": dtype, "req_items": req_items, "req_puzzles": req_puzzles})
        if conn.get("bidirectional", True):
            # Return path generally unlocked once opened from gated side, or mirrors lock
            adj[dst].append({"to": src, "door_type": dtype, "req_items": req_items, "req_puzzles": req_puzzles})

    # 4. Collect room puzzle definitions
    puzzles_by_id: dict[str, dict] = {}
    for p in data.get("puzzles", []):
        if isinstance(p, dict) and "id" in p:
            puzzles_by_id[p["id"]] = p

    # 5. Item-and-puzzle-gated fixed-point BFS from R01
    if "R01" not in rooms:
        errors.append("Cannot run BFS: R01 missing.")
        return errors

    inventory: set[str] = set(starting_items)
    solved_puzzles: set[str] = set()
    visited: set[str] = {"R01"}
    r03_lantern_before_r10 = False

    def collect_room_grants(rid: str) -> bool:
        nonlocal r03_lantern_before_r10
        changed = False
        room = rooms[rid]
        # Direct items/rewards/loot/drops
        for field in ("items", "rewards", "loot", "drops"):
            for entry in room.get(field, []):
                eid = extract_id(entry)
                if eid and eid not in inventory:
                    # Check if gated by a puzzle in this room
                    gate_p = entry.get("requires_puzzle") if isinstance(entry, dict) else None
                    if gate_p and gate_p not in solved_puzzles:
                        continue
                    inventory.add(eid)
                    changed = True
                    if rid == "R03" and eid == "WPN_CRYPT_LANTERN" and "R10" not in visited:
                        r03_lantern_before_r10 = True
        # Check puzzles in this room
        room_puzzles = room.get("puzzles", [])
        for p_entry in room_puzzles:
            pid = p_entry if isinstance(p_entry, str) else p_entry.get("id")
            p_obj = puzzles_by_id.get(pid, p_entry if isinstance(p_entry, dict) else {})
            if pid and pid not in solved_puzzles:
                req_items = list(p_obj.get("requires_items", []))
                if p_obj.get("requires_item"):
                    req_items.append(p_obj["requires_item"])
                if rid == "R10" and "WPN_CRYPT_LANTERN" not in req_items:
                    req_items.append("WPN_CRYPT_LANTERN")
                if all(req in inventory for req in req_items):
                    solved_puzzles.add(pid)
                    changed = True
                    for rw in p_obj.get("rewards", []):
                        rwid = extract_id(rw)
                        if rwid and rwid not in inventory:
                            inventory.add(rwid)
        return changed

    progress = True
    while progress:
        progress = False
        for rid in list(visited):
            if collect_room_grants(rid):
                progress = True
        queue = deque(visited)
        while queue:
            curr = queue.popleft()
            for edge in adj.get(curr, []):
                nxt = edge["to"]
                if nxt in visited:
                    continue
                if all(i in inventory for i in edge["req_items"]) and all(p in solved_puzzles for p in edge["req_puzzles"]):
                    visited.add(nxt)
                    queue.append(nxt)
                    progress = True
                    if collect_room_grants(nxt):
                        progress = True

    unreachable = sorted(CANONICAL_ROOMS - visited)
    if unreachable:
        errors.append(f"Unreachable rooms from R01 (soft-lock / missing key or puzzle): {', '.join(unreachable)}")

    if "WPN_CRYPT_LANTERN" not in inventory:
        errors.append("WPN_CRYPT_LANTERN never obtained during full traversal.")
    elif not r03_lantern_before_r10 and "R03" in rooms:
        # Check whether R03 explicitly grants WPN_CRYPT_LANTERN
        r03_ids = {extract_id(e) for f in ("items", "rewards", "loot") for e in rooms["R03"].get(f, [])}
        if "WPN_CRYPT_LANTERN" not in r03_ids:
            errors.append("R03 must grant WPN_CRYPT_LANTERN before Floor 2 (R10).")

    if "KEY_SANCTUM_SEAL" not in inventory:
        errors.append("KEY_SANCTUM_SEAL never obtained during traversal.")

    if "R20" not in visited:
        errors.append("R20 (Boss Sanctum) is NOT reachable from R01.")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Crypt of the Forgotten dungeon_data.json.")
    parser.add_argument(
        "--input",
        type=Path,
        default=Path("design/levels/dungeon_data.json"),
        help="Path to dungeon_data.json",
    )
    args = parser.parse_args()

    if not args.input.exists():
        print(f"[ERROR] File not found: {args.input}", file=sys.stderr)
        return 1

    try:
        data = json.loads(args.input.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        print(f"[ERROR] Invalid JSON in {args.input}: {exc}", file=sys.stderr)
        return 1

    errors = validate_dungeon(data)
    if errors:
        print(f"[FAIL] {args.input} failed validation ({len(errors)} issue(s)):")
        for err in errors:
            print(f"  - {err}")
        return 1

    print(f"[PASS] {args.input} validated: all 20 rooms (R01-R20), canonical IDs, and item-gated BFS from R01 to R20 passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
