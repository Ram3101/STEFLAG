## MAILBOX: the person's own messages to the players, newest first.
## Only the person writes these. Each one: {"id": <number, bigger = newer>, "title": "...", "lines": ["...", ...]}
const NOTES := [
	{"id": 4, "title": "Update 4", "lines": ["New skin: Ossis"]},
	{"id": 3, "title": "Update 3: Egypt", "lines": ["Bundle: Hydrox", "Snatcher: Nekhbet"]},
	{"id": 2, "title": "Update 2", "lines": ["New Snatcher: Azrael", "New Bundle: Exfel"]},
	{"id": 1, "title": "Update 1", "lines": ["New Snatcher: Thanatos", "New Bundle: Death", "Go to the game and try new update"]},
]


static func latest() -> int:
	var all: Array = NOTES
	return 0 if all.is_empty() else int(all[0].get("id", 0))
