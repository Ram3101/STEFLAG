extends RefCounted
## The picture behind every menu screen (account, menu, Together, Ranking, party).
## A dark layer on top keeps the buttons and text easy to read.

const PICTURE := preload("res://background.png")


static func add_to(screen: Control, darkness := 0.55) -> void:
	var pic := TextureRect.new()
	pic.texture = PICTURE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(pic)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.06, darkness)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(shade)
