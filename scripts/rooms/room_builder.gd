class_name RoomBuilder
extends RefCounted

const DUNGEON_DATA := preload("res://scripts/data/dungeon_data.gd")

const TILESETS: Dictionary = {
	&"TS_CRYPT_STONE": preload("res://resources/tilesets/TS_CRYPT_STONE.tres"),
	&"TS_FLOODED_RELIQUARY": preload("res://resources/tilesets/TS_FLOODED_RELIQUARY.tres"),
	&"TS_SANCTUM_MARBLE": preload("res://resources/tilesets/TS_SANCTUM_MARBLE.tres"),
}

const DOR_WOOD_TEX: Texture2D = preload("res://assets/props/DOR_WOOD_OPEN.png")
const TORCH_FRAMES: SpriteFrames = preload("res://resources/animations/PRP_TORCH_SCONCE.tres")
const TORCH_GLOW_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_TORCH_FLAME.tres")
const DART_FRAMES: SpriteFrames = preload("res://resources/animations/TRP_DART_WALL.tres")
const SLIME_FRAMES: SpriteFrames = preload("res://resources/animations/ENM_SLIME_OOZE.tres")
const ARCHER_FRAMES: SpriteFrames = preload("res://resources/animations/ENM_BONE_ARCHER.tres")

const DOOR_WOOD_SCRIPT := preload("res://scripts/props/door_wood_open.gd")
const DOOR_LOCKED_SCRIPT := preload("res://scripts/props/door_locked.gd")
const DOOR_SECRET_SCRIPT := preload("res://scripts/props/door_secret_wall.gd")
const DOOR_STAIRS_SCRIPT := preload("res://scripts/props/door_stairs.gd")
const PICKUP_SCRIPT := preload("res://scripts/props/pickup_item.gd")

const PRP_BRAZIER_SCRIPT := preload("res://scripts/props/prop_brazier.gd")
const PRP_CHEST_WOOD_SCRIPT := preload("res://scripts/props/prop_chest_wood.gd")
const PRP_CHEST_ORNATE_SCRIPT := preload("res://scripts/props/prop_chest_ornate.gd")
const PRP_CRATE_SCRIPT := preload("res://scripts/props/prop_crate.gd")
const PRP_LEVER_SCRIPT := preload("res://scripts/props/prop_lever_switch.gd")
const PRP_LORE_SCRIPT := preload("res://scripts/props/prop_lore_tablet.gd")
const PRP_PLATE_SCRIPT := preload("res://scripts/props/prop_pressure_plate.gd")
const PRP_PUSH_BLOCK_SCRIPT := preload("res://scripts/props/prop_push_block.gd")
const PRP_SARCOPHAGUS_SCRIPT := preload("res://scripts/props/prop_sarcophagus.gd")
const PRP_SHRINE_SCRIPT := preload("res://scripts/props/prop_shrine_heal.gd")
const PRP_URN_SCRIPT := preload("res://scripts/props/prop_urn.gd")

const TRP_DART_SCRIPT := preload("res://scripts/traps/trap_dart_wall.gd")
const TRP_SPIKES_SCRIPT := preload("res://scripts/traps/trap_floor_spikes.gd")
const TRP_POISON_SCRIPT := preload("res://scripts/traps/trap_poison_vent.gd")

const ENM_SLIME_SCRIPT := preload("res://scripts/enemies/enemy_slime_ooze.gd")
const ENM_ARCHER_SCRIPT := preload("res://scripts/enemies/enemy_bone_archer.gd")
const ENM_SKELETON_SCRIPT := preload("res://scripts/enemies/enemy_skeleton.gd")
const ENM_GARGOYLE_SCRIPT := preload("res://scripts/enemies/enemy_gargoyle.gd")
const ENM_WRAITH_SCRIPT := preload("res://scripts/enemies/enemy_wraith.gd")
const ENM_WARDEN_SCRIPT := preload("res://scripts/enemies/enemy_warden_knight.gd")
const BOSS_KING_SCRIPT := preload("res://scripts/enemies/boss_forgotten_king.gd")

const WATER_TOP_COLS: Array[int] = [0, 2, 3, 4]
const WATER_BODY_COLS: Array[int] = [1, 3, 4, 5, 6]


