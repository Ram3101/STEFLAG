## MAILBOX news: what each update added. Newest first. Add one entry with every update.
const NOTES := [
	{"build": 127, "title": "Mailbox and MELEE box", "lines": [
		"New MAIL button on the menu: read what every update brings.",
		"A red dot shows when there is news you haven't read.",
		"The knife now has its own MELEE box on the GUN board (right click it for skins)."]},
	{"build": 126, "title": "Ammo and reload", "lines": [
		"Every gun has a magazine now. Ammo shows above your weapons.",
		"Press R to reload, or click when empty to reload by itself.",
		"The Ram account owns every gun skin for free."]},
	{"build": 125, "title": "Skin shop", "lines": [
		"SHOP now has 2 parts: SNATCHER and SKIN.",
		"SKIN shop: a featured bundle on top, 4 daily offers that change every day.",
		"Right click a gun on the GUN board to choose its skin."]},
	{"build": 124, "title": "New gun looks", "lines": [
		"All guns and the knife have new, cleaner 3D models.",
		"Guns in other players' hands are no longer upside down."]},
	{"build": 123, "title": "Sniper and visible weapons", "lines": [
		"LONGSHOT shots now hit instantly in a straight line.",
		"Everyone sees the weapon each player is holding."]},
	{"build": 122, "title": "Knife", "lines": [
		"Press 3 for the knife: 50 damage up close, walk 15% faster."]},
	{"build": 120, "title": "New Snatcher: GALLAHAD", "lines": [
		"Defender. F Sword Slash, Q Iron Bastion, X Iron Eclipse."]},
	{"build": 119, "title": "Swordsman tournament", "lines": [
		"8 teams of 2, swords only: round 1, semifinals, final."]},
	{"build": 115, "title": "2 new maps", "lines": [
		"GRAND BRIDGE and CABLE CAR ISLANDS."]},
]


static func latest() -> int:
	return int(NOTES[0].build)
