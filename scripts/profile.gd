extends RefCounted
## Your profile look: a picture (icon) on your soldier and a ring color.
## Saved with your account in user://accounts.cfg (keys "icon" and "ring").

const ICONS := ["None", "Star", "Crown", "Bolt", "Heart", "Diamond", "Flame", "Shield"]
const RINGS := [
	Color(1, 1, 1),          # White
	Color(1, 0.82, 0.2),     # Gold
	Color(0.3, 1, 0.5),      # Green
	Color(0.35, 0.9, 1),     # Cyan
	Color(0.75, 0.45, 1),    # Purple
	Color(1, 0.45, 0.8),     # Pink
	Color(1, 0.55, 0.15),    # Orange
	Color(0.15, 0.15, 0.15), # Black
]
const RING_NAMES := ["White", "Gold", "Green", "Cyan", "Purple", "Pink", "Orange", "Black"]
const SAVE_PATH := "user://accounts.cfg"


## [icon, ring] for the logged-in account.
static func my_look() -> Array:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	return [clampi(cfg.get_value(key, "icon", 0), 0, ICONS.size() - 1),
			clampi(cfg.get_value(key, "ring", 0), 0, RINGS.size() - 1)]


static func save_my_look(icon: int, ring: int) -> void:
	var key: String = Engine.get_meta("account", "").to_lower()
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	if key == "" or not cfg.has_section(key):
		return
	cfg.set_value(key, "icon", icon)
	cfg.set_value(key, "ring", ring)
	cfg.save(SAVE_PATH)


## Draws picture number `icon` centered at c, about `s` pixels wide.
static func draw_icon(ci: CanvasItem, icon: int, c: Vector2, s: float, col: Color) -> void:
	var r := s / 2.0
	match icon:
		1:   # Star
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI / 2 + i * PI / 5
				pts.append(c + Vector2.RIGHT.rotated(a) * (r if i % 2 == 0 else r * 0.45))
			ci.draw_colored_polygon(pts, col)
		2:   # Crown
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r, r * 0.6), c + Vector2(-r, -r * 0.5), c + Vector2(-r * 0.5, 0),
				c + Vector2(0, -r * 0.8), c + Vector2(r * 0.5, 0), c + Vector2(r, -r * 0.5),
				c + Vector2(r, r * 0.6)]), col)
		3:   # Bolt
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(r * 0.2, -r), c + Vector2(-r * 0.6, r * 0.15), c + Vector2(-r * 0.05, r * 0.15),
				c + Vector2(-r * 0.3, r), c + Vector2(r * 0.6, -r * 0.2), c + Vector2(r * 0.05, -r * 0.2)]), col)
		4:   # Heart
			ci.draw_circle(c + Vector2(-r * 0.45, -r * 0.25), r * 0.5, col)
			ci.draw_circle(c + Vector2(r * 0.45, -r * 0.25), r * 0.5, col)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.93, -r * 0.05), c + Vector2(r * 0.93, -r * 0.05), c + Vector2(0, r * 0.9)]), col)
		5:   # Diamond
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r), c + Vector2(r * 0.7, 0), c + Vector2(0, r), c + Vector2(-r * 0.7, 0)]), col)
		6:   # Flame
			ci.draw_circle(c + Vector2(0, r * 0.3), r * 0.6, col)
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.6, r * 0.3), c + Vector2(-r * 0.2, -r * 0.4), c + Vector2(0, -r),
				c + Vector2(r * 0.3, -r * 0.3), c + Vector2(r * 0.6, r * 0.3)]), col)
		7:   # Shield
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.8, -r * 0.8), c + Vector2(r * 0.8, -r * 0.8), c + Vector2(r * 0.8, 0),
				c + Vector2(0, r), c + Vector2(-r * 0.8, 0)]), col)
