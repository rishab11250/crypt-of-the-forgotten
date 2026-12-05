#!/usr/bin/env python3
"""
Crypt of the Forgotten — Vertical Slice Validator (M6 default, --m5 legacy mode)
Deterministic black-box validator for SPEC.md structural & contract invariants.
"""

from __future__ import annotations

import argparse
import json
import re
import struct
import sys
from collections import deque
from pathlib import Path

try:
    from PIL import Image
except ImportError:  # pragma: no cover
    Image = None  # type: ignore[assignment]


EXPECTED_ANIMATIONS = [
    "PLR_HERO",
    "ENM_SLIME_OOZE",
    "ENM_BONE_ARCHER",
    "PRP_TORCH_SCONCE",
    "TRP_DART_WALL",
    "VFX_SLASH_ARC",
    "VFX_HIT_SPARK",
    "VFX_DUST_PUFF",
    "VFX_TORCH_FLAME",
    "VFX_DEATH_POOF",
]

REQUIRED_SCENE_NODES = {
    "WorldRoot": ".",
    "ActiveRoom": "WorldRoot",
    "GroundLayer": "WorldRoot/ActiveRoom",
    "BridgeLayer": "WorldRoot/ActiveRoom",
    "WallDecalLayer": "WorldRoot/ActiveRoom",
    "YSortEntities": "WorldRoot/ActiveRoom",
    "WallCapLayer": "WorldRoot/ActiveRoom",
    "LightingVFXLayer": "WorldRoot/ActiveRoom",
    "PLR_HERO": "WorldRoot/ActiveRoom/YSortEntities",
    "ENM_SLIME_OOZE_A": "WorldRoot/ActiveRoom/YSortEntities",
    "ENM_SLIME_OOZE_B": "WorldRoot/ActiveRoom/YSortEntities",
    "ENM_BONE_ARCHER": "WorldRoot/ActiveRoom/YSortEntities",
    "DOR_WOOD_OPEN_E": "WorldRoot/ActiveRoom/YSortEntities",
    "DOR_SECRET_WALL_N": "WorldRoot/ActiveRoom/YSortEntities",
    "PRP_LEVER_SWITCH": "WorldRoot/ActiveRoom/YSortEntities",
    "PRP_CHEST_WOOD": "WorldRoot/ActiveRoom/YSortEntities",
    "PRP_URN_Herb": "WorldRoot/ActiveRoom/YSortEntities",
    "PRP_URN_Gold": "WorldRoot/ActiveRoom/YSortEntities",
    "TRP_DART_WALL_W": "WorldRoot/ActiveRoom/YSortEntities",
    "TRP_DART_WALL_E": "WorldRoot/ActiveRoom/YSortEntities",
    "Camera2D": ".",
    "HUDLayer": ".",
    "AudioManager": ".",
    "BGMPlayer": "AudioManager",
    "AMBPlayer": "AudioManager",
}

ATTR_RE = re.compile(r'([A-Za-z0-9_]+)\s*=\s*("([^"]*)"|\[[^\]]*\]|[A-Za-z0-9_]+\([^)]*\)|[^\s\]]+)')
VEC2_RE = re.compile(r'^Vector2\(\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*\)$')
VEC2I_RE = re.compile(r'^Vector2i\(\s*([-+]?\d+)\s*,\s*([-+]?\d+)\s*\)$')
RECT2_RE = re.compile(
    r'^Rect2\(\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*\)$'
)
EXT_RES_VAL_RE = re.compile(r'^ExtResource\(\s*"([^"]+)"\s*\)$')
SUB_RES_VAL_RE = re.compile(r'^SubResource\(\s*"([^"]+)"\s*\)$')
GD_REF_RE = re.compile(r'\.gd(?:["\'\s\]\)]|$)', re.IGNORECASE)
CLASS_NAME_RE = re.compile(r'^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)\b', re.MULTILINE)

EXPECTED_M6_SCRIPTS = [
    "scripts/autoload/game_state.gd",
    "scripts/autoload/audio_manager.gd",
    "scripts/audio/room_audio_controller.gd",
    "scripts/ui/hud_controller.gd",
    "scripts/rooms/r09_sunken_cistern.gd",
    "scripts/player/player_hero.gd",
    "scripts/combat/projectile.gd",
    "scripts/vfx/vfx_oneshot.gd",
    "scripts/enemies/enemy_slime_ooze.gd",
    "scripts/enemies/enemy_bone_archer.gd",
    "scripts/traps/trap_dart_wall.gd",
    "scripts/props/pickup_item.gd",
    "scripts/props/prop_lever_switch.gd",
    "scripts/props/prop_chest_wood.gd",
    "scripts/props/prop_urn.gd",
    "scripts/props/door_wood_open.gd",
    "scripts/props/door_secret_wall.gd",
    "tests/run_m6_tests.gd",
]

EXPECTED_PHYSICS_LAYERS = {
    "2d_physics/layer_1": "world_solid",
    "2d_physics/layer_2": "player_body",
    "2d_physics/layer_3": "enemy_body",
    "2d_physics/layer_4": "player_hitbox",
    "2d_physics/layer_5": "player_hurtbox",
    "2d_physics/layer_6": "enemy_hitbox",
    "2d_physics/layer_7": "enemy_hurtbox",
    "2d_physics/layer_8": "interactable",
}

EXPECTED_INPUT_ACTIONS = [
    "move_up",
    "move_down",
    "move_left",
    "move_right",
    "attack",
    "lantern_flare",
    "dodge",
    "guard",
    "interact",
    "use_herb",
    "pause",
    "restart",
]

