#!/usr/bin/env python3
"""
Crypt of the Forgotten — Milestone 7 Full Dungeon Validator
Deterministic black-box structural & parity validator for SPEC.md M7 contracts.
"""

from __future__ import annotations

import argparse
import ast
import json
import re
import struct
import subprocess
import sys
from pathlib import Path

try:
    from PIL import Image
except ImportError:  # pragma: no cover
    Image = None  # type: ignore[assignment]


ATTR_RE = re.compile(r'([A-Za-z0-9_]+)\s*=\s*("([^"]*)"|\[[^\]]*\]|[A-Za-z0-9_]+\([^)]*\)|[^\s\]]+)')
VEC2I_RE = re.compile(r'^Vector2i\(\s*([-+]?\d+)\s*,\s*([-+]?\d+)\s*\)$')
RECT2_RE = re.compile(
    r'^Rect2\(\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*,\s*([-+]?\d+(?:\.\d+)?)\s*\)$'
)
EXT_RES_VAL_RE = re.compile(r'^ExtResource\(\s*"([^"]+)"\s*\)$')
CLASS_NAME_RE = re.compile(r'^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)\b', re.MULTILINE)
TILE_POLY_RE = re.compile(r'^(\d+):(\d+)/0/physics_layer_0/polygon_0/points$')
TILE_CELL_RE = re.compile(r'^(\d+):(\d+)/0$')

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

EXPECTED_INPUT_ACTIONS_16 = [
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
    "inventory",
    "use_heal_vial",
    "use_mana_flask",
    "toggle_skill",
]

EXPECTED_TILESETS: dict[str, dict] = {
    "TS_CRYPT_STONE": {
        "png": "res://assets/tilesets/TS_CRYPT_STONE.png",
        "row3_solid_start": 4,
    },
    "TS_FLOODED_RELIQUARY": {
        "png": "res://assets/tilesets/TS_FLOODED_RELIQUARY.png",
        "row3_solid_start": 8,
    },
    "TS_SANCTUM_MARBLE": {
        "png": "res://assets/tilesets/TS_SANCTUM_MARBLE.png",
        "row3_solid_start": 4,
    },
}

# Exact animation contracts for all 21 SpriteFrames .tres files (10 M5 + 11 M7)
EXPECTED_SPRITE_FRAMES: dict[str, dict[str, tuple[int, float, bool]]] = {
    "PLR_HERO": {
        "idle_down": (2, 4.0, True),
        "idle_up": (2, 4.0, True),
        "idle_side": (2, 4.0, True),
        "spin_charge": (2, 8.0, True),
        "walk_down": (6, 10.0, True),
        "roll_down": (2, 10.0, False),
        "walk_up": (6, 10.0, True),
        "roll_up": (2, 10.0, False),
        "walk_side": (6, 10.0, True),
        "roll_side": (2, 10.0, False),
        "attack_down": (4, 14.0, False),
        "attack_up": (4, 14.0, False),
        "attack_side": (4, 14.0, False),
        "guard": (1, 1.0, False),
        "hurt": (1, 8.0, False),
        "death": (2, 8.0, False),
    },
    "ENM_SLIME_OOZE": {
        "idle": (6, 8.0, True),
        "telegraph_lunge": (6, 12.0, False),
        "hurt_die": (6, 10.0, False),
    },
    "ENM_BONE_ARCHER": {
        "idle": (4, 4.0, True),
        "move": (6, 8.0, True),
        "telegraph_shoot": (5, 14.0, False),
        "arrow_projectile": (1, 1.0, False),
        "hurt_die": (6, 10.0, False),
    },
    "PRP_TORCH_SCONCE": {
        "flicker": (4, 8.0, True),
    },
    "TRP_DART_WALL": {
        "idle": (1, 1.0, False),
        "warning": (1, 1.0, False),
        "fire": (1, 10.0, False),
        "dart_projectile": (1, 1.0, False),
    },
    "VFX_SLASH_ARC": {"play": (4, 18.0, False)},
    "VFX_HIT_SPARK": {"play": (4, 20.0, False)},
    "VFX_DUST_PUFF": {"play": (4, 12.0, False)},
    "VFX_TORCH_FLAME": {"play": (6, 14.0, False)},
    "VFX_DEATH_POOF": {"play": (6, 12.0, False)},
    "ENM_SKELETON": {
        "idle": (4, 4.0, True),
        "move": (6, 9.0, True),
        "telegraph": (2, 4.0, False),
        "attack": (3, 14.0, False),
        "recover": (1, 1.0, False),
        "hurt_die": (6, 10.0, False),
    },
    "ENM_GARGOYLE": {
        "dormant": (1, 1.0, False),
        "wake": (3, 10.0, False),
        "idle": (2, 6.0, True),
        "move": (6, 10.0, True),
        "telegraph": (3, 6.0, False),
        "swoop": (2, 15.0, False),
        "stun": (1, 1.0, False),
        "hurt_die": (6, 10.0, False),
    },
    "ENM_WRAITH": {
        "idle": (6, 6.0, True),
        "move": (6, 8.0, True),
        "telegraph": (3, 5.0, False),
        "cast": (2, 12.0, False),
        "teleport": (1, 1.0, False),
        "hurt_die": (6, 10.0, False),
    },
    "ENM_WARDEN_KNIGHT": {
        "idle": (4, 5.0, True),
        "block": (2, 8.0, False),
        "move": (6, 8.0, True),
        "telegraph_sweep": (2, 4.0, False),
        "sweep": (1, 12.0, False),
        "telegraph_slam": (2, 4.0, False),
        "slam": (1, 12.0, False),
        "fire_stagger": (2, 6.0, True),
        "hurt_die": (4, 9.0, False),
    },
    "BOSS_FORGOTTEN_KING": {
        "idle": (6, 6.0, True),
        "idle_p3": (2, 6.0, True),
        "telegraph_cleave": (3, 6.0, False),
        "cleave": (2, 14.0, False),
        "cleave_reverse": (3, 14.0, False),
        "telegraph_lunge": (3, 6.0, False),
        "lunge": (3, 14.0, False),
        "blink": (2, 10.0, False),
        "roar": (2, 6.0, True),
        "cast": (2, 12.0, False),
        "leap": (2, 8.0, False),
        "slam": (2, 12.0, False),
        "exhausted": (3, 6.0, True),
        "death": (5, 10.0, False),
    },
    "PRP_BRAZIER": {
        "unlit": (1, 1.0, False),
        "lit": (3, 8.0, True),
    },
    "PRP_SHRINE_HEAL": {
        "idle": (4, 6.0, True),
    },
    "TRP_FLOOR_SPIKES": {
        "idle": (1, 1.0, False),
        "warning": (1, 1.0, False),
        "active": (2, 8.0, True),
    },
    "TRP_POISON_VENT": {
        "idle": (1, 1.0, False),
        "warning": (1, 1.0, False),
        "active": (2, 8.0, True),
    },
    "VFX_DARK_BOLT": {"play": (4, 12.0, True)},
    "VFX_HEAL_GLOW": {"play": (6, 10.0, False)},
}

