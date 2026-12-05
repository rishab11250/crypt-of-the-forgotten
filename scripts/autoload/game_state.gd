extends Node

signal inventory_changed(keys: int, gold: int, equipped: Dictionary)
signal status_message(msg: String)
signal stats_changed(hp: int, max_hp: int, mp: int, max_mp: int, sta: float, max_sta: float)

const CONSUMABLE_CAP: int = 5
const GOLD_CAP: int = 999
const CONSUMABLE_IDS: Array[StringName] = [
	&"CON_HEAL_VIAL",
	&"CON_MANA_FLASK",
	&"CON_ANTIDOTE_HERB",
	&"CON_ANCIENT_SHARD",
]
const KEY_IDS: Array[StringName] = [
	&"KEY_IRON_CRYPT",
	&"KEY_SILVER_RELIQUARY",
	&"KEY_SANCTUM_SEAL",
	&"KEY_BOSS_CROWN",
]

var vertical_slice_mode: bool = false
var in_full_dungeon: bool = false
var save_file_path: String = "user://savegame.json"

var max_hp: int = 16
var hp: int = 16
var max_mp: int = 60
var mp: int = 60
var max_sta: float = 100.0
var sta: float = 100.0
var gold: int = 79
var keys: int = 0
var inventory: Dictionary = {}
var equipped: Dictionary = {}
var room_flags: Dictionary = {}
var toxin_active: bool = false
var poison_immune_timer: float = 0.0

var current_room: StringName = &"R01"
var checkpoint_room: StringName = &"R01"
var visited_rooms: Array[StringName] = []
var cleared_rooms: Array[StringName] = []
var bonus_sword_damage: int = 0
var shard_tempering_used: bool = false
var active_slot1_skill: StringName = &"WPN_CRYPT_LANTERN"
var death_count: int = 0
var elapsed_time: float = 0.0
var victory_achieved: bool = false
var shards_found: int = 0


func _ready() -> void:
	reset_vertical_slice()


func reset_vertical_slice() -> void:
	vertical_slice_mode = true
	in_full_dungeon = false
	max_hp = 16
	hp = 16
	max_mp = 60
	mp = 60
	max_sta = 100.0
	sta = 100.0
	gold = 79
	keys = 0
	toxin_active = false
	poison_immune_timer = 0.0
	current_room = &"R09"
	checkpoint_room = &"R09"
	visited_rooms.clear()
	cleared_rooms.clear()
	bonus_sword_damage = 0
	shard_tempering_used = false
	active_slot1_skill = &"WPN_CRYPT_LANTERN"
	death_count = 0
	elapsed_time = 0.0
	victory_achieved = false
	shards_found = 0
	inventory = {
		&"WPN_RUSTED_BLADE": 1,
		&"WPN_CRYPT_LANTERN": 1,
		&"ARM_LEATHER_MAIL": 1,
	}
	equipped = {
		"weapon": &"WPN_RUSTED_BLADE",
		"lantern": &"WPN_CRYPT_LANTERN",
		"armor": &"ARM_LEATHER_MAIL",
		"shield": &"",
	}
	room_flags = {
		&"R09_bridge_extended": false,
		&"R09_secret_wall_open": false,
	}
	inventory_changed.emit(keys, gold, get_equipped_dict())
	stats_changed.emit(hp, max_hp, mp, max_mp, sta, max_sta)


func reset_new_game() -> void:
	vertical_slice_mode = false
	in_full_dungeon = true
	max_hp = 12
	hp = 12
	max_mp = 60
	mp = 60
	max_sta = 100.0
	sta = 100.0
	gold = 0
	keys = 0
	toxin_active = false
	poison_immune_timer = 0.0
	current_room = &"R01"
	checkpoint_room = &"R01"
	visited_rooms = [&"R01"]
	cleared_rooms.clear()
	bonus_sword_damage = 0
	shard_tempering_used = false
	active_slot1_skill = &"WPN_CRYPT_LANTERN"
	death_count = 0
	elapsed_time = 0.0
	victory_achieved = false
	shards_found = 0
	inventory = {
		&"WPN_RUSTED_BLADE": 1,
		&"ARM_LEATHER_MAIL": 1,
	}
	equipped = {
		"weapon": &"WPN_RUSTED_BLADE",
		"lantern": &"",
		"armor": &"ARM_LEATHER_MAIL",
		"shield": &"",
	}
	room_flags = {}
	inventory_changed.emit(keys, gold, get_equipped_dict())
	stats_changed.emit(hp, max_hp, mp, max_mp, sta, max_sta)


