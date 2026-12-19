extends RefCounted
## Your profile picture: any picture file you choose from your computer.
## It is cut to a circle, made small (96 x 96) and saved on this PC in
## user://avatars/<account>.png. Friends get a copy when you play together.

const SIZE := 96


static func _path(account: String) -> String:
	var safe := ""
	for ch in account.to_lower():
		safe += ch if ch.is_valid_identifier() or ch.is_valid_int() else "_"
	return "user://avatars/%s.png" % safe


## The logged-in account's picture as PNG bytes (empty = no picture).
static func my_avatar_bytes() -> PackedByteArray:
	var p := _path(Engine.get_meta("account", ""))
	if FileAccess.file_exists(p):
		return FileAccess.get_file_as_bytes(p)
	return PackedByteArray()


## Load a picture file, cut it to a circle and save it. Returns "" or an error text.
static func save_avatar_from_file(file: String) -> String:
	var img := _load_any(file)
	if img == null:
		return "This file is not a picture the game can open.\nUse PNG, JPG, WEBP, BMP, TGA or SVG."
	img.convert(Image.FORMAT_RGBA8)
	var side := mini(img.get_width(), img.get_height())
	img = img.get_region(Rect2i((img.get_width() - side) / 2, (img.get_height() - side) / 2, side, side))
	img.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	var r := SIZE / 2.0
	for y in SIZE:
		for x in SIZE:
			var d := Vector2(x + 0.5 - r, y + 0.5 - r).length()
			if d > r - 1.0:
				var c := img.get_pixel(x, y)
				c.a *= clampf(r - d, 0.0, 1.0)
				img.set_pixel(x, y, c)
	DirAccess.make_dir_recursive_absolute("user://avatars")
	var err := img.save_png(_path(Engine.get_meta("account", "")))
	return "" if err == OK else "Could not save the picture."


## Tries every picture type the game knows, whatever the file is named.
static func _load_any(file: String) -> Image:
	var bytes := FileAccess.get_file_as_bytes(file)
	if bytes.is_empty():
		return null
	var img := Image.new()
	for f in [img.load_png_from_buffer, img.load_jpg_from_buffer, img.load_webp_from_buffer,
			img.load_bmp_from_buffer, img.load_tga_from_buffer, img.load_svg_from_buffer]:
		if f.call(bytes) == OK and not img.is_empty():
			return img
	return null


static func remove_my_avatar() -> void:
	DirAccess.remove_absolute(_path(Engine.get_meta("account", "")))


## PNG bytes -> texture (null if empty or broken).
static func texture_from_bytes(bytes: PackedByteArray) -> Texture2D:
	if bytes.is_empty() or bytes.size() > 200000:
		return null
	var img := Image.new()
	if img.load_png_from_buffer(bytes) != OK:
		return null
	return ImageTexture.create_from_image(img)


# ---------- player stats (Profile screen) ----------
const STAT_KEYS := ["matches", "wins", "losses", "draws", "kills", "deaths", "assists", "flags", "mvp", "smvp"]
const SAVE_PATH := "user://accounts.cfg"


static func my_stats() -> Dictionary:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	var s := {}
	for k in STAT_KEYS:
		s[k] = int(cfg.get_value(key, "stat_" + k, 0))
	return s


## Called once when a match ends. result: "win", "loss" or "draw".
static func record_match(result: String, kills: int, deaths: int, assists: int, flags: int, mvp: bool, smvp: bool) -> void:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	if key == "" or not cfg.has_section(key):
		return
	var add := {"matches": 1, "wins": int(result == "win"), "losses": int(result == "loss"),
			"draws": int(result == "draw"), "kills": kills, "deaths": deaths, "assists": assists,
			"flags": flags, "mvp": int(mvp), "smvp": int(smvp)}
	for k in add:
		cfg.set_value(key, "stat_" + k, int(cfg.get_value(key, "stat_" + k, 0)) + add[k])
	cfg.save(SAVE_PATH)
