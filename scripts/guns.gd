extends RefCounted
## All guns. Each player carries one SMALL gun (pistol) and one BIG gun.
## Switch in the match with 1 (big) / 2 (small) or the mouse wheel.
## dmg = damage per bullet, rate = shots a second, pellets = bullets per shot,
## spread = how wide the shots go (radians), spd = bullet speed (px/s),
## life = how long a bullet flies (s), move = walking speed x, len = gun length (3D).

const Abilities = preload("res://scripts/abilities.gd")

const LIST := {
	"spark":    {"name": "SPARK",    "slot": "small", "type": "PISTOLS",  "dmg": 22, "rate": 3.0,  "pellets": 1, "spread": 0.02, "spd": 760.0,  "life": 1.2,  "move": 1.05, "len": 0.12,
			"info": "22 dmg, 3 shots/s, accurate"},
	"snub":     {"name": "SNUB",     "slot": "small", "type": "PISTOLS",  "dmg": 10, "rate": 1.4,  "pellets": 5, "spread": 0.22, "spd": 620.0,  "life": 0.25, "move": 1.05, "len": 0.13, "look": "shorty",
			"info": "5 x 10 dmg, very close"},
	"thunder":  {"name": "THUNDER",  "slot": "small", "type": "PISTOLS",  "dmg": 55, "rate": 1.3,  "pellets": 1, "spread": 0.0,  "spd": 900.0,  "life": 1.4,  "move": 1.0,  "len": 0.16, "look": "revolver",
			"info": "55 dmg, 1.3 shots/s"},
	"flick":    {"name": "FLICK",    "slot": "small", "type": "PISTOLS",  "dmg": 12, "rate": 9.0,  "pellets": 1, "spread": 0.07, "spd": 720.0,  "life": 0.9,  "move": 1.05, "len": 0.14,
			"info": "12 dmg, 9 shots/s, full auto"},
	"hornet":   {"name": "HORNET",   "slot": "big",   "type": "SMGS",     "dmg": 14, "rate": 10.0, "pellets": 1, "spread": 0.06, "spd": 720.0,  "life": 1.0,  "move": 1.0,  "len": 0.2,
			"info": "14 dmg, 10 shots/s"},
	"blitz":    {"name": "BLITZ",    "slot": "big",   "type": "SMGS",     "dmg": 10, "rate": 13.0, "pellets": 1, "spread": 0.09, "spd": 700.0,  "life": 0.9,  "move": 1.0,  "len": 0.18,
			"info": "10 dmg, 13 shots/s"},
	"razor":    {"name": "RAZOR",    "slot": "big",   "type": "SMGS",     "dmg": 16, "rate": 9.0,  "pellets": 1, "spread": 0.045, "spd": 760.0, "life": 1.1,  "move": 1.02, "len": 0.21,
			"info": "16 dmg, 9 shots/s, steady"},
	"boomer":   {"name": "BOOMER",   "slot": "big",   "type": "SHOTGUNS", "dmg": 13, "rate": 1.1,  "pellets": 6, "spread": 0.2,  "spd": 650.0,  "life": 0.38, "move": 0.95, "len": 0.26,
			"info": "6 x 13 dmg, short range"},
	"crusher":  {"name": "CRUSHER",  "slot": "big",   "type": "SHOTGUNS", "dmg": 9,  "rate": 3.0,  "pellets": 6, "spread": 0.22, "spd": 640.0,  "life": 0.33, "move": 0.95, "len": 0.27,
			"info": "6 x 9 dmg, auto shotgun"},
	"standard": {"name": "STANDARD", "slot": "big",   "type": "RIFLES",   "dmg": 25, "rate": 10.2, "pellets": 1, "spread": 0.0,  "spd": 650.0,  "life": 1.2,  "move": 1.0,  "len": 0.24,
			"info": "25 dmg, 10.2 shots/s"},
	"talon":    {"name": "TALON",    "slot": "big",   "type": "RIFLES",   "dmg": 38, "rate": 8.5,  "pellets": 1, "spread": 0.0,  "spd": 820.0,  "life": 1.4,  "move": 0.95, "len": 0.28,
			"info": "38 dmg, 8.5 shots/s"},
	"nova":     {"name": "NOVA",     "slot": "big",   "type": "RIFLES",   "dmg": 45, "rate": 4.0,  "pellets": 1, "spread": 0.0, "ads": true,  "spd": 950.0,  "life": 1.5,  "move": 0.97, "len": 0.3,
			"info": "45 dmg, 4 shots/s, far"},
	"longshot": {"name": "LONGSHOT", "slot": "big",   "type": "SNIPERS",  "dmg": 90, "rate": 0.8,  "pellets": 1, "spread": 0.0, "scope": true, "oneshot": true,  "spd": 1500.0, "life": 1.6,  "move": 0.85, "len": 0.34,
			"info": "90 dmg, slow, very far"},
	"hawk":     {"name": "HAWK",     "slot": "big",   "type": "SNIPERS",  "dmg": 70, "rate": 1.6,  "pellets": 1, "spread": 0.0, "scope": true,  "spd": 1400.0, "life": 1.6,  "move": 0.9,  "len": 0.32,
			"info": "70 dmg, quick sniper"},
	"rumble":   {"name": "RUMBLE",   "slot": "big",   "type": "HEAVY",    "dmg": 24, "rate": 15.0,  "pellets": 1, "spread": 0.08, "spd": 700.0,  "life": 1.5,  "move": 0.8,  "len": 0.32,
			"info": "17 dmg, 8/s, walk slower"},
	"titan":    {"name": "TITAN",    "slot": "big",   "type": "HEAVY",    "dmg": 12, "rate": 15.0, "pellets": 1, "spread": 0.09, "spd": 720.0,  "life": 1.4,  "move": 0.75, "len": 0.34,
			"info": "12 dmg, 15/s, very slow walk"},
}

