class_name DungeonData
extends RefCounted

const TITLE: String = "Crypt of the Forgotten"
const VERSION: String = "1.0.0-m2"
const TILE_SIZE_PX: int = 16
const VIEWPORT_PX: Dictionary = {
	"width": 320,
	"height": 240,
	"tiles_w": 20,
	"tiles_h": 15,
	"hud_top_reserve_px": 24,
	"playable_height_px": 216
}
const STARTING_ITEMS: Array = ["WPN_RUSTED_BLADE", "ARM_LEATHER_MAIL"]
const TILE_LEGEND: Dictionary = {
	"#": "Solid wall / indestructible pillar",
	".": "Walkable floor",
	"~": "Shallow floodwater / cistern channel",
	" ": "Chasm void",
	"D": "Unlocked or secret doorway (2-tile span)",
	"L": "Locked, puzzle-gated, or boss gate (2-tile span)",
	"S": "Staircase between floors (2-tile span)",
	"T": "Trap (TRP_FLOOR_SPIKES, TRP_DART_WALL, TRP_POISON_VENT)",
	"P": "Interactive prop, shrine, brazier, lever, tablet, or cover",
	"E": "Enemy or Boss spawn point",
	"I": "Chest, key pedestal, weapon, armor, relic, or shard"
}
const PUZZLES: Array = [
	{
		"id": "PZL_R04_BONE_GATE",
		"room": "R04",
		"name": "Twin Bone-Gate Plates",
		"type": "push_block_pressure_plate",
		"requires_items": [],
		"unlocks_doors": [
			"R04->R05"
		],
		"rewards": []
	},
	{
		"id": "PZL_R10_FOUR_BRAZIERS",
		"room": "R10",
		"name": "Hymn of Four Flames",
		"type": "clockwise_brazier_ignition",
		"requires_items": [
			"WPN_CRYPT_LANTERN"
		],
		"unlocks_doors": [
			"R10->R11",
			"R10->R12"
		],
		"rewards": []
	},
	{
		"id": "PZL_R16_THREE_SEALS",
		"room": "R16",
		"name": "Canticle of the Three Seals",
		"type": "three_lever_alignment",
		"requires_items": [],
		"unlocks_doors": [],
		"rewards": [
			"KEY_SANCTUM_SEAL"
		]
	}
]
const CONNECTIONS: Array = [
	{
		"from": "R01",
		"to": "R02",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R01",
		"to": "R03",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R02",
		"to": "R04",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R04",
		"to": "R05",
		"door_type": "DOR_PUZZLE_GATE",
		"requires_puzzles": [
			"PZL_R04_BONE_GATE"
		],
		"bidirectional": true
	},
	{
		"from": "R05",
		"to": "R06",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R05",
		"to": "R07",
		"door_type": "DOR_IRON_LOCKED",
		"requires_items": [
			"KEY_IRON_CRYPT"
		],
		"bidirectional": true
	},
	{
		"from": "R07",
		"to": "R08",
		"door_type": "STAIRS",
		"bidirectional": true
	},
	{
		"from": "R08",
		"to": "R09",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R08",
		"to": "R10",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R09",
		"to": "R13",
		"door_type": "DOR_SECRET_WALL",
		"requires_items": [
			"WPN_CRYPT_LANTERN"
		],
		"bidirectional": true
	},
	{
		"from": "R10",
		"to": "R11",
		"door_type": "DOR_PUZZLE_GATE",
		"requires_puzzles": [
			"PZL_R10_FOUR_BRAZIERS"
		],
		"bidirectional": true
	},
	{
		"from": "R10",
		"to": "R12",
		"door_type": "DOR_PUZZLE_GATE",
		"requires_puzzles": [
			"PZL_R10_FOUR_BRAZIERS"
		],
		"bidirectional": true
	},
	{
		"from": "R12",
		"to": "R14",
		"door_type": "DOR_SILVER_LOCKED",
		"requires_items": [
			"KEY_SILVER_RELIQUARY"
		],
		"bidirectional": true
	},
	{
		"from": "R14",
		"to": "R15",
		"door_type": "STAIRS",
		"bidirectional": true
	},
	{
		"from": "R15",
		"to": "R16",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R15",
		"to": "R17",
		"door_type": "DOR_WOOD_OPEN",
		"bidirectional": true
	},
	{
		"from": "R15",
		"to": "R18",
		"door_type": "DOR_SEAL_GATE",
		"requires_items": [
			"KEY_SANCTUM_SEAL"
		],
		"bidirectional": true
	},
	{
		"from": "R18",
		"to": "R19",
		"door_type": "DOR_SECRET_WALL",
		"requires_items": [
			"WPN_CRYPT_LANTERN"
		],
		"bidirectional": true
	},
	{
		"from": "R18",
		"to": "R20",
		"door_type": "DOR_BOSS_GATE",
		"requires_items": [
			"KEY_BOSS_CROWN"
		],
		"bidirectional": true
	}
]
const DOOR_LOCK_FLAGS: Dictionary = {
	"DOR_IRON_LOCKED": "door_iron_R05_R07",
	"DOR_SILVER_LOCKED": "door_silver_R12_R14",
	"DOR_SEAL_GATE": "door_seal_R15_R18",
	"DOR_BOSS_GATE": "door_boss_R18_R20"
}
const LORE_TABLETS: Dictionary = {
	"R01": {
		"id": "LORE_R01",
		"room": "R01",
		"title": "Oath of the Threshold",
		"text": "Here sleeps a crown the world struck from its ledger. Tread softly, Warden—iron rusts, yet oaths endure in stone."
	},
	"R03": {
		"id": "LORE_R03",
		"room": "R03",
		"title": "The Fallen Warden's Note",
		"text": "Take my lantern (WPN_CRYPT_LANTERN). In the West Bone-Gate (R04), weight holds the twin stones silent—shift the block where the dust lies thickest."
	},
	"R10": {
		"id": "LORE_R10",
		"room": "R10",
		"title": "Hymn of Four Flames",
		"text": "From coldest north to setting west, wake the hearth in clockwise rest. Only living flame (WPN_CRYPT_LANTERN) unlocks the armory and the Captain's hall."
	},
	"R16": {
		"id": "LORE_R16",
		"room": "R16",
		"title": "Canticle of the Three Seals",
		"text": "First Ash, then Crown, then Vigil last—turn the three pillars (PRP_LEVER_SWITCH) as the King's reign passed."
	},
	"R18": {
		"id": "LORE_R18",
		"room": "R18",
		"title": "Malakor's Confession",
		"text": "I locked the sun outside to save my house from rot. Now I am ash wearing gold. Take the Crown (KEY_BOSS_CROWN)—open R20 and grant me the mercy of an ending."
	},
	"R20": {
		"id": "LORE_R20",
		"room": "R20",
		"title": "Sanctum Ascension Altar",
		"text": "The seal is broken and King Malakor's vigil has ended. Step into the light of the Ascension Altar to deliver the Warden's Appraisal."
	}
}
const ITEM_META: Dictionary = {
	"WPN_RUSTED_BLADE": {
		"id": "WPN_RUSTED_BLADE",
		"name": "Rusted Relic-Blade",
		"category": "weapon",
		"stack_cap": 1,
		"where_found": "Starting Gear (R01)",
		"description": "Damage: 2 normal / 3 Charged Spin. Reach: 20 px, 0.28s cycle. Reliable iron shortblade.",
		"icon_path": "res://assets/items/WPN_RUSTED_BLADE.png"
	},
	"WPN_CRYPT_LANTERN": {
		"id": "WPN_CRYPT_LANTERN",
		"name": "Brass Crypt-Lantern",
		"category": "lantern",
		"stack_cap": 1,
		"where_found": "R03 (East Rest Alcove)",
		"description": "36 px passive light & secret-wall glint. Skill: Lantern Flare (15 MP, 48 px wave, 2 Fire dmg / 4 vs Slime & Wraith).",
		"icon_path": "res://assets/items/WPN_CRYPT_LANTERN.png"
	},
	"WPN_RUNED_LONGSWORD": {
		"id": "WPN_RUNED_LONGSWORD",
		"name": "Runed Longsword",
		"category": "weapon",
		"stack_cap": 1,
		"where_found": "R11 (Cursed Treasury)",
		"description": "Damage: 4 normal / 6 Charged Spin (+1 vs undead on Spin). Reach: 26 px, 0.26s cycle.",
		"icon_path": "res://assets/items/WPN_RUNED_LONGSWORD.png"
	},
	"ARM_LEATHER_MAIL": {
		"id": "ARM_LEATHER_MAIL",
		"name": "Boiled Leather Mail",
		"category": "armor",
		"stack_cap": 1,
		"where_found": "Starting Gear (R01)",
		"description": "Defense: 0 flat reduction, full 96 px/s speed. Light traveler's brigandine.",
		"icon_path": "res://assets/items/ARM_LEATHER_MAIL.png"
	},
	"SHD_IRON_BUCKLER": {
		"id": "SHD_IRON_BUCKLER",
		"name": "Iron Crypt-Buckler",
		"category": "shield",
		"stack_cap": 1,
		"where_found": "R13 (Secret Shadow Vault)",
		"description": "Blocks 100% of frontal melee & arrow damage (50% boss slam mitigation) at 15 STA; 0.18s parry reflects projectiles.",
		"icon_path": "res://assets/items/SHD_IRON_BUCKLER.png"
	},
	"ARM_WARDEN_PLATE": {
		"id": "ARM_WARDEN_PLATE",
		"name": "Sanctified Warden Plate",
		"category": "armor",
		"stack_cap": 1,
		"where_found": "R17 (Ash Gallery)",
		"description": "Reduces incoming damage by 1 (min 1), limits Toxin/Poison to 1 tick (1 HP), and prevents graze knockback.",
		"icon_path": "res://assets/items/ARM_WARDEN_PLATE.png"
	},
	"KEY_IRON_CRYPT": {
		"id": "KEY_IRON_CRYPT",
		"name": "Iron Crypt Key",
		"category": "key",
		"stack_cap": 1,
		"where_found": "R06 (Crypt-Keeper's Study)",
		"description": "Unlocks DOR_IRON_LOCKED in R05/R07 leading down to Floor 2.",
		"icon_path": "res://assets/items/KEY_IRON_CRYPT.png"
	},
	"KEY_SILVER_RELIQUARY": {
		"id": "KEY_SILVER_RELIQUARY",
		"name": "Silver Reliquary Key",
		"category": "key",
		"stack_cap": 1,
		"where_found": "R12 (Warden's Barracks)",
		"description": "Unlocks DOR_SILVER_LOCKED in R12/R14 leading down to Floor 3.",
		"icon_path": "res://assets/items/KEY_SILVER_RELIQUARY.png"
	},
	"KEY_SANCTUM_SEAL": {
		"id": "KEY_SANCTUM_SEAL",
		"name": "Sanctum Seal",
		"category": "key",
		"stack_cap": 1,
		"where_found": "R16 (Ritual Pillar Puzzle)",
		"description": "Unlocks DOR_SEAL_GATE in R15/R18 opening the Pre-Boss Sanctuary.",
		"icon_path": "res://assets/items/KEY_SANCTUM_SEAL.png"
	},
	"KEY_BOSS_CROWN": {
		"id": "KEY_BOSS_CROWN",
		"name": "Crown of the Forgotten",
		"category": "key",
		"stack_cap": 1,
		"where_found": "R18 (Pre-Boss Sanctuary)",
		"description": "Unlocks DOR_BOSS_GATE in R18/R20 opening The Forgotten King's Sanctum.",
		"icon_path": "res://assets/items/KEY_BOSS_CROWN.png"
	},
	"CON_HEAL_VIAL": {
		"id": "CON_HEAL_VIAL",
		"name": "Crimson Heal Vial",
		"category": "consumable",
		"stack_cap": 5,
		"where_found": "Chests (R02, R12, R19) & Shrine Basin",
		"description": "Restores +6 HP (3 Hearts). Quick-key 1.",
		"icon_path": "res://assets/items/CON_HEAL_VIAL.png"
	},
	"CON_MANA_FLASK": {
		"id": "CON_MANA_FLASK",
		"name": "Azure Mana Flask",
		"category": "consumable",
		"stack_cap": 5,
		"where_found": "R10, R11, R15, R19 & Shrine Basin",
		"description": "Restores +40 MP (4 crystals). Quick-key 2.",
		"icon_path": "res://assets/items/CON_MANA_FLASK.png"
	},
	"CON_ANTIDOTE_HERB": {
		"id": "CON_ANTIDOTE_HERB",
		"name": "Pale Antidote Herb",
		"category": "consumable",
		"stack_cap": 5,
		"where_found": "Urns/Crates (R08, R09, R12, R14, R17) & Shrine Basin",
		"description": "Cures Toxin/Poison and grants 15s Poison Immunity. Quick-key 3.",
		"icon_path": "res://assets/items/CON_ANTIDOTE_HERB.png"
	},
	"CON_GOLD_COIN": {
		"id": "CON_GOLD_COIN",
		"name": "Ancient Gold Coin",
		"category": "currency",
		"stack_cap": 999,
		"where_found": "Crates, urns, chests, and enemies",
		"description": "Spent at Shrine Offering Basins (R03, R18) and tallied in the Final Appraisal.",
		"icon_path": "res://assets/items/CON_GOLD_COIN.png"
	},
	"CON_ANCIENT_SHARD": {
		"id": "CON_ANCIENT_SHARD",
		"name": "Ancient Sanctum Shard",
		"category": "shard",
		"stack_cap": 5,
		"where_found": "Hidden caches (R02, R05, R09, R13, R19)",
		"description": "Offer 3 Shards at a Healing Shrine for permanent Tempering (+1 DMG, +2 Max HP, or +20 Max MP).",
		"icon_path": "res://assets/items/CON_ANCIENT_SHARD.png"
	},
	"REL_HEART_VESSEL": {
		"id": "REL_HEART_VESSEL",
		"name": "Vessel of Undying Pulse",
		"category": "relic",
		"stack_cap": 1,
		"where_found": "R06 (Crypt-Keeper's Study)",
		"description": "Permanently increases Max HP by +4 (+2 Hearts) and refills health to full.",
		"icon_path": "res://assets/items/REL_HEART_VESSEL.png"
	},
	"REL_SHADOW_CLOAK": {
		"id": "REL_SHADOW_CLOAK",
		"name": "Cloak of the Dusk-Scout",
		"category": "relic",
		"stack_cap": 1,
		"where_found": "R13 (Secret Shadow Vault)",
		"description": "Extends Dodge Roll i-frames to 0.26s, passes safely over spikes & poison vents, and reduces enemy aggro range by 25%.",
		"icon_path": "res://assets/items/REL_SHADOW_CLOAK.png"
	},
	"REL_EMBER_RING": {
		"id": "REL_EMBER_RING",
		"name": "Ring of Kindled Ash",
		"category": "relic",
		"stack_cap": 1,
		"where_found": "R17 (Ash Gallery)",
		"description": "Unlocks Ember Bolt (20 MP, piercing 160 px/s 5 Fire dmg / 10 vs Slime & Wraith) and lowers Lantern Flare cost to 10 MP.",
		"icon_path": "res://assets/items/REL_EMBER_RING.png"
	}
}
const ROOMS: Dictionary = {
	"R01": {
		"id": "R01",
		"name": "Crypt Entrance Hall",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 16,
		"height": 12,
		"viewport_mode": "centered",
		"spawn_point": {
			"x": 7.5,
			"y": 8.5
		},
		"enemies": [],
		"items": [],
		"props": [
			{
				"id": "PRP_LORE_TABLET",
				"x": 7,
				"y": 2,
				"note": "Oath of the Threshold"
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 12,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 10
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 12,
				"y": 8
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 4,
				"drop": "CON_GOLD_COIN",
				"amount": 4
			},
			{
				"id": "PRP_URN",
				"x": 12,
				"y": 4,
				"drop": "CON_GOLD_COIN",
				"amount": 4
			},
			{
				"id": "PRP_URN",
				"x": 12,
				"y": 10
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 8,
				"drop": "CON_GOLD_COIN",
				"amount": 3
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R02",
				"span_tiles": 2,
				"tiles": [[0, 5], [0, 6]]
			},
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R03",
				"span_tiles": 2,
				"tiles": [[15, 5], [15, 6]]
			}
		],
		"grid": [
			"################",
			"#..P........P..#",
			"#......PP......#",
			"#..............#",
			"#..P........P..#",
			"D..............D",
			"D..............D",
			"#..............#",
			"#..P........P..#",
			"#..............#",
			"#..P........P..#",
			"################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(16, 12),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_WIND_HOLLOW",
		"camera_mode": "centered",
		"spawn_default": Vector2(7.5, 8.5),
		"connections": [
			{
				"from": "R01",
				"to": "R02",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R01",
				"to": "R03",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": []
	},
	"R02": {
		"id": "R02",
		"name": "West Ossuary",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 18,
		"height": 13,
		"viewport_mode": "centered",
		"enemies": [
			{
				"id": "ENM_SKELETON",
				"x": 7,
				"y": 2,
				"patrol": [[7, 2], [11, 2]]
			},
			{
				"id": "ENM_SKELETON",
				"x": 10,
				"y": 6,
				"patrol": [[8, 6], [13, 6]]
			}
		],
		"items": [
			{
				"id": "CON_HEAL_VIAL",
				"x": 14,
				"y": 10,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 14,
				"y": 10,
				"amount": 12,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_ANCIENT_SHARD",
				"x": 1,
				"y": 1,
				"shard_index": 1,
				"note": "Behind smashable PRP_CRATE cluster"
			}
		],
		"props": [
			{
				"id": "PRP_CRATE",
				"x": 2,
				"y": 1
			},
			{
				"id": "PRP_CRATE",
				"x": 1,
				"y": 2
			},
			{
				"id": "PRP_CRATE",
				"x": 2,
				"y": 2
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 8,
				"drop": "CON_GOLD_COIN",
				"amount": 3
			},
			{
				"id": "PRP_CRATE",
				"x": 4,
				"y": 8
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 5,
				"y": 3
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 11,
				"y": 3
			},
			{
				"id": "PRP_URN",
				"x": 16,
				"y": 5,
				"drop": "CON_GOLD_COIN",
				"amount": 3
			},
			{
				"id": "PRP_URN",
				"x": 13,
				"y": 8
			},
			{
				"id": "PRP_URN",
				"x": 14,
				"y": 8,
				"drop": "CON_GOLD_COIN",
				"amount": 3
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 10
			},
			{
				"id": "PRP_CHEST_WOOD",
				"x": 14,
				"y": 10
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R01",
				"span_tiles": 2,
				"tiles": [[17, 5], [17, 6]]
			},
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "N",
				"target": "R04",
				"span_tiles": 2,
				"tiles": [[8, 0], [9, 0]]
			}
		],
		"grid": [
			"########DD########",
			"#IP.............P#",
			"#PP....E.........#",
			"#....PP....PP....#",
			"#....PP....PP....#",
			"#...............PD",
			"#.........E......D",
			"#................#",
			"#..PP........PP..#",
			"#................#",
			"#..P..........I..#",
			"#................#",
			"##################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(18, 13),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_WIND_HOLLOW",
		"camera_mode": "centered",
		"spawn_default": Vector2(9.0, 6.5),
		"connections": [
			{
				"from": "R01",
				"to": "R02",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R02",
				"to": "R04",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [
			{
				"id": "CON_ANCIENT_SHARD",
				"x": 1,
				"y": 1,
				"shard_index": 1,
				"note": "Behind smashable PRP_CRATE cluster"
			}
		],
		"room_flags": [
			"pickup_R02_shard_1"
		]
	},
	"R03": {
		"id": "R03",
		"name": "East Rest Alcove",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 14,
		"height": 12,
		"viewport_mode": "centered",
		"enemies": [],
		"items": [
			{
				"id": "WPN_CRYPT_LANTERN",
				"x": 6,
				"y": 5,
				"container": "PRP_CHEST_ORNATE",
				"guaranteed": true
			}
		],
		"props": [
			{
				"id": "PRP_SHRINE_HEAL",
				"x": 6,
				"y": 2,
				"checkpoint": true
			},
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 6,
				"y": 5
			},
			{
				"id": "PRP_LORE_TABLET",
				"x": 6,
				"y": 9,
				"note": "The Fallen Warden's Note"
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 10,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 8,
				"drop": "CON_GOLD_COIN",
				"amount": 4
			},
			{
				"id": "PRP_URN",
				"x": 10,
				"y": 8,
				"drop": "CON_GOLD_COIN",
				"amount": 4
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R01",
				"span_tiles": 2,
				"tiles": [[0, 5], [0, 6]]
			}
		],
		"grid": [
			"##############",
			"#..P......P..#",
			"#.....PP.....#",
			"#.....PP.....#",
			"#............#",
			"D.....I......#",
			"D............#",
			"#............#",
			"#..P......P..#",
			"#.....PP.....#",
			"#............#",
			"##############"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(14, 12),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "centered",
		"spawn_default": Vector2(7.0, 6.0),
		"connections": [
			{
				"from": "R01",
				"to": "R03",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": []
	},
	"R04": {
		"id": "R04",
		"name": "Bone-Gate Puzzle Chamber",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"puzzles": [
			"PZL_R04_BONE_GATE"
		],
		"enemies": [],
		"items": [
			{
				"id": "CON_GOLD_COIN",
				"x": 16,
				"y": 11,
				"amount": 6,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_PRESSURE_PLATE",
				"x": 5,
				"y": 2
			},
			{
				"id": "PRP_PRESSURE_PLATE",
				"x": 14,
				"y": 2
			},
			{
				"id": "PRP_PUSH_BLOCK",
				"x": 6,
				"y": 7
			},
			{
				"id": "PRP_PUSH_BLOCK",
				"x": 13,
				"y": 7
			},
			{
				"id": "PRP_LEVER_SWITCH",
				"x": 3,
				"y": 11,
				"note": "Resets push blocks if unsolved"
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 3,
				"y": 6
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 15,
				"y": 6
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 13
			},
			{
				"id": "PRP_URN",
				"x": 16,
				"y": 11
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 13
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "S",
				"target": "R02",
				"span_tiles": 2,
				"tiles": [[9, 14], [10, 14]]
			},
			{
				"id": "DOR_PUZZLE_GATE",
				"direction": "N",
				"target": "R05",
				"span_tiles": 2,
				"tiles": [[9, 0], [10, 0]],
				"requires_puzzles": [
					"PZL_R04_BONE_GATE"
				]
			}
		],
		"grid": [
			"#########LL#########",
			"#..P............P..#",
			"#....P........P....#",
			"#..................#",
			"#......##..##......#",
			"#..................#",
			"#..PP..........PP..#",
			"#.....P......P.....#",
			"#..................#",
			"#......##..##......#",
			"#..................#",
			"#..P............P..#",
			"#..................#",
			"#..P............P..#",
			"#########DD#########"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_WIND_HOLLOW",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R02",
				"to": "R04",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R04",
				"to": "R05",
				"door_type": "DOR_PUZZLE_GATE",
				"requires_puzzles": [
					"PZL_R04_BONE_GATE"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"puzzle_PZL_R04_BONE_GATE"
		]
	},
	"R05": {
		"id": "R05",
		"name": "Catacomb Gauntlet",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"enemies": [
			{
				"id": "ENM_SKELETON",
				"x": 3,
				"y": 3,
				"patrol": [[3, 3], [6, 3]]
			},
			{
				"id": "ENM_SKELETON",
				"x": 3,
				"y": 8,
				"patrol": [[3, 8], [8, 8]]
			},
			{
				"id": "ENM_BONE_ARCHER",
				"x": 16,
				"y": 3,
				"patrol": [[14, 3], [16, 3]]
			}
		],
		"items": [
			{
				"id": "CON_ANCIENT_SHARD",
				"x": 16,
				"y": 11,
				"shard_index": 2,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 16,
				"y": 11,
				"amount": 15,
				"container": "PRP_CHEST_WOOD"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_WOOD",
				"x": 16,
				"y": 11
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 10,
				"drop": "CON_GOLD_COIN",
				"amount": 4
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 11
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 13
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 13
			}
		],
		"traps": [
			{
				"id": "TRP_FLOOR_SPIKES",
				"x": 7,
				"y": 2
			},
			{
				"id": "TRP_FLOOR_SPIKES",
				"x": 12,
				"y": 2
			},
			{
				"id": "TRP_FLOOR_SPIKES",
				"x": 12,
				"y": 5
			},
			{
				"id": "TRP_FLOOR_SPIKES",
				"x": 6,
				"y": 6
			},
			{
				"id": "TRP_FLOOR_SPIKES",
				"x": 15,
				"y": 9
			}
		],
		"doors": [
			{
				"id": "DOR_PUZZLE_GATE",
				"direction": "S",
				"target": "R04",
				"span_tiles": 2,
				"tiles": [[9, 14], [10, 14]],
				"requires_puzzles": [
					"PZL_R04_BONE_GATE"
				]
			},
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R06",
				"span_tiles": 2,
				"tiles": [[19, 6], [19, 7]]
			},
			{
				"id": "DOR_IRON_LOCKED",
				"direction": "N",
				"target": "R07",
				"span_tiles": 2,
				"tiles": [[9, 0], [10, 0]],
				"requires_items": [
					"KEY_IRON_CRYPT"
				]
			}
		],
		"grid": [
			"#########LL#########",
			"#..P............P..#",
			"#......T....T......#",
			"#..E............E..#",
			"#......#....#......#",
			"#...........T......#",
			"#.....T............D",
			"#..................D",
			"#..E........#......#",
			"#...........#..T...#",
			"#..P........#......#",
			"#..P........#...I..#",
			"#..................#",
			"#..P............P..#",
			"#########LL#########"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_WIND_HOLLOW",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R04",
				"to": "R05",
				"door_type": "DOR_PUZZLE_GATE",
				"requires_puzzles": [
					"PZL_R04_BONE_GATE"
				],
				"bidirectional": true
			},
			{
				"from": "R05",
				"to": "R06",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R05",
				"to": "R07",
				"door_type": "DOR_IRON_LOCKED",
				"requires_items": [
					"KEY_IRON_CRYPT"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"puzzle_PZL_R04_BONE_GATE",
			"door_iron_R05_R07"
		]
	},
	"R06": {
		"id": "R06",
		"name": "Crypt-Keeper's Study",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 16,
		"height": 12,
		"viewport_mode": "centered",
		"enemies": [
			{
				"id": "ENM_SKELETON",
				"x": 4,
				"y": 4,
				"patrol": [[4, 4], [4, 7]]
			},
			{
				"id": "ENM_SKELETON",
				"x": 11,
				"y": 4,
				"patrol": [[11, 4], [11, 7]]
			}
		],
		"items": [
			{
				"id": "KEY_IRON_CRYPT",
				"x": 6,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "REL_HEART_VESSEL",
				"x": 9,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 12,
				"y": 8,
				"amount": 8,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 6,
				"y": 2
			},
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 9,
				"y": 2
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 7,
				"y": 5
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 8
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 9
			},
			{
				"id": "PRP_URN",
				"x": 12,
				"y": 8
			},
			{
				"id": "PRP_URN",
				"x": 12,
				"y": 9
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 12,
				"y": 1
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R05",
				"span_tiles": 2,
				"tiles": [[0, 5], [0, 6]]
			}
		],
		"grid": [
			"################",
			"#..P........P..#",
			"#.....I..I.....#",
			"#..............#",
			"#...E......E...#",
			"D......PP......#",
			"D..............#",
			"#..............#",
			"#..P........P..#",
			"#..P........P..#",
			"#..............#",
			"################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(16, 12),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_WIND_HOLLOW",
		"camera_mode": "centered",
		"spawn_default": Vector2(8.0, 6.0),
		"connections": [
			{
				"from": "R05",
				"to": "R06",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": []
	},
	"R07": {
		"id": "R07",
		"name": "Vestibule Stairwell",
		"floor": 1,
		"tileset": "TS_CRYPT_STONE",
		"width": 14,
		"height": 11,
		"viewport_mode": "centered",
		"enemies": [],
		"items": [
			{
				"id": "CON_GOLD_COIN",
				"x": 3,
				"y": 7,
				"amount": 6,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 10,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 7
			},
			{
				"id": "PRP_URN",
				"x": 10,
				"y": 7
			}
		],
		"traps": [],
		"stairs": [
			{
				"direction": "DOWN",
				"target": "R08",
				"span_tiles": 2,
				"tiles": [[6, 3], [7, 3]]
			}
		],
		"doors": [
			{
				"id": "DOR_IRON_LOCKED",
				"direction": "S",
				"target": "R05",
				"span_tiles": 2,
				"tiles": [[6, 10], [7, 10]],
				"requires_items": [
					"KEY_IRON_CRYPT"
				]
			}
		],
		"grid": [
			"##############",
			"#..P......P..#",
			"#............#",
			"#.....SS.....#",
			"#............#",
			"#..#......#..#",
			"#............#",
			"#..P......P..#",
			"#............#",
			"#............#",
			"######LL######"
		],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(14, 11),
		"bgm": "BGM_FLOOR1_VESTIBULE",
		"ambience": "AMB_WIND_HOLLOW",
		"camera_mode": "centered",
		"spawn_default": Vector2(7.0, 5.5),
		"connections": [
			{
				"from": "R05",
				"to": "R07",
				"door_type": "DOR_IRON_LOCKED",
				"requires_items": [
					"KEY_IRON_CRYPT"
				],
				"bidirectional": true
			},
			{
				"from": "R07",
				"to": "R08",
				"door_type": "STAIRS",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"door_iron_R05_R07"
		]
	},
	"R08": {
		"id": "R08",
		"name": "Reliquary Landing",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 18,
		"height": 13,
		"viewport_mode": "centered",
		"enemies": [
			{
				"id": "ENM_SLIME_OOZE",
				"x": 6,
				"y": 5,
				"patrol": [[5, 5], [7, 5]]
			},
			{
				"id": "ENM_SLIME_OOZE",
				"x": 11,
				"y": 5,
				"patrol": [[10, 5], [12, 5]]
			}
		],
		"items": [
			{
				"id": "CON_ANTIDOTE_HERB",
				"x": 14,
				"y": 10,
				"container": "PRP_URN"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 3,
				"y": 10,
				"amount": 5,
				"container": "PRP_CRATE"
			}
		],
		"props": [
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 14,
				"y": 1
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 10
			},
			{
				"id": "PRP_URN",
				"x": 14,
				"y": 10
			}
		],
		"traps": [],
		"stairs": [
			{
				"direction": "UP",
				"target": "R07",
				"span_tiles": 2,
				"tiles": [[8, 2], [9, 2]]
			}
		],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R09",
				"span_tiles": 2,
				"tiles": [[0, 5], [0, 6]]
			},
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R10",
				"span_tiles": 2,
				"tiles": [[17, 5], [17, 6]]
			}
		],
		"grid": [
			"##################",
			"#..P..........P..#",
			"#.......SS.......#",
			"#..~~~~....~~~~..#",
			"#..~~~~....~~~~..#",
			"D.....E....E.....D",
			"D................D",
			"#..~~~~....~~~~..#",
			"#..~~~~....~~~~..#",
			"#................#",
			"#..P..........P..#",
			"#................#",
			"##################"
		],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(18, 13),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "centered",
		"spawn_default": Vector2(9.0, 6.5),
		"connections": [
			{
				"from": "R07",
				"to": "R08",
				"door_type": "STAIRS",
				"bidirectional": true
			},
			{
				"from": "R08",
				"to": "R09",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R08",
				"to": "R10",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": []
	},
	"R09": {
		"id": "R09",
		"name": "Sunken Cistern",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"enemies": [
			{
				"id": "ENM_SLIME_OOZE",
				"x": 5,
				"y": 5,
				"patrol": [[4, 5], [7, 5]]
			},
			{
				"id": "ENM_SLIME_OOZE",
				"x": 9,
				"y": 11,
				"patrol": [[8, 11], [11, 11]]
			},
			{
				"id": "ENM_BONE_ARCHER",
				"x": 14,
				"y": 5,
				"patrol": [[13, 5], [15, 5]]
			}
		],
		"items": [
			{
				"id": "CON_ANCIENT_SHARD",
				"x": 3,
				"y": 11,
				"shard_index": 3,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 3,
				"y": 11,
				"amount": 20,
				"container": "PRP_CHEST_WOOD"
			}
		],
		"props": [
			{
				"id": "PRP_LEVER_SWITCH",
				"x": 9,
				"y": 8,
				"note": "Extends stone bridge across SW moat to Shard #3"
			},
			{
				"id": "PRP_CHEST_WOOD",
				"x": 3,
				"y": 11
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 13
			},
			{
				"id": "PRP_URN",
				"x": 16,
				"y": 11,
				"drop": "CON_ANTIDOTE_HERB"
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 13,
				"drop": "CON_GOLD_COIN",
				"amount": 5
			}
		],
		"traps": [
			{
				"id": "TRP_DART_WALL",
				"x": 3,
				"y": 4,
				"fires": "E"
			},
			{
				"id": "TRP_DART_WALL",
				"x": 16,
				"y": 4,
				"fires": "W"
			}
		],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R08",
				"span_tiles": 2,
				"tiles": [[19, 6], [19, 7]]
			},
			{
				"id": "DOR_SECRET_WALL",
				"direction": "N",
				"target": "R13",
				"span_tiles": 2,
				"tiles": [[9, 0], [10, 0]],
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				]
			}
		],
		"grid": [
			"#########DD#########",
			"#..P............P..#",
			"#..~~~~~~..~~~~~~..#",
			"#..~~~~~~..~~~~~~..#",
			"#..T............T..#",
			"#....E........E....#",
			"#..................D",
			"#..~~~~......~~~~..D",
			"#..~~~~..P...~~~~..#",
			"#~~~~~~......~~~~..#",
			"#....~~......~~....#",
			"#..I.~~..E...~~.P..#",
			"#....~~......~~....#",
			"#..P.~~.........P..#",
			"####################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R08",
				"to": "R09",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R09",
				"to": "R13",
				"door_type": "DOR_SECRET_WALL",
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"R09_bridge_extended",
			"R09_secret_wall_open"
		]
	},
	"R10": {
		"id": "R10",
		"name": "Torch-Brazier Puzzle Room",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"puzzles": [
			"PZL_R10_FOUR_BRAZIERS"
		],
		"enemies": [],
		"items": [
			{
				"id": "CON_MANA_FLASK",
				"x": 3,
				"y": 13,
				"container": "PRP_URN"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 16,
				"y": 13,
				"amount": 6,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_BRAZIER",
				"x": 5,
				"y": 2,
				"order": 1,
				"label": "NW"
			},
			{
				"id": "PRP_BRAZIER",
				"x": 14,
				"y": 2,
				"order": 2,
				"label": "NE"
			},
			{
				"id": "PRP_BRAZIER",
				"x": 14,
				"y": 11,
				"order": 3,
				"label": "SE"
			},
			{
				"id": "PRP_BRAZIER",
				"x": 5,
				"y": 11,
				"order": 4,
				"label": "SW"
			},
			{
				"id": "PRP_LORE_TABLET",
				"x": 9,
				"y": 7,
				"note": "Hymn of Four Flames"
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 13
			},
			{
				"id": "PRP_URN",
				"x": 16,
				"y": 13
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R08",
				"span_tiles": 2,
				"tiles": [[0, 6], [0, 7]]
			},
			{
				"id": "DOR_PUZZLE_GATE",
				"direction": "N",
				"target": "R11",
				"span_tiles": 2,
				"tiles": [[9, 0], [10, 0]],
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				]
			},
			{
				"id": "DOR_PUZZLE_GATE",
				"direction": "E",
				"target": "R12",
				"span_tiles": 2,
				"tiles": [[19, 6], [19, 7]],
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				]
			}
		],
		"grid": [
			"#########LL#########",
			"#..................#",
			"#....P........P....#",
			"#..................#",
			"#......~~..~~......#",
			"#......~....~......#",
			"D..................L",
			"D........PP........L",
			"#......~....~......#",
			"#......~~..~~......#",
			"#..................#",
			"#....P........P....#",
			"#..................#",
			"#..P............P..#",
			"####################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R08",
				"to": "R10",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R10",
				"to": "R11",
				"door_type": "DOR_PUZZLE_GATE",
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				],
				"bidirectional": true
			},
			{
				"from": "R10",
				"to": "R12",
				"door_type": "DOR_PUZZLE_GATE",
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"puzzle_PZL_R10_FOUR_BRAZIERS"
		]
	},
	"R11": {
		"id": "R11",
		"name": "Cursed Treasury",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 16,
		"height": 12,
		"viewport_mode": "centered",
		"enemies": [
			{
				"id": "ENM_GARGOYLE",
				"x": 3,
				"y": 4,
				"ambush_trigger": "enter_56px_or_chest"
			},
			{
				"id": "ENM_GARGOYLE",
				"x": 12,
				"y": 4,
				"ambush_trigger": "enter_56px_or_chest"
			}
		],
		"items": [
			{
				"id": "WPN_RUNED_LONGSWORD",
				"x": 5,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "CON_MANA_FLASK",
				"x": 10,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 10,
				"y": 2,
				"amount": 20,
				"container": "PRP_CHEST_ORNATE"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 5,
				"y": 2
			},
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 10,
				"y": 2
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 12,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 9
			},
			{
				"id": "PRP_URN",
				"x": 12,
				"y": 9,
				"drop": "CON_GOLD_COIN",
				"amount": 5
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_PUZZLE_GATE",
				"direction": "S",
				"target": "R10",
				"span_tiles": 2,
				"tiles": [[7, 11], [8, 11]],
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				]
			}
		],
		"grid": [
			"################",
			"#..P........P..#",
			"#....I....I....#",
			"#..............#",
			"#..E........E..#",
			"#......##......#",
			"#..............#",
			"#..#........#..#",
			"#..............#",
			"#..P........P..#",
			"#..............#",
			"#######LL#######"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(16, 12),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "centered",
		"spawn_default": Vector2(8.0, 6.0),
		"connections": [
			{
				"from": "R10",
				"to": "R11",
				"door_type": "DOR_PUZZLE_GATE",
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"puzzle_PZL_R10_FOUR_BRAZIERS"
		]
	},
	"R12": {
		"id": "R12",
		"name": "Warden's Barracks",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"enemies": [
			{
				"id": "ENM_WARDEN_KNIGHT",
				"x": 9,
				"y": 6,
				"mini_boss": true,
				"title": "Sir Vaelor"
			}
		],
		"drops": [
			{
				"id": "KEY_SILVER_RELIQUARY",
				"from": "ENM_WARDEN_KNIGHT"
			},
			{
				"id": "CON_GOLD_COIN",
				"amount": 15,
				"from": "ENM_WARDEN_KNIGHT"
			}
		],
		"items": [
			{
				"id": "CON_HEAL_VIAL",
				"x": 8,
				"y": 2,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 8,
				"y": 2,
				"amount": 15,
				"container": "PRP_CHEST_WOOD"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_WOOD",
				"x": 8,
				"y": 2
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 5,
				"y": 4
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 13,
				"y": 4
			},
			{
				"id": "PRP_CRATE",
				"x": 3,
				"y": 11,
				"drop": "CON_ANTIDOTE_HERB"
			},
			{
				"id": "PRP_CRATE",
				"x": 16,
				"y": 11
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 13
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 13
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_PUZZLE_GATE",
				"direction": "W",
				"target": "R10",
				"span_tiles": 2,
				"tiles": [[0, 6], [0, 7]],
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				]
			},
			{
				"id": "DOR_SILVER_LOCKED",
				"direction": "S",
				"target": "R14",
				"span_tiles": 2,
				"tiles": [[9, 14], [10, 14]],
				"requires_items": [
					"KEY_SILVER_RELIQUARY"
				]
			}
		],
		"grid": [
			"####################",
			"#..P............P..#",
			"#.......I..........#",
			"#..................#",
			"#....PP......PP....#",
			"#..................#",
			"L........E.........#",
			"L..................#",
			"#..................#",
			"#....#........#....#",
			"#..................#",
			"#..P............P..#",
			"#..................#",
			"#..P............P..#",
			"#########LL#########"
		],
		"stairs": [],
		"bosses": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R10",
				"to": "R12",
				"door_type": "DOR_PUZZLE_GATE",
				"requires_puzzles": [
					"PZL_R10_FOUR_BRAZIERS"
				],
				"bidirectional": true
			},
			{
				"from": "R12",
				"to": "R14",
				"door_type": "DOR_SILVER_LOCKED",
				"requires_items": [
					"KEY_SILVER_RELIQUARY"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"puzzle_PZL_R10_FOUR_BRAZIERS",
			"R12_warden_defeated",
			"R12_silver_key_collected",
			"door_silver_R12_R14"
		]
	},
	"R13": {
		"id": "R13",
		"name": "Secret Shadow Vault",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 14,
		"height": 11,
		"viewport_mode": "centered",
		"secret_room": true,
		"enemies": [],
		"items": [
			{
				"id": "REL_SHADOW_CLOAK",
				"x": 4,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "SHD_IRON_BUCKLER",
				"x": 9,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "CON_ANCIENT_SHARD",
				"x": 6,
				"y": 4,
				"shard_index": 4,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 6,
				"y": 4,
				"amount": 25,
				"container": "PRP_CHEST_WOOD"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 4,
				"y": 2
			},
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 9,
				"y": 2
			},
			{
				"id": "PRP_CHEST_WOOD",
				"x": 6,
				"y": 4
			},
			{
				"id": "PRP_BRAZIER",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_BRAZIER",
				"x": 10,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 8
			},
			{
				"id": "PRP_URN",
				"x": 10,
				"y": 8
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_SECRET_WALL",
				"direction": "S",
				"target": "R09",
				"span_tiles": 2,
				"tiles": [[6, 10], [7, 10]],
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				]
			}
		],
		"grid": [
			"##############",
			"#..P......P..#",
			"#...I....I...#",
			"#............#",
			"#.....I......#",
			"#............#",
			"#..#......#..#",
			"#............#",
			"#..P......P..#",
			"#............#",
			"######DD######"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"optional": false,
		"dimensions": Vector2i(14, 11),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "centered",
		"spawn_default": Vector2(7.0, 5.5),
		"connections": [
			{
				"from": "R09",
				"to": "R13",
				"door_type": "DOR_SECRET_WALL",
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"R09_secret_wall_open"
		]
	},
	"R14": {
		"id": "R14",
		"name": "Reliquary Descent",
		"floor": 2,
		"tileset": "TS_FLOODED_RELIQUARY",
		"width": 14,
		"height": 11,
		"viewport_mode": "centered",
		"enemies": [],
		"items": [
			{
				"id": "CON_ANTIDOTE_HERB",
				"x": 3,
				"y": 8,
				"container": "PRP_URN"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 10,
				"y": 8,
				"amount": 6,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 2
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 10,
				"y": 2
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 8
			},
			{
				"id": "PRP_URN",
				"x": 10,
				"y": 8
			}
		],
		"traps": [],
		"stairs": [
			{
				"direction": "DOWN",
				"target": "R15",
				"span_tiles": 2,
				"tiles": [[6, 6], [7, 6]]
			}
		],
		"doors": [
			{
				"id": "DOR_SILVER_LOCKED",
				"direction": "N",
				"target": "R12",
				"span_tiles": 2,
				"tiles": [[6, 0], [7, 0]],
				"requires_items": [
					"KEY_SILVER_RELIQUARY"
				]
			}
		],
		"grid": [
			"######LL######",
			"#............#",
			"#..P......P..#",
			"#............#",
			"#..#......#..#",
			"#............#",
			"#.....SS.....#",
			"#............#",
			"#..P......P..#",
			"#............#",
			"##############"
		],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(14, 11),
		"bgm": "BGM_FLOOR2_RELIQUARY",
		"ambience": "AMB_CRYPT_DRIP",
		"camera_mode": "centered",
		"spawn_default": Vector2(7.0, 5.5),
		"connections": [
			{
				"from": "R12",
				"to": "R14",
				"door_type": "DOR_SILVER_LOCKED",
				"requires_items": [
					"KEY_SILVER_RELIQUARY"
				],
				"bidirectional": true
			},
			{
				"from": "R14",
				"to": "R15",
				"door_type": "STAIRS",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"door_silver_R12_R14"
		]
	},
	"R15": {
		"id": "R15",
		"name": "Sanctum Antechamber",
		"floor": 3,
		"tileset": "TS_SANCTUM_MARBLE",
		"width": 18,
		"height": 13,
		"viewport_mode": "centered",
		"enemies": [
			{
				"id": "ENM_WRAITH",
				"x": 5,
				"y": 3
			},
			{
				"id": "ENM_WRAITH",
				"x": 12,
				"y": 3
			}
		],
		"items": [
			{
				"id": "CON_MANA_FLASK",
				"x": 3,
				"y": 10,
				"container": "PRP_URN"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 14,
				"y": 10,
				"amount": 10,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 14,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 8
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 14,
				"y": 8
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 10
			},
			{
				"id": "PRP_URN",
				"x": 14,
				"y": 10
			}
		],
		"traps": [],
		"stairs": [
			{
				"direction": "UP",
				"target": "R14",
				"span_tiles": 2,
				"tiles": [[8, 9], [9, 9]]
			}
		],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R16",
				"span_tiles": 2,
				"tiles": [[0, 5], [0, 6]]
			},
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R17",
				"span_tiles": 2,
				"tiles": [[17, 5], [17, 6]]
			},
			{
				"id": "DOR_SEAL_GATE",
				"direction": "N",
				"target": "R18",
				"span_tiles": 2,
				"tiles": [[8, 0], [9, 0]],
				"requires_items": [
					"KEY_SANCTUM_SEAL"
				]
			}
		],
		"grid": [
			"########LL########",
			"#..P..........P..#",
			"#................#",
			"#....E......E....#",
			"#................#",
			"D...  ......  ...D",
			"D...  ......  ...D",
			"#................#",
			"#..P..........P..#",
			"#.......SS.......#",
			"#..P..........P..#",
			"#................#",
			"##################"
		],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(18, 13),
		"bgm": "BGM_FLOOR3_SANCTUM",
		"ambience": "AMB_SANCTUM_HUM",
		"camera_mode": "centered",
		"spawn_default": Vector2(9.0, 6.5),
		"connections": [
			{
				"from": "R14",
				"to": "R15",
				"door_type": "STAIRS",
				"bidirectional": true
			},
			{
				"from": "R15",
				"to": "R16",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R15",
				"to": "R17",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			},
			{
				"from": "R15",
				"to": "R18",
				"door_type": "DOR_SEAL_GATE",
				"requires_items": [
					"KEY_SANCTUM_SEAL"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"door_seal_R15_R18"
		]
	},
	"R16": {
		"id": "R16",
		"name": "Ritual Pillar Puzzle",
		"floor": 3,
		"tileset": "TS_SANCTUM_MARBLE",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"puzzles": [
			"PZL_R16_THREE_SEALS"
		],
		"enemies": [],
		"items": [
			{
				"id": "KEY_SANCTUM_SEAL",
				"x": 9,
				"y": 2,
				"container": "PRP_CHEST_ORNATE",
				"requires_puzzle": "PZL_R16_THREE_SEALS"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 16,
				"y": 11,
				"amount": 10,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 9,
				"y": 2
			},
			{
				"id": "PRP_LEVER_SWITCH",
				"x": 4,
				"y": 5,
				"order": 1,
				"label": "Ash"
			},
			{
				"id": "PRP_LEVER_SWITCH",
				"x": 9,
				"y": 5,
				"order": 2,
				"label": "Crown"
			},
			{
				"id": "PRP_LEVER_SWITCH",
				"x": 14,
				"y": 5,
				"order": 3,
				"label": "Vigil"
			},
			{
				"id": "PRP_LORE_TABLET",
				"x": 9,
				"y": 7,
				"note": "Canticle of the Three Seals"
			},
			{
				"id": "PRP_BRAZIER",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_BRAZIER",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_BRAZIER",
				"x": 3,
				"y": 11
			},
			{
				"id": "PRP_URN",
				"x": 16,
				"y": 11
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 13
			},
			{
				"id": "PRP_BRAZIER",
				"x": 16,
				"y": 13
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "E",
				"target": "R15",
				"span_tiles": 2,
				"tiles": [[19, 6], [19, 7]]
			}
		],
		"grid": [
			"####################",
			"#..P............P..#",
			"#........I.........#",
			"#..................#",
			"#..................#",
			"#...P....P....P....#",
			"#..................D",
			"#........PP........D",
			"#..................#",
			"#...#....#....#....#",
			"#..................#",
			"#..P............P..#",
			"#..................#",
			"#..P............P..#",
			"####################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR3_SANCTUM",
		"ambience": "AMB_SANCTUM_HUM",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R15",
				"to": "R16",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"puzzle_PZL_R16_THREE_SEALS"
		]
	},
	"R17": {
		"id": "R17",
		"name": "Ash Gallery",
		"floor": 3,
		"tileset": "TS_SANCTUM_MARBLE",
		"width": 20,
		"height": 15,
		"viewport_mode": "single_screen",
		"enemies": [
			{
				"id": "ENM_WRAITH",
				"x": 4,
				"y": 6
			},
			{
				"id": "ENM_WRAITH",
				"x": 15,
				"y": 6
			},
			{
				"id": "ENM_GARGOYLE",
				"x": 9,
				"y": 5,
				"ambush_trigger": "enter_56px"
			}
		],
		"items": [
			{
				"id": "ARM_WARDEN_PLATE",
				"x": 6,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "REL_EMBER_RING",
				"x": 13,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "CON_ANTIDOTE_HERB",
				"x": 3,
				"y": 12,
				"container": "PRP_URN"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 16,
				"y": 12,
				"amount": 20,
				"container": "PRP_URN"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 6,
				"y": 2
			},
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 13,
				"y": 2
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 16,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 12
			},
			{
				"id": "PRP_URN",
				"x": 16,
				"y": 12
			}
		],
		"traps": [
			{
				"id": "TRP_POISON_VENT",
				"x": 5,
				"y": 4
			},
			{
				"id": "TRP_POISON_VENT",
				"x": 14,
				"y": 4
			},
			{
				"id": "TRP_POISON_VENT",
				"x": 5,
				"y": 10
			},
			{
				"id": "TRP_POISON_VENT",
				"x": 14,
				"y": 10
			}
		],
		"doors": [
			{
				"id": "DOR_WOOD_OPEN",
				"direction": "W",
				"target": "R15",
				"span_tiles": 2,
				"tiles": [[0, 6], [0, 7]]
			}
		],
		"grid": [
			"####################",
			"#..P............P..#",
			"#.....I......I.....#",
			"#..................#",
			"#....T........T....#",
			"#........E.........#",
			"D...E..........E...#",
			"D..................#",
			"#....#........#....#",
			"#..................#",
			"#....T........T....#",
			"#..................#",
			"#..P............P..#",
			"#..................#",
			"####################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(20, 15),
		"bgm": "BGM_FLOOR3_SANCTUM",
		"ambience": "AMB_SANCTUM_HUM",
		"camera_mode": "single_screen",
		"spawn_default": Vector2(10.0, 7.5),
		"connections": [
			{
				"from": "R15",
				"to": "R17",
				"door_type": "DOR_WOOD_OPEN",
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": []
	},
	"R18": {
		"id": "R18",
		"name": "Pre-Boss Sanctuary",
		"floor": 3,
		"tileset": "TS_SANCTUM_MARBLE",
		"width": 18,
		"height": 14,
		"viewport_mode": "centered",
		"enemies": [],
		"items": [
			{
				"id": "KEY_BOSS_CROWN",
				"x": 8,
				"y": 2,
				"container": "PRP_CHEST_ORNATE"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 8,
				"y": 2
			},
			{
				"id": "PRP_LORE_TABLET",
				"x": 8,
				"y": 4,
				"note": "Malakor's Confession"
			},
			{
				"id": "PRP_SHRINE_HEAL",
				"x": 8,
				"y": 6,
				"checkpoint": true
			},
			{
				"id": "PRP_BRAZIER",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_BRAZIER",
				"x": 14,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 10,
				"drop": "CON_GOLD_COIN",
				"amount": 5
			},
			{
				"id": "PRP_URN",
				"x": 14,
				"y": 10
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_SEAL_GATE",
				"direction": "S",
				"target": "R15",
				"span_tiles": 2,
				"tiles": [[8, 13], [9, 13]],
				"requires_items": [
					"KEY_SANCTUM_SEAL"
				]
			},
			{
				"id": "DOR_SECRET_WALL",
				"direction": "E",
				"target": "R19",
				"span_tiles": 2,
				"tiles": [[17, 6], [17, 7]],
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				]
			},
			{
				"id": "DOR_BOSS_GATE",
				"direction": "N",
				"target": "R20",
				"span_tiles": 2,
				"tiles": [[8, 0], [9, 0]],
				"requires_items": [
					"KEY_BOSS_CROWN"
				]
			}
		],
		"grid": [
			"########LL########",
			"#..P..........P..#",
			"#.......I........#",
			"#................#",
			"#.......PP.......#",
			"#................#",
			"#.......PP.......D",
			"#.......PP.......D",
			"#................#",
			"#..#..........#..#",
			"#..P..........P..#",
			"#................#",
			"#................#",
			"########LL########"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(18, 14),
		"bgm": "BGM_FLOOR3_SANCTUM",
		"ambience": "AMB_SANCTUM_HUM",
		"camera_mode": "centered",
		"spawn_default": Vector2(9.0, 7.0),
		"connections": [
			{
				"from": "R15",
				"to": "R18",
				"door_type": "DOR_SEAL_GATE",
				"requires_items": [
					"KEY_SANCTUM_SEAL"
				],
				"bidirectional": true
			},
			{
				"from": "R18",
				"to": "R19",
				"door_type": "DOR_SECRET_WALL",
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				],
				"bidirectional": true
			},
			{
				"from": "R18",
				"to": "R20",
				"door_type": "DOR_BOSS_GATE",
				"requires_items": [
					"KEY_BOSS_CROWN"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"door_seal_R15_R18",
			"R18_secret_wall_open",
			"door_boss_R18_R20"
		]
	},
	"R19": {
		"id": "R19",
		"name": "High Crypt Overlook",
		"floor": 3,
		"tileset": "TS_SANCTUM_MARBLE",
		"width": 18,
		"height": 13,
		"viewport_mode": "centered",
		"optional": true,
		"enemies": [
			{
				"id": "ENM_SKELETON",
				"x": 4,
				"y": 4,
				"variant": "elite",
				"hp": 8
			},
			{
				"id": "ENM_SKELETON",
				"x": 13,
				"y": 4,
				"variant": "elite",
				"hp": 8
			},
			{
				"id": "ENM_SKELETON",
				"x": 8,
				"y": 5,
				"variant": "elite",
				"hp": 8
			}
		],
		"items": [
			{
				"id": "CON_HEAL_VIAL",
				"x": 4,
				"y": 2,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_ANCIENT_SHARD",
				"x": 8,
				"y": 2,
				"shard_index": 5,
				"container": "PRP_CHEST_ORNATE"
			},
			{
				"id": "CON_MANA_FLASK",
				"x": 13,
				"y": 2,
				"container": "PRP_CHEST_WOOD"
			},
			{
				"id": "CON_GOLD_COIN",
				"x": 13,
				"y": 2,
				"amount": 25,
				"container": "PRP_CHEST_WOOD"
			}
		],
		"props": [
			{
				"id": "PRP_CHEST_WOOD",
				"x": 4,
				"y": 2
			},
			{
				"id": "PRP_CHEST_ORNATE",
				"x": 8,
				"y": 2
			},
			{
				"id": "PRP_CHEST_WOOD",
				"x": 13,
				"y": 2
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 5,
				"y": 7
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 11,
				"y": 7
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 3,
				"y": 1
			},
			{
				"id": "PRP_TORCH_SCONCE",
				"x": 14,
				"y": 1
			},
			{
				"id": "PRP_URN",
				"x": 3,
				"y": 9
			},
			{
				"id": "PRP_URN",
				"x": 14,
				"y": 9
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_SECRET_WALL",
				"direction": "W",
				"target": "R18",
				"span_tiles": 2,
				"tiles": [[0, 5], [0, 6]],
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				]
			}
		],
		"grid": [
			"##################",
			"#..P..........P..#",
			"#...I...I....I...#",
			"#................#",
			"#...E........E...#",
			"D.......E........#",
			"D................#",
			"#....PP....PP....#",
			"#................#",
			"#..P..........P..#",
			"#................#",
			"#................#",
			"##################"
		],
		"stairs": [],
		"bosses": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"dimensions": Vector2i(18, 13),
		"bgm": "BGM_FLOOR3_SANCTUM",
		"ambience": "AMB_SANCTUM_HUM",
		"camera_mode": "centered",
		"spawn_default": Vector2(9.0, 6.5),
		"connections": [
			{
				"from": "R18",
				"to": "R19",
				"door_type": "DOR_SECRET_WALL",
				"requires_items": [
					"WPN_CRYPT_LANTERN"
				],
				"bidirectional": true
			}
		],
		"boss": {},
		"pickups": [],
		"room_flags": [
			"R18_secret_wall_open"
		]
	},
	"R20": {
		"id": "R20",
		"name": "The Forgotten King's Sanctum",
		"floor": 3,
		"tileset": "TS_SANCTUM_MARBLE",
		"width": 28,
		"height": 22,
		"viewport_mode": "scrolling_camera",
		"camera_bounds_px": {
			"x_min": 0,
			"x_max": 448,
			"y_min": -24,
			"y_max": 352
		},
		"spawn_point": {
			"x": 13.5,
			"y": 19.0
		},
		"bosses": [
			{
				"id": "BOSS_FORGOTTEN_KING",
				"x": 13,
				"y": 6,
				"hp": 60,
				"phases": 3
			}
		],
		"enemies": [
			{
				"id": "ENM_SKELETON",
				"x": 3,
				"y": 10,
				"spawn_trigger": "phase_2_summon"
			},
			{
				"id": "ENM_SKELETON",
				"x": 24,
				"y": 10,
				"spawn_trigger": "phase_2_summon"
			}
		],
		"items": [],
		"props": [
			{
				"id": "PRP_LORE_TABLET",
				"x": 13,
				"y": 2,
				"note": "Sanctum Ascension Altar (post-victory trigger)"
			},
			{
				"id": "PRP_BRAZIER",
				"x": 3,
				"y": 3,
				"ignite_phase": 2
			},
			{
				"id": "PRP_BRAZIER",
				"x": 24,
				"y": 3,
				"ignite_phase": 2
			},
			{
				"id": "PRP_BRAZIER",
				"x": 3,
				"y": 18,
				"ignite_phase": 2
			},
			{
				"id": "PRP_BRAZIER",
				"x": 24,
				"y": 18,
				"ignite_phase": 2
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 2,
				"y": 10
			},
			{
				"id": "PRP_SARCOPHAGUS",
				"x": 25,
				"y": 10
			}
		],
		"traps": [],
		"doors": [
			{
				"id": "DOR_BOSS_GATE",
				"direction": "S",
				"target": "R18",
				"span_tiles": 2,
				"tiles": [[13, 21], [14, 21]],
				"requires_items": [
					"KEY_BOSS_CROWN"
				],
				"locks_during_boss": true
			}
		],
		"grid": [
			"############################",
			"#..........................#",
			"#...........PPPP...........#",
			"#..P....................P..#",
			"#..........................#",
			"#..........................#",
			"#............E.............#",
			"#.....##............##.....#",
			"#.....##............##.....#",
			"#..........................#",
			"#.PE....................EP.#",
			"#.P......................P.#",
			"#..........................#",
			"#..........................#",
			"#.....##............##.....#",
			"#.....##............##.....#",
			"#..........................#",
			"#..........................#",
			"#..P....................P..#",
			"#..........................#",
			"#..........................#",
			"#############LL#############"
		],
		"stairs": [],
		"drops": [],
		"puzzles": [],
		"secret_room": false,
		"optional": false,
		"dimensions": Vector2i(28, 22),
		"bgm": "BGM_BOSS_KING",
		"ambience": "AMB_SANCTUM_HUM",
		"camera_mode": "scrolling_camera",
		"spawn_default": Vector2(13.5, 19.0),
		"connections": [
			{
				"from": "R18",
				"to": "R20",
				"door_type": "DOR_BOSS_GATE",
				"requires_items": [
					"KEY_BOSS_CROWN"
				],
				"bidirectional": true
			}
		],
		"boss": {
			"id": "BOSS_FORGOTTEN_KING",
			"x": 13,
			"y": 6,
			"hp": 60,
			"phases": 3
		},
		"pickups": [],
		"room_flags": [
			"door_boss_R18_R20",
			"boss_malakor_defeated"
		]
	}
}


static func get_all_room_ids() -> Array[StringName]:
	var keys: Array = ROOMS.keys()
	keys.sort()
	var ids: Array[StringName] = []
	for key in keys:
		ids.append(StringName(key))
	return ids


static func has_room(room_id: StringName) -> bool:
	return ROOMS.has(String(room_id))


static func get_room(room_id: StringName) -> Dictionary:
	var key: String = String(room_id)
	if ROOMS.has(key):
		return ROOMS[key]
	return {}


static func get_room_grid(room_id: StringName) -> Array:
	var room: Dictionary = get_room(room_id)
	return room.get("grid", [])


static func get_room_audio(room_id: StringName) -> Dictionary:
	var room: Dictionary = get_room(room_id)
	return {
		"bgm": StringName(room.get("bgm", "BGM_FLOOR1_VESTIBULE")),
		"ambience": StringName(room.get("ambience", "AMB_WIND_HOLLOW")),
	}


static func get_lore_tablet(room_id: StringName) -> Dictionary:
	var key: String = String(room_id)
	if LORE_TABLETS.has(key):
		return LORE_TABLETS[key]
	return {}


static func get_item_meta(item_id: StringName) -> Dictionary:
	var key: String = String(item_id)
	if ITEM_META.has(key):
		return ITEM_META[key]
	return {}


static func get_puzzle(puzzle_id: StringName) -> Dictionary:
	var pid: String = String(puzzle_id)
	for entry in PUZZLES:
		if entry is Dictionary and String(entry.get("id", "")) == pid:
			return entry
	return {}


static func get_door_lock_flag(door_id: StringName) -> StringName:
	var key: String = String(door_id)
	if DOOR_LOCK_FLAGS.has(key):
		return StringName(DOOR_LOCK_FLAGS[key])
	return &""


static func is_tile_walkable(tile_char: String) -> bool:
	return tile_char != "#" and tile_char != " " and tile_char != "~"