func has_item(id: StringName) -> bool:
	var key: StringName = StringName(id)
	return int(inventory.get(key, 0)) > 0


func get_item_count(id: StringName) -> int:
	var key: StringName = StringName(id)
	return int(inventory.get(key, 0))


func grant_item(id: StringName, count: int = 1) -> void:
	if count <= 0:
		return
	var key: StringName = StringName(id)
	if key == &"CON_GOLD_COIN":
		add_gold(count)
		return

	var old_count: int = int(inventory.get(key, 0))
	var stats_updated: bool = false

	if key in CONSUMABLE_IDS:
		var new_count: int = mini(CONSUMABLE_CAP, old_count + count)
		inventory[key] = new_count
		if key == &"CON_ANCIENT_SHARD":
			var added: int = maxi(0, new_count - old_count)
			shards_found = mini(CONSUMABLE_CAP, shards_found + added)
	else:
		inventory[key] = old_count + count

	if key in KEY_IDS:
		keys = _recompute_keys()
	elif key == &"SHD_IRON_BUCKLER":
		equipped["shield"] = &"SHD_IRON_BUCKLER"
	elif key == &"WPN_RUNED_LONGSWORD":
		equipped["weapon"] = &"WPN_RUNED_LONGSWORD"
	elif key == &"WPN_RUSTED_BLADE":
		if StringName(equipped.get("weapon", &"")) != &"WPN_RUNED_LONGSWORD":
			equipped["weapon"] = &"WPN_RUSTED_BLADE"
	elif key == &"WPN_CRYPT_LANTERN":
		equipped["lantern"] = key
		if active_slot1_skill == &"" or not has_item(&"REL_EMBER_RING"):
			active_slot1_skill = &"WPN_CRYPT_LANTERN"
	elif key == &"ARM_WARDEN_PLATE":
		equipped["armor"] = &"ARM_WARDEN_PLATE"
	elif key == &"ARM_LEATHER_MAIL":
		if StringName(equipped.get("armor", &"")) != &"ARM_WARDEN_PLATE":
			equipped["armor"] = &"ARM_LEATHER_MAIL"
	elif key == &"REL_HEART_VESSEL":
		if old_count == 0:
			max_hp += 4
			hp = max_hp
			stats_updated = true
	elif key == &"REL_EMBER_RING":
		if not has_item(&"WPN_CRYPT_LANTERN"):
			active_slot1_skill = &"REL_EMBER_RING"

	inventory_changed.emit(keys, gold, get_equipped_dict())
	if stats_updated:
		stats_changed.emit(hp, max_hp, mp, max_mp, sta, max_sta)


func consume_item(id: StringName, count: int = 1) -> bool:
	if count <= 0:
		return false
	var key: StringName = StringName(id)
	var current: int = int(inventory.get(key, 0))
	if current < count:
		return false
	var remaining: int = current - count
	if remaining <= 0:
		inventory.erase(key)
	else:
		inventory[key] = remaining
	if key in KEY_IDS:
		keys = _recompute_keys()
	inventory_changed.emit(keys, gold, get_equipped_dict())
	return true


func add_gold(amount: int) -> void:
	gold = clampi(gold + amount, 0, GOLD_CAP)
	inventory_changed.emit(keys, gold, get_equipped_dict())