EXPECTED_M7_SCRIPTS = [
    "scripts/autoload/game_state.gd",
    "scripts/autoload/audio_manager.gd",
    "scripts/audio/room_audio_controller.gd",
    "scripts/combat/projectile.gd",
    "scripts/data/dungeon_data.gd",
    "scripts/enemies/boss_forgotten_king.gd",
    "scripts/enemies/enemy_bone_archer.gd",
    "scripts/enemies/enemy_gargoyle.gd",
    "scripts/enemies/enemy_skeleton.gd",
    "scripts/enemies/enemy_slime_ooze.gd",
    "scripts/enemies/enemy_warden_knight.gd",
    "scripts/enemies/enemy_wraith.gd",
    "scripts/player/player_hero.gd",
    "scripts/props/door_locked.gd",
    "scripts/props/door_secret_wall.gd",
    "scripts/props/door_stairs.gd",
    "scripts/props/door_wood_open.gd",
    "scripts/props/pickup_item.gd",
    "scripts/props/prop_brazier.gd",
    "scripts/props/prop_chest_ornate.gd",
    "scripts/props/prop_chest_wood.gd",
    "scripts/props/prop_crate.gd",
    "scripts/props/prop_lever_switch.gd",
    "scripts/props/prop_lore_tablet.gd",
    "scripts/props/prop_pressure_plate.gd",
    "scripts/props/prop_push_block.gd",
    "scripts/props/prop_sarcophagus.gd",
    "scripts/props/prop_shrine_heal.gd",
    "scripts/props/prop_urn.gd",
    "scripts/rooms/dungeon_controller.gd",
    "scripts/rooms/r09_sunken_cistern.gd",
    "scripts/rooms/room_builder.gd",
    "scripts/traps/trap_dart_wall.gd",
    "scripts/traps/trap_floor_spikes.gd",
    "scripts/traps/trap_poison_vent.gd",
    "scripts/ui/game_over_overlay.gd",
    "scripts/ui/hud_controller.gd",
    "scripts/ui/lore_popup.gd",
    "scripts/ui/pause_menu.gd",
    "scripts/ui/shrine_menu.gd",
    "scripts/ui/title_screen.gd",
    "scripts/ui/victory_screen.gd",
    "scripts/vfx/vfx_oneshot.gd",
]

EXPECTED_SCENES = {
    "scenes/ui/TitleScreen.tscn": {
        "root_name": "TitleScreen",
        "required_nodes": {
            "TitleScreen": None,
            "Background": ".",
            "TitleLogo": ".",
            "MenuPanel": ".",
        },
        "scripts": {
            "TitleScreen": "res://scripts/ui/title_screen.gd",
        },
    },
    "scenes/game/DungeonGame.tscn": {
        "root_name": "DungeonGame",
        "required_nodes": {
            "DungeonGame": None,
            "WorldRoot": ".",
            "ActiveRoom": "WorldRoot",
            "GroundLayer": "WorldRoot/ActiveRoom",
            "BridgeLayer": "WorldRoot/ActiveRoom",
            "WallDecalLayer": "WorldRoot/ActiveRoom",
            "YSortEntities": "WorldRoot/ActiveRoom",
            "PLR_HERO": "WorldRoot/ActiveRoom/YSortEntities",
            "WallCapLayer": "WorldRoot/ActiveRoom",
            "LightingVFXLayer": "WorldRoot/ActiveRoom",
            "Camera2D": ".",
            "HUDLayer": ".",
            "PauseMenu": ".",
            "ShrineMenu": ".",
            "LorePopup": ".",
            "GameOverOverlay": ".",
        },
        "scripts": {
            "DungeonGame": "res://scripts/rooms/dungeon_controller.gd",
            "PLR_HERO": "res://scripts/player/player_hero.gd",
            "HUDLayer": "res://scripts/ui/hud_controller.gd",
            "PauseMenu": "res://scripts/ui/pause_menu.gd",
            "ShrineMenu": "res://scripts/ui/shrine_menu.gd",
            "LorePopup": "res://scripts/ui/lore_popup.gd",
            "GameOverOverlay": "res://scripts/ui/game_over_overlay.gd",
        },
    },
    "scenes/ui/VictoryScreen.tscn": {
        "root_name": "VictoryScreen",
        "required_nodes": {
            "VictoryScreen": None,
            "Background": ".",
            "AppraisalPanel": ".",
        },
        "scripts": {
            "VictoryScreen": "res://scripts/ui/victory_screen.gd",
        },
    },
    "scenes/vertical_slice/R09_SunkenCistern.tscn": {
        "root_name": "R09_SunkenCistern",
        "required_nodes": {
            "R09_SunkenCistern": None,
            "WorldRoot": ".",
            "ActiveRoom": "WorldRoot",
            "PLR_HERO": "WorldRoot/ActiveRoom/YSortEntities",
            "HUDLayer": ".",
            "Camera2D": ".",
        },
        "scripts": {
            "R09_SunkenCistern": "res://scripts/rooms/r09_sunken_cistern.gd",
        },
    },
}