static func build_room(room_id: StringName, active_room: Node2D, game_state: Node = null) -> Dictionary:
	var room: Dictionary = DUNGEON_DATA.get_room(room_id)
	if room.is_empty() or active_room == null:
		return {}

	var ground_layer := active_room.get_node_or_null("GroundLayer") as TileMapLayer
	var bridge_layer := active_room.get_node_or_null("BridgeLayer") as TileMapLayer
	var wall_decal_layer := active_room.get_node_or_null("WallDecalLayer") as TileMapLayer
	var ysort_entities := active_room.get_node_or_null("YSortEntities") as Node2D
	var wall_cap_layer := active_room.get_node_or_null("WallCapLayer") as TileMapLayer
	var lighting_vfx_layer := active_room.get_node_or_null("LightingVFXLayer") as Node2D

	var tileset_id := StringName(str(room.get("tileset", "TS_CRYPT_STONE")))
	var ts: TileSet = TILESETS.get(tileset_id, TILESETS[&"TS_CRYPT_STONE"])

	for layer in [ground_layer, bridge_layer, wall_decal_layer, wall_cap_layer]:
		if layer != null:
			layer.clear()
			layer.tile_set = ts

	var w: int = int(room.get("width", 20))
	var h: int = int(room.get("height", 15))
	var grid: Array = room.get("grid", [])

	var door_tiles: Dictionary = {}
	for d in room.get("doors", []):
		if d is Dictionary:
			for t in d.get("tiles", []):
				if t is Array and t.size() >= 2:
					door_tiles[Vector2i(int(t[0]), int(t[1]))] = d

	var stair_tiles: Dictionary = {}
	for st in room.get("stairs", []):
		if st is Dictionary:
			for t in st.get("tiles", []):
				if t is Array and t.size() >= 2:
					stair_tiles[Vector2i(int(t[0]), int(t[1]))] = st

	for y in range(h):
		var row_str: String = str(grid[y]) if y < grid.size() else ""
		for x in range(w):
			var ch: String = row_str[x] if x < row_str.length() else "#"
			var cell := Vector2i(x, y)

			if y == 0:
				if door_tiles.has(cell):
					if ground_layer != null:
						ground_layer.set_cell(cell, 0, _floor_atlas(x, y))
				else:
					if wall_cap_layer != null:
						wall_cap_layer.set_cell(Vector2i(x, -1), 0, Vector2i(1 + (x % 6), 0))
						if x == 0 or x == w - 1:
							wall_cap_layer.set_cell(cell, 0, Vector2i(15, 0))
					if wall_decal_layer != null and x > 0 and x < w - 1:
						wall_decal_layer.set_cell(cell, 0, Vector2i(x % 8, 2))
			elif y == h - 1:
				if door_tiles.has(cell):
					if ground_layer != null:
						ground_layer.set_cell(cell, 0, _floor_atlas(x, y))
				else:
					if wall_cap_layer != null:
						wall_cap_layer.set_cell(cell, 0, Vector2i(1 + (x % 6), 1))
			elif x == 0 or x == w - 1:
				if door_tiles.has(cell):
					if ground_layer != null:
						ground_layer.set_cell(cell, 0, _floor_atlas(x, y))
				else:
					if wall_cap_layer != null:
						wall_cap_layer.set_cell(cell, 0, Vector2i(15, 0))
			else:
				if ground_layer == null:
					continue
				if ch == "#":
					ground_layer.set_cell(cell, 0, Vector2i(12 + (x % 4), 2))
				elif ch == "~":
					var above_ch: String = _grid_char(grid, x, y - 1)
					if above_ch != "~":
						ground_layer.set_cell(cell, 0, Vector2i(WATER_TOP_COLS[x % WATER_TOP_COLS.size()], 8))
					else:
						ground_layer.set_cell(cell, 0, Vector2i(WATER_BODY_COLS[(x + y) % WATER_BODY_COLS.size()], 9))
				elif ch == " ":
					var above_void: String = _grid_char(grid, x, y - 1)
					if above_void != " ":
						ground_layer.set_cell(cell, 0, Vector2i(0, 8))
					else:
						ground_layer.set_cell(cell, 0, Vector2i(5, 9))
				elif ch == "S" and stair_tiles.has(cell):
					var st_info: Dictionary = stair_tiles[cell]
					var st_arr: Array = st_info.get("tiles", [])
					var is_right: bool = st_arr.size() >= 2 and int(st_arr[1][0]) == x
					var is_down: bool = str(st_info.get("direction", "DOWN")) == "DOWN"
					var ax: int = 5 if is_right else 4
					var ay: int = 10 if is_down else 11
					ground_layer.set_cell(cell, 0, Vector2i(ax, ay))
				else:
					ground_layer.set_cell(cell, 0, _floor_atlas(x, y))

	if bridge_layer != null:
		if room_id == &"R09":
			bridge_layer.set_cell(Vector2i(5, 11), 0, Vector2i(0, 6))
			bridge_layer.set_cell(Vector2i(6, 11), 0, Vector2i(1, 6))
			if _get_flag(game_state, &"R09_bridge_extended"):
				bridge_layer.visible = true
				if ground_layer != null:
					ground_layer.set_cell(Vector2i(5, 11), 0, Vector2i(0, 4))
					ground_layer.set_cell(Vector2i(6, 11), 0, Vector2i(0, 4))
			else:
				bridge_layer.visible = false
		else:
			bridge_layer.visible = false

	var doors: Array[Node] = []
	var puzzle_gates: Array[Node] = []
	var secret_walls: Array[Node] = []
	var boss_gate: Node = null
	var levers: Array[Node] = []
	var braziers: Array[Node] = []
	var plates: Array[Node] = []
	var push_blocks: Array[Node] = []
	var ornate_chests: Array[Node] = []
	var lore_tablets: Array[Node] = []
	var ascension_altar: Node = null
	var shrines: Array[Node] = []
	var enemies: Array[Node] = []
	var gargoyles: Array[Node] = []
	var boss_node: Node = null

	if ysort_entities == null:
		return {"room_id": room_id, "width": w, "height": h}

	# Doors
	for d in room.get("doors", []):
		if not (d is Dictionary):
			continue
		var d_node: Node = _spawn_door(room_id, w, h, d, ysort_entities, game_state)
		if d_node != null:
			doors.append(d_node)
			var d_id := StringName(str(d.get("id", "")))
			if d_id == &"DOR_PUZZLE_GATE":
				puzzle_gates.append(d_node)
			elif d_id == &"DOR_BOSS_GATE":
				boss_gate = d_node
			elif d_id == &"DOR_SECRET_WALL":
				secret_walls.append(d_node)

	# Stairs
	for st in room.get("stairs", []):
		if not (st is Dictionary):
			continue
		var st_node: Node = _spawn_stairs(st, ysort_entities)
		if st_node != null:
			doors.append(st_node)

	# Index container items by tile coordinate
	var container_items: Dictionary = {}
	var loose_pickups: Array[Dictionary] = []
	var seen_loose: Dictionary = {}

	for item in room.get("items", []):
		if not (item is Dictionary):
			continue
		var tx: int = int(item.get("x", 0))
		var ty: int = int(item.get("y", 0))
		var cont: String = str(item.get("container", ""))
		if not cont.is_empty():
			var key := "%d,%d" % [tx, ty]
			if not container_items.has(key):
				container_items[key] = []
			(container_items[key] as Array).append(item)
		else:
			var lkey := "%s,%d,%d" % [str(item.get("id", "")), tx, ty]
			if not seen_loose.has(lkey):
				seen_loose[lkey] = true
				loose_pickups.append(item)

	for item in room.get("pickups", []):
		if not (item is Dictionary):
			continue
		var tx: int = int(item.get("x", 0))
		var ty: int = int(item.get("y", 0))
		var lkey := "%s,%d,%d" % [str(item.get("id", "")), tx, ty]
		if not seen_loose.has(lkey):
			seen_loose[lkey] = true
			loose_pickups.append(item)

	# Loose Pickups (e.g. R02 Shard #1)
	for l_item in loose_pickups:
		var item_id := StringName(str(l_item.get("id", "")))
		var tx: int = int(l_item.get("x", 0))
		var ty: int = int(l_item.get("y", 0))
		var amount: int = int(l_item.get("amount", 1))
		var p_flag := &""
		if room_id == &"R02" and item_id == &"CON_ANCIENT_SHARD":
			p_flag = &"pickup_R02_shard_1"
		if p_flag != &"" and _get_flag(game_state, p_flag):
			continue
		var pickup: Area2D = PICKUP_SCRIPT.new()
		pickup.name = StringName("Pickup_%s_%d_%d" % [String(item_id), tx, ty])
		pickup.position = _tile_center(tx, ty)
		pickup.setup(item_id, amount, p_flag)
		ysort_entities.add_child(pickup)

	# Compute push-block walkable tiles if needed
	var block_walkable: Array[Vector2i] = []
	if room_id == &"R04":
		for y in range(1, h - 1):
			for x in range(1, w - 1):
				var c: String = _grid_char(grid, x, y)
				if c != "#" and c != "~" and c != " " and c != "D" and c != "L":
					block_walkable.append(Vector2i(x, y))

	# Props
	for p in room.get("props", []):
		if not (p is Dictionary):
			continue
		var pid := StringName(str(p.get("id", "")))
		var tx: int = int(p.get("x", 0))
		var ty: int = int(p.get("y", 0))
		var pos_key := "%d,%d" % [tx, ty]
		var c_items: Array = container_items.get(pos_key, [])

		match pid:
			&"PRP_TORCH_SCONCE":
				_spawn_torch(tx, ty, ysort_entities, lighting_vfx_layer)
			&"PRP_URN":
				var urn := _spawn_urn(room_id, tx, ty, p, c_items, ysort_entities, game_state)
				if urn != null:
					pass
			&"PRP_CRATE":
				_spawn_crate(room_id, tx, ty, p, c_items, ysort_entities, game_state)
			&"PRP_CHEST_WOOD":
				_spawn_chest_wood(room_id, tx, ty, c_items, ysort_entities, game_state)
			&"PRP_CHEST_ORNATE":
				var ochest := _spawn_chest_ornate(room_id, tx, ty, c_items, ysort_entities, game_state)
				if ochest != null:
					ornate_chests.append(ochest)
			&"PRP_LEVER_SWITCH":
				var lev := _spawn_lever(room_id, tx, ty, p, ysort_entities, game_state)
				if lev != null:
					levers.append(lev)
			&"PRP_BRAZIER":
				var braz := _spawn_brazier(room_id, tx, ty, p, ysort_entities, game_state)
				if braz != null:
					braziers.append(braz)
			&"PRP_PRESSURE_PLATE":
				var plate := _spawn_pressure_plate(room_id, tx, ty, ysort_entities, game_state)
				if plate != null:
					plates.append(plate)
			&"PRP_PUSH_BLOCK":
				var blk := _spawn_push_block(room_id, tx, ty, block_walkable, ysort_entities, game_state)
				if blk != null:
					push_blocks.append(blk)
			&"PRP_SARCOPHAGUS":
				_spawn_sarcophagus(tx, ty, grid, ysort_entities)
			&"PRP_LORE_TABLET":
				var tab := _spawn_lore_tablet(room_id, tx, ty, ysort_entities, game_state)
				if tab != null:
					lore_tablets.append(tab)
					if room_id == &"R20":
						ascension_altar = tab
			&"PRP_SHRINE_HEAL":
				var shr := _spawn_shrine(room_id, tx, ty, ysort_entities)
				if shr != null:
					shrines.append(shr)

	# Traps
	var traps_arr: Array = room.get("traps", [])
	for i in range(traps_arr.size()):
		var t = traps_arr[i]
		if t is Dictionary:
			_spawn_trap(t, ysort_entities)

	# Enemies
	var room_cleared: bool = game_state != null and game_state.has_method(&"is_room_cleared") and bool(game_state.call(&"is_room_cleared", room_id))
	var wraith_walkable: Array[Vector2] = []
	var inner_bounds := Rect2(16.0, 16.0, float((w - 2) * 16), float((h - 2) * 16))
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var ch_w: String = _grid_char(grid, x, y)
			if ch_w == ".":
				wraith_walkable.append(_tile_center(x, y))

	if not room_cleared:
		for e in room.get("enemies", []):
			if not (e is Dictionary):
				continue
			if str(e.get("spawn_trigger", "")) == "phase_2_summon":
				continue
			var enm := _spawn_enemy(room_id, e, grid, wraith_walkable, inner_bounds, ysort_entities, game_state)
			if enm != null:
				enemies.append(enm)
				if is_instance_of(enm, ENM_GARGOYLE_SCRIPT):
					gargoyles.append(enm)

	# R12 Silver Key softlock recovery if Warden defeated but key not yet picked up
	if room_id == &"R12" and _get_flag(game_state, &"R12_warden_defeated") and not _get_flag(game_state, &"R12_silver_key_collected"):
		var has_key: bool = game_state != null and game_state.has_method(&"has_item") and bool(game_state.call(&"has_item", &"KEY_SILVER_RELIQUARY"))
		if not has_key:
			var key_pickup: Area2D = PICKUP_SCRIPT.new()
			key_pickup.name = &"Pickup_KEY_SILVER_RELIQUARY"
			key_pickup.position = _tile_center(9, 6)
			key_pickup.setup(&"KEY_SILVER_RELIQUARY", 1, &"R12_silver_key_collected")
			ysort_entities.add_child(key_pickup)

	# Boss in R20
	if room_id == &"R20" and not _get_flag(game_state, &"boss_malakor_defeated"):
		var boss_data: Dictionary = room.get("boss", {})
		if not boss_data.is_empty():
			var bx: int = int(boss_data.get("x", 13))
			var by: int = int(boss_data.get("y", 6))
			var boss: CharacterBody2D = BOSS_KING_SCRIPT.new()
			boss.name = &"BOSS_FORGOTTEN_KING"
			boss.position = Vector2(float(bx) * 16.0 + 16.0, float(by) * 16.0 + 8.0)
			boss.set_walkable_tiles(wraith_walkable, inner_bounds)
			ysort_entities.add_child(boss)
			boss_node = boss

	return {
		"room_id": room_id,
		"width": w,
		"height": h,
		"camera_mode": str(room.get("camera_mode", "centered")),
		"doors": doors,
		"puzzle_gates": puzzle_gates,
		"boss_gate": boss_gate,
		"secret_walls": secret_walls,
		"levers": levers,
		"braziers": braziers,
		"plates": plates,
		"push_blocks": push_blocks,
		"ornate_chests": ornate_chests,
		"lore_tablets": lore_tablets,
		"ascension_altar": ascension_altar,
		"shrines": shrines,
		"enemies": enemies,
		"gargoyles": gargoyles,
		"boss": boss_node,
	}


