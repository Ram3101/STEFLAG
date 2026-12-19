extends RefCounted
## Abilities (press F in a match) and coins, saved with your account.
## Buy them in the SHOP, then EQUIP one. Dash is free.

const LIST := {
	"dash":   {"name": "DASH",       "price": 0,   "cd": 6.0,  "time": 0.18, "color": Color(0.35, 0.9, 1.0),
			"desc": "Jump forward very fast in the way you walk."},
	"shield": {"name": "SHIELD",     "price": 300, "cd": 15.0, "time": 3.0,  "color": Color(0.4, 0.7, 1.0),
			"desc": "No damage for 3 seconds."},
	"heal":   {"name": "HEAL",       "price": 350, "cd": 18.0, "time": 0.0,  "color": Color(0.35, 1.0, 0.45),
			"desc": "Get 40 HP back at once."},
	"rapid":  {"name": "RAPID FIRE", "price": 450, "cd": 20.0, "time": 4.0,  "color": Color(1.0, 0.6, 0.2),
			"desc": "Shoot 2.5 times faster for 4 seconds."},
	"ghost":  {"name": "GHOST",      "price": 600, "cd": 22.0, "time": 4.0,  "color": Color(0.8, 0.6, 1.0),
			"desc": "Enemies can't see you for 4 seconds."},
}
const START_COINS := 300
const SAVE_PATH := "user://accounts.cfg"


static func _cfg() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	return cfg


static func _key() -> String:
	return Engine.get_meta("account", "").to_lower()


static func my_coins() -> int:
	return int(_cfg().get_value(_key(), "coins", START_COINS))


static func add_coins(n: int) -> void:
	var cfg := _cfg()
	if _key() == "" or not cfg.has_section(_key()):
		return
	cfg.set_value(_key(), "coins", maxi(0, int(cfg.get_value(_key(), "coins", START_COINS)) + n))
	cfg.save(SAVE_PATH)


static func owned() -> Array:
	var o: Array = _cfg().get_value(_key(), "owned", ["dash"])
	if not "dash" in o:
		o.append("dash")
	return o


static func my_ability() -> String:
	var a: String = _cfg().get_value(_key(), "ability", "dash")
	return a if LIST.has(a) and a in owned() else "dash"


## Returns "" or why it can't be bought.
static func buy(id: String) -> String:
	if not LIST.has(id) or id in owned():
		return ""
	var cfg := _cfg()
	if _key() == "" or not cfg.has_section(_key()):
		return "Log in first."
	var coins := int(cfg.get_value(_key(), "coins", START_COINS))
	if coins < LIST[id].price:
		return "Not enough coins."
	var o := owned()
	o.append(id)
	cfg.set_value(_key(), "coins", coins - LIST[id].price)
	cfg.set_value(_key(), "owned", o)
	cfg.set_value(_key(), "ability", id)   # equip what you just bought
	cfg.save(SAVE_PATH)
	return ""


static func equip(id: String) -> void:
	if not id in owned():
		return
	var cfg := _cfg()
	if _key() == "" or not cfg.has_section(_key()):
		return
	cfg.set_value(_key(), "ability", id)
	cfg.save(SAVE_PATH)


## Coins for one match: win 100, draw 60, loss 40, +5 a kill, +20 a flag.
static func match_coins(result: String, kills: int, flags: int) -> int:
	return {"win": 100, "draw": 60}.get(result, 40) + kills * 5 + flags * 20
