extends RefCounted
## Characters: each one has its own ability (press F in a match).
## Pick one on the CHARACTERS screen. All are free. Saved with your account.

const LIST := {
	"dash":   {"char": "KAI",   "role": "attack", "name": "DASH + WIND", "price": 0,   "cd": 10.0, "time": 0.18, "color": Color(0.35, 0.9, 1.0),
			"keys": true, "cd2": 20.0, "f_name": "DASH", "q_name": "WIND", "x_name": "AIR LOCK", "x_short": "AIR",
			"desc": "F: dash (10 s).  Q: wind pushes enemies back, -10 HP (20 s).  X: air lock (8 kills)."},
	"shield": {"char": "BRUNO", "role": "help", "name": "SHIELDS + GRENADE", "price": 0, "cd": 15.0, "time": 0.0, "color": Color(0.4, 0.7, 1.0),
			"keys": true, "cd2": 10.0, "f_name": "SHIELD", "q_name": "GRENADE", "x_name": "3 SHIELDS", "x_short": "SHIELDS",
			"desc": "F: 50 HP shield on a teammate (15 s).  Q: bouncing grenade, 35-40 damage (10 s).  X: 3 shields, 150 HP (8 kills)."},
	"heal":   {"char": "MIA",   "role": "defend", "name": "POTION + POLLEN", "price": 0, "cd": 7.0, "time": 0.0, "color": Color(0.35, 1.0, 0.45),
			"keys": true, "cd2": 10.0, "f_name": "POTION", "q_name": "POLLEN", "x_name": "RECALL", "x_short": "RECALL",
			"desc": "F: healing potion area (7 s).  Q: pollen cloud hides vision, heals teammates (10 s).  X: pull a teammate back to you (8 kills)."},
	"rapid":  {"char": "REX",   "role": "help", "name": "FLASH + FIRE BOW", "price": 0, "cd": 10.0, "time": 0.0,  "color": Color(1.0, 0.6, 0.2),
			"keys": true, "cd2": 15.0, "f_name": "FLASH", "q_name": "FIRE BOW", "x_name": "SUN BEAM", "x_short": "BEAM",
			"desc": "F: sunlight flash blinds enemies (10 s).  Q: fire bow, 3 arrows of 25 + burning (15 s).  X: light beam you can steer, 40 damage (8 kills)."},
	"ghost":  {"char": "SHADE", "role": "attack", "name": "CROWS + VANISH", "price": 0, "cd": 10.0, "time": 5.0,  "color": Color(0.8, 0.6, 1.0),
			"keys": true, "cd2": 15.0, "f_name": "CROWS", "q_name": "VANISH", "x_name": "SHADOW STEP", "x_short": "STEP",
			"desc": "F: crow swarm flies at an enemy, 25 damage (10 s).  Q: invisible for 5 s (15 s).  X: pick a spot on the map and teleport there (8 kills)."},
	"water":  {"char": "KIFF",  "role": "help", "name": "SUBMERGE + BARRIER", "price": 1850, "cd": 12.0, "time": 6.0, "color": Color(0.3, 0.8, 1.0),
			"keys": true, "cd2": 15.0, "f_name": "SUBMERGE", "q_name": "BARRIER", "x_name": "TSUNAMI", "x_short": "TSUNAMI",
			"desc": "F: go under the ground for up to 6 s, F again to come up (12 s).  Q: water wall slows enemies for 9 s (15 s).  X: pick a path on the map, a tsunami sweeps it (8 kills)."},
	"nature": {"char": "NAYAR", "role": "defend", "name": "ROOTS + SPORE", "price": 1850, "cd": 15.0, "time": 0.0, "color": Color(0.45, 0.95, 0.35),
			"keys": true, "cd2": 7.0, "f_name": "ROOT SNARE", "q_name": "TOXIC SPORE", "x_name": "ANCIENT GROVE", "x_short": "GROVE",
			"desc": "F: roots slow enemies, 7 damage/s for 10 s (15 s).  Q: a toxic mushroom sprays enemies who come close (7 s).  X: ancient tree sends a wolf, fox and rabbit every 2 s (8 kills)."},
	"eyes":   {"char": "ASSOX", "role": "attack", "name": "SIPHON + CAMERA", "price": 1850, "cd": 9.0, "time": 0.0, "color": Color(1.0, 0.75, 0.3),
			"keys": true, "cd2": 10.0, "f_name": "SIPHON", "q_name": "CAMERA", "x_name": "ARENA", "x_short": "ARENA",
			"desc": "F: an eye drains 5 HP/s from enemies it sees, 5 s (9 s).  Q: place a 360 camera eye, Q opens / closes its view (10 s if destroyed).  X: takes you and nearby enemies to the eye arena, until you or they all die (8 kills)."},
	"wolf":   {"char": "FENIR", "role": "attack", "name": "FRENZY + SCENT", "price": 1850, "cd": 10.0, "time": 5.0, "color": Color(0.9, 0.25, 0.25),
			"keys": true, "cd2": 10.0, "f_name": "BLOOD FRENZY", "q_name": "BLOOD SCENT", "x_name": "WOLF FORM", "x_short": "WOLF",
			"desc": "F: pay 18 HP, much faster moving and shooting for 5 s, a kill or assist gives the HP back (10 s).  Q: track enemy footprints, see them through walls every 2 s, faster in pursuit (10 s).  X: become the wolf until its 250 HP are gone: claws, F feral leap over walls, Q savage rend with bleeding (8 kills)."},
	"ninja":  {"char": "ANNIE", "role": "help", "name": "CLONE + DARK STEP + DECOYS", "price": 1850, "cd": 10.0, "time": 0.0, "color": Color(0.45, 0.5, 0.95),
			"keys": true, "cd2": 12.0, "f_name": "CLONE", "q_name": "DARK STEP", "x_name": "GHOST DECOYS", "x_short": "DECOYS",
			"desc": "F: a clone of you stays until an enemy shoots it, then it explodes and blinds them (10 s).  Q: dark step, very fast for 5 s with a shadow trail, enemies it touches lose 25 HP, Q again to stop (12 s).  X: 6 ghostly decoys of you appear around you for 10 s, standing or darting, to bait enemy fire (8 kills)."},
	"scan":   {"char": "VEX", "role": "help", "name": "MUTE + PING + GLITCH", "price": 1850, "cd": 12.0, "time": 0.0, "color": Color(0.25, 0.9, 0.9),
			"keys": true, "cd2": 10.0, "f_name": "MUTE WAVE", "q_name": "PING DISC", "x_name": "GLITCH WAVE", "x_short": "GLITCH",
			"desc": "F: a sound wave in front of you, hit enemies can't use their skills for 5 s (12 s).  Q: throw a ping disc, it scans twice and shows every enemy nearby to your whole team, even through walls (10 s).  X: a glitch wave around you, enemies' screens break up and go dark for 5.5 s (8 kills)."},
	"chain":  {"char": "REEL", "role": "help", "name": "CHAINS", "price": 1850, "cd": 12.0, "time": 0.0, "color": Color(1.0, 0.6, 0.2),
			"keys": true, "cd2": 12.0, "f_name": "CHAIN DASH", "q_name": "CHAIN PULL", "x_name": "BINDING CHAIN", "x_short": "BIND",
			"desc": "F: throw a chain; if it hits an enemy, press F again to dash to them, 25 damage (12 s).  Q: throw a chain; if it hits an enemy, press Q again to pull them to you, 25 damage (12 s).  X: a chain binds an enemy: tethered, they can't move or shoot for 4 s (8 kills)."},
	"grav":   {"char": "RIO", "role": "attack", "name": "GRAVITY", "price": 1850, "cd": 15.0, "time": 0.0, "color": Color(0.55, 0.5, 1.0),
			"keys": true, "cd2": 10.0, "f_name": "DAMPEN FIELD", "q_name": "GRAV ANCHOR", "x_name": "SINGULARITY WELL", "x_short": "WELL",
			"desc": "F: a gravity pulse in front of you, hit enemies can't jump, run or dash for 1.5 s (15 s).  Q: drop a grav anchor on the floor for 8 s, enemies near it are pulled in, slowed, and their mini-map goes dark (10 s).  X: a singularity well for 7 s, enemies inside are pulled to the middle, can't get out, and their vision closes in from the edges (8 kills)."},
	"void":   {"char": "NEXUS", "role": "help", "name": "PORTALS", "price": 1850, "cd": 12.0, "time": 0.0, "color": Color(0.72, 0.42, 1.0),
			"keys": true, "cd2": 22.0, "f_name": "BLACK HOLE", "q_name": "SPATIAL LINK", "x_name": "RIFT PRISON", "x_short": "RIFT",
			"desc": "F: a black hole in front of you for 5 s, enemy bullets that fly near it bend in and vanish (12 s).  Q: a map opens, click 2 spots and linked portals open there; you and your teammates step in one and come out of the other for 10 s, Q again closes them (22 s, starts when they close).  X: pull the enemy in your crosshair into a 1 vs 1 rift; win the duel and your Q cooldown is cut by 40% (8 kills)."},
	"toxic":  {"char": "HEZA", "role": "attack", "name": "TOXIC", "price": 1850, "cd": 12.0, "time": 0.0, "color": Color(0.45, 0.95, 0.25),
			"keys": true, "cd2": 15.0, "f_name": "CORROSIVE TRAP", "q_name": "MIASMA VENT", "x_name": "BIOHAZARD LOCKDOWN", "x_short": "BIOHAZARD",
			"desc": "F: place a hidden acid trap (2 charges, 12 s each); an enemy who steps on it is Corroded for 3.5 s: takes 15% more damage and is shown to your team.  Q: throw a gas canister, a 4.5 m toxic cloud for 6 s, enemies inside lose 8 HP a second and are 25% slower (15 s).  X: a toxic cloud locks down the area for 8 s; every kill after the first 8 makes it bigger and stronger (8 kills)."},
	"fox":    {"char": "ASTRAT", "role": "attack", "name": "KITSUNE", "price": 1850, "cd": 16.0, "time": 0.18, "color": Color(1.0, 0.5, 0.2),
			"keys": true, "cd2": 14.0, "f_name": "MIRAGE STEP", "q_name": "FOXFIRE PING", "x_name": "KITSUNE TRANSFORMATION", "x_short": "KITSUNE",
			"desc": "F: a quick dash that leaves a glowing fox decoy facing where you came from; enemies shoot at it (16 s).  Q: a fox spirit flame flies ahead through walls and marks every enemy it finds for your team; your team is told when it finds one (14 s).  X: turn into a white kitsune with 250 HP; claws instead of a gun; you turn back when the kitsune's HP is gone (8 kills)."},
	"volt":   {"char": "MIGU", "role": "defend", "name": "ELECTRIC", "price": 1850, "cd": 12.0, "time": 0.0, "color": Color(0.3, 0.85, 1.0),
			"keys": true, "cd2": 15.0, "f_name": "HIGH SPEED", "q_name": "SHOCK WIRE", "x_name": "ELECTRIC ORBS", "x_short": "ORBS",
			"desc": "F: run much faster until the meter runs out (6 s), F again stops early; then it recharges (12 s).  Q: a shock wire from wall to wall, an enemy who walks into it is stunned 5 s, then slowed 5 s, and loses 5 HP a second; it stays until shot (5 HP), no limit on how many (15 s).  X: 3 electric orbs, one per press: each makes a field where enemies move 3 times slower and bullets fly slowly (8 kills)."},
	"steel":  {"char": "BASTION", "role": "defend", "name": "WALL + SLAM + BLAST", "price": 1850, "cd": 15.0, "time": 0.0, "color": Color(1.0, 0.55, 0.15),
			"keys": true, "cd2": 10.0, "f_name": "STEEL WALL", "q_name": "LEAP-SLAM", "x_name": "STEEL-FIST BLAST", "x_short": "BLAST",
			"desc": "F: slam the ground, a thick steel wall rises in front of you for 10 s (15 s).  Q: leap up and slam both fists down, 35 damage around you and enemies are stunned 1.2 s (10 s).  X: charge, then fire a steel-fist blast through walls: 70 damage, stun 1.5 s and blind (8 kills)."},
	"reaper": {"char": "THANATOS", "role": "attack", "name": "REAPER", "price": 1850, "cd": 14.0, "time": 0.0, "color": Color(0.85, 0.15, 0.15),
			"keys": true, "cd2": 17.0, "f_name": "TACTICAL SMOKE", "q_name": "SUPPRESSIVE SWEEP", "x_name": "DEATH", "x_short": "DEATH",
			"desc": "F: throw a gray smoke grenade, a thick smoke cloud for 10 s that blocks sight (14 s).  Q: a tight burst in front of you, 30 damage to enemies in reach, they are marked for your team for 3 s and slowed (17 s).  X: turn into Death with 250 HP and keep your guns; you turn back when Death's HP is gone (8 kills)."},
	"angel":  {"char": "AZRAEL", "role": "help", "name": "HEAVENLY ARBITER", "price": 1850, "cd": 14.0, "time": 0.0, "color": Color(1.0, 0.85, 0.4),
			"keys": true, "cd2": 15.0, "f_name": "HEAVENLY ASCEND", "q_name": "CELESTIAL WARD", "x_name": "DIVINE JUDGEMENT", "x_short": "JUDGEMENT",
			"desc": "F: spread your wings and jump forward over walls, leaving a holy trail; teammates who touch it get +20% speed for 2.5 s (14 s).  Q: a sacred beacon makes a 4 m zone for 4 s: teammates inside take 20% less damage and heal, enemies inside are 15% slower (15 s).  X: rise for 2 s, then a holy beam falls where you clicked on the map: damage and knock back, then a sanctum for 5 s where enemies can't take a flag and teammates can't die (8 kills)."},
	"anubis": {"char": "NEKHBET", "role": "attack", "name": "GUARDIAN OF THE TOMB", "price": 1850, "cd": 13.0, "time": 0.0, "color": Color(0.85, 0.65, 0.3),
			"keys": true, "cd2": 16.0, "f_name": "JACKAL'S LEAP", "q_name": "SANDSTORM SHROUD", "x_name": "SANDS OF REBIRTH", "x_short": "REBIRTH",
			"desc": "F: melt into sand and leap forward over low walls and gaps; your next shot or stab right after comes at once and does 20% more damage (13 s).  Q: a cone of blinding sandstorm: enemies in it are 25% slower, can barely see and take 35 damage over 3 s (16 s).  X: when you die, press X within 2.5 s: you rise from a sand mound, become sand for up to 3 s (can't be hurt, 30% faster, no shooting or flag, X ends it early), then come back with full HP; get a kill or assist within 15 s or you fall again (8 kills)."},
	"iron":   {"char": "GALLAHAD", "role": "defend", "name": "IRON KNIGHT", "price": 1850, "cd": 12.0, "time": 0.0, "color": Color(0.95, 0.2, 0.2),
			"keys": true, "cd2": 25.0, "f_name": "SWORD SLASH", "q_name": "IRON BASTION", "x_name": "IRON ECLIPSE", "x_short": "ECLIPSE",
			"desc": "F: swing your sword, a slash wave flies forward and hits enemies for 35 damage (12 s).  Q: +100 extra HP for 10 s (25 s).  X: a shadow wave spreads across the map for 2 s and marks every enemy it reaches in red for your team; then enemies' screens go black for 10 s while the red marks stay (8 kills)."},
}
const START_COINS := 300
## Free for every player (newbies too). New characters added later go to the shop.
const STARTERS := ["dash", "shield", "heal", "rapid", "ghost"]
## The game's money is SF. New characters cost SF; the account "Ram" gets every character free.
const FREE_ALL := ["ram"]
## Roles (person's design, like agent classes): each character has one role.
## ATTACK (Kai, Shade) steals the flag, HELPER (Rex, Bruno) helps attack or defense, DEFENDER (Mia) guards the flag.
## Characters that are made but not in the game yet (the person will say when they are ready).
const HIDDEN := ["anubis"]