static func resolve_entry_spawn(room_id: StringName, from_room: StringName = &"", _spawn_marker: StringName = &"") -> Dictionary:
	var room: Dictionary = DUNGEON_DATA.get_room(room_id)
	if room.is_empty():
		return {"position": Vector2(120.0, 136.0), "facing": Vector2.DOWN}

	var w: int = int(room.get("width", 20))
	var h: int = int(room.get("height", 15))

	if from_room == &"":
		if room_id == &"R03":
			return {"position": Vector2(128.0, 116.0), "facing": Vector2.UP}
		if room_id == &"R18":
			return {"position": Vector2(144.0, 136.0), "facing": Vector2.UP}
		if room.has("spawn_point") and room["spawn_point"] is Dictionary:
			var sp: Dictionary = room["spawn_point"]
			var face := Vector2.UP if room_id == &"R20" else Vector2.DOWN
			return {"position": Vector2(float(sp.get("x", 7.5)) * 16.0, float(sp.get("y", 8.5)) * 16.0), "facing": face}
		var sd: Variant = room.get("spawn_default", Vector2(float(w) * 0.5, float(h) * 0.5))
		var sd_vec: Vector2 = sd if sd is Vector2 else Vector2(float(w) * 0.5, float(h) * 0.5)
		return {"position": sd_vec * 16.0, "facing": Vector2.DOWN}

	var from_str := String(from_room)
	for d in room.get("doors", []):
		if d is Dictionary and str(d.get("target", "")) == from_str:
			var dir := str(d.get("direction", "N"))
			var tiles: Array = d.get("tiles", [])
			if tiles.size() >= 2:
				var t0: Array = tiles[0]
				var t1: Array = tiles[1]
				var cx: float = (float(t0[0]) + float(t1[0]) + 1.0) * 8.0
				var cy: float = (float(t0[1]) + float(t1[1]) + 1.0) * 8.0
				match dir:
					"N":
						return {"position": Vector2(cx, 26.0), "facing": Vector2.DOWN}
					"S":
						var sy: float = float(h - 1) * 16.0 - 32.0 if room_id == &"R20" else float(h - 1) * 16.0 - 14.0
						return {"position": Vector2(cx, sy), "facing": Vector2.UP}
					"W":
						return {"position": Vector2(28.0, cy), "facing": Vector2.RIGHT}
					"E":
						return {"position": Vector2(float(w - 1) * 16.0 - 20.0, cy), "facing": Vector2.LEFT}

	for st in room.get("stairs", []):
		if st is Dictionary and str(st.get("target", "")) == from_str:
			var tiles: Array = st.get("tiles", [])
			if tiles.size() >= 2:
				var t0: Array = tiles[0]
				var t1: Array = tiles[1]
				var cx: float = (float(t0[0]) + float(t1[0]) + 1.0) * 8.0
				var sy_tile: int = int(t0[1])
				if room_id == &"R15":
					return {"position": Vector2(cx, float(sy_tile) * 16.0 - 10.0), "facing": Vector2.UP}
				return {"position": Vector2(cx, float(sy_tile + 1) * 16.0 + 10.0), "facing": Vector2.DOWN}

	var fallback: Variant = room.get("spawn_default", Vector2(float(w) * 0.5, float(h) * 0.5))
	var fb_vec: Vector2 = fallback if fallback is Vector2 else Vector2(float(w) * 0.5, float(h) * 0.5)
	return {"position": fb_vec * 16.0, "facing": Vector2.DOWN}