const SMALL_TYPES := ["PISTOLS"]
const BIG_TYPES := ["SMGS", "SHOTGUNS", "RIFLES", "SNIPERS", "HEAVY"]

static var _small := ""
static var _big := ""
static var _for := "x"   # account the saved guns belong to


## AMMO: how many shots a full magazine has, and how long a reload takes (seconds).
const MAGS := {"spark": [12, 1.2], "snub": [2, 1.5], "thunder": [6, 2.0], "hornet": [30, 1.8], "blitz": [35, 1.7],
		"boomer": [6, 2.4], "standard": [30, 2.0], "talon": [20, 2.2], "longshot": [5, 2.8], "rumble": [60, 3.2],
		"flick": [20, 1.4], "razor": [25, 1.6], "crusher": [8, 2.6], "nova": [15, 2.1], "hawk": [7, 2.4], "titan": [100, 4.0]}


static func mag(id: String) -> int:
	return int(MAGS.get(id, [30, 2.0])[0])


static func reload_time(id: String) -> float:
	return float(MAGS.get(id, [30, 2.0])[1])


## The knife (key 3): every player has it. Click = stab in front of you. Walk faster with it out.
const KNIFE := {"name": "KNIFE", "slot": "melee", "type": "MELEE", "dmg": 50, "rate": 1.6, "move": 1.15, "len": 0.12,
		"range": 75.0, "info": "50 dmg stab, walk faster"}


static func get_gun(id: String) -> Dictionary:
	if id == "knife":
		return KNIFE
	return LIST.get(id, LIST["standard"])


## What I hold in slot 0 (big gun, key 1), 1 (small gun, key 2) or 2 (knife, key 3).
static var round_on := false     # STORM FLAG: only the guns you bought this round
static var round_big := ""
static var round_small := "spark"
static func slot_gun(slot: int) -> String:
	if slot == 2:
		return "knife"
	if round_on:   # STORM FLAG: an empty slot falls back to the other gun, then the knife
		var first: String = round_big if slot == 0 else round_small
		var other: String = round_small if slot == 0 else round_big
		return first if first != "" else (other if other != "" else "knife")
	return my_big() if slot == 0 else my_small()


## The guns I carry (saved with my account).
static func my_small() -> String:
	if _for != Abilities._key():
		_load()
	return _small


static func my_big() -> String:
	if _for != Abilities._key():
		_load()
	return _big


static func _load() -> void:
	var cfg: ConfigFile = Abilities._cfg()
	var k: String = Abilities._key()
	_for = k
	_small = cfg.get_value(k, "gun_small", "spark") if k != "" else "spark"
	_big = cfg.get_value(k, "gun_big", "standard") if k != "" else "standard"
	if not LIST.has(_small) or LIST[_small].slot != "small":
		_small = "spark"
	if not LIST.has(_big) or LIST[_big].slot != "big":
		_big = "standard"


