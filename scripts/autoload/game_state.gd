extends Node

signal inventory_changed(keys: int, gold: int, equipped: Dictionary)
signal status_message(msg: String)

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


func _ready() -> void:
	reset_vertical_slice()


func reset_vertical_slice() -> void:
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
	inventory[key] = int(inventory.get(key, 0)) + count
	if key == &"KEY_IRON_CRYPT" or key == &"KEY_SILVER_RELIQUARY" or key == &"KEY_SANCTUM_SEAL" or key == &"KEY_BOSS_CROWN":
		keys = maxi(0, keys + count)
	elif key == &"SHD_IRON_BUCKLER":
		equipped["shield"] = &"SHD_IRON_BUCKLER"
	elif key == &"WPN_RUSTED_BLADE" or key == &"WPN_RUNED_LONGSWORD":
		equipped["weapon"] = key
	elif key == &"WPN_CRYPT_LANTERN":
		equipped["lantern"] = key
	elif key == &"ARM_LEATHER_MAIL" or key == &"ARM_WARDEN_PLATE":
		equipped["armor"] = key
	inventory_changed.emit(keys, gold, get_equipped_dict())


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
	inventory_changed.emit(keys, gold, get_equipped_dict())
	return true


func add_gold(amount: int) -> void:
	gold = clampi(gold + amount, 0, 999)
	inventory_changed.emit(keys, gold, get_equipped_dict())


func set_flag(flag_name: StringName, value: bool) -> void:
	room_flags[StringName(flag_name)] = value


func get_flag(flag_name: StringName) -> bool:
	return bool(room_flags.get(StringName(flag_name), false))


func get_equipped_dict() -> Dictionary:
	return equipped.duplicate()


func emit_status(msg: String) -> void:
	status_message.emit(msg)