static func _spawn_door(room_id: StringName, w: int, h: int, d: Dictionary, parent: Node2D, gs: Node) -> Node:
	var d_id := StringName(str(d.get("id", "DOR_WOOD_OPEN")))
	var dir := StringName(str(d.get("direction", "N")))
	var target := StringName(str(d.get("target", "")))
	var tiles: Array = d.get("tiles", [])
	if tiles.size() < 2:
		return null
	var t0: Array = tiles[0]
	var t1: Array = tiles[1]
	var pos := Vector2.ZERO
	if dir == &"N":
		pos = Vector2((float(t0[0]) + float(t1[0]) + 1.0) * 8.0, 0.0)
	elif dir == &"S":
		pos = Vector2((float(t0[0]) + float(t1[0]) + 1.0) * 8.0, float(h - 1) * 16.0)
	elif dir == &"W":
		pos = Vector2(8.0, (float(t0[1]) + float(t1[1]) + 1.0) * 8.0)
	else:
		pos = Vector2(float(w - 1) * 16.0 + 8.0, (float(t0[1]) + float(t1[1]) + 1.0) * 8.0)

	if d_id == &"DOR_WOOD_OPEN":
		var door: Area2D = DOOR_WOOD_SCRIPT.new()
		door.name = StringName("DOR_WOOD_OPEN_%s_%s" % [String(dir), String(target)])
		door.position = pos
		door.target_room = target
		door.spawn_marker = StringName("%s_%s" % [String(room_id), String(dir)])

		var sp := Sprite2D.new()
		sp.name = &"Sprite2D"
		sp.texture = DOR_WOOD_TEX
		sp.region_enabled = true
		sp.region_rect = Rect2(32, 0, 32, 32) if (dir == &"N" or dir == &"S") else Rect2(32, 32, 32, 32)
		door.add_child(sp)

		var col := CollisionShape2D.new()
		col.name = &"CollisionShape2D"
		var shape := RectangleShape2D.new()
		if dir == &"N" or dir == &"S":
			col.position = Vector2(0.0, 8.0)
			shape.size = Vector2(32.0, 16.0)
		else:
			shape.size = Vector2(16.0, 32.0)
		col.shape = shape
		door.add_child(col)

		parent.add_child(door)
		return door

	if d_id == &"DOR_SECRET_WALL":
		var sw: StaticBody2D = DOOR_SECRET_SCRIPT.new()
		sw.name = StringName("DOR_SECRET_WALL_%s_%s" % [String(dir), String(target)])
		sw.position = pos
		sw.side = dir
		sw.target_room = target
		sw.spawn_marker = StringName("%s_%s" % [String(room_id), String(dir)])
		if (room_id == &"R09" and target == &"R13") or (room_id == &"R13" and target == &"R09"):
			sw.flag_name = &"R09_secret_wall_open"
		elif (room_id == &"R18" and target == &"R19") or (room_id == &"R19" and target == &"R18"):
			sw.flag_name = &"R18_secret_wall_open"
		parent.add_child(sw)
		if sw.flag_name != &"" and _get_flag(gs, sw.flag_name):
			sw.set_shattered_silent()
		return sw

	var locked_door: StaticBody2D = DOOR_LOCKED_SCRIPT.new()
	locked_door.name = StringName("%s_%s_%s" % [String(d_id), String(dir), String(target)])
	locked_door.position = pos
	locked_door.door_id = d_id
	locked_door.side = dir
	locked_door.target_room = target
	locked_door.spawn_marker = StringName("%s_%s" % [String(room_id), String(dir)])

	var req_puzzles: Array = d.get("requires_puzzles", [])
	var req_items: Array = d.get("requires_items", [])
	if not req_puzzles.is_empty():
		locked_door.flag_name = StringName("puzzle_" + str(req_puzzles[0]))
		locked_door.required_key = &""
	else:
		locked_door.flag_name = DUNGEON_DATA.get_door_lock_flag(d_id)
		locked_door.required_key = StringName(str(req_items[0])) if not req_items.is_empty() else &""

	if locked_door.flag_name != &"" and _get_flag(gs, locked_door.flag_name):
		locked_door.is_open = true
	parent.add_child(locked_door)
	if locked_door.is_open:
		locked_door.unlock_silent()
	return locked_door