EXPECTED_SFX_18 = [
    "SFX_PLAYER_STEP",
    "SFX_SWORD_SWING",
    "SFX_SWORD_HIT",
    "SFX_PLAYER_HURT",
    "SFX_SHIELD_BLOCK",
    "SFX_LANTERN_IGNITE",
    "SFX_ENEMY_HIT",
    "SFX_ENEMY_DIE",
    "SFX_BONE_ARROW",
    "SFX_WRAITH_CAST",
    "SFX_BOSS_ROAR",
    "SFX_DOOR_OPEN",
    "SFX_DOOR_LOCKED",
    "SFX_CHEST_OPEN",
    "SFX_ITEM_PICKUP",
    "SFX_PUZZLE_SOLVED",
    "SFX_TRAP_TRIGGER",
    "SFX_UI_SELECT",
]

EXPECTED_BGM_5 = [
    "BGM_TITLE",
    "BGM_FLOOR1_VESTIBULE",
    "BGM_FLOOR2_RELIQUARY",
    "BGM_FLOOR3_SANCTUM",
    "BGM_BOSS_KING",
]

EXPECTED_AMB_3 = [
    "AMB_WIND_HOLLOW",
    "AMB_CRYPT_DRIP",
    "AMB_SANCTUM_HUM",
]

EXPECTED_ITEMS_18 = [
    "WPN_RUSTED_BLADE",
    "WPN_CRYPT_LANTERN",
    "WPN_RUNED_LONGSWORD",
    "ARM_LEATHER_MAIL",
    "SHD_IRON_BUCKLER",
    "ARM_WARDEN_PLATE",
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
]

PROHIBITED_FILENAMES = {"package.json", "package-lock.json", "pnpm-lock.yaml", "yarn.lock", "tsconfig.json"}
PROHIBITED_SUFFIXES = {".js", ".ts", ".tsx", ".jsx", ".cs"}
PROHIBITED_3D_RE = re.compile(r'\b(Node3D|MeshInstance3D|Camera3D|CharacterBody3D|RigidBody3D|Area3D)\b')


def approx_eq(a: float, b: float, tol: float = 1e-4) -> bool:
    return abs(a - b) <= tol


def get_png_size(path: Path) -> tuple[int, int]:
    if Image is not None:
        with Image.open(path) as im:
            return im.width, im.height
    raw = path.read_bytes()
    if len(raw) < 24 or raw[:8] != b"\x89PNG\r\n\x1a\n" or raw[12:16] != b"IHDR":
        raise ValueError(f"Not a valid PNG file: {path}")
    return struct.unpack(">II", raw[16:24])


def unquote_godot_str(val: str) -> str:
    s = val.strip()
    if s.startswith('&"') and s.endswith('"'):
        return s[2:-1]
    if s.startswith('"') and s.endswith('"'):
        return s[1:-1]
    return s


def parse_attrs(header_inner: str) -> dict[str, str]:
    attrs: dict[str, str] = {}
    for m in ATTR_RE.finditer(header_inner):
        key = m.group(1)
        val = m.group(3) if m.group(3) is not None else m.group(2)
        attrs[key] = val
    return attrs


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


def parse_godot_text(path: Path) -> dict:
    lines = path.read_text(encoding="utf-8").splitlines()
    header_type: str | None = None
    header_attrs: dict[str, str] = {}
    ext_resources: list[dict] = []
    sub_resources: dict[str, dict] = {}
    resource_props: dict[str, str] = {}
    nodes: list[dict] = []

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
                current_target = None
            elif tag == "ext_resource":
                ext_resources.append(attrs)
                current_target = None
            elif tag == "sub_resource":
                sub_id = attrs.get("id", "")
                props: dict[str, str] = {}
                sub_resources[sub_id] = {"attrs": attrs, "props": props}
                current_target = props
            elif tag == "resource":
                current_target = resource_props
            elif tag == "node":
                props = {}
                nodes.append({"attrs": attrs, "props": props})
                current_target = props
            else:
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


def parse_spriteframes_animations(raw_text: str) -> list[dict]:
    m = re.search(r'(?m)^animations\s*=\s*\[', raw_text)
    if not m:
        return []
    start_idx = m.end() - 1
    depth = 0
    in_str = False
    escaped = False
    end_idx = -1
    for i in range(start_idx, len(raw_text)):
        ch = raw_text[i]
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
            if ch == "[":
                depth += 1
            elif ch == "]":
                depth -= 1
                if depth == 0:
                    end_idx = i + 1
                    break
    if end_idx < 0:
        return []
    arr_str = raw_text[start_idx:end_idx]
    arr_str = re.sub(r'&"([^"]*)"', r'"\1"', arr_str)
    arr_str = re.sub(r'SubResource\(\s*"([^"]+)"\s*\)', r'"\1"', arr_str)
    arr_str = re.sub(r'\btrue\b', 'True', arr_str)
    arr_str = re.sub(r'\bfalse\b', 'False', arr_str)
    data = ast.literal_eval(arr_str)
    return data if isinstance(data, list) else []


