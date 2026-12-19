extends RefCounted
## The lobby song: plays on every menu screen, stops when a match starts.
## One player node lives on the root, so the song keeps going between screens.

const Settings = preload("res://scripts/settings.gd")
const NAME := "LobbyMusic"


static func play(tree: SceneTree) -> void:
	Settings.apply()
	if tree.root.has_node(NAME):
		return
	var p := AudioStreamPlayer.new()
	p.name = NAME
	p.bus = "Music"
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	var song = load("res://music/lobby.ogg")
	if song == null:
		return
	song.loop = true
	p.stream = song
	p.autoplay = true
	tree.root.add_child.call_deferred(p)


static func stop(tree: SceneTree) -> void:
	Settings.apply()
	var p := tree.root.get_node_or_null(NAME)
	if p:
		p.queue_free()