static func _spawn_stairs(st: Dictionary, parent: Node2D) -> Node:
	var tiles: Array = st.get("tiles", [])
	if tiles.size() < 2:
		return null
	var t0: Array = tiles[0]
	var t1: Array = tiles[1]
	var dir := StringName(str(st.get("direction", "DOWN")))
	var target := StringName(str(st.get("target", "")))

	var stairs: Area2D = DOOR_STAIRS_SCRIPT.new()
	stairs.name = StringName("STAIRS_%s_%s" % [String(dir), String(target)])
	stairs.position = Vector2((float(t0[0]) + float(t1[0]) + 1.0) * 8.0, float(t0[1]) * 16.0 + 8.0)
	stairs.direction = dir
	stairs.target_room = target
	stairs.spawn_marker = StringName("STAIRS_%s" % String(dir))
	parent.add_child(stairs)
	return stairs


static func _spawn_torch(tx: int, ty: int, ysort: Node2D, vfx_layer: Node2D) -> void:
	var pos := _tile_center(tx, ty)
	var torch := Node2D.new()
	torch.name = StringName("PRP_TORCH_SCONCE_%d_%d" % [tx, ty])
	torch.position = pos
	var sp := AnimatedSprite2D.new()
	sp.name = &"AnimatedSprite2D"
	sp.sprite_frames = TORCH_FRAMES
	sp.animation = &"flicker"
	sp.autoplay = "flicker"
	torch.add_child(sp)
	ysort.add_child(torch)

	if vfx_layer != null:
		var glow := AnimatedSprite2D.new()
		glow.name = StringName("TorchGlow_%d_%d" % [tx, ty])
		glow.position = pos + Vector2(0.0, -4.0)
		glow.modulate = Color(1.0, 0.901961, 0.65098, 0.35)
		glow.sprite_frames = TORCH_GLOW_FRAMES
		glow.animation = &"play"
		glow.autoplay = "play"
		vfx_layer.add_child(glow)


