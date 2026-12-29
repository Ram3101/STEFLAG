## MAILBOX: the person's own messages to the players, newest first.
## Only the person writes these. Each one: {"id": <number, bigger = newer>, "title": "...", "lines": ["...", ...]}
const NOTES := []


static func latest() -> int:
	var all: Array = NOTES
	return 0 if all.is_empty() else int(all[0].get("id", 0))