func toggle_slot1_skill() -> StringName:
	var has_lantern: bool = has_item(&"WPN_CRYPT_LANTERN")
	var has_ring: bool = has_item(&"REL_EMBER_RING")
	if has_lantern and has_ring:
		if active_slot1_skill == &"REL_EMBER_RING":
			active_slot1_skill = &"WPN_CRYPT_LANTERN"
		else:
			active_slot1_skill = &"REL_EMBER_RING"
		inventory_changed.emit(keys, gold, get_equipped_dict())
	elif has_ring:
		active_slot1_skill = &"REL_EMBER_RING"
	else:
		active_slot1_skill = &"WPN_CRYPT_LANTERN"
	return active_slot1_skill


func apply_shard_tempering(choice: StringName) -> bool:
	if shard_tempering_used:
		return false
	if get_item_count(&"CON_ANCIENT_SHARD") < 3:
		return false
	var c: StringName = StringName(choice)
	if c != &"sword" and c != &"hp" and c != &"mp":
		return false
	if not consume_item(&"CON_ANCIENT_SHARD", 3):
		return false

	shard_tempering_used = true
	match c:
		&"sword":
			bonus_sword_damage += 1
		&"hp":
			max_hp += 2
			hp = max_hp
		&"mp":
			max_mp += 20
			mp = max_mp

	stats_changed.emit(hp, max_hp, mp, max_mp, sta, max_sta)
	inventory_changed.emit(keys, gold, get_equipped_dict())
	return true


func mark_room_visited(room_id: StringName) -> void:
	var rid: StringName = StringName(room_id)
	if rid == &"":
		return
	if not visited_rooms.has(rid):
		visited_rooms.append(rid)


func mark_room_cleared(room_id: StringName) -> void:
	var rid: StringName = StringName(room_id)
	if rid == &"":
		return
	if not cleared_rooms.has(rid):
		cleared_rooms.append(rid)


func is_room_cleared(room_id: StringName) -> bool:
	return cleared_rooms.has(StringName(room_id))


func get_total_shards_found() -> int:
	var held: int = get_item_count(&"CON_ANCIENT_SHARD")
	var spent: int = 3 if shard_tempering_used else 0
	return mini(CONSUMABLE_CAP, maxi(shards_found, held + spent))


func compute_appraisal_rank() -> String:
	var found_shards: int = get_total_shards_found()
	var has_r13: bool = visited_rooms.has(&"R13")
	var has_r19: bool = visited_rooms.has(&"R19")
	if visited_rooms.size() >= 20 and has_r13 and has_r19 and found_shards >= 5 and death_count <= 2:
		return "S"
	if (has_r13 or has_r19) and found_shards >= 3:
		return "A"
	return "B"


func restore_full_stats() -> void:
	hp = max_hp
	mp = max_mp
	sta = max_sta
	toxin_active = false
	poison_immune_timer = 0.0
	stats_changed.emit(hp, max_hp, mp, max_mp, sta, max_sta)


func has_save_file() -> bool:
	return FileAccess.file_exists(save_file_path)