static func _spawn_urn(room_id: StringName, tx: int, ty: int, p: Dictionary, c_items: Array, ysort: Node2D, gs: Node) -> Node:
	var drop_id := StringName(str(p.get("drop", "")))
	var drop_amt: int = int(p.get("amount", 1))
	if drop_id == &"":
		for item in c_items:
			if item is Dictionary and str(item.get("container", "")) == "PRP_URN":
				drop_id = StringName(str(item.get("id", "")))
				drop_amt = int(item.get("amount", 1))
				break

	var urn: StaticBody2D = PRP_URN_SCRIPT.new()
	urn.name = StringName("PRP_URN_%d_%d" % [tx, ty])
	urn.position = _tile_center(tx, ty)
	urn.drop_item_id = drop_id
	urn.drop_amount = drop_amt
	if drop_id != &"":
		urn.flag_name = StringName("drop_%s_%d_%d" % [String(room_id), tx, ty])
	ysort.add_child(urn)
	if urn.flag_name != &"" and _get_flag(gs, urn.flag_name):
		urn.set_broken_silent()
	return urn


static func _spawn_crate(room_id: StringName, tx: int, ty: int, p: Dictionary, c_items: Array, ysort: Node2D, gs: Node) -> Node:
	var drop_id := StringName(str(p.get("drop", "")))
	var drop_amt: int = int(p.get("amount", 1))
	if drop_id == &"":
		for item in c_items:
			if item is Dictionary and str(item.get("container", "")) == "PRP_CRATE":
				drop_id = StringName(str(item.get("id", "")))
				drop_amt = int(item.get("amount", 1))
				break

	var crate: StaticBody2D = PRP_CRATE_SCRIPT.new()
	crate.name = StringName("PRP_CRATE_%d_%d" % [tx, ty])
	crate.position = _tile_center(tx, ty)
	crate.drop_item_id = drop_id
	crate.drop_amount = drop_amt
	if drop_id != &"":
		crate.flag_name = StringName("drop_%s_%d_%d" % [String(room_id), tx, ty])
	ysort.add_child(crate)
	if crate.flag_name != &"" and _get_flag(gs, crate.flag_name):
		crate.set_broken_silent()
	return crate


static func _spawn_chest_wood(room_id: StringName, tx: int, ty: int, c_items: Array, ysort: Node2D, gs: Node) -> Node:
	var ids: Array[StringName] = []
	var gold: int = 0
	for item in c_items:
		if not (item is Dictionary):
			continue
		var iid := StringName(str(item.get("id", "")))
		if iid == &"CON_GOLD_COIN":
			gold += int(item.get("amount", 1))
		elif iid != &"":
			ids.append(iid)

	var flag := StringName("chest_%s_%d_%d" % [String(room_id), tx, ty])
	var chest: StaticBody2D = PRP_CHEST_WOOD_SCRIPT.new()
	chest.name = StringName("PRP_CHEST_WOOD_%d_%d" % [tx, ty])
	chest.position = _tile_center(tx, ty)
	chest.chest_id = flag
	chest.flag_name = flag
	chest.item_ids = ids
	chest.gold_amount = gold
	ysort.add_child(chest)
	if _get_flag(gs, flag):
		chest.set_opened_silent()
	return chest


static func _spawn_chest_ornate(room_id: StringName, tx: int, ty: int, c_items: Array, ysort: Node2D, gs: Node) -> Node:
	var ids: Array[StringName] = []
	var gold: int = 0
	var req_puzzle: String = ""
	for item in c_items:
		if not (item is Dictionary):
			continue
		var iid := StringName(str(item.get("id", "")))
		if iid == &"CON_GOLD_COIN":
			gold += int(item.get("amount", 1))
		elif iid != &"":
			ids.append(iid)
		if item.has("requires_puzzle"):
			req_puzzle = str(item.get("requires_puzzle", ""))

	var flag := StringName("chest_%s_%d_%d" % [String(room_id), tx, ty])
	var chest: StaticBody2D = PRP_CHEST_ORNATE_SCRIPT.new()
	chest.name = StringName("PRP_CHEST_ORNATE_%d_%d" % [tx, ty])
	chest.position = _tile_center(tx, ty)
	chest.chest_id = flag
	chest.flag_name = flag
	chest.item_ids = ids
	chest.gold_amount = gold
	if not req_puzzle.is_empty():
		chest.locked = not _get_flag(gs, StringName("puzzle_" + req_puzzle))
	ysort.add_child(chest)
	if _get_flag(gs, flag):
		chest.set_opened_silent()
	return chest


static func _spawn_lever(room_id: StringName, tx: int, ty: int, p: Dictionary, ysort: Node2D, gs: Node) -> Node:
	var lev: Area2D = PRP_LEVER_SCRIPT.new()
	lev.name = StringName("PRP_LEVER_SWITCH_%d_%d" % [tx, ty])
	lev.position = _tile_center(tx, ty)
	lev.order = int(p.get("order", 0))
	lev.label = str(p.get("label", ""))

	if room_id == &"R09":
		lev.lever_id = &"R09_bridge_lever"
		lev.repeatable = false
		ysort.add_child(lev)
		if _get_flag(gs, &"R09_bridge_extended"):
			lev.set_pulled_silent()
	elif room_id == &"R04":
		lev.lever_id = &"R04_reset_lever"
		lev.repeatable = true
		ysort.add_child(lev)
		if _get_flag(gs, &"puzzle_PZL_R04_BONE_GATE"):
			lev.set_disabled()
	elif room_id == &"R16":
		lev.lever_id = StringName("R16_seal_%d" % lev.order)
		lev.repeatable = false
		ysort.add_child(lev)
		if _get_flag(gs, &"puzzle_PZL_R16_THREE_SEALS"):
			lev.set_pulled_silent()
			lev.set_disabled()
	else:
		lev.lever_id = StringName("%s_lever_%d_%d" % [String(room_id), tx, ty])
		ysort.add_child(lev)
	return lev