static func equip(id: String) -> void:
	if not LIST.has(id):
		return
	_load()
	if LIST[id].slot == "small":
		_small = id
	else:
		_big = id
	var cfg: ConfigFile = Abilities._cfg()
	var k: String = Abilities._key()
	if k == "" or not cfg.has_section(k):
		return
	cfg.set_value(k, "gun_small", _small)
	cfg.set_value(k, "gun_big", _big)
	cfg.save(Abilities.SAVE_PATH)


## GUN SKINS: recolours for any gun. "default" = the normal look, everyone has it.
## Other skins must be bought in SHOP > SKIN (saved per account as "gun:skin"). Ram (admin) owns every skin free.
const SKINS := {
	"default": {"name": "DEFAULT"},
	# DEATH bundle (person's "Thanatos collection"): one skin for one gun each
	"mortal_reap":    {"name": "MORTAL REAP", "guns": ["thunder"], "body": Color(0.24, 0.23, 0.22), "glow": Color(1.0, 0.12, 0.05), "metal": 0.6, "deco": "mortal_reap", "fx": "red", "price": 2900},
	"soul_harvester": {"name": "SOUL HARVESTER", "guns": ["longshot"], "body": Color(0.2, 0.19, 0.18), "glow": Color(1.0, 0.12, 0.05), "metal": 0.55, "deco": "soul_harvester", "fx": "red", "price": 2900},
	"death_scythe":   {"name": "DEATH SCYTHE", "guns": ["knife"], "model": "scythe", "fx": "red", "price": 2900},
	"reapers_claw":   {"name": "REAPER'S CLAW", "guns": ["talon"], "body": Color(0.22, 0.21, 0.2), "glow": Color(1.0, 0.12, 0.05), "metal": 0.55, "deco": "reapers_claw", "fx": "red", "price": 2900},
	# EXFEL bundle (person's "Heaven // Celestial Arbiter collection"): white, gold and glowing crystal
	"celestial_spear": {"name": "CELESTIAL SPEAR", "guns": ["knife"], "model": "spear", "fx": "holy", "price": 2900},
	"divine_light":    {"name": "DIVINE LIGHT", "guns": ["spark"], "body": Color(0.93, 0.92, 0.88), "glow": Color(0.35, 0.9, 1.0), "metal": 0.15, "deco": "divine_light", "fx": "holy", "price": 2900},
	"archangel":       {"name": "ARCHANGEL", "guns": ["standard"], "body": Color(0.93, 0.92, 0.88), "glow": Color(0.35, 0.9, 1.0), "metal": 0.15, "deco": "archangel", "fx": "holy", "price": 2900},
	"seraph":          {"name": "SERAPH", "guns": ["razor"], "body": Color(0.93, 0.92, 0.88), "glow": Color(0.35, 0.9, 1.0), "metal": 0.15, "deco": "seraph", "fx": "holy", "price": 2900},
	# HYDROX bundle (person's "Sun-Forged collection"): dark metal, gold, glowing orange-gold glyphs
	"khopesh_sun":     {"name": "KHOPESH OF THE SUN", "guns": ["knife"], "model": "khopesh", "fx": "sun", "price": 2900},
	"horus_reckoning": {"name": "HORUS'S RECKONING", "guns": ["hawk"], "body": Color(0.14, 0.14, 0.16), "glow": Color(1.0, 0.62, 0.15), "metal": 0.5, "deco": "horus_reckoning", "fx": "sun", "price": 2900},
	"eclipse_of_ra":   {"name": "ECLIPSE OF RA", "guns": ["nova"], "body": Color(0.92, 0.88, 0.78), "glow": Color(1.0, 0.62, 0.15), "metal": 0.2, "deco": "eclipse_of_ra", "fx": "sun", "price": 2900},
	"solar_forge":     {"name": "SOLAR FORGE", "guns": ["titan"], "body": Color(0.17, 0.16, 0.16), "glow": Color(1.0, 0.55, 0.12), "metal": 0.55, "deco": "solar_forge", "fx": "sun", "price": 2900},
	# OSSIS (person's "Boneforge collection"): NO bundle, each skin is sold on its own (FEATURED_SKINS)
	"boneforge_katana": {"name": "BONEFORGE KATANA", "guns": ["knife"], "model": "bonekatana", "fx": "bone", "price": 2900},
	"marrow_reaper":    {"name": "MARROW REAPER", "guns": ["talon"], "body": Color(0.85, 0.79, 0.64), "glow": Color(0.35, 1.0, 0.85), "metal": 0.05, "deco": "marrow_reaper", "fx": "bone", "price": 2900},
	"ossuary_goliath":  {"name": "OSSUARY GOLIATH", "guns": ["rumble"], "body": Color(0.85, 0.79, 0.64), "glow": Color(0.35, 1.0, 0.85), "metal": 0.05, "deco": "ossuary_goliath", "fx": "bone", "price": 2900},
	"vertebrae_reaper": {"name": "VERTEBRAE REAPER", "guns": ["crusher"], "body": Color(0.85, 0.79, 0.64), "glow": Color(0.35, 1.0, 0.85), "metal": 0.05, "deco": "vertebrae_reaper", "fx": "bone", "price": 2900},
	# The person designs the skins and sends them; add each one here, like:
	# "gold": {"name": "GOLDEN", "body": Color(0.95, 0.74, 0.25), "glow": Color(1.0, 0.95, 0.6), "metal": 0.85},
}