## Every character players can pick, buy or meet (the hidden ones left out).
static func ids() -> Array:
	return LIST.keys().filter(func(k): return not HIDDEN.has(k))


const ROLES := {
	"attack": {"name": "ATTACKER", "short": "ATK", "color": Color(1.0, 0.45, 0.35), "desc": "Steal the enemy flag."},
	"help":   {"name": "HELPER",   "short": "HLP", "color": Color(1.0, 0.85, 0.3),  "desc": "Help attack take the flag, or help defense."},
	"defend": {"name": "DEFENDER", "short": "DEF", "color": Color(0.45, 0.8, 1.0),  "desc": "Guard your own flag."},
}
## A team of 5: 2 attack, 1 helper, 2 defenders.
const TEAM_ROLES := ["attack", "attack", "help", "defend", "defend"]
const SAVE_PATH := "user://accounts.cfg"


## One-time SF gifts from the admin (added once, the first time that account is used after the update).
## Each gift has its own id so a new gift is given even if an older one was. Add new gifts at the end.
const GIFTS := {"chippi": [["g1", 5000], ["g2", 10000]]}


static func _cfg() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var k := _key()
	if GIFTS.has(k) and cfg.has_section(k):
		var changed := false
		for gf in GIFTS[k]:
			var given: bool = cfg.get_value(k, "gift_" + gf[0], false) or (gf[0] == "g1" and cfg.get_value(k, "gift_given", false))
			if not given:
				cfg.set_value(k, "coins", int(cfg.get_value(k, "coins", START_COINS)) + int(gf[1]))
				cfg.set_value(k, "gift_" + gf[0], true)
				changed = true
		if changed:
			cfg.save(SAVE_PATH)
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