EXPECTED_SCENE_SCRIPTS = {
    "R09_SunkenCistern": "res://scripts/rooms/r09_sunken_cistern.gd",
    "PLR_HERO": "res://scripts/player/player_hero.gd",
    "ENM_SLIME_OOZE_A": "res://scripts/enemies/enemy_slime_ooze.gd",
    "ENM_SLIME_OOZE_B": "res://scripts/enemies/enemy_slime_ooze.gd",
    "ENM_BONE_ARCHER": "res://scripts/enemies/enemy_bone_archer.gd",
    "DOR_WOOD_OPEN_E": "res://scripts/props/door_wood_open.gd",
    "DOR_SECRET_WALL_N": "res://scripts/props/door_secret_wall.gd",
    "PRP_LEVER_SWITCH": "res://scripts/props/prop_lever_switch.gd",
    "PRP_CHEST_WOOD": "res://scripts/props/prop_chest_wood.gd",
    "PRP_URN_Herb": "res://scripts/props/prop_urn.gd",
    "PRP_URN_Gold": "res://scripts/props/prop_urn.gd",
    "TRP_DART_WALL_W": "res://scripts/traps/trap_dart_wall.gd",
    "TRP_DART_WALL_E": "res://scripts/traps/trap_dart_wall.gd",
    "HUDLayer": "res://scripts/ui/hud_controller.gd",
    "AudioManager": "res://scripts/audio/room_audio_controller.gd",
}


def get_png_size(path: Path) -> tuple[int, int]:
    if Image is not None:
        with Image.open(path) as im:
            return im.width, im.height
    raw = path.read_bytes()
    if len(raw) < 24 or raw[:8] != b"\x89PNG\r\n\x1a\n" or raw[12:16] != b"IHDR":
        raise ValueError(f"Not a valid PNG file: {path}")
    return struct.unpack(">II", raw[16:24])


def parse_attrs(header_inner: str) -> dict[str, str]:
    attrs: dict[str, str] = {}
    for m in ATTR_RE.finditer(header_inner):
        key = m.group(1)
        val = m.group(3) if m.group(3) is not None else m.group(2)
        attrs[key] = val
    return attrs


def unquote_godot_str(val: str) -> str:
    s = val.strip()
    if s.startswith('&"') and s.endswith('"'):
        return s[2:-1]
    if s.startswith('"') and s.endswith('"'):
        return s[1:-1]
    return s


def parse_ini_sections(path: Path) -> dict[str, dict[str, str]]:
    sections: dict[str, dict[str, str]] = {"": {}}
    current = ""
    depth = 0
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith(";"):
            continue
        if depth == 0 and line.startswith("[") and line.endswith("]"):
            current = line[1:-1].strip()
            sections.setdefault(current, {})
            continue
        if depth == 0 and "=" in line:
            k, v = line.split("=", 1)
            sections[current][k.strip()] = v.strip()
        depth += _bracket_delta(raw_line)
        if depth < 0:
            depth = 0
    return sections


def _bracket_delta(text: str) -> int:
    delta = 0
    in_str = False
    escaped = False
    for ch in text:
        if escaped:
            escaped = False
            continue
        if ch == "\\" and in_str:
            escaped = True
            continue
        if ch == '"':
            in_str = not in_str
            continue
        if not in_str:
            if ch in "([{":
                delta += 1
            elif ch in ")]}":
                delta -= 1
    return delta


def parse_godot_text(path: Path) -> dict:
    lines = path.read_text(encoding="utf-8").splitlines()
    header_type: str | None = None
    header_attrs: dict[str, str] = {}
    ext_resources: list[dict] = []
    sub_resources: dict[str, dict] = {}
    resource_props: dict[str, str] = {}
    nodes: list[dict] = []

    current_kind: str | None = None
    current_target: dict[str, str] | None = None
    depth = 0

    for raw_line in lines:
        stripped = raw_line.strip()
        if not stripped or stripped.startswith(";"):
            continue
        if depth == 0 and stripped.startswith("[") and stripped.endswith("]"):
            inner = stripped[1:-1].strip()
            parts = inner.split(None, 1)
            tag = parts[0]
            attrs = parse_attrs(parts[1]) if len(parts) > 1 else {}
            if tag in ("gd_resource", "gd_scene"):
                header_type = tag
                header_attrs = attrs
                current_kind = None
                current_target = None
            elif tag == "ext_resource":
                ext_resources.append(attrs)
                current_kind = None
                current_target = None
            elif tag == "sub_resource":
                sub_id = attrs.get("id", "")
                props: dict[str, str] = {}
                sub_resources[sub_id] = {"attrs": attrs, "props": props}
                current_kind = "sub_resource"
                current_target = props
            elif tag == "resource":
                current_kind = "resource"
                current_target = resource_props
            elif tag == "node":
                props = {}
                nodes.append({"attrs": attrs, "props": props})
                current_kind = "node"
                current_target = props
            else:
                current_kind = None
                current_target = None
            continue

        if depth == 0 and current_target is not None and "=" in stripped:
            k, v = stripped.split("=", 1)
            current_target[k.strip()] = v.strip()

        depth += _bracket_delta(raw_line)
        if depth < 0:
            depth = 0

    return {
        "header_type": header_type,
        "header_attrs": header_attrs,
        "ext_resources": ext_resources,
        "sub_resources": sub_resources,
        "resource_props": resource_props,
        "nodes": nodes,
    }