static func _spawn_brazier(room_id: StringName, tx: int, ty: int, p: Dictionary, ysort: Node2D, gs: Node) -> Node:
	var braz: StaticBody2D = PRP_BRAZIER_SCRIPT.new()
	braz.name = StringName("PRP_BRAZIER_%d_%d" % [tx, ty])
	braz.position = _tile_center(tx, ty)
	braz.order = int(p.get("order", 0))
	braz.label = str(p.get("label", ""))
	if room_id == &"R10":
		braz.start_lit = _get_flag(gs, &"puzzle_PZL_R10_FOUR_BRAZIERS")
	elif room_id == &"R20":
		braz.start_lit = _get_flag(gs, &"boss_malakor_defeated")
	else:
		braz.start_lit = true
	ysort.add_child(braz)
	return braz


static func _spawn_pressure_plate(room_id: StringName, tx: int, ty: int, ysort: Node2D, gs: Node) -> Node:
	var plate: Node2D = PRP_PLATE_SCRIPT.new()
	plate.name = StringName("PRP_PRESSURE_PLATE_%d_%d" % [tx, ty])
	plate.position = _tile_center(tx, ty)
	ysort.add_child(plate)
	if room_id == &"R04" and _get_flag(gs, &"puzzle_PZL_R04_BONE_GATE"):
		plate.set_pressed_silent(true)
	return plate


static func _spawn_push_block(room_id: StringName, tx: int, ty: int, walkable: Array[Vector2i], ysort: Node2D, gs: Node) -> Node:
	var blk: StaticBody2D = PRP_PUSH_BLOCK_SCRIPT.new()
	blk.name = StringName("PRP_PUSH_BLOCK_%d_%d" % [tx, ty])
	blk.start_tile = Vector2i(tx, ty)
	blk.position = _tile_center(tx, ty)
	blk.set_walkable_tiles(walkable)
	ysort.add_child(blk)
	if room_id == &"R04" and _get_flag(gs, &"puzzle_PZL_R04_BONE_GATE"):
		var solved_tile := Vector2i(5, 2) if tx < 10 else Vector2i(14, 2)
		blk.snap_to_tile(solved_tile)
		blk.lock_in_place()
	return blk


static func _spawn_sarcophagus(tx: int, ty: int, grid: Array, ysort: Node2D) -> Node:
	var right_p: bool = _grid_char(grid, tx + 1, ty) == "P"
	var below_p: bool = _grid_char(grid, tx, ty + 1) == "P"
	var fp := Vector2i(2, 1)
	var center := _tile_center(tx, ty)
	if right_p and below_p:
		fp = Vector2i(2, 2)
		center = Vector2(float(tx) * 16.0 + 16.0, float(ty) * 16.0 + 16.0)
	elif below_p:
		fp = Vector2i(1, 2)
		center = Vector2(float(tx) * 16.0 + 8.0, float(ty) * 16.0 + 16.0)
	else:
		fp = Vector2i(2, 1)
		center = Vector2(float(tx) * 16.0 + 16.0, float(ty) * 16.0 + 8.0)

	var sarc: StaticBody2D = PRP_SARCOPHAGUS_SCRIPT.new()
	sarc.name = StringName("PRP_SARCOPHAGUS_%d_%d" % [tx, ty])
	sarc.position = center
	ysort.add_child(sarc)
	sarc.configure(fp, false)
	return sarc


static func _spawn_lore_tablet(room_id: StringName, tx: int, ty: int, ysort: Node2D, gs: Node) -> Node:
	var meta: Dictionary = DUNGEON_DATA.get_lore_tablet(room_id)
	var tab: StaticBody2D = PRP_LORE_SCRIPT.new()
	tab.name = StringName("PRP_LORE_TABLET_%s" % String(room_id))
	var cx: float = float(tx + 1) * 16.0 if room_id == &"R20" else float(tx) * 16.0 + 16.0
	tab.position = Vector2(cx, float(ty) * 16.0 + 8.0)
	tab.tablet_id = StringName(str(meta.get("id", "LORE_%s" % String(room_id))))
	tab.title = str(meta.get("title", "Ancient Tablet"))
	tab.text = str(meta.get("text", ""))
	tab.is_ascension_altar = (room_id == &"R20")
	ysort.add_child(tab)
	if room_id == &"R20" and _get_flag(gs, &"boss_malakor_defeated"):
		tab.illuminate()
	return tab


static func _spawn_shrine(room_id: StringName, tx: int, ty: int, ysort: Node2D) -> Node:
	var shrine: StaticBody2D = PRP_SHRINE_SCRIPT.new()
	shrine.name = StringName("PRP_SHRINE_HEAL_%s" % String(room_id))
	shrine.shrine_id = StringName("%s_shrine" % String(room_id))
	shrine.position = Vector2(float(tx) * 16.0 + 16.0, float(ty) * 16.0 + 16.0)
	ysort.add_child(shrine)
	return shrine


static func _spawn_trap(t: Dictionary, ysort: Node2D) -> void:
	var tid := StringName(str(t.get("id", "")))
	var tx: int = int(t.get("x", 0))
	var ty: int = int(t.get("y", 0))
	var pos := _tile_center(tx, ty)

	match tid:
		&"TRP_DART_WALL":
			var fires := str(t.get("fires", "E"))
			var fdir := Vector2.RIGHT
			if fires == "W":
				fdir = Vector2.LEFT
			elif fires == "N":
				fdir = Vector2.UP
			elif fires == "S":
				fdir = Vector2.DOWN
			var trap: StaticBody2D = TRP_DART_SCRIPT.new()
			trap.name = StringName("TRP_DART_WALL_%d_%d" % [tx, ty])
			trap.position = pos
			trap.fire_direction = fdir
			var sp := AnimatedSprite2D.new()
			sp.name = &"AnimatedSprite2D"
			sp.sprite_frames = DART_FRAMES
			sp.animation = &"idle"
			sp.autoplay = "idle"
			trap.add_child(sp)
			var col := CollisionShape2D.new()
			col.name = &"CollisionShape2D"
			var shape := RectangleShape2D.new()
			shape.size = Vector2(14.0, 14.0)
			col.shape = shape
			trap.add_child(col)
			ysort.add_child(trap)
		&"TRP_FLOOR_SPIKES":
			var spikes: Area2D = TRP_SPIKES_SCRIPT.new()
			spikes.name = StringName("TRP_FLOOR_SPIKES_%d_%d" % [tx, ty])
			spikes.position = pos
			ysort.add_child(spikes)
		&"TRP_POISON_VENT":
			var vent: Area2D = TRP_POISON_SCRIPT.new()
			vent.name = StringName("TRP_POISON_VENT_%d_%d" % [tx, ty])
			vent.position = pos
			ysort.add_child(vent)