## Characters you own. KAI is free; buy the others in the CHARACTER SHOP.
## (The character you used before shops came back stays yours.)
static func owned() -> Array:
	if _key() in FREE_ALL:
		return ids()
	var o: Array = _cfg().get_value(_key(), "owned", []).duplicate()
	for id in STARTERS:   # the 5 starter characters are free for everyone
		if not id in o:
			o.append(id)
	return o


## The character someone plays (bots get one from their name, so everyone sees the same).
static func char_of(ability: String, name: String) -> String:
	if LIST.has(ability):
		return ability
	var keys := ids()
	return keys[posmod(name.hash(), keys.size())]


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
		return "Not enough SF."
	var o := owned()
	o.append(id)
	cfg.set_value(_key(), "coins", coins - LIST[id].price)
	cfg.set_value(_key(), "owned", o)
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


static func my_role() -> String:
	return role_of_char(my_ability())


## The role of a character (ability id).
static func role_of_char(id: String) -> String:
	return LIST.get(id, LIST["dash"]).role


## A bot's character for a role: the n-th character with that role.
static func char_for_role(r: String, n: int) -> String:
	var pool: Array = ids().filter(func(k): return LIST[k].role == r)
	return pool[posmod(n, pool.size())] if not pool.is_empty() else "dash"


static func set_role(r: String) -> void:
	if not ROLES.has(r):
		return
	var cfg := _cfg()
	if _key() == "" or not cfg.has_section(_key()):
		return
	cfg.set_value(_key(), "role", r)
	cfg.save(SAVE_PATH)


static func role_of(r: String) -> Dictionary:
	return ROLES.get(r, ROLES["attack"])