def approx_eq(a: float, b: float, tol: float = 1e-4) -> bool:
    return abs(a - b) <= tol


def parse_vec2(val: str) -> tuple[float, float] | None:
    m = VEC2_RE.match(val.strip())
    if not m:
        return None
    return float(m.group(1)), float(m.group(2))


def parse_vec2i(val: str) -> tuple[int, int] | None:
    m = VEC2I_RE.match(val.strip())
    if not m:
        return None
    return int(m.group(1)), int(m.group(2))


def parse_rect2(val: str) -> tuple[float, float, float, float] | None:
    m = RECT2_RE.match(val.strip())
    if not m:
        return None
    return float(m.group(1)), float(m.group(2)), float(m.group(3)), float(m.group(4))


WALKABLE_TILES = {".", "D", "L", "S", "T", "P", "E", "I"}


def bfs_grid_reachable(
    grid: list[str],
    start: tuple[int, int],
    bridge_tiles: set[tuple[int, int]] | None = None,
) -> set[tuple[int, int]]:
    bridges = bridge_tiles or set()
    height = len(grid)

    def is_walkable(x: int, y: int) -> bool:
        if y < 0 or y >= height:
            return False
        row = grid[y]
        if x < 0 or x >= len(row):
            return False
        if (x, y) in bridges:
            return True
        return row[x] in WALKABLE_TILES

    if not is_walkable(*start):
        return set()

    visited: set[tuple[int, int]] = {start}
    queue = deque([start])
    while queue:
        cx, cy = queue.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = cx + dx, cy + dy
            if (nx, ny) not in visited and is_walkable(nx, ny):
                visited.add((nx, ny))
                queue.append((nx, ny))
    return visited