static func _spawn_enemy(_room_id: StringName, e: Dictionary, grid: Array, wraith_walkable: Array[Vector2], inner_bounds: Rect2, ysort: Node2D, gs: Node) -> Node:
	var eid := StringName(str(e.get("id", "")))
	var tx: int = int(e.get("x", 0))
	var ty: int = int(e.get("y", 0))
	var pos := _tile_center(tx, ty)
	var patrol: Array = e.get("patrol", [])

	match eid:
		&"ENM_SLIME_OOZE":
			var slime: CharacterBody2D = ENM_SLIME_SCRIPT.new()
			slime.name = StringName("ENM_SLIME_OOZE_%d_%d" % [tx, ty])
			slime.position = pos
			if patrol.size() >= 2:
				slime.patrol_start = _tile_center(int(patrol[0][0]), int(patrol[0][1]))
				slime.patrol_end = _tile_center(int(patrol[1][0]), int(patrol[1][1]))
			var sp := AnimatedSprite2D.new()
			sp.name = &"AnimatedSprite2D"
			sp.sprite_frames = SLIME_FRAMES
			sp.animation = &"idle"
			sp.autoplay = "idle"
			slime.add_child(sp)
			var col := CollisionShape2D.new()
			col.name = &"CollisionShape2D"
			col.position = Vector2(0.0, 2.0)
			var shape := RectangleShape2D.new()
			shape.size = Vector2(12.0, 10.0)
			col.shape = shape
			slime.add_child(col)
			ysort.add_child(slime)
			return slime

		&"ENM_BONE_ARCHER":
			var archer: CharacterBody2D = ENM_ARCHER_SCRIPT.new()
			archer.name = StringName("ENM_BONE_ARCHER_%d_%d" % [tx, ty])
			archer.position = pos
			if patrol.size() >= 2:
				archer.patrol_start = _tile_center(int(patrol[0][0]), int(patrol[0][1]))
				archer.patrol_end = _tile_center(int(patrol[1][0]), int(patrol[1][1]))
			var sp := AnimatedSprite2D.new()
			sp.name = &"AnimatedSprite2D"
			sp.sprite_frames = ARCHER_FRAMES
			sp.animation = &"idle"
			sp.autoplay = "idle"
			archer.add_child(sp)
			var col := CollisionShape2D.new()
			col.name = &"CollisionShape2D"
			col.position = Vector2(0.0, 2.0)
			var shape := RectangleShape2D.new()
			shape.size = Vector2(12.0, 12.0)
			col.shape = shape
			archer.add_child(col)
			ysort.add_child(archer)
			return archer

		&"ENM_SKELETON":
			var skel: CharacterBody2D = ENM_SKELETON_SCRIPT.new()
			skel.name = StringName("ENM_SKELETON_%d_%d" % [tx, ty])
			skel.position = pos
			skel.is_elite = (str(e.get("variant", "")) == "elite")
			if patrol.size() >= 2:
				skel.patrol_start = _tile_center(int(patrol[0][0]), int(patrol[0][1]))
				skel.patrol_end = _tile_center(int(patrol[1][0]), int(patrol[1][1]))
			ysort.add_child(skel)
			return skel

		&"ENM_GARGOYLE":
			var garg: CharacterBody2D = ENM_GARGOYLE_SCRIPT.new()
			garg.name = StringName("ENM_GARGOYLE_%d_%d" % [tx, ty])
			garg.position = pos
			garg.start_dormant = true
			ysort.add_child(garg)
			return garg

		&"ENM_WRAITH":
			var wraith: CharacterBody2D = ENM_WRAITH_SCRIPT.new()
			wraith.name = StringName("ENM_WRAITH_%d_%d" % [tx, ty])
			wraith.position = pos
			wraith.set_room_grid(grid, 16)
			if wraith.walkable_tiles.is_empty():
				wraith.set_walkable_tiles(wraith_walkable, inner_bounds)
			ysort.add_child(wraith)
			return wraith

		&"ENM_WARDEN_KNIGHT":
			if _get_flag(gs, &"R12_warden_defeated"):
				return null
			var warden: CharacterBody2D = ENM_WARDEN_SCRIPT.new()
			warden.name = &"ENM_WARDEN_KNIGHT"
			warden.position = pos
			ysort.add_child(warden)
			return warden

	return null


static func _tile_center(tx: int, ty: int) -> Vector2:
	return Vector2(float(tx) * 16.0 + 8.0, float(ty) * 16.0 + 8.0)


static func _floor_atlas(x: int, y: int) -> Vector2i:
	var idx: int = (x * 3 + y * 5) % 8
	return Vector2i(idx, 4 + (idx % 2))


static func _grid_char(grid: Array, x: int, y: int) -> String:
	if y < 0 or y >= grid.size():
		return "#"
	var row: String = str(grid[y])
	if x < 0 or x >= row.length():
		return "#"
	return row[x]


static func _get_flag(gs: Node, flag_name: StringName) -> bool:
	if gs == null or flag_name == &"" or not gs.has_method(&"get_flag"):
		return false
	return bool(gs.call(&"get_flag", flag_name))