def extract_gd_const(text: str, name: str):
    pat = re.compile(rf'^const\s+{re.escape(name)}\s*(?::\s*[^=]+)?=\s*', re.MULTILINE)
    m = pat.search(text)
    if not m:
        raise KeyError(f"Missing const {name} in dungeon_data.gd")
    idx = m.end()
    while idx < len(text) and text[idx] in " \t":
        idx += 1
    first = text[idx]
    if first in "[{":
        open_ch = first
        close_ch = "]" if open_ch == "[" else "}"
        depth = 0
        in_str = False
        escaped = False
        end_idx = -1
        for i in range(idx, len(text)):
            ch = text[i]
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
                if ch == open_ch:
                    depth += 1
                elif ch == close_ch:
                    depth -= 1
                    if depth == 0:
                        end_idx = i + 1
                        break
        raw_expr = text[idx:end_idx]
    else:
        eol = text.find("\n", idx)
        raw_expr = text[idx:] if eol < 0 else text[idx:eol]
        raw_expr = raw_expr.strip()

    py_expr = re.sub(r'\bVector2i\s*\(\s*([^,]+?)\s*,\s*([^)]+?)\s*\)', r'[\1, \2]', raw_expr)
    py_expr = re.sub(r'\bVector2\s*\(\s*([^,]+?)\s*,\s*([^)]+?)\s*\)', r'[\1, \2]', py_expr)
    py_expr = re.sub(r'&"([^"]*)"', r'"\1"', py_expr)
    py_expr = re.sub(r'\btrue\b', 'True', py_expr)
    py_expr = re.sub(r'\bfalse\b', 'False', py_expr)
    return ast.literal_eval(py_expr)


def expected_solid_cells(row3_solid_start: int) -> set[tuple[int, int]]:
    solid: set[tuple[int, int]] = set()
    for c in range(16):
        solid.add((c, 0))
        solid.add((c, 1))
        solid.add((c, 8))
        solid.add((c, 9))
    for c in range(0, 8):
        solid.add((c, 2))
    for c in range(12, 16):
        solid.add((c, 2))
    for c in range(row3_solid_start, 16):
        solid.add((c, 3))
    for c in range(0, 4):
        solid.add((c, 13))
    for c in range(8, 12):
        solid.add((c, 13))
    return solid


