extends Control
## First screen: checks GitHub for a newer version of the game and downloads it.
## Only the game data (a small .pck file) is downloaded, never a new .exe.
## Then it opens the account screen.

## The version built into this .exe. Every update makes this number bigger.
const BUILD := 157
const BASE_URL := "https://raw.githubusercontent.com/Ram3101/STEFLAG/main/download/"
const PACK_PATH := "user://update.pck"
const VERSION_PATH := "user://update_version.txt"

var status: Label
var http := HTTPRequest.new()
var remote := 0
var downloaded := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.07, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var logo := TextureRect.new()
	logo.texture = load("res://logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.position = Vector2(640 - 200, 40)
	logo.size = Vector2(400, 400)
	add_child(logo)
	status = Label.new()
	status.position = Vector2(0, 470)
	status.size = Vector2(1280, 120)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 28)
	status.text = ""   # nothing is shown unless there really is an update to download
	add_child(status)

	# The browser version is always the newest: nothing to update.
	# Playing from the Godot editor uses your project files directly: no update either.
	if OS.has_feature("web") or (OS.has_feature("editor") and _base() == BASE_URL):
		_start_game.call_deferred()
		return
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(_on_version)
	if http.request(_base() + "version.txt") != OK:
		_start_game()


func _base() -> String:
	for a in OS.get_cmdline_user_args():   # test hook: -- --update-url=http://...
		if a.begins_with("--update-url="):
			return a.trim_prefix("--update-url=")
	return BASE_URL


func _installed() -> int:
	var f := FileAccess.open(VERSION_PATH, FileAccess.READ)
	var v := int(f.get_as_text().strip_edges()) if f else 0
	return maxi(v, BUILD) if FileAccess.file_exists(PACK_PATH) else BUILD


func _on_version(result: int, code: int, _h, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_start_game()   # no internet: play the version we have
		return
	remote = int(body.get_string_from_utf8().strip_edges())
	if remote <= _installed():
		_start_game()
		return
	status.text = "Downloading update (version %d) ..." % remote
	http.request_completed.disconnect(_on_version)
	http.request_completed.connect(_on_pack)
	http.download_file = PACK_PATH + ".part"
	http.timeout = 60.0
	if http.request(_base() + "STEFLAG-update.pck") != OK:
		_start_game()


func _on_pack(result: int, code: int, _h, _body) -> void:
	if result == HTTPRequest.RESULT_SUCCESS and code == 200:
		DirAccess.rename_absolute(PACK_PATH + ".part", PACK_PATH)
		var f := FileAccess.open(VERSION_PATH, FileAccess.WRITE)
		f.store_string(str(remote))
		f.close()
		downloaded = true
	else:
		DirAccess.remove_absolute(PACK_PATH + ".part")
	_start_game()


func _start_game() -> void:
	# Use the downloaded update if it is newer than this .exe.
	if _installed() > BUILD:
		if ProjectSettings.load_resource_pack(PACK_PATH, true) and downloaded:
			status.text = "Updated!"
	# Window / taskbar icon: the game logo (also comes with updates).
	var icon = load("res://logo.png")
	if icon and not OS.has_feature("web"):
		DisplayServer.set_icon(icon.get_image())
	get_tree().change_scene_to_file.call_deferred("res://account.tscn")
