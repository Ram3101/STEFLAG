extends RefCounted
## Ranks for "Ranking" mode, and your rank points (RP) saved with your account.
## Every rank is 100 RP. Win a ranked match: +25 RP. Lose: -20 RP.

const NAMES := [
	"Bronze I", "Bronze II", "Bronze III",
	"Iron I", "Iron II", "Iron III",
	"Gold I", "Gold II", "Gold III",
	"Diamond I", "Diamond II", "Diamond III",
	"GOD",
]
const RP_PER_RANK := 100
const WIN_RP := 25
const LOSE_RP := 20
const SAVE_PATH := "user://accounts.cfg"


static func color_of(rank: int) -> Color:
	if rank >= 12:
		return Color(1.0, 0.3, 0.9)      # GOD
	elif rank >= 9:
		return Color(0.5, 0.9, 1.0)      # Diamond
	elif rank >= 6:
		return Color(1.0, 0.82, 0.25)    # Gold
	elif rank >= 3:
		return Color(0.7, 0.72, 0.75)    # Iron
	return Color(0.8, 0.5, 0.3)          # Bronze


static func rank_of(rp: int) -> int:
	return clampi(rp / RP_PER_RANK, 0, NAMES.size() - 1)


static func get_rp(account: String) -> int:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var rp: int = cfg.get_value(account.to_lower(), "rp", 0)
	if account.to_lower() == "ram":   # the admin account (the game's owner) is always GOD
		rp = maxi(rp, (NAMES.size() - 1) * RP_PER_RANK)
	return rp


static func my_rp() -> int:
	return get_rp(Engine.get_meta("account", ""))


static func my_rank() -> int:
	return rank_of(my_rp())


## Adds (or takes away) RP for the logged-in account. Returns the new RP.
static func add_my_rp(delta: int) -> int:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	if key == "" or not cfg.has_section(key):
		return 0
	var rp: int = maxi(0, get_rp(key) + delta)
	cfg.set_value(key, "rp", rp)
	cfg.save(SAVE_PATH)
	return rp


# ---------- leaving a ranked match early ----------
## Leave a ranked match before it ends (Esc, log out, close the game) and you
## get a ranked ban. 1st time 2 min, 2nd 5 min, 3rd 10 min, 4th 1 hour,
## 5th 18 hours, 6th time: banned from ranked forever.
const BAN_SECONDS := [2 * 60, 5 * 60, 10 * 60, 60 * 60, 18 * 60 * 60]
const FOREVER := -1


static func _now() -> int:
	return int(Time.get_unix_time_from_system())


## Called when a ranked match starts (on) and when it ends the normal way (off).
static func set_in_match(on: bool) -> void:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	if key == "" or not cfg.has_section(key):
		return
	cfg.set_value(key, "in_match", on)
	cfg.save(SAVE_PATH)


## If the last ranked match was left before it ended, give the ban now.
## Returns a message to show, or "" if nothing happened.
static func check_unfinished() -> String:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	if key == "" or not cfg.has_section(key) or not cfg.get_value(key, "in_match", false):
		return ""
	var leaves: int = cfg.get_value(key, "leaves", 0) + 1
	cfg.set_value(key, "leaves", leaves)
	cfg.set_value(key, "in_match", false)
	var text := ""
	if leaves > BAN_SECONDS.size():
		cfg.set_value(key, "ban_until", FOREVER)
		text = "You left a ranked match %d times. You are banned from ranked forever." % leaves
	else:
		var secs: int = BAN_SECONDS[leaves - 1]
		cfg.set_value(key, "ban_until", _now() + secs)
		text = "You left a ranked match before it ended (%d time%s). Ranked ban: %s." \
				% [leaves, "" if leaves == 1 else "s", time_text(secs)]
	cfg.save(SAVE_PATH)
	return text


## Seconds of ranked ban left: 0 = not banned, FOREVER (-1) = banned forever.
static func ban_left() -> int:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var until: int = cfg.get_value(key, "ban_until", 0)
	if until == FOREVER:
		return FOREVER
	return maxi(0, until - _now())


static func time_text(secs: int) -> String:
	if secs >= 3600:
		return "%dh %02dm" % [secs / 3600, (secs % 3600) / 60]
	return "%d:%02d" % [secs / 60, secs % 60]