def validate(project_root: Path) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    passes: list[str] = []

    # 1. project.godot (TitleScreen, autoloads, display, audio, 8 physics layers, 16 input actions)
    proj_path = project_root / "project.godot"
    if not proj_path.is_file():
        errors.append("Missing project.godot")
    else:
        sec = parse_ini_sections(proj_path)
        proj_ok = True
        main_scene = unquote_godot_str(sec.get("application", {}).get("run/main_scene", ""))
        if main_scene != "res://scenes/ui/TitleScreen.tscn":
            errors.append(
                f"project.godot run/main_scene={main_scene!r} (expected 'res://scenes/ui/TitleScreen.tscn')"
            )
            proj_ok = False

        autoloads = sec.get("autoload", {})
        for al_name, al_path in (
            ("GameState", "*res://scripts/autoload/game_state.gd"),
            ("AudioManager", "*res://scripts/autoload/audio_manager.gd"),
        ):
            actual = unquote_godot_str(autoloads.get(al_name, ""))
            if actual != al_path:
                errors.append(f"project.godot [autoload] {al_name}={actual!r} (expected {al_path!r})")
                proj_ok = False

        disp = sec.get("display", {})
        expected_disp = {
            "window/size/viewport_width": "320",
            "window/size/viewport_height": "240",
            "window/size/window_width_override": "1280",
            "window/size/window_height_override": "960",
            "window/stretch/mode": '"viewport"',
            "window/stretch/scale_mode": '"integer"',
        }
        for dk, dv in expected_disp.items():
            if disp.get(dk) != dv:
                errors.append(f"project.godot [display] {dk}={disp.get(dk)!r} (expected {dv!r})")
                proj_ok = False

        bus_layout = unquote_godot_str(sec.get("audio", {}).get("buses/default_bus_layout", ""))
        if bus_layout != "res://resources/audio/default_bus_layout.tres":
            errors.append(f"project.godot [audio] buses/default_bus_layout={bus_layout!r}")
            proj_ok = False

        layers = sec.get("layer_names", {})
        for lk, lv in EXPECTED_PHYSICS_LAYERS.items():
            if unquote_godot_str(layers.get(lk, "")) != lv:
                errors.append(f"project.godot [layer_names] {lk}={layers.get(lk)!r} (expected {lv!r})")
                proj_ok = False

        inputs = sec.get("input", {})
        missing_inputs = [act for act in EXPECTED_INPUT_ACTIONS_16 if act not in inputs]
        if missing_inputs:
            errors.append(f"project.godot [input] missing action(s): {', '.join(missing_inputs)}")
            proj_ok = False

        if proj_ok:
            passes.append(
                "project.godot validated (TitleScreen.tscn main_scene, 2 autoloads, 320x240 integer 4x display, 8 layers, 16 input actions)"
            )

    # 2. All 3 TileSets
    ts_ok_cnt = 0
    for ts_name, ts_meta in EXPECTED_TILESETS.items():
        ts_path = project_root / "resources/tilesets" / f"{ts_name}.tres"
        if not ts_path.is_file():
            errors.append(f"Missing TileSet resource: resources/tilesets/{ts_name}.tres")
            continue
        parsed = parse_godot_text(ts_path)
        ok = True
        if parsed["header_type"] != "gd_resource" or parsed["header_attrs"].get("type") != "TileSet":
            errors.append(f"{ts_name}.tres is not [gd_resource type=\"TileSet\"]")
            ok = False
        if parsed["header_attrs"].get("format") != "3":
            errors.append(f"{ts_name}.tres must use format=3")
            ok = False
        if parse_vec2i(parsed["resource_props"].get("tile_size", "")) != (16, 16):
            errors.append(f"{ts_name}.tres tile_size != Vector2i(16, 16)")
            ok = False
        if parsed["resource_props"].get("physics_layer_0/collision_layer") != "1":
            errors.append(f"{ts_name}.tres physics_layer_0/collision_layer != 1")
            ok = False

        ext_by_id = {e.get("id", ""): e.get("path", "") for e in parsed["ext_resources"]}
        expected_png = ts_meta["png"]
        png_disk = project_root / expected_png[6:]
        if not png_disk.is_file():
            errors.append(f"{ts_name}.tres missing PNG on disk: {expected_png}")
            ok = False
        png_ids = [eid for eid, p in ext_by_id.items() if p == expected_png]
        if not png_ids:
            errors.append(f"{ts_name}.tres does not reference {expected_png}")
            ok = False
        else:
            atlas_subs = [
                s for s in parsed["sub_resources"].values()
                if s["attrs"].get("type") == "TileSetAtlasSource"
            ]
            if not atlas_subs:
                errors.append(f"{ts_name}.tres missing TileSetAtlasSource")
                ok = False
            else:
                src = atlas_subs[0]
                tex_m = EXT_RES_VAL_RE.match(src["props"].get("texture", ""))
                if not tex_m or tex_m.group(1) not in png_ids:
                    errors.append(f"{ts_name}.tres TileSetAtlasSource does not bind {expected_png}")
                    ok = False
                if parse_vec2i(src["props"].get("texture_region_size", "")) != (16, 16):
                    errors.append(f"{ts_name}.tres texture_region_size != Vector2i(16, 16)")
                    ok = False

                defined_cells: set[tuple[int, int]] = set()
                solid_cells: set[tuple[int, int]] = set()
                for k in src["props"]:
                    pm = TILE_POLY_RE.match(k)
                    if pm:
                        solid_cells.add((int(pm.group(1)), int(pm.group(2))))
                    cm = TILE_CELL_RE.match(k)
                    if cm:
                        defined_cells.add((int(cm.group(1)), int(cm.group(2))))

                exp_solid = expected_solid_cells(ts_meta["row3_solid_start"])
                if len(defined_cells) != 256:
                    errors.append(f"{ts_name}.tres defines {len(defined_cells)} atlas cells (expected 256)")
                    ok = False
                if solid_cells != exp_solid:
                    missing_s = sorted(exp_solid - solid_cells)
                    extra_s = sorted(solid_cells - exp_solid)
                    errors.append(
                        f"{ts_name}.tres solid collision cells mismatch SPEC 2.1 (missing={missing_s[:6]}, extra={extra_s[:6]})"
                    )
                    ok = False
        if ok:
            ts_ok_cnt += 1

    if ts_ok_cnt == len(EXPECTED_TILESETS):
        passes.append(
            f"All {len(EXPECTED_TILESETS)} TileSet resources validated (16x16, 256 cells, physics_layer_0 solid/non-solid parity)"
        )

    # 3. All 21 SpriteFrames resources
    art_spec_path = project_root / "design/art/art_spec.json"
    art_assets: dict[str, dict] = {}
    if not art_spec_path.is_file():
        errors.append("Missing design/art/art_spec.json")
    else:
        art_assets = json.loads(art_spec_path.read_text(encoding="utf-8")).get("assets", {})

    anim_ok_cnt = 0
    for stem, exp_anims in EXPECTED_SPRITE_FRAMES.items():
        anim_path = project_root / "resources/animations" / f"{stem}.tres"
        if not anim_path.is_file():
            errors.append(f"Missing SpriteFrames resource: resources/animations/{stem}.tres")
            continue
        raw_text = anim_path.read_text(encoding="utf-8")
        parsed = parse_godot_text(anim_path)
        ok = True
        if parsed["header_type"] != "gd_resource" or parsed["header_attrs"].get("type") != "SpriteFrames":
            errors.append(f"{stem}.tres must be [gd_resource type=\"SpriteFrames\"]")
            ok = False

        png_dims: dict[str, tuple[int, int]] = {}
        png_stems: dict[str, str] = {}
        for ext in parsed["ext_resources"]:
            eid = ext.get("id", "")
            rpath = ext.get("path", "")
            if not rpath.startswith("res://"):
                errors.append(f"{stem}.tres invalid ExtResource path: {rpath!r}")
                ok = False
                continue
            disk = project_root / rpath[6:]
            if not disk.is_file():
                errors.append(f"{stem}.tres missing ExtResource on disk: {rpath}")
                ok = False
                continue
            if disk.suffix.lower() == ".png":
                png_dims[eid] = get_png_size(disk)
                png_stems[eid] = disk.stem

        atlas_subs = {
            sid: s for sid, s in parsed["sub_resources"].items()
            if s["attrs"].get("type") == "AtlasTexture"
        }
        if not atlas_subs:
            errors.append(f"{stem}.tres contains 0 AtlasTexture sub_resources")
            ok = False

        for sid, sub in atlas_subs.items():
            am = EXT_RES_VAL_RE.match(sub["props"].get("atlas", ""))
            if not am or am.group(1) not in png_dims:
                errors.append(f"{stem}.tres sub_resource {sid} invalid atlas={sub['props'].get('atlas')!r}")
                ok = False
                continue
            eid = am.group(1)
            png_w, png_h = png_dims[eid]
            spec = art_assets.get(png_stems[eid]) or art_assets.get(stem)
            if not spec:
                errors.append(f"art_spec.json missing entry for {stem}")
                ok = False
                continue
            cw, ch = int(spec["cell_w"]), int(spec["cell_h"])
            rect = parse_rect2(sub["props"].get("region", ""))
            if rect is None:
                errors.append(f"{stem}.tres {sid} invalid region")
                ok = False
                continue
            rx, ry, rw, rh = rect
            if not (approx_eq(rw, cw) and approx_eq(rh, ch)):
                errors.append(f"{stem}.tres {sid} region {rw}x{rh} != {cw}x{ch}")
                ok = False
            if rx < 0 or ry < 0 or rx + rw > png_w or ry + rh > png_h:
                errors.append(f"{stem}.tres {sid} region out of PNG bounds ({png_w}x{png_h})")
                ok = False
            elif not (approx_eq(rx % cw, 0) and approx_eq(ry % ch, 0)):
                errors.append(f"{stem}.tres {sid} region ({rx}, {ry}) misaligned to {cw}x{ch}")
                ok = False

        parsed_anims = parse_spriteframes_animations(raw_text)
        actual_map: dict[str, tuple[int, float, bool]] = {}
        for anim_entry in parsed_anims:
            if not isinstance(anim_entry, dict):
                continue
            aname = str(anim_entry.get("name", ""))
            frames = anim_entry.get("frames", [])
            spd = float(anim_entry.get("speed", 0.0))
            loop = bool(anim_entry.get("loop", False))
            actual_map[aname] = (len(frames), spd, loop)
            for fr in frames:
                if isinstance(fr, dict):
                    tex_id = str(fr.get("texture", ""))
                    if tex_id not in atlas_subs:
                        errors.append(f"{stem}.tres anim '{aname}' references unknown SubResource {tex_id!r}")
                        ok = False

        if set(actual_map.keys()) != set(exp_anims.keys()):
            errors.append(
                f"{stem}.tres animations mismatch: missing={sorted(set(exp_anims) - set(actual_map))}, extra={sorted(set(actual_map) - set(exp_anims))}"
            )
            ok = False
        else:
            for aname, (exp_cnt, exp_fps, exp_loop) in exp_anims.items():
                act_cnt, act_fps, act_loop = actual_map[aname]
                if act_cnt != exp_cnt or not approx_eq(act_fps, exp_fps) or act_loop != exp_loop:
                    errors.append(
                        f"{stem}.tres anim '{aname}'=({act_cnt} frames, {act_fps} fps, loop={act_loop}) "
                        f"!= expected ({exp_cnt}, {exp_fps}, loop={exp_loop})"
                    )
                    ok = False

        if ok:
            anim_ok_cnt += 1

    if anim_ok_cnt == len(EXPECTED_SPRITE_FRAMES):
        passes.append(
            f"All {len(EXPECTED_SPRITE_FRAMES)} SpriteFrames resources validated (animation names, frame counts, fps, loop, art_spec.json bounds)"
        )

    # 4. dungeon_data.gd 100% parity with design/levels/dungeon_data.json
    json_path = project_root / "design/levels/dungeon_data.json"
    gd_path = project_root / "scripts/data/dungeon_data.gd"
    if not json_path.is_file() or not gd_path.is_file():
        errors.append("Missing design/levels/dungeon_data.json or scripts/data/dungeon_data.gd")
    else:
        jdata = json.loads(json_path.read_text(encoding="utf-8"))
        gd_text = gd_path.read_text(encoding="utf-8")
        parity_ok = True
        try:
            for jkey, gdconst in (
                ("title", "TITLE"),
                ("version", "VERSION"),
                ("tile_size_px", "TILE_SIZE_PX"),
                ("viewport_px", "VIEWPORT_PX"),
                ("starting_items", "STARTING_ITEMS"),
                ("tile_legend", "TILE_LEGEND"),
                ("puzzles", "PUZZLES"),
                ("connections", "CONNECTIONS"),
            ):
                gd_val = extract_gd_const(gd_text, gdconst)
                if gd_val != jdata.get(jkey):
                    errors.append(f"dungeon_data.gd {gdconst} differs from dungeon_data.json '{jkey}'")
                    parity_ok = False

            gd_rooms = extract_gd_const(gd_text, "ROOMS")
            j_rooms = jdata.get("rooms", {})
            if set(gd_rooms.keys()) != set(j_rooms.keys()) or len(gd_rooms) != 20:
                errors.append(
                    f"dungeon_data.gd ROOMS keys mismatch ({len(gd_rooms)} vs {len(j_rooms)} in JSON)"
                )
                parity_ok = False
            else:
                for rid in sorted(j_rooms.keys()):
                    jr = j_rooms[rid]
                    gr = gd_rooms[rid]
                    for field in (
                        "id", "name", "floor", "tileset", "width", "height",
                        "viewport_mode", "enemies", "items", "props", "traps",
                        "doors", "stairs", "bosses", "drops", "puzzles",
                        "secret_room", "optional", "grid", "bgm", "ambience",
                        "camera_mode", "connections", "boss", "pickups",
                    ):
                        if field in jr and gr.get(field) != jr.get(field):
                            errors.append(f"dungeon_data.gd ROOMS['{rid}']['{field}'] differs from JSON")
                            parity_ok = False
                    if "spawn_point" in jr and gr.get("spawn_point") != jr.get("spawn_point"):
                        errors.append(f"dungeon_data.gd ROOMS['{rid}']['spawn_point'] differs from JSON")
                        parity_ok = False
                    exp_dims = [jr["width"], jr["height"]]
                    if gr.get("dimensions") != exp_dims:
                        errors.append(f"dungeon_data.gd ROOMS['{rid}']['dimensions']={gr.get('dimensions')} != {exp_dims}")
                        parity_ok = False
                    if len(gr.get("grid", [])) != jr["height"] or any(len(r) != jr["width"] for r in gr.get("grid", [])):
                        errors.append(f"dungeon_data.gd ROOMS['{rid}']['grid'] shape != {jr['width']}x{jr['height']}")
                        parity_ok = False

            door_flags = extract_gd_const(gd_text, "DOOR_LOCK_FLAGS")
            expected_flags = {
                "DOR_IRON_LOCKED": "door_iron_R05_R07",
                "DOR_SILVER_LOCKED": "door_silver_R12_R14",
                "DOR_SEAL_GATE": "door_seal_R15_R18",
                "DOR_BOSS_GATE": "door_boss_R18_R20",
            }
            if door_flags != expected_flags:
                errors.append(f"dungeon_data.gd DOOR_LOCK_FLAGS={door_flags!r} != {expected_flags!r}")
                parity_ok = False

            lore = extract_gd_const(gd_text, "LORE_TABLETS")
            if set(lore.keys()) != {"R01", "R03", "R10", "R16", "R18", "R20"}:
                errors.append(f"dungeon_data.gd LORE_TABLETS keys mismatch: {sorted(lore.keys())}")
                parity_ok = False

            items_meta = extract_gd_const(gd_text, "ITEM_META")
            if set(items_meta.keys()) != set(EXPECTED_ITEMS_18):
                errors.append(f"dungeon_data.gd ITEM_META keys mismatch: {sorted(items_meta.keys())}")
                parity_ok = False
            else:
                for iid, imeta in items_meta.items():
                    ipath = str(imeta.get("icon_path", ""))
                    if not ipath.startswith("res://") or not (project_root / ipath[6:]).is_file():
                        errors.append(f"dungeon_data.gd ITEM_META['{iid}'] missing icon_path on disk: {ipath!r}")
                        parity_ok = False
        except Exception as exc:
            errors.append(f"Failed parsing scripts/data/dungeon_data.gd: {exc}")
            parity_ok = False

        if parity_ok:
            passes.append(
                "scripts/data/dungeon_data.gd 100% parity with design/levels/dungeon_data.json (20 rooms, grids, 19 connections, 3 puzzles, 4 lock flags, 6 tablets, 18 items)"
            )

    # 5. Scenes & Required Scripts
    missing_scripts = [rel for rel in EXPECTED_M7_SCRIPTS if not (project_root / rel).is_file()]
    if missing_scripts:
        errors.append(f"Missing required M7 GDScript(s): {', '.join(missing_scripts)}")
    else:
        passes.append(f"All {len(EXPECTED_M7_SCRIPTS)} required M7 GDScript files exist on disk")

    autoload_ok = True
    for rel, bad_cls in (
        ("scripts/autoload/game_state.gd", "GameState"),
        ("scripts/autoload/audio_manager.gd", "AudioManager"),
    ):
        p = project_root / rel
        if p.is_file():
            m = CLASS_NAME_RE.search(p.read_text(encoding="utf-8"))
            if m and m.group(1) == bad_cls:
                errors.append(f"{rel} declares colliding 'class_name {bad_cls}'")
                autoload_ok = False
    if autoload_ok:
        passes.append("Autoload scripts avoid colliding class_name declarations")

    scenes_ok = True
    for sc_rel, sc_spec in EXPECTED_SCENES.items():
        sc_path = project_root / sc_rel
        if not sc_path.is_file():
            errors.append(f"Missing required scene: {sc_rel}")
            scenes_ok = False
            continue
        parsed = parse_godot_text(sc_path)
        if parsed["header_type"] != "gd_scene" or parsed["header_attrs"].get("format") != "3":
            errors.append(f"{sc_rel} must be [gd_scene format=3]")
            scenes_ok = False
        ext_by_id = {e.get("id", ""): e.get("path", "") for e in parsed["ext_resources"]}
        nodes_by_name: dict[str, dict] = {}
        for n in parsed["nodes"]:
            nname = n["attrs"].get("name")
            if nname:
                nodes_by_name[nname] = n

        for req_n, exp_parent in sc_spec["required_nodes"].items():
            if req_n not in nodes_by_name:
                errors.append(f"{sc_rel} missing node '{req_n}'")
                scenes_ok = False
            else:
                actual_parent = nodes_by_name[req_n]["attrs"].get("parent")
                if actual_parent != exp_parent:
                    errors.append(f"{sc_rel} node '{req_n}' parent={actual_parent!r} != {exp_parent!r}")
                    scenes_ok = False

        for nname, exp_script in sc_spec["scripts"].items():
            node = nodes_by_name.get(nname)
            if not node:
                continue
            sm = EXT_RES_VAL_RE.match(node["props"].get("script", ""))
            actual_script = ext_by_id.get(sm.group(1), "") if sm else ""
            if actual_script != exp_script:
                errors.append(f"{sc_rel} node '{nname}' script={actual_script!r} != {exp_script!r}")
                scenes_ok = False

        if sc_rel == "scenes/game/DungeonGame.tscn":
            cam = nodes_by_name.get("Camera2D")
            if not cam or cam["props"].get("anchor_mode") != "0":
                errors.append("DungeonGame.tscn Camera2D must set anchor_mode = 0")
                scenes_ok = False

    if scenes_ok:
        passes.append(
            f"All {len(EXPECTED_SCENES)} core scenes validated (TitleScreen, DungeonGame, VictoryScreen, R09_SunkenCistern)"
        )

    # 6. All 26 Audio asset references (18 SFX + 5 BGM + 3 AMB)
    am_path = project_root / "scripts/autoload/audio_manager.gd"
    if not am_path.is_file():
        errors.append("Missing scripts/autoload/audio_manager.gd")
    else:
        am_txt = am_path.read_text(encoding="utf-8")
        audio_ok = True
        for sfx_id in EXPECTED_SFX_18:
            exp_res = f"res://assets/audio/sfx/{sfx_id}.wav"
            disk = project_root / exp_res[6:]
            if exp_res not in am_txt:
                errors.append(f"audio_manager.gd missing SFX preload: {exp_res}")
                audio_ok = False
            if not disk.is_file() or not (disk.parent / f"{disk.name}.import").is_file():
                errors.append(f"Missing audio file or .import sidecar: {exp_res}")
                audio_ok = False
        for bgm_id in EXPECTED_BGM_5:
            exp_res = f"res://assets/audio/bgm/{bgm_id}.ogg"
            disk = project_root / exp_res[6:]
            if exp_res not in am_txt:
                errors.append(f"audio_manager.gd missing BGM preload: {exp_res}")
                audio_ok = False
            if not disk.is_file() or not (disk.parent / f"{disk.name}.import").is_file():
                errors.append(f"Missing audio file or .import sidecar: {exp_res}")
                audio_ok = False
        for amb_id in EXPECTED_AMB_3:
            exp_res = f"res://assets/audio/ambience/{amb_id}.ogg"
            disk = project_root / exp_res[6:]
            if exp_res not in am_txt:
                errors.append(f"audio_manager.gd missing AMB preload: {exp_res}")
                audio_ok = False
            if not disk.is_file() or not (disk.parent / f"{disk.name}.import").is_file():
                errors.append(f"Missing audio file or .import sidecar: {exp_res}")
                audio_ok = False
        if audio_ok:
            passes.append("All 26 audio assets (18 SFX + 5 BGM + 3 AMB) preloaded in AudioManager and present with .import sidecars")

    # 7. Global ExtResource res:// resolution across ALL .tres and .tscn files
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
        parsed = parse_godot_text(rf)
        for ext in parsed["ext_resources"]:
            rpath = ext.get("path", "")
            ext_checked += 1
            if not rpath.startswith("res://"):
                errors.append(f"{rel_rf} non-res:// ExtResource: {rpath!r}")
                ext_ok = False
                continue
            if not (project_root / rpath[6:]).is_file():
                errors.append(f"{rel_rf} unresolved ExtResource: {rpath}")
                ext_ok = False
    if res_files and ext_ok:
        passes.append(f"All {ext_checked} ExtResource res:// path(s) across {len(res_files)} .tres/.tscn files resolve on disk")

    # 8. Zero prohibited technologies + README.md preservation
    prohibited_hits: list[str] = []
    if (project_root / "addons").exists():
        prohibited_hits.append("addons/ directory")
    for p in project_root.rglob("*"):
        if ".godot" in p.relative_to(project_root).parts or ".git" in p.relative_to(project_root).parts:
            continue
        if p.is_file():
            rel = p.relative_to(project_root).as_posix()
            if p.name in PROHIBITED_FILENAMES or p.suffix.lower() in PROHIBITED_SUFFIXES:
                prohibited_hits.append(rel)
            elif p.suffix.lower() in (".tscn", ".gd") and not rel.startswith("tests/"):
                txt = p.read_text(encoding="utf-8", errors="ignore")
                if PROHIBITED_3D_RE.search(txt):
                    prohibited_hits.append(f"{rel} (3D node reference)")
    if prohibited_hits:
        errors.append(f"Prohibited technology detected: {', '.join(prohibited_hits)}")
    else:
        passes.append("Zero prohibited technologies (no JS/TS/React/Electron/C#/addons/3D nodes)")

    readme_path = project_root / "README.md"
    if not readme_path.is_file() or not readme_path.read_text(encoding="utf-8").strip():
        errors.append("README.md is missing or empty")
    else:
        git_check = subprocess.run(
            ["git", "diff", "--quiet", "README.md"],
            cwd=str(project_root),
            capture_output=True,
            text=True,
        )
        if git_check.returncode == 0:
            passes.append("README.md preserved untouched (git diff clean)")
        elif git_check.returncode == 1:
            errors.append("README.md was modified (git diff README.md is non-empty)")
        else:
            passes.append("README.md exists and is non-empty")

    return passes, errors


def main() -> int:
    default_root = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description="Validate Milestone 7 Full Dungeon deliverables.")
    parser.add_argument(
        "--project-root",
        type=Path,
        default=default_root,
        help="Path to the Godot project root.",
    )
    args = parser.parse_args()
    project_root = args.project_root.resolve()
    if not project_root.is_dir():
        print(f"[FAIL] Project root not found: {project_root}", file=sys.stderr)
        return 1

    passes, errors = validate(project_root)
    for p in passes:
        print(f"[PASS] {p}")
    if errors:
        print(f"\n[FAIL] M7 validation failed with {len(errors)} issue(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"\n[PASS] M7 validation succeeded ({len(passes)} check groups passed, 0 errors).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