## BUNDLES for the big box at the top of the SKIN shop. The first one that has not ended is shown.
## Each: {"name": "...", "skins": ["gun:skin", ...], "price": SF, "ends": "2027-01-31"}
const BUNDLES := [
	{"name": "HYDROX", "skins": ["knife:khopesh_sun", "hawk:horus_reckoning", "nova:eclipse_of_ra", "titan:solar_forge"], "image": "res://hydrox_bundle.png", "price": 4525, "ends": "2027-03-31"},
	{"name": "EXFEL", "skins": ["knife:celestial_spear", "spark:divine_light", "standard:archangel", "razor:seraph", "buddy:halo"], "image": "res://exfel_bundle.png", "price": 4525, "ends": "2027-02-28"},
	{"name": "DEATH", "skins": ["thunder:mortal_reap", "longshot:soul_harvester", "talon:reapers_claw", "knife:death_scythe", "buddy:death_skull"], "image": "res://death_bundle.png", "price": 4525, "ends": "2027-01-31"},
]

## Built but not out yet (they wait for the person's "update"): not sold, not usable.
const HIDDEN_SKINS := []

## GUN BUDDIES: a small charm that hangs on every gun you hold (bought in a bundle, "buddy:<id>").
const BUDDIES := {"death_skull": {"name": "DEATH SKULL", "copies": 3}, "halo": {"name": "HALO", "copies": 3}}   # copies = on how many guns at once
const HIDDEN_BUNDLES := []

## How much one skin costs in the daily offers (a skin can set its own "price").
const DAILY_PRICE := 600


## Every skin you can buy, as "gun:skin" (each skin works on the guns in its "guns" list, or all guns).
static func all_offers() -> Array:
	var out := []
	for sk in SKINS:
		if sk == "default" or sk in HIDDEN_SKINS:
			continue
		var gl: Array = SKINS[sk].get("guns", LIST.keys())
		for g in gl:
			out.append("%s:%s" % [g, sk])
	return out


## Skins sold on their own, always in the shop's offer row (person: OSSIS has no bundle).
const FEATURED_SKINS := ["knife:boneforge_katana", "talon:marrow_reaper", "rumble:ossuary_goliath", "crusher:vertebrae_reaper"]


## Today's 4 daily skins: the same for everyone, new ones every day at midnight.
## FEATURED_SKINS come first, then random ones fill the rest.
static func daily_offers() -> Array:
	var all := all_offers()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Time.get_date_string_from_system())
	var out := []
	for f in FEATURED_SKINS:
		if f in all:
			out.append(f)
			all.erase(f)
	while out.size() < 4 and all.size() > 0:
		out.append(all.pop_at(rng.randi() % all.size()))
	return out


static func price_of(gun: String, skin: String) -> int:
	return int(SKINS.get(skin, {}).get("price", DAILY_PRICE))


## The bundle on sale now, or {}.
static func featured_bundle() -> Dictionary:
	var today := Time.get_date_string_from_system()
	for b in BUNDLES:
		if str(b.get("ends", "9999-12-31")) >= today and not str(b.name) in HIDDEN_BUNDLES:
			return b
	return {}