def validate(project_root: Path, legacy_m5: bool = False) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    passes: list[str] = []

    # 1. GDScript presence / M5 zero-.gd check
    if legacy_m5:
        gd_files = sorted(
            p.relative_to(project_root).as_posix()
            for p in project_root.rglob("*")
            if p.is_file() and p.suffix.lower() == ".gd"
        )
        if gd_files:
            errors.append(f"Found {len(gd_files)} forbidden .gd file(s): {', '.join(gd_files)}")
        else:
            passes.append("Zero .gd scripts found across workspace (0)")
    else:
        missing_scripts = [
            rel for rel in EXPECTED_M6_SCRIPTS if not (project_root / rel).is_file()
        ]
        if missing_scripts:
            errors.append(
                f"Missing expected M6 GDScript file(s): {', '.join(missing_scripts)}"
            )
        else:
            passes.append(f"All {len(EXPECTED_M6_SCRIPTS)} expected M6 GDScript files exist on disk")

        # Autoloads must not declare colliding class_name GameState / AudioManager
        autoload_collision_ok = True
        for rel, forbidden_cls in (
            ("scripts/autoload/game_state.gd", "GameState"),
            ("scripts/autoload/audio_manager.gd", "AudioManager"),
        ):
            p = project_root / rel
            if p.is_file():
                m = CLASS_NAME_RE.search(p.read_text(encoding="utf-8"))
                if m and m.group(1) == forbidden_cls:
                    errors.append(
                        f"{rel} declares colliding 'class_name {forbidden_cls}' (forbidden for autoload singleton)"
                    )
                    autoload_collision_ok = False
        if autoload_collision_ok:
            passes.append("Autoload scripts avoid colliding class_name GameState/AudioManager declarations")

    # 2. project.godot checks
    proj_godot = project_root / "project.godot"
    if not proj_godot.is_file():
        errors.append("Missing project.godot")
    else:
        sections = parse_ini_sections(proj_godot)
        app_sec = sections.get("application", {})
        audio_sec = sections.get("audio", {})
        main_scene = unquote_godot_str(app_sec.get("run/main_scene", ""))
        bus_layout = unquote_godot_str(audio_sec.get("buses/default_bus_layout", ""))
        proj_ok = True
        if legacy_m5:
            expected_mains = ("res://scenes/boot_check.tscn",)
        else:
            expected_mains = (
                "res://scenes/vertical_slice/R09_SunkenCistern.tscn",
                "res://scenes/ui/TitleScreen.tscn",
            )
        if main_scene not in expected_mains:
            errors.append(
                f"project.godot [application] run/main_scene={main_scene!r} (expected one of {expected_mains!r})"
            )
            proj_ok = False
        if bus_layout != "res://resources/audio/default_bus_layout.tres":
            errors.append(
                f"project.godot [audio] buses/default_bus_layout={bus_layout!r} "
                "(expected 'res://resources/audio/default_bus_layout.tres')"
            )
            proj_ok = False

        if not legacy_m5:
            autoload_sec = sections.get("autoload", {})
            expected_autoloads = {
                "GameState": "*res://scripts/autoload/game_state.gd",
                "AudioManager": "*res://scripts/autoload/audio_manager.gd",
            }
            for al_name, al_target in expected_autoloads.items():
                actual_al = unquote_godot_str(autoload_sec.get(al_name, ""))
                if actual_al != al_target:
                    errors.append(
                        f"project.godot [autoload] {al_name}={actual_al!r} (expected {al_target!r})"
                    )
                    proj_ok = False

            layer_sec = sections.get("layer_names", {})
            for lkey, lval in EXPECTED_PHYSICS_LAYERS.items():
                actual_layer = unquote_godot_str(layer_sec.get(lkey, ""))
                if actual_layer != lval:
                    errors.append(
                        f"project.godot [layer_names] {lkey}={actual_layer!r} (expected {lval!r})"
                    )
                    proj_ok = False

            input_sec = sections.get("input", {})
            missing_actions = [act for act in EXPECTED_INPUT_ACTIONS if act not in input_sec]
            if missing_actions:
                errors.append(
                    f"project.godot [input] missing required action(s): {', '.join(missing_actions)}"
                )
                proj_ok = False

        if proj_ok:
            if legacy_m5:
                passes.append("project.godot preserves boot_check.tscn and wires default_bus_layout.tres")
            else:
                passes.append(
                    f"project.godot validated ({Path(main_scene).name} main_scene, GameState/AudioManager autoloads, 8 physics layers, 12 input actions, default_bus_layout.tres)"
                )

    # 3. UI_FONT_BITMAP.png.import importer="texture"
    font_import = project_root / "assets/ui/UI_FONT_BITMAP.png.import"
    if not font_import.is_file():
        errors.append("Missing assets/ui/UI_FONT_BITMAP.png.import")
    else:
        imp_sections = parse_ini_sections(font_import)
        importer = unquote_godot_str(imp_sections.get("remap", {}).get("importer", ""))
        if importer != "texture":
            errors.append(f"assets/ui/UI_FONT_BITMAP.png.import importer={importer!r} (expected 'texture')")
        else:
            passes.append("assets/ui/UI_FONT_BITMAP.png.import preserves importer='texture'")

    # 4. Audio bus layout
    bus_path = project_root / "resources/audio/default_bus_layout.tres"
    if not bus_path.is_file():
        errors.append("Missing resources/audio/default_bus_layout.tres")
    else:
        parsed = parse_godot_text(bus_path)
        bus_ok = True
        if parsed["header_type"] != "gd_resource" or parsed["header_attrs"].get("type") != "AudioBusLayout":
            errors.append("resources/audio/default_bus_layout.tres must be [gd_resource type=\"AudioBusLayout\"]")
            bus_ok = False
        if parsed["header_attrs"].get("format") != "3":
            errors.append("resources/audio/default_bus_layout.tres must use format=3")
            bus_ok = False

        buses: dict[str, dict] = {}
        bus_idx_props: dict[int, dict[str, str]] = {}
        for k, v in parsed["resource_props"].items():
            m = re.match(r'^bus/(\d+)/(.+)$', k)
            if m:
                idx = int(m.group(1))
                prop = m.group(2)
                bus_idx_props.setdefault(idx, {})[prop] = v

        for idx, props in bus_idx_props.items():
            # Godot omits bus/0/name when it is the default "Master" bus
            default_name = "Master" if idx == 0 else ""
            name = unquote_godot_str(props.get("name", default_name))
            if name:
                buses[name] = {"idx": idx, "props": props}

        # Master + AudioEffectLimiter (-1.0 dB)
        if "Master" not in buses:
            errors.append("default_bus_layout.tres missing 'Master' bus")
            bus_ok = False
        else:
            m_props = buses["Master"]["props"]
            if m_props.get("mute") == "true":
                errors.append("default_bus_layout.tres Master bus must not be muted")
                bus_ok = False
            limiter_found = False
            for k, v in m_props.items():
                em = re.match(r'^effect/(\d+)/effect$', k)
                if em:
                    eff_idx = em.group(1)
                    sm = SUB_RES_VAL_RE.match(v)
                    if not sm:
                        continue
                    sub = parsed["sub_resources"].get(sm.group(1))
                    if sub and sub["attrs"].get("type") == "AudioEffectLimiter":
                        limiter_found = True
                        enabled = m_props.get(f"effect/{eff_idx}/enabled", "true")
                        if enabled != "true":
                            errors.append("default_bus_layout.tres Master AudioEffectLimiter must be enabled=true")
                            bus_ok = False
                        ceil_raw = sub["props"].get("ceiling_db")
                        if ceil_raw is None:
                            errors.append("default_bus_layout.tres Master AudioEffectLimiter missing ceiling_db")
                            bus_ok = False
                        else:
                            try:
                                if not approx_eq(float(ceil_raw), -1.0):
                                    errors.append(
                                        f"default_bus_layout.tres Master AudioEffectLimiter ceiling_db={ceil_raw} (expected -1.0)"
                                    )
                                    bus_ok = False
                            except ValueError:
                                errors.append(f"Invalid ceiling_db value: {ceil_raw!r}")
                                bus_ok = False
            if not limiter_found:
                errors.append("default_bus_layout.tres Master bus missing AudioEffectLimiter")
                bus_ok = False

        expected_buses = {"BGM": -6.0, "Ambience": -12.0, "SFX": 0.0}
        for bname, exp_db in expected_buses.items():
            if bname not in buses:
                errors.append(f"default_bus_layout.tres missing '{bname}' bus")
                bus_ok = False
                continue
            bprops = buses[bname]["props"]
            if bprops.get("mute") == "true":
                errors.append(f"default_bus_layout.tres '{bname}' bus must not be muted")
                bus_ok = False
            send = unquote_godot_str(bprops.get("send", "Master"))
            if send != "Master":
                errors.append(f"default_bus_layout.tres '{bname}' send={send!r} (expected 'Master')")
                bus_ok = False
            vol_raw = bprops.get("volume_db")
            if vol_raw is None and bname != "SFX":
                errors.append(f"default_bus_layout.tres '{bname}' missing volume_db (expected {exp_db})")
                bus_ok = False
            else:
                try:
                    vol = float(vol_raw) if vol_raw is not None else 0.0
                    if not approx_eq(vol, exp_db):
                        errors.append(
                            f"default_bus_layout.tres '{bname}' volume_db={vol} (expected {exp_db})"
                        )
                        bus_ok = False
                except ValueError:
                    errors.append(f"default_bus_layout.tres '{bname}' invalid volume_db={vol_raw!r}")
                    bus_ok = False

        if bus_ok:
            passes.append("resources/audio/default_bus_layout.tres AudioBusLayout validated (Master/-1.0dB, BGM/-6.0dB, Ambience/-12.0dB, SFX/0.0dB)")

    # 5. Tileset TS_FLOODED_RELIQUARY.tres
    ts_path = project_root / "resources/tilesets/TS_FLOODED_RELIQUARY.tres"
    if not ts_path.is_file():
        errors.append("Missing resources/tilesets/TS_FLOODED_RELIQUARY.tres")
    else:
        ts = parse_godot_text(ts_path)
        ts_ok = True
        if ts["header_type"] != "gd_resource" or ts["header_attrs"].get("type") != "TileSet":
            errors.append("TS_FLOODED_RELIQUARY.tres must be [gd_resource type=\"TileSet\"]")
            ts_ok = False
        if ts["header_attrs"].get("format") != "3":
            errors.append("TS_FLOODED_RELIQUARY.tres must use format=3")
            ts_ok = False

        tile_size = parse_vec2i(ts["resource_props"].get("tile_size", ""))
        if tile_size != (16, 16):
            errors.append(
                f"TS_FLOODED_RELIQUARY.tres tile_size={ts['resource_props'].get('tile_size')!r} (expected Vector2i(16, 16))"
            )
            ts_ok = False

        has_phys_layer_0 = any(k.startswith("physics_layer_0/") for k in ts["resource_props"])
        if not has_phys_layer_0:
            errors.append("TS_FLOODED_RELIQUARY.tres missing physics_layer_0 definition")
            ts_ok = False

        ext_by_id = {e.get("id", ""): e.get("path", "") for e in ts["ext_resources"]}
        expected_png = "res://assets/tilesets/TS_FLOODED_RELIQUARY.png"
        png_ext_ids = [eid for eid, p in ext_by_id.items() if p == expected_png]
        if not png_ext_ids:
            errors.append(f"TS_FLOODED_RELIQUARY.tres does not reference {expected_png}")
            ts_ok = False
        else:
            atlas_sources = [
                s for s in ts["sub_resources"].values()
                if s["attrs"].get("type") == "TileSetAtlasSource"
            ]
            if not atlas_sources:
                errors.append("TS_FLOODED_RELIQUARY.tres missing TileSetAtlasSource sub_resource")
                ts_ok = False
            else:
                matched_atlas = False
                for src in atlas_sources:
                    tex_m = EXT_RES_VAL_RE.match(src["props"].get("texture", ""))
                    if tex_m and tex_m.group(1) in png_ext_ids:
                        matched_atlas = True
                        reg = src["props"].get("texture_region_size")
                        if reg is not None and parse_vec2i(reg) != (16, 16):
                            errors.append(
                                f"TS_FLOODED_RELIQUARY.tres TileSetAtlasSource texture_region_size={reg!r} (expected Vector2i(16, 16))"
                            )
                            ts_ok = False
                if not matched_atlas:
                    errors.append(f"TS_FLOODED_RELIQUARY.tres TileSetAtlasSource does not bind {expected_png}")
                    ts_ok = False

        if ts_ok:
            passes.append("resources/tilesets/TS_FLOODED_RELIQUARY.tres validated (16x16, physics_layer_0, PNG atlas)")

    # 6. 10 SpriteFrames resources under resources/animations/*.tres
    art_spec_path = project_root / "design/art/art_spec.json"
    art_assets: dict[str, dict] = {}
    if not art_spec_path.is_file():
        errors.append("Missing design/art/art_spec.json")
    else:
        art_assets = json.loads(art_spec_path.read_text(encoding="utf-8")).get("assets", {})

    anim_ok_count = 0
    for stem in EXPECTED_ANIMATIONS:
        anim_path = project_root / "resources/animations" / f"{stem}.tres"
        if not anim_path.is_file():
            errors.append(f"Missing animation resource: resources/animations/{stem}.tres")
            continue

        parsed = parse_godot_text(anim_path)
        file_ok = True
        if parsed["header_type"] != "gd_resource" or parsed["header_attrs"].get("type") != "SpriteFrames":
            errors.append(f"resources/animations/{stem}.tres must be [gd_resource type=\"SpriteFrames\"]")
            file_ok = False
        if parsed["header_attrs"].get("format") != "3":
            errors.append(f"resources/animations/{stem}.tres must use format=3")
            file_ok = False
        if "animations" not in parsed["resource_props"]:
            errors.append(f"resources/animations/{stem}.tres missing 'animations' property in [resource]")
            file_ok = False

        ext_paths: dict[str, Path] = {}
        png_dims: dict[str, tuple[int, int]] = {}
        png_stems: dict[str, str] = {}
        for ext in parsed["ext_resources"]:
            eid = ext.get("id", "")
            rpath = ext.get("path", "")
            if not rpath.startswith("res://"):
                errors.append(f"resources/animations/{stem}.tres invalid ExtResource path: {rpath!r}")
                file_ok = False
                continue
            disk_path = project_root / rpath[6:]
            if not disk_path.is_file():
                errors.append(f"resources/animations/{stem}.tres missing ExtResource on disk: {rpath}")
                file_ok = False
                continue
            ext_paths[eid] = disk_path
            if disk_path.suffix.lower() == ".png":
                try:
                    png_dims[eid] = get_png_size(disk_path)
                    png_stems[eid] = disk_path.stem
                except Exception as exc:
                    errors.append(f"resources/animations/{stem}.tres failed reading PNG {rpath}: {exc}")
                    file_ok = False

        if not png_dims:
            errors.append(f"resources/animations/{stem}.tres references no PNG ExtResource")
            file_ok = False

        atlas_subs = [
            (sid, s) for sid, s in parsed["sub_resources"].items()
            if s["attrs"].get("type") == "AtlasTexture"
        ]
        if not atlas_subs:
            errors.append(f"resources/animations/{stem}.tres contains zero AtlasTexture sub_resources")
            file_ok = False

        for sid, sub in atlas_subs:
            atlas_raw = sub["props"].get("atlas", "")
            am = EXT_RES_VAL_RE.match(atlas_raw)
            if not am or am.group(1) not in png_dims:
                errors.append(
                    f"resources/animations/{stem}.tres sub_resource {sid} has invalid/missing PNG atlas={atlas_raw!r}"
                )
                file_ok = False
                continue
            eid = am.group(1)
            png_w, png_h = png_dims[eid]
            asset_id = png_stems[eid]
            spec = art_assets.get(asset_id) or art_assets.get(stem)
            if not spec:
                errors.append(f"art_spec.json missing entry for '{asset_id}' (used by {stem}.tres)")
                file_ok = False
                continue
            cell_w = int(spec["cell_w"])
            cell_h = int(spec["cell_h"])

            reg_raw = sub["props"].get("region", "")
            rect = parse_rect2(reg_raw)
            if rect is None:
                errors.append(
                    f"resources/animations/{stem}.tres sub_resource {sid} invalid region={reg_raw!r}"
                )
                file_ok = False
                continue
            rx, ry, rw, rh = rect
            if not (approx_eq(rw, cell_w) and approx_eq(rh, cell_h)):
                errors.append(
                    f"resources/animations/{stem}.tres sub_resource {sid} region size ({rw}x{rh}) "
                    f"!= art_spec.json cell ({cell_w}x{cell_h})"
                )
                file_ok = False
            if rx < 0 or ry < 0 or rx + rw > png_w or ry + rh > png_h:
                errors.append(
                    f"resources/animations/{stem}.tres sub_resource {sid} region Rect2({rx}, {ry}, {rw}, {rh}) "
                    f"exceeds PNG bounds ({png_w}x{png_h})"
                )
                file_ok = False
            elif not (approx_eq(rx % cell_w, 0) and approx_eq(ry % cell_h, 0)):
                errors.append(
                    f"resources/animations/{stem}.tres sub_resource {sid} region origin ({rx}, {ry}) "
                    f"is not aligned to {cell_w}x{cell_h} grid"
                )
                file_ok = False

        if file_ok:
            anim_ok_count += 1

    if anim_ok_count == len(EXPECTED_ANIMATIONS):
        passes.append(f"All {len(EXPECTED_ANIMATIONS)} SpriteFrames resources validated against art_spec.json and PNG bounds")

    # 7. R09_SunkenCistern.tscn + dungeon_data.json R09 row 13
    scene_path = project_root / "scenes/vertical_slice/R09_SunkenCistern.tscn"
    if not scene_path.is_file():
        errors.append("Missing scenes/vertical_slice/R09_SunkenCistern.tscn")
    else:
        raw_scene = scene_path.read_text(encoding="utf-8")
        sc = parse_godot_text(scene_path)
        sc_ok = True
        if sc["header_type"] != "gd_scene" or sc["header_attrs"].get("format") != "3":
            errors.append("R09_SunkenCistern.tscn must be [gd_scene ... format=3]")
            sc_ok = False
        if legacy_m5:
            if GD_REF_RE.search(raw_scene):
                errors.append("R09_SunkenCistern.tscn contains forbidden .gd script reference")
                sc_ok = False
            for n in sc["nodes"]:
                if "script" in n["props"]:
                    errors.append(f"R09_SunkenCistern.tscn node '{n['attrs'].get('name')}' has forbidden script property")
                    sc_ok = False

        scene_ext_by_id = {e.get("id", ""): e.get("path", "") for e in sc["ext_resources"]}
        nodes_by_name: dict[str, dict] = {}
        nodes_by_key: dict[tuple[str | None, str], dict] = {}
        for n in sc["nodes"]:
            nname = n["attrs"].get("name")
            nparent = n["attrs"].get("parent")
            if nname:
                nodes_by_name[nname] = n
                nodes_by_key[(nparent, nname)] = n

        if not legacy_m5:
            for n in sc["nodes"]:
                s_val = n["props"].get("script")
                if s_val:
                    sm = EXT_RES_VAL_RE.match(s_val)
                    if not sm or sm.group(1) not in scene_ext_by_id:
                        errors.append(
                            f"R09_SunkenCistern.tscn node '{n['attrs'].get('name')}' has unresolved script={s_val!r}"
                        )
                        sc_ok = False
                    else:
                        sp = scene_ext_by_id[sm.group(1)]
                        if not sp.startswith("res://") or not (project_root / sp[6:]).is_file():
                            errors.append(
                                f"R09_SunkenCistern.tscn node '{n['attrs'].get('name')}' script does not exist on disk: {sp}"
                            )
                            sc_ok = False

            for node_name, expected_script in EXPECTED_SCENE_SCRIPTS.items():
                node = nodes_by_name.get(node_name)
                if not node:
                    continue
                s_val = node["props"].get("script", "")
                sm = EXT_RES_VAL_RE.match(s_val)
                actual_script = scene_ext_by_id.get(sm.group(1), "") if sm else ""
                if actual_script != expected_script:
                    errors.append(
                        f"R09_SunkenCistern.tscn node '{node_name}' script={actual_script!r} (expected {expected_script!r})"
                    )
                    sc_ok = False

        for req_name, exp_parent in REQUIRED_SCENE_NODES.items():
            if req_name not in nodes_by_name:
                errors.append(f"R09_SunkenCistern.tscn missing required node: {req_name}")
                sc_ok = False
                continue
            actual_parent = nodes_by_name[req_name]["attrs"].get("parent")
            if actual_parent != exp_parent:
                errors.append(
                    f"R09_SunkenCistern.tscn node '{req_name}' parent={actual_parent!r} (expected {exp_parent!r})"
                )
                sc_ok = False

        def check_node_pos(node_name: str, exp_x: float, exp_y: float) -> None:
            nonlocal sc_ok
            node = nodes_by_name.get(node_name)
            if not node:
                return
            pos_raw = node["props"].get("position", "")
            vec = parse_vec2(pos_raw)
            if vec is None or not (approx_eq(vec[0], exp_x) and approx_eq(vec[1], exp_y)):
                errors.append(
                    f"R09_SunkenCistern.tscn node '{node_name}' position={pos_raw!r} "
                    f"(expected Vector2({exp_x:g}, {exp_y:g}))"
                )
                sc_ok = False

        check_node_pos("DOR_SECRET_WALL_N", 160, 0)
        check_node_pos("DOR_WOOD_OPEN_E", 312, 112)
        check_node_pos("Camera2D", 0, -24)

        cam = nodes_by_name.get("Camera2D")
        if cam:
            expected_limits = {
                "limit_left": 0,
                "limit_top": -24,
                "limit_right": 320,
                "limit_bottom": 240,
            }
            for lkey, lval in expected_limits.items():
                raw_lim = cam["props"].get(lkey)
                if raw_lim is None:
                    errors.append(f"R09_SunkenCistern.tscn Camera2D missing {lkey} (expected {lval})")
                    sc_ok = False
                else:
                    try:
                        if int(float(raw_lim)) != lval:
                            errors.append(
                                f"R09_SunkenCistern.tscn Camera2D {lkey}={raw_lim} (expected {lval})"
                            )
                            sc_ok = False
                    except ValueError:
                        errors.append(f"R09_SunkenCistern.tscn Camera2D invalid {lkey}={raw_lim!r}")
                        sc_ok = False

        # PLR_HERO/AnimatedSprite2D facing regression test
        plr_sprite = nodes_by_key.get(("WorldRoot/ActiveRoom/YSortEntities/PLR_HERO", "AnimatedSprite2D"))
        if not plr_sprite:
            errors.append("R09_SunkenCistern.tscn missing PLR_HERO/AnimatedSprite2D node")
            sc_ok = False
        else:
            pprops = plr_sprite["props"]
            anim_val = unquote_godot_str(pprops.get("animation", ""))
            auto_val = unquote_godot_str(pprops.get("autoplay", ""))
            flip_h = pprops.get("flip_h", "")
            if anim_val != "idle_side":
                errors.append(
                    f"R09_SunkenCistern.tscn PLR_HERO/AnimatedSprite2D animation={pprops.get('animation')!r} "
                    "(expected &'idle_side')"
                )
                sc_ok = False
            if auto_val != "idle_side":
                errors.append(
                    f"R09_SunkenCistern.tscn PLR_HERO/AnimatedSprite2D autoplay={pprops.get('autoplay')!r} "
                    "(expected 'idle_side')"
                )
                sc_ok = False
            if flip_h != "true":
                errors.append(
                    f"R09_SunkenCistern.tscn PLR_HERO/AnimatedSprite2D flip_h={flip_h!r} (expected true)"
                )
                sc_ok = False

        if sc_ok:
            if legacy_m5:
                passes.append(
                    f"scenes/vertical_slice/R09_SunkenCistern.tscn validated ({len(REQUIRED_SCENE_NODES)} required nodes, 0 .gd scripts, Camera2D, door coordinates & PLR_HERO idle_side flip_h=true)"
                )
            else:
                passes.append(
                    f"scenes/vertical_slice/R09_SunkenCistern.tscn validated ({len(REQUIRED_SCENE_NODES)} required nodes, {len(EXPECTED_SCENE_SCRIPTS)} M6 scripts attached, Camera2D, door coordinates & PLR_HERO idle_side flip_h=true)"
                )

    # dungeon_data.json R09 rows 9 & 13 sealed moat + BFS isolation regression test
    dungeon_path = project_root / "design/levels/dungeon_data.json"
    if not dungeon_path.is_file():
        errors.append("Missing design/levels/dungeon_data.json")
    else:
        ddata = json.loads(dungeon_path.read_text(encoding="utf-8"))
        rooms = ddata.get("rooms", {})
        r09 = rooms.get("R09") if isinstance(rooms, dict) else None
        if not isinstance(r09, dict):
            errors.append("dungeon_data.json missing rooms.R09")
        else:
            grid = r09.get("grid", [])
            grid_ok = True
            if not isinstance(grid, list) or len(grid) <= 13:
                errors.append("dungeon_data.json R09.grid missing row 9/13")
                grid_ok = False
            else:
                if grid[9] != "#~~~~~~......~~~~..#":
                    errors.append(
                        f"dungeon_data.json R09.grid[9]={grid[9]!r} (expected '#~~~~~~......~~~~..#')"
                    )
                    grid_ok = False
                if grid[13] != "#..P.~~.........P..#":
                    errors.append(
                        f"dungeon_data.json R09.grid[13]={grid[13]!r} (expected '#..P.~~.........P..#')"
                    )
                    grid_ok = False

                before_reach = bfs_grid_reachable(grid, (18, 6))
                if (3, 11) in before_reach or (3, 13) in before_reach:
                    errors.append(
                        "R09.grid SW moat isolation failed: (3,11) or (3,13) reachable from (18,6) without bridge"
                    )
                    grid_ok = False

                after_reach = bfs_grid_reachable(grid, (18, 6), bridge_tiles={(5, 11), (6, 11)})
                if (3, 11) not in after_reach or (3, 13) not in after_reach:
                    errors.append(
                        "R09.grid SW bridge traversal failed: (3,11) and (3,13) not both reachable with bridge at (5,11)&(6,11)"
                    )
                    grid_ok = False

            if grid_ok:
                passes.append(
                    "design/levels/dungeon_data.json R09 SW moat isolation & bridge BFS passed (rows 9 & 13 sealed; SW island gated by (5,11)&(6,11))"
                )

    # 8. VERTICAL_SLICE_SPEC.md, VERTICAL_SLICE_PREVIEW.png, MILESTONE_TRACKER.md
    spec_doc = project_root / "design/VERTICAL_SLICE_SPEC.md"
    if not spec_doc.is_file() or not spec_doc.read_text(encoding="utf-8").strip():
        errors.append("Missing or empty design/VERTICAL_SLICE_SPEC.md")
    else:
        passes.append("design/VERTICAL_SLICE_SPEC.md exists and is non-empty")

    tracker_doc = project_root / "production/MILESTONE_TRACKER.md"
    if not tracker_doc.is_file():
        errors.append("Missing production/MILESTONE_TRACKER.md")
    else:
        tracker_txt = tracker_doc.read_text(encoding="utf-8")
        if not (re.search(r'\bM5\b', tracker_txt) and re.search(r'(?i)Vertical\s+Slice\s+Design', tracker_txt)):
            errors.append("production/MILESTONE_TRACKER.md missing M5 ('Vertical Slice Design') entry")
        else:
            passes.append("production/MILESTONE_TRACKER.md contains M5 (Vertical Slice Design) entry")

    preview_png = project_root / "production/VERTICAL_SLICE_PREVIEW.png"
    if not preview_png.is_file():
        errors.append("Missing production/VERTICAL_SLICE_PREVIEW.png")
    else:
        try:
            pw, ph = get_png_size(preview_png)
            if (pw, ph) != (640, 480):
                errors.append(f"production/VERTICAL_SLICE_PREVIEW.png size {pw}x{ph} (expected 640x480)")
            else:
                passes.append("production/VERTICAL_SLICE_PREVIEW.png exists (640x480 PNG)")
        except Exception as exc:
            errors.append(f"production/VERTICAL_SLICE_PREVIEW.png unreadable: {exc}")

    # 9. Global ExtResource res:// resolution across ALL .tres and .tscn files
    res_files = sorted(
        p for p in project_root.rglob("*")
        if p.is_file()
        and p.suffix.lower() in (".tres", ".tscn")
        and ".godot" not in p.relative_to(project_root).parts
    )
    ext_checked = 0
    ext_ok = True
    for rf in res_files:
        rel_rf = rf.relative_to(project_root).as_posix()
        txt = rf.read_text(encoding="utf-8")
        if legacy_m5 and GD_REF_RE.search(txt):
            errors.append(f"{rel_rf} contains forbidden .gd reference")
            ext_ok = False
        parsed = parse_godot_text(rf)
        for ext in parsed["ext_resources"]:
            rpath = ext.get("path", "")
            ext_checked += 1
            if not rpath.startswith("res://"):
                errors.append(f"{rel_rf} has non-res:// ExtResource path: {rpath!r}")
                ext_ok = False
                continue
            target = project_root / rpath[6:]
            if not target.is_file():
                errors.append(f"{rel_rf} unresolved ExtResource: {rpath}")
                ext_ok = False
    if res_files and ext_ok:
        passes.append(f"All {ext_checked} ExtResource res:// path(s) across {len(res_files)} .tres/.tscn file(s) resolve on disk")

    return passes, errors


def main() -> int:
    default_root = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(
        description="Validate Vertical Slice deliverables (M6 default, --m5 legacy mode)."
    )
    parser.add_argument(
        "--project-root",
        type=Path,
        default=default_root,
        help="Path to the Godot project root (defaults to repo root).",
    )
    parser.add_argument(
        "--m5",
        action="store_true",
        help="Run legacy Milestone 5 scriptless checks instead of Milestone 6 checks.",
    )
    args = parser.parse_args()
    project_root = args.project_root.resolve()

    if not project_root.is_dir():
        print(f"[FAIL] Project root directory not found: {project_root}", file=sys.stderr)
        return 1

    passes, errors = validate(project_root, legacy_m5=args.m5)

    for p in passes:
        print(f"[PASS] {p}")

    if errors:
        print(f"\n[FAIL] Vertical slice validation failed with {len(errors)} issue(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"\n[PASS] Vertical slice validation succeeded ({len(passes)} check groups passed, 0 errors).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
