extends RefCounted
## Game settings (Esc MENU): sound volume, music volume, fullscreen.
## Saved on this PC in user://settings.cfg.

const PATH := "user://settings.cfg"


static func get_value(key: String, default):
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	return cfg.get_value("settings", key, default)


static func set_value(key: String, value) -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("settings", key, value)
	cfg.save(PATH)
	apply()


## Makes the "SFX" and "Music" sound buses and sets everything from the saved settings.
static func apply() -> void:
	for bus in ["SFX", "Music"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_set_volume("SFX", get_value("sound", 80))
	_set_volume("Music", get_value("music", 60))
	if not OS.has_feature("web"):
		var full: bool = get_value("fullscreen", false)
		var mode := DisplayServer.window_get_mode()
		var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		if full != is_full:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)


static func _set_volume(bus: String, percent: int) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(i, percent <= 0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(percent, 1) / 100.0))