static func owns_skin(gun: String, skin: String) -> bool:
	if skin == "default":
		return true
	if skin in HIDDEN_SKINS:
		return false
	if gun == "buddy":
		if not BUDDIES.has(skin):
			return false
		if Abilities._key() in Abilities.FREE_ALL:
			return true
		return ("buddy:" + skin) in Abilities._cfg().get_value(Abilities._key(), "skins_owned", [])
	if not gun in SKINS.get(skin, {}).get("guns", LIST.keys()):
		return false
	if Abilities._key() in Abilities.FREE_ALL:   # Ram (admin) owns every skin, free
		return true
	var k: String = Abilities._key()
	if k == "":
		return false
	var owned: Array = Abilities._cfg().get_value(k, "skins_owned", [])
	return ("%s:%s" % [gun, skin]) in owned


## Skins of this gun that I own (default first).
static func my_skins(gun: String) -> Array:
	var out := []
	for s in SKINS:
		if owns_skin(gun, s):
			out.append(s)
	return out


## The skin I put on this gun ("default" if none or not owned any more).
static var _skins := {}   # gun -> skin, cached (read every frame in a match)
static var _skins_for := "-"


static func skin_of(gun: String) -> String:
	var k: String = Abilities._key()
	if k == "":
		return "default"
	if _skins_for != k:
		_skins = {}
		_skins_for = k
	if not _skins.has(gun):
		var s: String = Abilities._cfg().get_value(k, "skin_" + gun, "default")
		_skins[gun] = s if SKINS.has(s) and owns_skin(gun, s) else "default"
	return _skins[gun]


static func set_skin(gun: String, skin: String) -> void:
	if not owns_skin(gun, skin):
		return
	var cfg: ConfigFile = Abilities._cfg()
	var k: String = Abilities._key()
	if k == "" or not cfg.has_section(k):
		return
	cfg.set_value(k, "skin_" + gun, skin)
	cfg.save(Abilities.SAVE_PATH)
	_skins_for = "-"


## Give a skin to my account (for a shop / reward later).
static func give_skin(gun: String, skin: String) -> void:
	var cfg: ConfigFile = Abilities._cfg()
	var k: String = Abilities._key()
	if k == "" or not (SKINS.has(skin) or (gun == "buddy" and BUDDIES.has(skin))):
		return
	var owned: Array = cfg.get_value(k, "skins_owned", [])
	var key := "%s:%s" % [gun, skin]
	if not key in owned:
		owned.append(key)
	cfg.set_value(k, "skins_owned", owned)
	cfg.save(Abilities.SAVE_PATH)
	_skins_for = "-"


## Name of a bundle item ("gun:skin" or "buddy:id").
static func item_name(gun: String, skin: String) -> String:
	if gun == "buddy":
		return "%s GUN BUDDY" % BUDDIES.get(skin, {}).get("name", skin)
	return "%s %s" % [SKINS.get(skin, {}).get("name", skin), get_gun(gun).get("name", gun)]


## The gun buddy on this gun ("" = none). Each gun has its own.
static var _buds := {}
static var _buds_for := "-"


static func buddy(gun: String) -> String:
	var k: String = Abilities._key()
	if k == "":
		return ""
	if _buds_for != k:
		_buds = {}
		_buds_for = k
	if not _buds.has(gun):
		var b: String = Abilities._cfg().get_value(k, "buddy_" + gun, "")
		_buds[gun] = b if owns_skin("buddy", b) else ""
	return _buds[gun]


## How many guns have this buddy on now / how many copies you have.
static func buddy_used(b: String, except_gun := "") -> int:
	var n := 0
	for g in LIST:
		if g != except_gun and buddy(g) == b:
			n += 1
	return n


static func buddy_copies(b: String) -> int:
	return int(BUDDIES.get(b, {}).get("copies", 1))


static func set_buddy(gun: String, b: String) -> void:
	if b != "" and not owns_skin("buddy", b):
		return
	if b != "" and buddy_used(b, gun) >= buddy_copies(b):   # all copies are on other guns
		return
	var cfg: ConfigFile = Abilities._cfg()
	var k: String = Abilities._key()
	if k == "" or not cfg.has_section(k):
		return
	cfg.set_value(k, "buddy_" + gun, b)
	cfg.save(Abilities.SAVE_PATH)
	_buds_for = "-"


static func my_buddies() -> Array:
	var out := []
	for b in BUDDIES:
		if owns_skin("buddy", b):
			out.append(b)
	return out