func save_checkpoint(room_id: StringName = &"") -> bool:
	if room_id != &"":
		checkpoint_room = StringName(room_id)

	var inv_out: Dictionary = {}
	for k in inventory.keys():
		inv_out[String(k)] = int(inventory[k])

	var eq_out: Dictionary = {}
	for k in equipped.keys():
		eq_out[String(k)] = String(equipped[k])

	var flags_out: Dictionary = {}
	for k in room_flags.keys():
		flags_out[String(k)] = bool(room_flags[k])

	var visited_out: Array[String] = []
	for r in visited_rooms:
		visited_out.append(String(r))

	var cleared_out: Array[String] = []
	for r in cleared_rooms:
		cleared_out.append(String(r))

	var payload: Dictionary = {
		"version": 1,
		"checkpoint_room": String(checkpoint_room),
		"current_room": String(current_room),
		"max_hp": max_hp,
		"max_mp": max_mp,
		"max_sta": max_sta,
		"gold": gold,
		"keys": keys,
		"inventory": inv_out,
		"equipped": eq_out,
		"room_flags": flags_out,
		"visited_rooms": visited_out,
		"cleared_rooms": cleared_out,
		"bonus_sword_damage": bonus_sword_damage,
		"shard_tempering_used": shard_tempering_used,
		"active_slot1_skill": String(active_slot1_skill),
		"death_count": death_count,
		"elapsed_time": elapsed_time,
		"victory_achieved": victory_achieved,
		"shards_found": shards_found,
	}

	var file := FileAccess.open(save_file_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true


func load_checkpoint() -> bool:
	if not has_save_file():
		return false
	var file := FileAccess.open(save_file_path, FileAccess.READ)
	if file == null:
		return false
	var raw_text: String = file.get_as_text()
	file.close()

	var json := JSON.new()
	if json.parse(raw_text) != OK:
		return false
	if not (json.data is Dictionary):
		return false

	var data: Dictionary = json.data
	vertical_slice_mode = false
	in_full_dungeon = true

	checkpoint_room = StringName(str(data.get("checkpoint_room", "R01")))
	current_room = checkpoint_room
	max_hp = maxi(1, int(data.get("max_hp", 12)))
	max_mp = maxi(0, int(data.get("max_mp", 60)))
	max_sta = maxf(1.0, float(data.get("max_sta", 100.0)))
	hp = max_hp
	mp = max_mp
	sta = max_sta
	toxin_active = false
	poison_immune_timer = 0.0
	gold = clampi(int(data.get("gold", 0)), 0, GOLD_CAP)

	inventory.clear()
	var inv_raw: Variant = data.get("inventory", {})
	if inv_raw is Dictionary:
		for k in inv_raw.keys():
			var count: int = int(inv_raw[k])
			if count > 0:
				inventory[StringName(str(k))] = count

	equipped = {
		"weapon": &"WPN_RUSTED_BLADE",
		"lantern": &"",
		"armor": &"ARM_LEATHER_MAIL",
		"shield": &"",
	}
	var eq_raw: Variant = data.get("equipped", {})
	if eq_raw is Dictionary:
		for k in eq_raw.keys():
			equipped[str(k)] = StringName(str(eq_raw[k]))

	room_flags.clear()
	var flags_raw: Variant = data.get("room_flags", {})
	if flags_raw is Dictionary:
		for k in flags_raw.keys():
			room_flags[StringName(str(k))] = bool(flags_raw[k])

	visited_rooms.clear()
	var vis_raw: Variant = data.get("visited_rooms", [])
	if vis_raw is Array:
		for r in vis_raw:
			mark_room_visited(StringName(str(r)))
	mark_room_visited(checkpoint_room)

	cleared_rooms.clear()
	var clr_raw: Variant = data.get("cleared_rooms", [])
	if clr_raw is Array:
		for r in clr_raw:
			mark_room_cleared(StringName(str(r)))

	bonus_sword_damage = int(data.get("bonus_sword_damage", 0))
	shard_tempering_used = bool(data.get("shard_tempering_used", false))
	active_slot1_skill = StringName(str(data.get("active_slot1_skill", "WPN_CRYPT_LANTERN")))
	death_count = int(data.get("death_count", 0))
	elapsed_time = float(data.get("elapsed_time", 0.0))
	victory_achieved = bool(data.get("victory_achieved", false))
	shards_found = int(data.get("shards_found", get_item_count(&"CON_ANCIENT_SHARD")))

	keys = _recompute_keys()
	inventory_changed.emit(keys, gold, get_equipped_dict())
	stats_changed.emit(hp, max_hp, mp, max_mp, sta, max_sta)
	return true


func set_flag(flag_name: StringName, value: bool) -> void:
	room_flags[StringName(flag_name)] = value


func get_flag(flag_name: StringName) -> bool:
	return bool(room_flags.get(StringName(flag_name), false))


func get_equipped_dict() -> Dictionary:
	return equipped.duplicate()


func emit_status(msg: String) -> void:
	status_message.emit(msg)


func _recompute_keys() -> int:
	var total: int = 0
	for k in KEY_IDS:
		total += int(inventory.get(k, 0))
	return total
