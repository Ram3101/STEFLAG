extends Node2D
## The game manager: builds the map, spawns the teams, handles flags and score.

const Unit = preload("res://scripts/unit.gd")
const Guns = preload("res://scripts/guns.gd")
const Flag = preload("res://scripts/flag.gd")
const Ranks = preload("res://scripts/ranks.gd")
const TouchControls = preload("res://scripts/touch_controls.gd")
const Profile = preload("res://scripts/profile.gd")
const Sfx = preload("res://scripts/sfx.gd")
const Settings = preload("res://scripts/settings.gd")
const Music = preload("res://scripts/music.gd")
const Abilities = preload("res://scripts/abilities.gd")
const Bullet = preload("res://scripts/bullet.gd")
const ULT_KILLS := 8   # KAI's X is ready after this many kills (same as unit.gd)
const View3D = preload("res://scripts/view3d.gd")
const ShopScreen = preload("res://scripts/shop_screen.gd")
const PickScreen = preload("res://scripts/pick_screen.gd")
const PICK_TIME := 30.0
const MATCH_TIME := 600.0   # 10 minutes: if no team has 10 points by then, it is a DRAW

const TILE := 32
const COLS := 40
const ROWS := 22
const WIN_SCORE := 10
const OBO_WIN_SCORE := 20   # ONE BY ONE (1 vs 1): no flags, first to 20 kills
const OBO_MAP := "Roman Arena"


## A random map for normal matches (the 1 vs 1 arena is only for ONE BY ONE).
## New maps that are built but not out yet (the person says "update" to let them out).
const HIDDEN_MAPS := ["Sandstone Outpost"]   # Outpost is a STORM FLAG-only round map
## Maps written FULL width (not a left half that gets mirrored): round-shooter style layouts.
const FULL_MAPS := ["Sandstone Outpost", "Summit Peak", "Molten Forge", "Neon Harbor", "Sky Temple", "Cyber Lab", "Autumn Shrine", "Red Canyon"]

## FLAG PLANT mode (new mode, being built, hidden): only 2 plant spots per map, in the MIDDLE of the map
## (person), A = top, B = bottom, same distance from both spawns. Value = the tile ROW of A and B;
## both sit on the centre line. Cable Car Islands has only sea in the middle, so it isn't used in this mode.
const PLANT_SITES := {
	"Village": [11, 32],
	"Japan Town": [14, 29],
	"Floating Island City": [10, 33],
	"Paradise": [11, 32],
	"Crystal Cave": [10, 33],
	"Underground Station": [12, 31],
	"Industrial Port": [6, 37],
	"Grand Bridge": [10, 33],
	"Jungle": [12, 23],
	"Sandstone Outpost": [Vector2i(59, 10), Vector2i(59, 33)],   # near the defenders (right)
	"Summit Peak": [Vector2i(60, 8), Vector2i(60, 35)],
	"Molten Forge": [Vector2i(51, 7), Vector2i(53, 34)],
	"Neon Harbor": [Vector2i(56, 8), Vector2i(46, 35)],
	"Sky Temple": [Vector2i(58, 7), Vector2i(58, 36)],
	"Cyber Lab": [Vector2i(45, 8), Vector2i(52, 35)],
	"Autumn Shrine": [Vector2i(56, 7), Vector2i(45, 35)],
	"Red Canyon": [Vector2i(52, 10), Vector2i(52, 34)],
}
const SITE_R := 3.0   # plant spot radius in tiles (metres)
var plant := false    # FLAG PLANT mode on (hidden for now: Engine meta "plant")


## Centre (px) of plant spot k (0 = A, 1 = B): on the map's centre line.
func site_pos(k: int) -> Vector2:
	var rows: Array = ROUND_SITES[map_name] if ROUND_SITES.has(map_name) else PLANT_SITES.get(map_name, [int(mrows * 0.25), int(mrows * 0.75)])
	if rows[k] is Vector2i:   # a full tile spot (round-shooter maps: sites near the defenders)
		return (Vector2(rows[k]) + Vector2(0.5, 0.5)) * TILE
	return Vector2(mcols / 2.0 * TILE, (int(rows[k]) + 0.5) * TILE)


## Which plant spot (0 = A / 1 = B) pos is in, or -1.
func site_at(pos: Vector2) -> int:
	for k in 2:
		if pos.distance_to(site_pos(k)) <= SITE_R * TILE:
			return k
	return -1


static func random_map() -> String:
	return map_names().pick_random()


## The maps players can choose (no 1 vs 1 arena, no hidden maps).
static func map_names() -> Array:
	if SUMMIT_LIVE:   # the person deleted all the old maps: only the new ones
		return live_maps()
	var keys: Array = MAPS.keys()
	keys.erase(OBO_MAP)
	for h in HIDDEN_MAPS:
		keys.erase(h)
	return keys
const HOLD_TIME := 2.0   # seconds to hold E (take flag) or Q (score)
const TEAM_COLORS := [Color(0.3, 0.6, 1.0), Color(1.0, 0.35, 0.35), Color(0.35, 0.9, 0.4), Color(1.0, 0.85, 0.25),
		Color(0.7, 0.45, 1.0), Color(1.0, 0.6, 0.2), Color(0.3, 0.95, 0.95), Color(1.0, 0.5, 0.8)]
const TEAM_NAMES := ["BLUE", "RED", "GREEN", "YELLOW", "PURPLE", "ORANGE", "CYAN", "PINK"]
# SWORDSMAN (MORE in the menu): 8 teams of 2, swords only, steal the flags
const SWD_TEAMS := 8
const SWD_TEAM_SIZE := 2
const SWD_WIN_SCORE := 10
const SWORD_DMG := 40
const SWORD_RANGE := 90.0
const SWORD_CD := 0.45
const POTION_HEAL := 50        # HP a healing potion gives back
const POTION_TIME := 20.0      # seconds before a taken potion comes back

# Maps (Lunar New Year removed by the person, 2026-12-30).
# This is the LEFT half: "#" = wall, "." = floor.
# The right half is a mirror copy, so the map is fair for both teams.
const MAPS := {
	# ONE BY ONE only (1 vs 1): a small Roman arena. Not in the random list or the MAP list.
	"Roman Arena": [
		"SSSSSSSSSSWWWWWWWWWWWWWW",
		"SSSSSSWWWW..............",
		"SSSSWW..................",
		"SSSW............B.......",
		"SSW...................T.",
		"SW...T......P...........",
		"SW...............R......",
		"W........B.........ZZ...",
		"W..................ZZ...",
		"W.......................",
		"W..LLLL.....P...........",
		"W..............LLL......",
		"W.......L...............",
		"W.......L...............",
		"W.......................",
		"W.......................",
		"W.......L...............",
		"W.......L...............",
		"W..............LLL......",
		"W..LLLL.....P...........",
		"W.......................",
		"W..................ZZ...",
		"W........B.........ZZ...",
		"SW...............R......",
		"SW...T......P...........",
		"SSW...................T.",
		"SSSW............B.......",
		"SSSSWW..................",
		"SSSSSSWWWW..............",
		"SSSSSSSSSSWWWWWWWWWWWWWW",
	],
	"Village": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"W.......................................",
		"W.......................................",
		"W..........K.....Y.....K.........K......",
		"W............HHHH...HHH...HHHH..........",
		"W............HHHH...HHH...HHHH....HHH...",
		"W............HHHH...HHH...HHHH....HHH...",
		"W.................................HHH...",
		"W.........K....Q.........C..............",
		"W............HHH....HHHH....HHH......R..",
		"W............HHH....HHHH....HHH.........",
		"W............HHH....HHHH....HHH.....K...",
		"W.......................................",
		"W........................Y..............",
		"WFFF...FFFF..K..........................",
		"W.........F......HHH.....HHH.....P......",
		"W.........F......HHH.....HHH............",
		"W.T.......F......HHH.....HHH........OOOO",
		"W.........F..............Y..........OOOO",
		"W.........F......R...................XX.",
		"W..................................N....",
		"W.......................................",
		"W.......................................",
		"W..................................N....",
		"W.........F......R...................XX.",
		"W.........F..............Y..........OOOO",
		"W.T.......F......HHH.....HHH........OOOO",
		"W.........F......HHH.....HHH............",
		"W.........F......HHH.....HHH.....P......",
		"WFFF...FFFF..K..........................",
		"W........................Y..............",
		"W.......................................",
		"W............HHH....HHHH....HHH.....K...",
		"W............HHH....HHHH....HHH.........",
		"W............HHH....HHHH....HHH......R..",
		"W.........K....Q.........C..............",
		"W.................................HHH...",
		"W............HHHH...HHH...HHHH....HHH...",
		"W............HHHH...HHH...HHHH....HHH...",
		"W............HHHH...HHH...HHHH..........",
		"W..........K.....Y.....K.........K......",
		"W.......................................",
		"W.......................................",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",

	],
	"Japan Town": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"W.......................................",
		"W.......................................",
		"W..........K......L.....................",
		"W............HHHH..HHH..HHHH...HHH..K...",
		"W............HHHH..HHH..HHHH...HHH......",
		"W............HHHH..HHH..HHHH...HHH......",
		"W.......................................",
		"W...........................L.........PP",
		"W............HHH....T.T..HHHH.HHH.....PP",
		"W............HHH.........HHHH.HHH.....PP",
		"W............HHH.........HHHH.HHH.....PP",
		"W............HHH..............HHH..K....",
		"W...................T.T.................",
		"WFFF...FFFF..L..........................",
		"W.........F.......................HHH...",
		"W.L.......F......HHHH....HHHH.....HHH...",
		"W.........F......HHHH....HHHH.....HHH...",
		"W.........F...K..HHHH..L.HHHH....L......",
		"W.........F..................K.......V..",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.........F..................K.......V..",
		"W.........F...K..HHHH..L.HHHH....L......",
		"W.........F......HHHH....HHHH.....HHH...",
		"W.L.......F......HHHH....HHHH.....HHH...",
		"W.........F.......................HHH...",
		"WFFF...FFFF..L..........................",
		"W...................T.T.................",
		"W............HHH..............HHH..K....",
		"W............HHH.........HHHH.HHH.....PP",
		"W............HHH.........HHHH.HHH.....PP",
		"W............HHH....T.T..HHHH.HHH.....PP",
		"W...........................L.........PP",
		"W.......................................",
		"W............HHHH..HHH..HHHH...HHH......",
		"W............HHHH..HHH..HHHH...HHH......",
		"W............HHHH..HHH..HHHH...HHH..K...",
		"W..........K......L.....................",
		"W.......................................",
		"W.......................................",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Floating Island City": [
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
		"O.......................................",
		"O.......................................",
		"O.......................................",
		"O...........OOOO.............OOOO.......",
		"O...........OOOO.BBB...BBBB..OOOO..OOO..",
		"O...........OOOO.BBB...BBBB..OOOO..OOO..",
		"O...........OOOO.BBB.........OOOO..OOO..",
		"O...........OOOO.............OOOO.......",
		"O...........OOOO........................",
		"O...........OOOO........BBB.......BB....",
		"O...........OOOO..BB....BBB.......BB....",
		"O...........OOOO..BB....BBB..OOOO.......",
		"O...........OOOO..BB.........OOOO.....FF",
		"OGGG...GGGG.OOOO..BB.........OOOO.....FF",
		"O.........G.OOOO.............OOOO.....FF",
		"O..K......G.OOOO.....BBB.....OOOO.......",
		"O.........G.OOOO.....BBB.....OOOO.......",
		"O.........G.OOOO.K.........K.OOOO...K...",
		"O.........G.............................",
		"O.......................................",
		"O.......................................",
		"O.......................................",
		"O.......................................",
		"O.........G.............................",
		"O.........G.OOOO.K.........K.OOOO...K...",
		"O.........G.OOOO.....BBB.....OOOO.......",
		"O..K......G.OOOO.....BBB.....OOOO.......",
		"O.........G.OOOO.............OOOO.....FF",
		"OGGG...GGGG.OOOO..BB.........OOOO.....FF",
		"O...........OOOO..BB.........OOOO.....FF",
		"O...........OOOO..BB....BBB..OOOO.......",
		"O...........OOOO..BB....BBB.......BB....",
		"O...........OOOO........BBB.......BB....",
		"O...........OOOO........................",
		"O...........OOOO.............OOOO.......",
		"O...........OOOO.BBB.........OOOO..OOO..",
		"O...........OOOO.BBB...BBBB..OOOO..OOO..",
		"O...........OOOO.BBB...BBBB..OOOO..OOO..",
		"O...........OOOO.............OOOO.......",
		"O.......................................",
		"O.......................................",
		"O.......................................",
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
	],
	"Paradise": [
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
		"O.......................................",
		"O.......................................",
		"O.........K.......K..........K..........",
		"O...........OOOOO....MMMMM......CCC.....",
		"O...........OOOOO....MMMMM..............",
		"O....CC.....OOOOO....MMMMM.....P...P....",
		"O...........OOOOO.......................",
		"O.......K...OOOOO...P...WWWW...P...P....",
		"O...................P...WWWW.........K..",
		"O......FF.......K.......WWWW.....OOOO...",
		"O......FF....A.............C.....OOOO...",
		"O................MMM.......C.....OOOO...",
		"O................MMM.....K.......OOOO...",
		"OGGG...GGGG......MMM....................",
		"O.........G..........P.....HH......A....",
		"O.........G....K.....P.....HH...........",
		"O.A.......G..........................FF.",
		"O.........G.......CC.....K...P.......FF.",
		"O.........G.............................",
		"O.......................................",
		"O.......................................",
		"O.......................................",
		"O.......................................",
		"O.........G.............................",
		"O.........G.......CC.....K...P.......FF.",
		"O.A.......G..........................FF.",
		"O.........G....K.....P.....HH...........",
		"O.........G..........P.....HH......A....",
		"OGGG...GGGG......MMM....................",
		"O................MMM.....K.......OOOO...",
		"O................MMM.......C.....OOOO...",
		"O......FF....A.............C.....OOOO...",
		"O......FF.......K.......WWWW.....OOOO...",
		"O...................P...WWWW.........K..",
		"O.......K...OOOOO...P...WWWW...P...P....",
		"O...........OOOOO.......................",
		"O....CC.....OOOOO....MMMMM.....P...P....",
		"O...........OOOOO....MMMMM..............",
		"O...........OOOOO....MMMMM......CCC.....",
		"O.........K.......K..........K..........",
		"O.......................................",
		"O.......................................",
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
	],
	"Crystal Cave": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.............CC.....S.....C.....RR.....",
		"W................M.........C.....RR.....",
		"W....................................LLL",
		"W.......................RRR..........LLL",
		"W.................LLLLL.RRR.............",
		"W............RR...LLLLL......RR....S....",
		"W............RR...LLLLL......RR.........",
		"W............RR..............RR...CC....",
		"W............................RR...CC....",
		"W...................S.....S.............",
		"WFFF...FFFF.............................",
		"W.........F.....RRR....M......LLL.......",
		"W.M.......F.....RRR...........LLL.....CC",
		"W.........F.............C.............CC",
		"W.........F..S......................S...",
		"W.........F.....................M.......",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.........F.....................M.......",
		"W.........F..S......................S...",
		"W.........F.............C.............CC",
		"W.M.......F.....RRR...........LLL.....CC",
		"W.........F.....RRR....M......LLL.......",
		"WFFF...FFFF.............................",
		"W...................S.....S.............",
		"W............................RR...CC....",
		"W............RR..............RR...CC....",
		"W............RR...LLLLL......RR.........",
		"W............RR...LLLLL......RR....S....",
		"W.................LLLLL.RRR.............",
		"W.......................RRR..........LLL",
		"W....................................LLL",
		"W................M.........C.....RR.....",
		"W.............CC.....S.....C.....RR.....",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Underground Station": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"W.......................................",
		"W.......................................",
		"W...............BBB.........BBB.........",
		"W.......................................",
		"W.......................................",
		"W............TTTTTTTTTT..TTTTTTTTTT.....",
		"W............TTTTTTTTTT..TTTTTTTTTT.....",
		"W.......................................",
		"W.............P....P....P....P....P.KK..",
		"W...................................KK..",
		"W.......................................",
		"W................TTTTTTTT..TTTTTTTT.....",
		"W................TTTTTTTT..TTTTTTTT.....",
		"WGGG...GGGG.............................",
		"W.........G...........................KK",
		"W..KK.....G...P.....P.....P.....P.....KK",
		"W.........G...........................KK",
		"W.........G..SSS........................",
		"W.........G.............................",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.........G.............................",
		"W.........G..SSS........................",
		"W.........G...........................KK",
		"W..KK.....G...P.....P.....P.....P.....KK",
		"W.........G...........................KK",
		"WGGG...GGGG.............................",
		"W................TTTTTTTT..TTTTTTTT.....",
		"W................TTTTTTTT..TTTTTTTT.....",
		"W.......................................",
		"W...................................KK..",
		"W.............P....P....P....P....P.KK..",
		"W.......................................",
		"W............TTTTTTTTTT..TTTTTTTTTT.....",
		"W............TTTTTTTTTT..TTTTTTTTTT.....",
		"W.......................................",
		"W.......................................",
		"W...............BBB.........BBB.........",
		"W.......................................",
		"W.......................................",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Industrial Port": [
		"WAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"W.......................................",
		"W.......................................",
		"W................................X......",
		"W...................R..............R....",
		"W.............CCCCCC....CCCCCC..........",
		"W.............CCCCCC....CCCCCC..........",
		"W.......................................",
		"W...................................XX..",
		"W.....................CC................",
		"W...............CC....CC...CCCCCC.......",
		"W...............CC....CC...CCCCCC.....CC",
		"W...............CC....CC..............CC",
		"W...............CC....CC............X...",
		"WHHH...HHHH.....CC....CC......CC........",
		"W.........H...................CC........",
		"W..X......H...................CC........",
		"W.........H..XX.....R.........CC...R....",
		"W.........H...................CC........",
		"W.........H.............................",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.......................................",
		"W.........H.............................",
		"W.........H...................CC........",
		"W.........H..XX.....R.........CC...R....",
		"W..X......H...................CC........",
		"W.........H...................CC........",
		"WHHH...HHHH.....CC....CC......CC........",
		"W...............CC....CC............X...",
		"W...............CC....CC..............CC",
		"W...............CC....CC...CCCCCC.....CC",
		"W...............CC....CC...CCCCCC.......",
		"W.....................CC................",
		"W...................................XX..",
		"W.......................................",
		"W.............CCCCCC....CCCCCC..........",
		"W.............CCCCCC....CCCCCC..........",
		"W...................R..............R....",
		"W................................X......",
		"W.......................................",
		"W.......................................",
		"WAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
	],
	"Grand Bridge": [
		"ERRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR",
		"E.......................................",
		"E.......................................",
		"E................CC.....................",
		"E............BB...........PPP.....KKKK..",
		"E............BB...........PPP.....KKKK..",
		"E.........................PPP...........",
		"E..................KKKK..............CC.",
		"E..................KKKK.................",
		"E............BB................KKKK.....",
		"E............BB..JJJJ..........KKKK.....",
		"E......................CC...............",
		"E...................CC..........JJJCC...",
		"E.........................PPP...........",
		"EFFF...FFFF...............PPP...........",
		"E.........F...............PPP.CC........",
		"E.........F...........KKKK..............",
		"E.........F...........KKKK..........UUUU",
		"E.........F.....CC..........CC......UUUU",
		"E.........F.............................",
		"E.......................................",
		"E.......................................",
		"E.......................................",
		"E.......................................",
		"E.........F.............................",
		"E.........F.....CC..........CC......UUUU",
		"E.........F...........KKKK..........UUUU",
		"E.........F...........KKKK..............",
		"E.........F...............PPP.CC........",
		"EFFF...FFFF...............PPP...........",
		"E.........................PPP...........",
		"E...................CC..........JJJCC...",
		"E......................CC...............",
		"E............BB..JJJJ..........KKKK.....",
		"E............BB................KKKK.....",
		"E..................KKKK.................",
		"E..................KKKK..............CC.",
		"E.........................PPP...........",
		"E............BB...........PPP.....KKKK..",
		"E............BB...........PPP.....KKKK..",
		"E................CC.....................",
		"E.......................................",
		"E.......................................",
		"ERRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR",
	],
	"Cable Car Islands": [
		"WWWWWWWWWWWWWWWWWWWWWWWW~~~~~~~~~~~~~~~~",
		"W.......................~~~~~~~~~~~~~~~~",
		"W...........HHH.....LL~~~~~~~~~~~~~~~~~~",
		"W........T..HHH.....LL.~~~~~~~~~~~~~~~~~",
		"W...HHHH....HHH.T.......~~~~~~~~~~~~~~~~",
		"W...HHHH................~~~~~~~~~~~~~~~~",
		"W...HHHH..........SSSSSS~~~~~~~~~~~~~~~~",
		"W.......................~~~~~~~~~~~~~~~~",
		"W..........KK...........~~~~~~~~~~~~~~~~",
		"W.T........KK...........~~~~~~~~~~~~~~~~",
		"W.......T...............~~~~~~~~~~~~~~~~",
		"W.................SSSSSS~~~~~~~~~~~~~~~~",
		"W.T............T........~~~~~~~~~~~~~~~~",
		"W.......................~~~~~~~~~~~~~~~~",
		"WFFF...FFFF.........KK.~~~~~~~~~~~~~~~~~",
		"W.........F...........~~~~~~~~~~~~~~~~~~",
		"W.........F..HHH.......~~~~~~~~~~~~~~~~~",
		"W.........F..HHH...T....~~~~~~~~~~~~~~~~",
		"W.........F..HHH........~~~~~~~~~~~~~~~~",
		"W.....KK..F.............~~~~~~~~~~~~~~~~",
		"W................T.....~~~~~~~~~~~~~~~~~",
		"W...........T..........~~~~~~~~~~~~~~~~~",
		"W...........T..........~~~~~~~~~~~~~~~~~",
		"W................T.....~~~~~~~~~~~~~~~~~",
		"W.....KK..F.............~~~~~~~~~~~~~~~~",
		"W.........F..HHH........~~~~~~~~~~~~~~~~",
		"W.........F..HHH...T....~~~~~~~~~~~~~~~~",
		"W.........F..HHH.......~~~~~~~~~~~~~~~~~",
		"W.........F...........~~~~~~~~~~~~~~~~~~",
		"WFFF...FFFF.........KK.~~~~~~~~~~~~~~~~~",
		"W.......................~~~~~~~~~~~~~~~~",
		"W.T............T........~~~~~~~~~~~~~~~~",
		"W.................SSSSSS~~~~~~~~~~~~~~~~",
		"W.......T...............~~~~~~~~~~~~~~~~",
		"W.T........KK...........~~~~~~~~~~~~~~~~",
		"W..........KK...........~~~~~~~~~~~~~~~~",
		"W.......................~~~~~~~~~~~~~~~~",
		"W...HHHH..........SSSSSS~~~~~~~~~~~~~~~~",
		"W...HHHH................~~~~~~~~~~~~~~~~",
		"W...HHHH....HHH.T.......~~~~~~~~~~~~~~~~",
		"W........T..HHH.....LL.~~~~~~~~~~~~~~~~~",
		"W...........HHH.....LL~~~~~~~~~~~~~~~~~~",
		"W.......................~~~~~~~~~~~~~~~~",
		"WWWWWWWWWWWWWWWWWWWWWWWW~~~~~~~~~~~~~~~~",
	],
	"Jungle": [
		"################################",
		"#...............................",
		"#...............................",
		"#.......#.##...#.........#.#....",
		"#.#.....#.##...#.#.###.......##.",
		"#.#..........#..........###..##.",
		"#.........##.#.##.....#.........",
		"#.......#......##.###.#......##.",
		"#.......................#.##.##.",
		"#.............##.##.............",
		"####...####...##.##.##.##....#..",
		"#.........#............##.#.....",
		"#.........#..#...##.............",
		"#.........#..#...##...##....#...",
		"#.........#...........##.##.#...",
		"#.........#..............##.....",
		"#...............................",
		"#...............................",
		"#...............................",
		"#...............................",
		"#.........#..............##.....",
		"#.........#...........##.##.#...",
		"#.........#..#...##...##....#...",
		"#.........#..#...##.............",
		"#.........#............##.#.....",
		"####...####...##.##.##.##....#..",
		"#.............##.##.............",
		"#.......................#.##.##.",
		"#.......#......##.###.#......##.",
		"#.........##.#.##.....#.........",
		"#.#..........#..........###..##.",
		"#.#.....#.##...#.#.###.......##.",
		"#.......#.##...#.........#.#....",
		"#...............................",
		"#...............................",
		"################################",
	],
	# SUMMIT PEAK (person, 2026-12-30): original 2-site mountain map, layout from mapgen/summit.py
	# 5 more maps (person, 2026-12-30: "create for me more 5 map"): mapgen/maps5.py
	"Neon Harbor": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~.........RR..............RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR............XX.....................RR.........HH...RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR...................................RR...XX....HH...RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......................~~~~..............XX.........RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......................~~~~....SS...................RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......................~~~~....SS...................RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRR~~~~.........RR..............RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRR.............RR...........S..RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRR.............RR......XX...S..RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRR~~~~.........RR..SS..XX......RRRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRR~~~~....RRRRRRR..............RRRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRR....RRRRRRR..............RRRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRR..............RRRRRRRRRRRRRR....RRRRRR..........W",
		"W................RRRRRRRRRRRRRR............P.RRRRRRRRRR........................W",
		"W................RRRRRRRRRRRRRR..............RRRRRRRRRR........................W",
		"W.................................HH.........RRRRRRRRRR........................W",
		"W.................................HH...........................................W",
		"W.............XX............................................XX.................W",
		"W.............XX............................................XX.................W",
		"W.......................................HH.....................................W",
		"W.......................................HH...RRRRRRRRRR........................W",
		"W................RRRRRRRRRRRRRR.....P........RRRRRRRRRR........................W",
		"W................RRRRRRRRRRRRRR..............RRRRRRRRRR........................W",
		"WRRRRRRRR........RRRRRRRRRRRRRR..............RRRRRRRRRRRRRRRR....RRRR..........W",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRR..................RRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRR.........XXX......RRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRRR...XX....XXX......RRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRR~~~~...XX.........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRR~~~~...XX........XX...............RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRR~~~~.............XX...........RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR...................~~~~.......XX.................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR..............................XX.........RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR..............................XX.........RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.........................SS...........XX.RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR..........XX.......~~~~..SS...........XX.RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~..................RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Sky Temple": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..............RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR..............P..................................SS...RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR..............P..................SS........XX....SS...RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR...........................................XX.........RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR......................................................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.............................P........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.............................P........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRR......HH......RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR......HH....X.RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR..P.........X.RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR..P...........RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR..............RRRRRRRRRRRRRRW",
		"WRRRRRRRR.......RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRRRRRRRRRRR....RRRRRRRRRRRRRRRW",
		"WRRRRRRRR.......RRRRRRR~~~~~..............~~~~~RRRRRRRRRRRRR....RRRRRRRRRRRRRRRW",
		"WRRRRRRRR.......RRRRRRR~~~~~..............~~~~~RRRRRRRRRRRRR....RRRRR..........W",
		"W...............RRRRRRR~~~~~..............~~~~~RRRRRRRRRRRR....................W",
		"W...............RRRRRRR~~~~~...HH....HH...~~~~~RRRRRRRRRRRR....................W",
		"W......................~~~~~...HH....HH...~~~~~................................W",
		"W.................................HH...........................................W",
		"W...........SS....................HH................XX.........................W",
		"W...........SS....................HH................XX.........................W",
		"W.................................HH...........................................W",
		"W......................~~~~~...HH....HH...~~~~~................................W",
		"W...............RRRRRRR~~~~~...HH....HH...~~~~~RRRRRRRRRRRR....................W",
		"W...............RRRRRRR~~~~~..............~~~~~RRRRRRRRRRRR....................W",
		"WRRRRRRRR.......RRRRRRR~~~~~..............~~~~~RRRRRRRRRRRRR....RRRRR..........W",
		"WRRRRRRRR.......RRRRRRR~~~~~..............~~~~~RRRRRRRRRRRRR....RRRRRRRRRRRRRRRW",
		"WRRRRRRRR.......RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRRRRRRRRRRR....RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR..............RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR..P...........RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR..P.........X.RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRR~~~~~~~~~~....~~~~~~~~~~RRRR......HH....X.RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRR......HH......RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.............................P........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.............................P........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR......................................................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR...........................................XX.........RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR..............P..................SS........XX....SS...RRRRRRRRRRRRRRW",
		"WRRRRRRRRRR..............P..................................SS...RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..............RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Cyber Lab": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...................RRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...................RRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR.......XX.............HH...HH..HH..RRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR......................HH...HH..HH..RRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR......................HH...HH..HH..RRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR........................................RRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRR.....................RRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRR...XX......XX......RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRR...........XX......RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRR...................RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRRRRRR...RRRRRRR...RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRRRRRR...RRRRRRR...RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRRRRRRRRRRRRRR...RRRRRRR...RRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRR......RRRRRRRRRRRRRRRRRRRRRRRRR...RRRRRRR...RRRRRRRRRRRRRRRR..........W",
		"W..............RRRRRRRRRRRR.........RRRR...RRRRRRR...RRRRRRRRRRRRRRRR..........W",
		"W..............RRRRRRRRRRRR..P......RRRR...RRRRR.........RRRRRRRRRRRR..........W",
		"W..............RRRRRRRRRRRR.........RRRR...RRRRR...............................W",
		"W..........S..................XX....................XX.........................W",
		"W..........S..................XX....................XX..........XX.............W",
		"W.............................XX................................XX.............W",
		"W..............RRRRRRRRRRRR.........RRRRRRRRRRRR...............................W",
		"W..............RRRRRRRRRRRR......P..RRRRRRRRRRRR...............................W",
		"W..............RRRRRRRRRRRR......P..RRRRRRRRRRRRRRRRRRRRRRRR....RRRRR..........W",
		"W..............RRRRRRRRRRRR.........RRRRRRRRRRRRRRRRRRRRRRRR....RRRRR..........W",
		"WRRRRRRRR......RRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRRRRRRRRRRR....RRRRR..........W",
		"WRRRRRRRR.........RRRRRRRRRRRR...RRRRRRRRRRRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRR...RRRRR...........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRR...RRRRR...........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRR...RRRRR...........HHH.............RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRR...RRRRR....XX.....HHH........XX...RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRR...RRRRR....XX................XX...RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR...RRRRRRRRRRRR...RR..............................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR........................................XX........RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR.........XX.............................XX........RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRR.........XX.......................................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..S.....HHH................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..S.....HHH................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...........................RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Autumn Shrine": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR................RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR................................RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.........P.....RRRRR...................HH.....HH....RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR...............RRRRR...................HH.....HH....RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.................................RRR................RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.................................RRR................RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR....................................................RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR............P..............................XX....S..RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRRRRRRRRRRRRRRRR.....P....XX....S..RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..P.............RRRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR................RRRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRR....................RRRRRRRRRRRRRR....RRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRR.P................P.RRRRRRRRRRRRRR....RRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRR..........S.........RRRRRRRRRRR....................W",
		"W.................RRRRRRRRRR...~~~~~~.S.........RRRRRRRRRRR....................W",
		"W..............................~~~~~~.S.........RRRRRRRRRRR....................W",
		"W..............................~~~~~~.S........................................W",
		"W..............................~~~~~~.S........................................W",
		"W.............SS...............~~~~~~..........................XX..............W",
		"W.............SS.......................~~~~~~..................XX..............W",
		"W.................................SS...~~~~~~..................................W",
		"W......................................~~~~~~...RRRRRRRRRRR....................W",
		"W......................................~~~~~~...RRRRRRRRRRR....................W",
		"W.................RRRRRRRRRR...........~~~~~~...RRRRRRRRRRR....................W",
		"WRRRRRRRR.........RRRRRRRRRR....................RRRRRRRRRRR....................W",
		"WRRRRRRRR.........RRRRRRRRRR.P................P.RRRRRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRR....................RRRRRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRRRRR....................RRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRRRRR.................P..RRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRR...HH............P..RRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRR...HH......XX.......RRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR...............P..............XX.......RRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.................................................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.................................................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR..................................SS.............RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....................S............SS.............RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRR...............S....PP...........RRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRR..P.................PP...........RRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR....................RRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Red Canyon": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRR.....................RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRR......P..............RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRR......P..............RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRR................S....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR..........................S....RRRR................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.............RRRRRRRR..........RRRR..........HH....RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.............RRRRRRRR.................XX.....HH....RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.............RRRRRRRRRRRRRRRR.........XX...........RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRR......................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRR......................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR.............SS.RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR.......XX....SS.....RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRR..P....XX...........RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRR..P.................RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRR....................RRRR..........W",
		"W................RRRRRRRRRRRRR.......RRRRRRRRRRRRR...RRRRRRRRRR................W",
		"W................RRRRRRRRRRRRR.......RRRRRRRRRRRRR...RRRRRRRRRR................W",
		"W................RRRRRRRRRRRRR.......RRRRRRRRRRRRR...RRRRRRRRRR................W",
		"W.......................................HHHH...................................W",
		"W...........XX............HHHH..........HHHH...........HHHH....................W",
		"W...........XX............HHHH..........HHHH...........HHHH....................W",
		"W.........................HHHH.........................HHHH....................W",
		"W................RRRRRRRRRRRRR.......RRRRRRR...RRRRRRRRRRRRRRRR................W",
		"W................RRRRRRRRRRRRR.......RRRRRRR...RRRRRRRRRRRRRRRR................W",
		"W................RRRRRRRRRRRRR.......RRRRRRR...RRRRRRRRRRRRRRRR................W",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRR....RR..........W",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRR..........................RRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRR..........................RRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRR..........................RRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRR...HH...........XX....RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRR...HH...........XX....RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRR....................................................RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRR....................................................RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRR.........P.............................XXX..........RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRR..............SS.......................XXX.......S..RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRR.........SS.................................S..RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRR...............................P...............RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRR.................PP............P.......SS......RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRR.......................................SS......RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRR...............................................RRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	# MOLTEN FORGE (person: "a new map with different way and different design"): mapgen/forge.py
	"Molten Forge": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~~~~~RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~~~~~RRRRRRRR..............RRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR..........AA.....~~~~~~~~.......R.........AA...RRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR....................................XX.........RRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR....................................XX.........RRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR...............................................RRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRR~~~~~~~~...XX..R..............RRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRR~~~~~~~~...XX..R...........XX......RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRR~~~~~~~~RRRRRRRR......HH...XX......RRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRR~~~~~~~~RRRRRRRR..A...HH...........RRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRR..A................RRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRR........................RRRRRRRRRRRRRRRW",
		"WRRRRRRRR..A.....RRRRRRRRRRRRRRRRRRRRRRR........RRRRRRRRRRR.....RRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRR..RRRRRRRRRRRRRRRRR.....RRRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRR..............RRRRRRRRRRRRRRRRRR.........RRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRR.A............RRRRRRRRRRRRRRRRRR...................W",
		"W................RRRRRRRRRRR..............RRRRRRRRRRRRRRRRRR.A.................W",
		"W................RRRRRRRRRRR...~~~~~~~~...RRRRRRRRRRRRRRRRRR...................W",
		"W..............................~~~~~~~~...RRRRRRRRRRR..........................W",
		"W..............................~~~~~~~~........................................W",
		"W.............XX...............~~~~~~~~.........................XX.............W",
		"W.............XX...............~~~~~~~~.......XX................XX.............W",
		"W..............................~~~~~~~~.......XX...............................W",
		"W..............................~~~~~~~~...RRRRRRR...RRRRRRRR...................W",
		"W................RRRRRRRRRRR...~~~~~~~~...RRRRRRR...RRRRRRRR...................W",
		"W................RRRRRRRRRRR..............RRRRRRR...RRRRRRRR...................W",
		"WRRRRRRRR........RRRRRRRRRRR............A.RRRRRRR...RRRRRRRR...................W",
		"WRRRRRRRR........RRRRRRRRRRR..............RRRRRRR...RRRRRRRR.........RRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...RRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR..A.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..................RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR.........AA.......RRRRRRRRRRRRRRW",
		"WRRRRRRRR........RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...XX.........RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...XX.........RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..............RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..............RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR......HH......RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.....RRRRRRRRRRRRRRRRRRRRRRRRRRRRRR......HH......RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.......................X.........................RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.......................X......................XX.RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRR.............AA..................RR..AA.......XX.RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR..............RRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW"
,
	],
	"Summit Peak": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~~~~~~~~~~~RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR~~~~~~~~~~~~~~..P...RR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR............P......~~~~~~~~~~~~~~......RR..........XX...RRRRRRRRRRRW",
		"WRRRRRRRRRRR............................................XX..........RRRRRRRRRRRW",
		"WRRRRRRRRRRR............................................XX..........RRRRRRRRRRRW",
		"WRRRRRRRRRRR.......................................RR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR.........P.........~~~~~~~~~~~~~~......RR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRR~~~~~~~~~~~~~~...SS.RR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRR~~~~~~~~~~~~~~RRRRRRRR..S.........XX.RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRR~~~~~~~~~~~~~~RRRRRRRR..S...SS....XX.RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRRRRRRRRR..............................RRRRRRRRRRRW",
		"WRRRRRRRR........PRRRRRRRRRRRRRRRRRRRR..............................RRRRRRRRRRRW",
		"WRRRRRRRR....P....RRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRR...............RRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR.........RRRRRRRRR................RRRRRRRRRRRRRRRRRR....RRRR..........W",
		"W.................RRRRRRRRR................RRRRRRRRRRRRRRRRRR....RRRR..........W",
		"W.................RRRRRRRRR...HH......HH...RRRRR..........P....................W",
		"W.............................HH......HH...RRRRR...............................W",
		"W..........................................RRRRR...............................W",
		"W..............XX.................HH.......RRRRR..............XXX..............W",
		"W..............XX.................HH..............RRRRRRR.....XXX..............W",
		"W.................................................RRRRRRR......................W",
		"W.............................HH......HH..........RRRRRRR......................W",
		"W.................RRRRRRRRR...HH......HH.....SS...RRRRRRR.P....................W",
		"W.................RRRRRRRRR................RRRRRRRRRRRRRRRRRR....RRRR..........W",
		"WRRRRRRRR.........RRRRRRRRR................RRRRRRRRRRRRRRRRRR....RRRR..........W",
		"WRRRRRRRR.........RRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRRRRRRRRRR....RRRRRRRRRRRRRRW",
		"WRRRRRRRR....P....RRRRRRRRRRRRRRRRRRRR...RRRRRRRRRRRR...............RRRRRRRRRRRW",
		"WRRRRRRRR........PRRRRRRRRRRRRRRRRRRRR.....................SS.......RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRRRRRRRRR..............................RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR...XX.......XX.RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRR.....................RRRRRRR...XX.......XX.RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRR.....................RRRRRRR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRR..........SS.........RRRRRRR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR......RRRRRRR......RRRRRRRRRRRR........RR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRR................RRRRRRRRRRRRRRR............S............RRRRRRRRRRRW",
		"WRRRRRRRRRRR................RRRRRRRRRRRRRRR............S............RRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRR..........RRRRRRRRRRRRRRR........RR..........XX...RRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRR..SS......RRRRRRRRRRRRRRR....P...RR...............RRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW"
,
	],
	"Sandstone Outpost": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHW",
		"WHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH............SS....................WW.................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH............SS....................WW..........XX.....HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.........................................XX..........HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.......................XX................XX..........HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.......................XX.........WW.......XX........HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH...........................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH...........................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH.......................XX..HHHHHHHHHHHHW",
		"WHHHHHHHHH.........HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH..SS.......XX..HHHHHHHHHHHHW",
		"WHHHHHHHHH.........HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHHHHHHHHHHHW",
		"WHHHHHHHHH...P.....HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHHHHHHHHHHHW",
		"W..................HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHH.........W",
		"W..................HHHHHHHHHHHH...............HHHHHHHHHHHHHHHH.....HHH.........W",
		"W..................HHHHHHHHHHHH..P.........P..HHHHHHHHHHHHHHHH.....HHH.........W",
		"W..................HHHHHHHHHHHH...............HHHHHHHHHHHHH....................W",
		"W.............................................HHHHHHHHHHHHH....................W",
		"W....................................XXX.......................................W",
		"W..............SS....................XXX.......................XXX.............W",
		"W..............SS....................XXX.......................XXX.............W",
		"W....................................XXX.......................................W",
		"W.............................................HHHHHHHHHHHHH....................W",
		"W..................HHHHHHHHHHHH...............HHHHHHHHHHHHH....................W",
		"W..................HHHHHHHHHHHH..P.........P..HHHHHHHHHHHHHHHH.....HHH.........W",
		"W..................HHHHHHHHHHHH...............HHHHHHHHHHHHHHHH.....HHH.........W",
		"W..................HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHH.........W",
		"WHHHHHHHHH...P.....HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHHHHHHHHHHHW",
		"WHHHHHHHHH.........HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...XX..........HHHHHHHHHHHHW",
		"WHHHHHHHHH.........HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...XX......XX..HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH.......................XX..HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH...........................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH...........................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....HHHHHHHHHHHHHHHHHHHHH.....HHHHHHH...............HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.......................XX.........WW.......XX........HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.......................XX.........WW....SS...........HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH.....................................................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH............SS................................XX.....HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHH............SS....................WW.................HHHHHHHHHHHHW",
		"WHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHW",
		"WHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
}

## FLAG PLANT mode: each map gets its own ROUND layout (full width, attackers left, defenders right,
## A long / mid / B long, choke doors, sites near the defenders), made from the map's own pieces by
## /mnt/project-files/game/mapgen/roundmaps.py. Steal Flag keeps the normal MAPS layouts.
const ROUND_MAPS := {
	"Village": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWW",
		"WHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWW",
		"WWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHW",
		"WWWWHHHHWWWWH.....................................FF.................HHHWWWWHHHW",
		"WWWWHHHHWWWWH.............CR......................FF...RC.CR..Y......HHHWWWWHHHW",
		"WHHHWWWWHHHHW..........CR.RC...........................CR.....Y........WHHHHWWWW",
		"WHHHWWWWHHHHW..........RC......RC......................................WHHHHWWWW",
		"WHHHWWWWHHHHW..................CR.................FF............YYY....WHHHHWWWW",
		"WWWWHHHHWWWWH.....................................FF.................HHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWWWW.........................HHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWWWW.........................HHHWWWWHHHW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHHHH..............Y..........WWWHHHHWWWW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHHHH.....HHHWW...............WWWHHHHWWWW",
		"WHHHWWWWHH.....Y...HWWWWHHHHWWWWHHHHWWWWHHHH.....HHHWW...............WWWHHHHWWWW",
		"W..................WHHHHWWWWHHHHWWWWHHHHWWWW.....WWWHHHHWWWWHHH.....HH.........W",
		"W..................WHHHHWWWWHHHHWWWWHHHHWWWW.....WWWHHHHWWWWHHH.....HH.........W",
		"W..................WHHHHWWWWHHHHW................WWWHHHHWWWWHHH.....HH.........W",
		"W..................HWWWWHHHHWWWWH.T............WHHHHWWWWHH......RC.............W",
		"W..................HWWWWHHHHWWWWH.........T.K..WHHHHWWWWHH.....................W",
		"W..............................................................................W",
		"W...................................HHHHWWWW...................................W",
		"W.................................K.HHHHWWWW.K.................................W",
		"W...................................HHHHWWWW...................................W",
		"W..............................................WHHHHWWWWHH.........CR..........W",
		"W..........K.......HWWWWHHHHWWWWH.....CR.......WHHHHWWWWHH.....................W",
		"W..................HWWWWHHHHWWWWH.....RC.......WHHHHWWWWHHHHWWW.....WW.........W",
		"W..................WHHHHWWWWHHHHW................WWWHHHHWWWWHHH.....HH.........W",
		"W..................WHHHHWWWWHHHHWWWWHHHHWWWW.....WWWHHHHWWWWHHH.....HH.........W",
		"WWWWHHHHWW.........WHHHHWWWWHHHHWWWWHHHHWWWW.....WWWHH...............HHHWWWWHHHW",
		"WHHHWWWWHH.......T.HWWWWHHHHWWWWHHHHWWWWHHHH.....HHHWW...............WWWHHHHWWWW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHHHH.....HHHWW...............WWWHHHHWWWW",
		"WHHHWWWWHHHHW.....HHWWWWHHHHWWWWHHHHWWWWHHHH.....HHHWW.CR.......RCR..WWWHHHHWWWW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWWWW...........RC............HHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWWWW.......................C.HHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWWWW...........R...........R...HWWWWHHHW",
		"WHHHWWWWHHHHW......................................FF..C...............WHHHHWWWW",
		"WHHHWWWWHHHHW............R.............................................WHHHHWWWW",
		"WHHHWWWWHHHHW............C.........CR................................WWWHHHHWWWW",
		"WWWWHHHHWWWWH..............YY......................FF..RC....YY......HHHWWWWHHHW",
		"WWWWHHHHWWWWH......................................FF................HHHWWWWHHHW",
		"WWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHW",
		"WHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Japan Town": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWW",
		"WHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWW",
		"WWWWHHHHWWWWH....................................FF................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH....................................FF................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH......LL...............V............FF..........VV....WHHHHWWWWHHHW",
		"WHHHWWWWHHHHW......LL...............V..............................HWWWWHHHHWWWW",
		"WHHHWWWWHHHHW......................................................HWWWWHHHHWWWW",
		"WHHHWWWWHHHHW..............................VV......................HWWWWHHHHWWWW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWW.........................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWW.........................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWW.....HWWWW...............WHHHHWWWWHHHW",
		"WHHHWWWWHH....K....HWWWWHHHHWWWWHHHHWWWWHH.....WHHHH...VVV.V.......HWWWWHHHHWWWW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHH.....WHHHH...........VVV.HWWWWHHHHWWWW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHH.....WHHHH.LL.VV.........HWWWWHHHHWWWW",
		"W..................WHHHHWWWWHHHHWWWWHHHHWW.....HWWWW.LL.VV.........WHH.........W",
		"W.........L.....K..WHHHHWWWWHHH................HWWWW...............WHH.........W",
		"W..................WHHHHWWWWHHH..............HHHWWWWHHHHWWWWHH.....WHH.........W",
		"W..................HWWWWHHHHWWW...........K..WWWHHHHWWWWHHH....................W",
		"W..................HWWWWHHHHWWW..............WWWHHHHWWWWHHH....................W",
		"W.....................................K...VV...................................W",
		"W..................................VV.....VV...................................W",
		"W..................................VV..............................VV..........W",
		"W......................................K.K.....................................W",
		"W............................................WWWHHHHWWWWHHH...VV...............W",
		"W..................HWWWWHHHHWWW..............WWWHHHHWWWWHHH....................W",
		"W..................HWWWWHHHHWWW................WHHHHWWWWHHHHWW.....HWW.........W",
		"W..................WHHHHWWWWHHHHWWWWHHHHWW.....HWWWWHHHHWWWWHH.....WHH.........W",
		"W..................WHHHHWWWWHHHHWWWWHHHHWW.....HWWWWHHHHWWWWHH.....WHH.........W",
		"WWWWHHHHWW.........WHHHHWWWWHHHHWWWWHHHHWW.....HWWWW...............WHHHHWWWWHHHW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHH.....WHHHH.......LLL.....HWWWWHHHHWWWW",
		"WHHHWWWWHH.........HWWWWHHHHWWWWHHHHWWWWHH.....WHHHH...............HWWWWHHHHWWWW",
		"WHHHWWWWHHHHW.....HHWWWWHHHHWWWWHHHHWWWWHH.....WHHHH...............HWWWWHHHHWWWW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWW.........................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWW............VV.......VVV.WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH.....WWHHHHWWWWHHHHWWWWHHHHWW.........................WHHHHWWWWHHHW",
		"WHHHWWWWHHHHW....................................FF............VV..HWWWWHHHHWWWW",
		"WHHHWWWWHHHHW......................VV............FF................HWWWWHHHHWWWW",
		"WHHHWWWWHHHHW......................VV..L....V.................V....HWWWWHHHHWWWW",
		"WWWWHHHHWWWWH..........................L....V......................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH...................WWW..............FF................WHHHHWWWWHHHW",
		"WWWWHHHHWWWWH...................WWW..............FF................WHHHHWWWWHHHW",
		"WHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWWHHHHWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Floating Island City": [
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
		"OBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOO",
		"OBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOO",
		"OOOOBBBBOOOOBBBB...............................GG...............OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBB............................................FF..OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBB............FF....FF...F....................FF..OOOOBBBBOOOOBBBO",
		"OBBBOOOOBBBBOOOO..................FF...F.......GG......................OBBBBOOOO",
		"OBBBOOOOBBBBOOOO...............................GG..FFF.....FFF.........OBBBBOOOO",
		"OBBBOOOOBBBBOOOO.....OOOBBBBOOOOBBBBOOOOBBBBOOOOBB.....................OBBBBOOOO",
		"OOOOBBBBOOOOBBBB.....BBBOOOOBBBBOOOOBB..........................OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBB.....BBBOOOOBBBBOOOOBB..........................OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBB.....BBBOOOOBBBBOOOOBB..........................OOOOBBBBOOOOBBBO",
		"OBBBOOOOBB...........OOOBBBBOOOOBBBBOO.....BOOOOBB...FF.........BBBBOOOOBBBBOOOO",
		"OBBBOOOOBB.........BOOOOBBBBOOOOBBBBOO.....BOOOOBB.........FFF..BBBBOOOOBBBBOOOO",
		"OBBBOOOOBB.........BOOOOBBBBOOOOBBBBOO.....BOOOOBB..............BBBBOOOOBBBBOOOO",
		"O..................OBBBBOOOOBBBBOOOOBB.....OBBBBOOOOBBBBOOO.....OOOOBB.........O",
		"O..................OBBBBOOOOBBBBOOOOBB.....OBBBBOOOOBBBBOOO.....OOOOBB.........O",
		"O...............F..OBBBBOOOOBBB..............BBBOOOOBBBBOOO.....OOOOBB.........O",
		"O..................BOOOOBBBBOOO..............OOOBBBBOO.........................O",
		"O..................BOOOOBBBBOOO....K.........OOOBBBBOO.........................O",
		"O.......................................................FF.....................O",
		"O......................................K..K....................................O",
		"O...............................K............................FF................O",
		"O......................................K.......................................O",
		"O.............F..F...........................OOOBBBBOO.........................O",
		"O..................BOOOOBBBBOOO.K............OOOBBBBOO.........................O",
		"O..................BOOOOBBBBOOO..............OOOBBBBOOOOBBB.....BBBBOO.........O",
		"O..................OBBBBOOOOBBB...............BBOOOOBBBBOOO.....OOOOBB.........O",
		"O..................OBBBBOOOOBBBBOOOOBBBBO.....BBOOOOBBBBOOO.....OOOOBB.........O",
		"OOOOBBBBOO.........OBBBBOOOOBBBBOOOOBBBBO.....BBOO..............OOOOBBBBOOOOBBBO",
		"OBBBOOOOBB.........BOOOOBBBBOOOOBBBBOOOOB.....OOBB.F.....FF.....BBBBOOOOBBBBOOOO",
		"OBBBOOOOBB...........OOOBBBBOOOOBBBBOOOOB.....OOBB.F.....FF.F...BBBBOOOOBBBBOOOO",
		"OBBBOOOOBBBBOOOO.....OOOBBBBOOOOBBBBOOOOB.......................BBBBOOOOBBBBOOOO",
		"OOOOBBBBOOOOBBBB.....BBBOOOOBBBBOOOOBBBBO.......................OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBB.....BBBOOOOBBBBOOOOBBBBO....................FF.OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBB..............................GG.............FF........BOOOOBBBO",
		"OBBBOOOOBBBBOOOO.............FF.FF.......FF............................OBBBBOOOO",
		"OBBBOOOOBBBBOOOO.......................................................OBBBBOOOO",
		"OBBBOOOOBBBBOOOO..............................GG..........FF....BBBBOOOOBBBBOOOO",
		"OOOOBBBBOOOOBBBB..............................GG................OOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBO",
		"OOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBO",
		"OBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOOBBBBOOOO",
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
	],
	"Paradise": [
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
		"OMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOO",
		"OMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOO",
		"OOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMO",
		"OOOOMMMMOOOOMM....................................GG................MMMMOOOOMMMO",
		"OOOOMMMMOOOOMM.........................CC.........GG................MMMMOOOOMMMO",
		"OMMMOOOOMMMMOO......................C..CC..C............C..............OMMMMOOOO",
		"OMMMOOOOMMMMOO......................C......C............C..............OMMMMOOOO",
		"OMMMOOOOMMMMOO.................................................CCC.....OMMMMOOOO",
		"OOOOMMMMOOOOMM.....OMMMMOOOOMMMMOOOOMMMMOOO.........................MMMMOOOOMMMO",
		"OOOOMMMMOOOOMM.....OMMMMOOOOMMMMOOOOMMMMOOO.............CC......CC..MMMMOOOOMMMO",
		"OOOOMMMMOOOOMM.....OMMMMOOOOMMMMOOOOMMMMOOO.....OOOOMM..CC......CC..MMMMOOOOMMMO",
		"OMMMOOOOMM.........MOOOOMMMMOOOOMMMMOOOOMMM.....MMMMOO..............OOOOMMMMOOOO",
		"OMMMOOOOMM........MMOOOOMMMMOOOOMMMMOOOOMMM.....MMMMOO..HHH.........OOOOMMMMOOOO",
		"OMMMOOOOMM........MMOOOOMMMMOOOOMMMMOOOOMMM.....MMMMOO........C.....OOOOMMMMOOOO",
		"O.................OOMMMMOOOOMMMMOOOOMMMMOOO.....OOOOMM...............M.........O",
		"O.........H...A...OOMMMMOOOOM...................OOOOMMMMOOOOMMMM.....M.........O",
		"O.................OOMMMMOOOOM.......K..P......MMOOOOMMMMOOOOMMMM.....M.........O",
		"O.................MMOOOOMMMMO....A.........CC.OOMMMMOOOOMMMMO..................O",
		"O.................MMOOOOMMMMO..............CC.OOMMMMOOOOMMMMO..................O",
		"O..............................................................................O",
		"O...............................OOOOMMMMOOO....................................O",
		"O...............................OOOOMMMMOOO..................CC.CC.............O",
		"O...............................OOOOMMMMOOO....................................O",
		"O.............................................OOMMMMOOOOMMMMO..................O",
		"O.................MMOOOOMMMMO.A.........P.....OOMMMMOOOOMMMMO..................O",
		"O............H....MMOOOOMMMMO.................OOMMMMOOOOMMMMOOOO.....O.........O",
		"O.................OOMMMMOOOOM...................OOOOMMMMOOOOMMMM.....M.........O",
		"O.................OOMMMMOOOOMMMMOOOOMMMMOOO.....OOOOMM...............M.........O",
		"OOOOMMMMOO........OOMMMMOOOOMMMMOOOOMMMMOOO.....OOOOMM..CCC.........MMMMOOOOMMMO",
		"OMMMOOOOMM........MMOOOOMMMMOOOOMMMMOOOOMMM.....MMMMOO..........CCC.OOOOMMMMOOOO",
		"OMMMOOOOMM.........MOOOOMMMMOOOOMMMMOOOOMMM.....MMMMOO..............OOOOMMMMOOOO",
		"OMMMOOOOMMMMOO.....MOOOOMMMMOOOOMMMMOOOOMMM.....MMMMOO...CC.........OOOOMMMMOOOO",
		"OOOOMMMMOOOOMM.....OMMMMOOOOMMMMOOOOMMMMOOO..............CC.........MMMMOOOOMMMO",
		"OOOOMMMMOOOOMM.....OMMMMOOOOMMMMOOOOMMMMOOO.........................MMMMOOOOMMMO",
		"OOOOMMMMOOOOMM.........................................................MOOOOMMMO",
		"OMMMOOOOMMMMOO.....................................GG...........C......OMMMMOOOO",
		"OMMMOOOOMMMMOO...........................................CCC....C......OMMMMOOOO",
		"OMMMOOOOMMMMOO..............HH.....C.CC.............................OOOOMMMMOOOO",
		"OOOOMMMMOOOOMM.....................C...............GG...............MMMMOOOOMMMO",
		"OOOOMMMMOOOOMM.....................................GG...............MMMMOOOOMMMO",
		"OOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMO",
		"OMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOOMMMMOOOO",
		"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO",
	],
	"Crystal Cave": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.................................FF..................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.................................FF............RR....WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW......S.............RR...SS.............RRR..........WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW......S.............RR...............................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.................................FF...RRR.................WWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW.....................WWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW..........RRR........WWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW.........................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW...........SS........R...WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW...........SS...R....R...WWWWWWWWWWWWWW",
		"WWWWWWWWWW........WWWWWWWWWWWWWWWWWWWWWWW.....WWWW.......R........WWWWWWWWWWWWWW",
		"WWWWWWWWWW.S......WWWWWWWWWWWWWWWWWWWWWWW.....WWWW................WWWWWWWWWWWWWW",
		"WWWWWWWWWW........WWWWWWWWWWWWWWWWWWWWWWW.....WWWW.................WWWWWWWWWWWWW",
		"W.................WWWWWWWWWWWWWWWWWWWWWWW.....WWWWWWWWWWWWWWWW.....WWW.........W",
		"W.................WWWWWWWWWWWWW...............WWWWWWWWWWWWWWWW.....WWW.........W",
		"W.................WWWWWWWWWWWWW...............WWWWWWWWWWWWWWWW.....WWW.........W",
		"W.................WWWWWWWWWWWWW.....RR........WWWWWWWWWWW......................W",
		"W.................WWWWWWWWWWWWW.....RR...M....WWWWWWWWWWW.RR...................W",
		"W...............S..............................................................W",
		"W..........................................RR..................................W",
		"W...................................C......RR......................RR..........W",
		"W..............................................................................W",
		"W.................................C.....M.....WWWWWWWWWWW......................W",
		"W.................WWWWWWWWWWWWW...............WWWWWWWWWWW......................W",
		"W.................WWWWWWWWWWWWW...............WWWWWWWWWWWWWWWW.....WWW.........W",
		"W.................WWWWWWWWWWWWWWWWWWWWWWW.....WWWWWWWWWWWWWWWW.....WWW.........W",
		"W.................WWWWWWWWWWWWWWWWWWWWWWW.....WWWWWWWWWWWWWWWW.....WWW.........W",
		"WWWWWWWWWW........WWWWWWWWWWWWWWWWWWWWWWW.....WWWW.................WWWWWWWWWWWWW",
		"WWWWWWWWWW.....M..WWWWWWWWWWWWWWWWWWWWWWW.....WWWW........SSS.....WWWWWWWWWWWWWW",
		"WWWWWWWWWW........WWWWWWWWWWWWWWWWWWWWWWW.....WWWW......R.........WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW.....WWWW................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW.........................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW.........................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW............R.................WWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW...R.................WWWWWWWWW",
		"WWWWWWWWWWWWW.................................FF................R......WWWWWWWWW",
		"WWWWWWWWWWWWW......SS.........................FF................R.WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW......SS.....S.........................RRR...........WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.............S.........WWW..RR.......................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.......................WWW.......FF..................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Underground Station": [
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW....................................GG...............WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW..................KK.................................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW..............................................K......WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.........B........KK................GG..BBB...K.BBB.......WWWWWWWWW",
		"WWWWWWWWWWWWW.........B..........................GG....................WWWWWWWWW",
		"WWWWWWWWWWWWW....................................GG..K.................WWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW..............WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW.........................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWWW............KKK..........WWWWWWWWWWWWWW",
		"WWWWWWWWWW.........WWWWWWWWWWWWWWWWWWWWWW.........................WWWWWWWWWWWWWW",
		"WWWWWWWWWW.......B.WWWWWWWWWWWWWWWWWWWWWW.....WWWWWW..............WWWWWWWWWWWWWW",
		"WWWWWWWWWW.........WWWWWWWWWWWWWWWWWWWWWW.....WWWWWW..............WWWWWWWWWWWWWW",
		"W...........B......WWWWWWWWWWWWWWWWWWWWWW.....WWWWWWWWWWW.....WWWWWWWW.........W",
		"W..................WWWWWWWWWWWWWWWWWWWWWW.....WWWWWWWWWWW.....WWWWWWWW.........W",
		"W..................WWWWWWWWWWWW................WWWWWWWWWW.....WWWWWWWW.........W",
		"W..................WWWWWWWWWWWW........KK..P...WWWWWWWWW.......................W",
		"W..................WWWWWWWWWWWW........KK......WWWWWWWWW......KK...............W",
		"W..............................................................................W",
		"W..............................................................................W",
		"W.........................................P...................KK...............W",
		"W..............................................................................W",
		"W........................................P.....WWWWWWWWW.......................W",
		"W..................WWWWWWWWWWWW...P...KK.......WWWWWWWWW.......................W",
		"W.........P........WWWWWWWWWWWW.......KK.......WWWWWWWWWW.....WWWWWWWW.........W",
		"W..................WWWWWWWWWWWW................WWWWW..............WWWW.........W",
		"W..................WWWWWWWWWWWWWWWWWWWWW.....WWWWWWW..............WWWW.........W",
		"WWWWWWWWWW.........WWWWWWWWWWWWWWWWWWWWW.....WWWWWWW.BBB.....KK...WWWWWWWWWWWWWW",
		"WWWWWWWWWW.........WWWWWWWWWWWWWWWWWWWWW.....WWWWWWW.........KK...WWWWWWWWWWWWWW",
		"WWWWWWWWWW.........WWWWWWWWWWWWWWWWWWWWW.....WWWWWWW.KK...........WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWW.............KK...........WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWW......................KKK.WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.....WWWWWWWWWWWWWWWWWWWWWW..........................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW...................................GG.....................WWWWWWWWW",
		"WWWWWWWWWWWWW...................BB..............GG...K.................WWWWWWWWW",
		"WWWWWWWWWWWWW........BB.B............................K.................WWWWWWWWW",
		"WWWWWWWWWWWWW...........B.........................................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.......................WWW.........GG................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWW.......................WWW.........GG................WWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
		"WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW",
	],
	"Industrial Port": [
		"WAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAW",
		"WHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCW",
		"WHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCW",
		"WCCCHHHHCCCCH...................CCC...............WW.................HHHCCCCHHHW",
		"WCCCHHHHCCCCH...................CCC...............WW.................HHHCCCCHHHW",
		"WCCCHHHHCCCCH........X..............CC............WW........XX.......HHHCCCCHHHW",
		"WHHHCCCCHHHHC........X.........CC......................................CHHHHCCCW",
		"WHHHCCCCHHHHC..................CC.........................X............CHHHHCCCW",
		"WHHHCCCCHHHHC....................................................C.....CHHHHCCCW",
		"WCCCHHHHCCCCH.....CCHHHHCCCCHHHHCCCCHHH..........................C...HHHCCCCHHHW",
		"WCCCHHHHCCCCH.....CCHHHHCCCCHHHHCCCCHHH..............................HHHCCCCHHHW",
		"WCCCHHHHCCCCH.....CCHHHHCCCCHHHHCCCCHHH.....HHHHCCCCHH.C.............HHHCCCCHHHW",
		"WHHHCCCCHH...........CCCHHHHCCCCHHHHCCC.....CCCCHHHHCC.C....CC.X.....CCCHHHHCCCW",
		"WHHHCCCCHH...........CCCHHHHCCCCHHHHCCC.....CCCCHHHHCC...............CCCHHHHCCCW",
		"WHHHCCCCHH...........CCCHHHHCCCCHHHHCCC.....CCCCHHHHCC...............CCCHHHHCCCW",
		"W....................HHHCCCCHHHHCCCCHHH.....HHHHCCCCHHHHCCCCHHHH.....H.........W",
		"W....................HHHCCCCHHHHC.........R...HHCCCCHHHHCCCCHHHH.....H.........W",
		"W.............R......HHHCCCCHHHHC.............HHCCCCHHHHCCCCHHHH.....H.........W",
		"W....................CCCHHHHCCCCH....CC..HH...CCHHHHCCCCHHHHC..................W",
		"W....................CCCHHHHCCCCH..R.CC..HH...CCHHHHCCCCHHHHC..................W",
		"W..............................................................................W",
		"W...................................R...R.........................CC...........W",
		"W..............................................................................W",
		"W..................................R................................CC.........W",
		"W....................................CC..HH...CCHHHHCCCCHHHHC..................W",
		"W....................CCCHHHHCCCCH....CC..HH.R.CCHHHHCCCCHHHHC..................W",
		"W................R...CCCHHHHCCCCH.............CCHHHHCCCCHHHHCCCC.....C.........W",
		"W....................HHHCCCCHHHHCCCCHHHH.....HHHCCCCHHHHCCCCHHHH.....H.........W",
		"W....................HHHCCCCHHHHCCCCHHHH.....HHHCCCCHHHHCCCCHHHH.....H.........W",
		"WCCCHHHHCC........X..HHHCCCCHHHHCCCCHHHH.....HHHCCCCHH...............HHHCCCCHHHW",
		"WHHHCCCCHH...........CCCHHHHCCCCHHHHCCCC.....CCCHHHHCC....XX.........CCCHHHHCCCW",
		"WHHHCCCCHH...........CCCHHHHCCCCHHHHCCCC.....CCCHHHHCC....XX.........CCCHHHHCCCW",
		"WHHHCCCCHHHHC.....HHCCCCHHHHCCCCHHHHCCCC.....CCCHHHHCC...............CCCHHHHCCCW",
		"WCCCHHHHCCCCH.....CCHHHHCCCCHHHHCCCCHHHH.................CCC.........HHHCCCCHHHW",
		"WCCCHHHHCCCCH.....CCHHHHCCCCHHHHCCCCHHHH.............................HHHCCCCHHHW",
		"WCCCHHHHCCCCH......................................................C...HCCCCHHHW",
		"WHHHCCCCHHHHC..............................C......WW...............C...CHHHHCCCW",
		"WHHHCCCCHHHHC..............................C...............XXX.........CHHHHCCCW",
		"WHHHCCCCHHHHC.......X..................CC............................CCCHHHHCCCW",
		"WCCCHHHHCCCCH.......X..................CC.........WW...XXX...........HHHCCCCHHHW",
		"WCCCHHHHCCCCH.....................................WW.................HHHCCCCHHHW",
		"WCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHW",
		"WHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCCHHHHCCCW",
		"WAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAW",
	],
	"Grand Bridge": [
		"ERRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRE",
		"EKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUE",
		"EKKKUUUUKKKKU...................KKK.............FF..................UUUUKKKKUUUE",
		"EUUUKKKKUUUUK.............CC....UUU.............FF..................KKKKUUUUKKKE",
		"EUUUKKKKUUUUK...................................FF..................KKKKUUUUKKKE",
		"EUUUKKKKUUUUK...................J...JJ..............................KKKKUUUUKKKE",
		"EKKKUUUUKKKKU...................J...JJ.................................UKKKKUUUE",
		"EKKKUUUUKKKKU...................................FF..............J......UKKKKUUUE",
		"EKKKUUUUKKKKU.....KKUUUUKKKKUUUUKKKKUUUUK.........................J....UKKKKUUUE",
		"EUUUKKKKUUUUK.....UUKKKKUUUUKKKKUUUUKKKKU...........................KKKKUUUUKKKE",
		"EUUUKKKKUUUUK.....UUKKKKUUUUKKKKUUUUKKKKU.............CCC...........KKKKUUUUKKKE",
		"EUUUKKKKUUUUK.....UUKKKKUUUUKKKKUUUUKKKKU.....KKUUUU................KKKKUUUUKKKE",
		"EKKKUUUUKK........KKUUUUKKKKUUUUKKKKUUUUK.....UUKKKK........J.......UUUUKKKKUUUE",
		"EKKKUUUUKK........KKUUUUKKKKUUUUKKKKUUUUK.....UUKKKK........J..CCC..UUUUKKKKUUUE",
		"EKKKUUUUKK.J......KKUUUUKKKKUUUUKKKKUUUUK.....UUKKKK....CCC.........UUUUKKKKUUUE",
		"E.................UUKKKKUUUUKKKKUUUUKKKKU.....KKUUUU.................K.........E",
		"E.................UUKKKKUUUUKKKKUUUUKKKKU.....KKUUUUKKKKUUUUKKKK.....K.........E",
		"E.................UUKKKKUUUUKKKKU..............KUUUUKKKKUUUUKKKK.....K.........E",
		"E.................KKUUUUKKKKUUUUK.J.J...CC.....UKKKKUUUUKKK....................E",
		"E.................KKUUUUKKKKUUUUK.......CC.....UKKKKUUUUKKK....................E",
		"E..............................................................................E",
		"E..........................................J...................................E",
		"E............................................J...................CC............E",
		"E..............................................................................E",
		"E...........................................J..UKKKKUUUUKKK........CC..........E",
		"E.................KKUUUUKKKKUUUUK..............UKKKKUUUUKKK....................E",
		"E...............J.KKUUUUKKKKUUUUK..............UKKKKUUUUKKKKUUUU.....U.........E",
		"E.................UUKKKKUUUUKKKKUUUUKKKKUU.....KUUUUKKKKUUUUKKKK.....K.........E",
		"E.................UUKKKKUUUUKKKKUUUUKKKKUU.....KUUUUKKKKUUUUKKKK.....K.........E",
		"EUUUKKKKUU..J.....UUKKKKUUUUKKKKUUUUKKKKUU.....KUUUU.................KKKUUUUKKKE",
		"EKKKUUUUKK........KKUUUUKKKKUUUUKKKKUUUUKK.....UKKKK..............J.UUUUKKKKUUUE",
		"EKKKUUUUKK........KKUUUUKKKKUUUUKKKKUUUUKK...................CCC....UUUUKKKKUUUE",
		"EKKKUUUUKKKKU.....KKUUUUKKKKUUUUKKKKUUUUKK.......................JJ.UUUUKKKKUUUE",
		"EUUUKKKKUUUUK.....UUKKKKUUUUKKKKUUUUKKKKUU............JJJ...........KKKKUUUUKKKE",
		"EUUUKKKKUUUUK.....UUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUU................KKKKUUUUKKKE",
		"EUUUKKKKUUUUK.....UUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUU...................KUUUUKKKE",
		"EKKKUUUUKKKKU....................................FF....CCC.............UKKKKUUUE",
		"EKKKUUUUKKKKU....................................FF....................UKKKKUUUE",
		"EKKKUUUUKKKKU.........C.C.................J..........JJJ......JJJ...UUUUKKKKUUUE",
		"EUUUKKKKUUUUK.........C.C.................J.........................KKKKUUUUKKKE",
		"EUUUKKKKUUUUK....................................FF.................KKKKUUUUKKKE",
		"EUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKE",
		"EKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUUKKKKUUUE",
		"ERRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRE",
	],
	"Jungle": [
		"################################################################",
		"###########............................##............###########",
		"###########.......##.......##....#..........#.##..#..###########",
		"###########.......##.......##....#..........#.##.....###########",
		"###########............................##............###########",
		"###########....###########################...........###########",
		"###########....#################............##.......###########",
		"###########....#################............##.......###########",
		"###########....#################..................##.###########",
		"##########.......###############....######...##...##.###########",
		"##########.......###############....######...........###########",
		"#................###############....############....##.........#",
		"#.........#...#..########............###########....##.........#",
		"#................########............##########................#",
		"#................########.....##.#...##########....##..........#",
		"#.............#...............##...............................#",
		"#.........................#.........................##.........#",
		"#..............................#.#.............................#",
		"#................########..........#.##########................#",
		"#................########.............##########....##.........#",
		"#................#################....####...........#.........#",
		"##########.......#################....####......#.#..###########",
		"##########.......#################..........##....#..###########",
		"###########....###################...................###########",
		"###########....###################.........##........###########",
		"###########............................##............###########",
		"###########...............##..#.##...................###########",
		"###########...........###.....#.................###..###########",
		"###########...........###..............##............###########",
		"################################################################",
		"################################################################",
		"################################################################",
	],
}
const ROUND_SITES := {
	"Village": [Vector2i(61, 9), Vector2i(61, 34)],
	"Japan Town": [Vector2i(59, 9), Vector2i(59, 35)],
	"Floating Island City": [Vector2i(56, 8), Vector2i(56, 34)],
	"Paradise": [Vector2i(60, 9), Vector2i(60, 34)],
	"Crystal Cave": [Vector2i(57, 8), Vector2i(57, 35)],
	"Underground Station": [Vector2i(58, 8), Vector2i(58, 33)],
	"Industrial Port": [Vector2i(61, 8), Vector2i(61, 34)],
	"Grand Bridge": [Vector2i(59, 8), Vector2i(59, 34)],
	"Jungle": [Vector2i(47, 5), Vector2i(47, 24)],
}


## The rows of the map being played (round layout in FLAG PLANT mode).
func _map_rows() -> Array:
	if swd:
		return _gauntlet_rows(g_seed)
	if plant and ROUND_MAPS.has(map_name):
		return ROUND_MAPS[map_name]
	return MAPS[map_name]


func _full_rows() -> bool:
	return swd or map_name in FULL_MAPS or (plant and ROUND_MAPS.has(map_name))

var grid: Array[String] = []
var deco: Array[String] = []   # same as grid but walls keep their letter (3D look)
var map_name := ""
var bot_count := [0, 0, 0, 0, 0, 0, 0, 0]
var board: PanelContainer   # kill board (hold Tab)
var board_t := 0.0
var astar := AStarGrid2D.new()
var base_pos := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var flags := []
var units := []
var score := [0, 0, 0, 0, 0, 0, 0, 0]
var game_over := false
var together := false   # Together = play with friends online
var is_host := true      # Together: the host runs the game, friends only send keys
var bullet_layer: Node2D # Together, on a friend's computer: draws the host's bullets

var score_label: Label
var top_bar: Control   # top: blue players | score + time | red players
var msg_label: Label
var hint_label: Label
var rp_label: Label      # Ranking mode: "+25 RP" after the match
var rank_done := false
var msg_timer := 0.0
var match_time := MATCH_TIME
var winner := -1           # set when the match ends: 0 blue, 1 red, -1 draw
var end_t := 0.0           # seconds since the match ended (banner first, then the board)
var sfx: Node
var banner: Control
var end_step := 0   # 0 = VICTORY/DEFEAT, 1 = MVP / SMVP, 2 = kill board
var next_btn: Button
var leave_btn: Button   # after the match: LEAVE (or L) goes back to the menu
var energy_bar: Control   # Shift = run: big energy bar at the bottom
var health_bar: Control   # your HP, bottom left of the energy bar
var hp_shown := 100.0     # the white "damage" part that drains after a hit
var hp_flash := 0.0
var mcols := COLS   # map size in tiles (the map can be bigger than the screen)
var mrows := ROWS
var cam2d: Camera2D
var potions := []   # healing potions: [{pos, wait}], wait 0 = ready to take
# Character pick before the match: one [character, locked] per unit (same order on every computer)
var picking := false
var scoped := false   # holding the right mouse button with a sniper: zoomed in
var aim := false      # right click on a gun with no scope: aim with a small reticle (more accurate)
var ads := false      # holding the right mouse button with NOVA: aiming down its small scope
var picks := []
var pick_left := PICK_TIME
var pick_end := -1.0
var pick_elapsed := 0.0
var pick_send_t := 0.0
var bot_pick_t := {}
var pick_screen = null
# ONE AND MANY: first the team votes a captain, then the captain picks one Snatcher for everyone.
const CAP_TIME := 15.0
const OAM_PICK_TIME := 25.0
var oam := false
var obo := false   # ONE BY ONE: 1 vs 1 in the Roman Arena
var swd := false   # SWORDSMAN: 8 teams of 2, swords only
var win_score := WIN_SCORE
var cap_phase := false
var cap_left := 0.0
var cap_vote := []         # per unit: the teammate it voted for (-1 = not yet)
var captains := [-1, -1]   # unit index of each team's captain
var help_label: Label


func _ready() -> void:
	Unit.gun_slot = 0   # start with the big gun
	randomize()
	Music.stop(get_tree())   # the lobby song stops when a match starts
	# The menu picks the mode: "single" (you vs bots) or "together" (friends online).
	together = Engine.get_meta("mode", "single") == "together" and multiplayer.has_multiplayer_peer() \
			and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer
	oam = together and Engine.get_meta("oam", false)
	obo = together and Engine.get_meta("obo", false)
	if obo:
		win_score = OBO_WIN_SCORE
	swd = Engine.get_meta("swd", false)
	if swd:
		win_score = SWD_WIN_SCORE
	plant = not swd and not obo and not oam   # STORM FLAG rounds are the main gameplay (Single, Together, Normal, Ranked) since BUILD 148
	Guns.round_on = plant   # STORM FLAG: you only have the guns you buy
	if together:
		is_host = multiplayer.is_server()
		multiplayer.peer_disconnected.connect(_on_friend_left)
		multiplayer.server_disconnected.connect(_on_host_left)
		if Engine.get_meta("ranked", false):
			Ranks.set_in_match(true)   # leave before the end = ranked ban
	# Pick the map. Online, the host picks it and sends it to everyone.
	map_name = Engine.get_meta("map_name", "") if together else ""
	if Engine.has_meta("force_map"):   # testing
		map_name = Engine.get_meta("force_map")
	if obo and not Engine.has_meta("force_map"):
		map_name = OBO_MAP
	if swd:   # SWORDSMAN tournament: its own map of 9 rooms; the host sends "Gauntlet:<seed>"
		var raw: String = Engine.get_meta("map_name", "") if together else ""
		g_seed = int(raw.get_slice(":", 1)) if raw.begins_with(G_MAP + ":") else randi()
		map_name = G_MAP
		match_time = 3600.0   # the rounds have their own clock
	elif not MAPS.has(map_name):
		map_name = random_map()
	if plant and not map_name in plant_maps() and Engine.get_meta("force_map", "") != map_name:   # STORM FLAG: only the maps with A / B sites (same pick on every computer)
		var pm := plant_maps()
		map_name = pm[absi(hash(map_name)) % pm.size()]
	_build_map()
	_build_hud()
	_apply_view()
	var touch := TouchControls.new()   # phone / iPad buttons
	touch.exit_pressed.connect(_toggle_settings)
	add_child(touch)
	base_pos[0] = Vector2(3.5 * TILE, mrows / 2.0 * TILE)
	base_pos[1] = Vector2((mcols - 3.5) * TILE, mrows / 2.0 * TILE)
	# top-down view: the camera follows you (the map is bigger than the screen)
	cam2d = Camera2D.new()
	cam2d.limit_left = 0
	cam2d.limit_top = 0
	cam2d.limit_right = mcols * TILE
	cam2d.limit_bottom = mrows * TILE
	cam2d.position = base_pos[0]
	add_child(cam2d)
	cam2d.make_current()

	_place_potions()
	_build_arena()

	for t in team_count():
		var f = Flag.new()
		f.team = t
		f.home = base_pos[t]
		f.position = base_pos[t]
		f.color = TEAM_COLORS[t]
		f.visible = not obo
		add_child(f)
		flags.append(f)

	# Single: you + 4 bots (blue) vs 5 bots (red). Together: only friends, teams from the board.
	var autoplay := "--autoplay" in OS.get_cmdline_user_args()
	if together:
		var players: Dictionary = Engine.get_meta("net_players", {})
		var ids := players.keys()
		ids.sort()   # same order on every computer
		for id in ids:
			var u = _spawn(players[id].team, true, Abilities.role_of_char(players[id].get("ability", "dash")))
			u.peer_id = id
			u.pname = players[id].name
			u.admin = String(u.pname).to_lower() in Abilities.FREE_ALL
			u.board_name = u.pname
			u.avatar = Profile.texture_from_bytes(players[id].get("avatar", PackedByteArray()))
			var ab: String = players[id].get("ability", "dash")
			u.ability = ab if Abilities.LIST.has(ab) else "dash"
			u.puppet = not is_host
		# BOTS: ON in the room: bots take the empty places, up to 5 a team.
		# Every computer adds the same bots in the same order; the host moves them.
		if Engine.get_meta("fill_bots", false):
			for t in team_count():
				var used := {}
				var roles: Array = Abilities.TEAM_ROLES.duplicate()
				for u in units:
					if u.team == t:
						used[u.ability] = true
						roles.erase(u.role)
				var n := 0
				for id in ids:
					if players[id].team == t:
						n += 1
				var i := 0
				while n < (1 if obo else (SWD_TEAM_SIZE if swd else 5)):
					var r: String = roles[i] if i < roles.size() else Abilities.TEAM_ROLES[i % Abilities.TEAM_ROLES.size()]
					var ch := Abilities.char_for_role(r, 0)
					for k in 8:   # a character nobody on the team has yet
						ch = Abilities.char_for_role(r, k)
						if not used.has(ch):
							break
					used[ch] = true
					var b = _spawn(t, false, r)
					b.ability = ch
					b.puppet = not is_host
					b.peer_id = -1   # nobody's keys: the host's AI plays it
					n += 1
					i += 1
		if not is_host:
			bullet_layer = Node2D.new()
			bullet_layer.z_index = 4
			bullet_layer.draw.connect(_draw_net_bullets)
			add_child(bullet_layer)
	elif swd:
		# SWORDSMAN alone: you + 1 bot, and 7 more teams of 2 bots.
		var me = _spawn(0, not autoplay, Abilities.my_role())
		if me and not autoplay:
			me.admin = Abilities._key() in Abilities.FREE_ALL
		var roles: Array = Abilities.TEAM_ROLES
		for t in SWD_TEAMS:
			for n in range(1 if t == 0 else 0, SWD_TEAM_SIZE):
				var r: String = roles[(t + n) % roles.size()]
				_spawn(t, false, r).ability = Abilities.char_for_role(r, randi() % 3)
	else:
		# 5 vs 5. You play your role; bots fill the other roles of the team.
		var mine: String = Abilities.my_role()
		var rest: Array = Abilities.TEAM_ROLES.duplicate()
		rest.erase(mine)
		var me = _spawn(0, not autoplay, mine)
		if me and not autoplay:
			me.admin = Abilities._key() in Abilities.FREE_ALL
		# Bots play a character of their role (2 attackers = Kai + Shade, helpers = Rex or Bruno, defenders = Mia).
		for t in 2:
			var seen := {}
			var start := randi() % 2
			for r in (rest if t == 0 else Abilities.TEAM_ROLES):
				_spawn(t, false, r).ability = Abilities.char_for_role(r, start + seen.get(r, 0))
				seen[r] = seen.get(r, 0) + 1

	if swd and (is_host or not together):   # SWORDSMAN: round 1 of the tournament
		_g_start_round()
	if plant:
		_sf_setup()
	_update_score()
	if not autoplay and not Engine.get_meta("skip_pick", false):
		_start_picks()
	if plant:
		show_msg("STORM FLAG - Map: %s\nAttackers plant the flag on A or B (hold R). Defenders pull it out (hold R). First to %d rounds." % [map_name, SF_WIN], 5.0)
	elif swd:
		show_msg("SWORDSMAN - Map: %s\nSwords only! Steal any other team's flag. First team to %d wins." % [map_name, win_score], 5.0)
	elif together:
		show_msg("Map: %s\nSteal the other team's flag!" % map_name, 4.0)
	else:
		var ri: Dictionary = Abilities.role_of(Abilities.my_role())
		show_msg("Map: %s\nYour role: %s. %s" % [map_name, ri.name, ri.desc], 4.0)


# ---------- map ----------

func _build_map() -> void:
	# Letters (W, T, C, ...) are walls with a 3D look (train, container...): "#" for the game.
	var re := RegEx.create_from_string("[^.]")
	var src: Array = _map_rows()
	var whole := _full_rows()
	for row in src:
		var full: String = row if whole else row + row.reverse()
		deco.append(full)
		grid.append(re.sub(full, "#", true))

	mcols = grid[0].length()
	mrows = grid.size()
	astar.region = Rect2i(0, 0, mcols, mrows)
	astar.cell_size = Vector2(TILE, TILE)
	astar.offset = Vector2(TILE / 2.0, TILE / 2.0)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()

	for y in mrows:
		for x in mcols:
			if grid[y][x] == "#":
				astar.set_point_solid(Vector2i(x, y))
				var body := StaticBody2D.new()
				body.collision_layer = 4 if deco[y][x] == "~" else 2   # layer 2 = walls, layer 3 = sea (bullets fly over it)
				body.collision_mask = 0
				body.position = Vector2(x * TILE + TILE / 2.0, y * TILE + TILE / 2.0)
				var cs := CollisionShape2D.new()
				var shape := RectangleShape2D.new()
				shape.size = Vector2(TILE, TILE)
				cs.shape = shape
				body.add_child(cs)
				add_child(body)


# ---------- healing potions ----------
# 2 per map, on the middle line: one at the top, one at the bottom. Walk over one to get
# +50 HP (only if you are hurt). It comes back 20 seconds later.

func _place_potions() -> void:
	# On the middle line: one near the top wall, one near the bottom wall.
	var x := mcols * TILE / 2.0
	if cars_on():   # CABLE CAR ISLANDS: the middle is the sea, one potion on each island
		potions = [{"pos": Vector2(16.5 * TILE, 8.5 * TILE), "wait": 0.0},
				{"pos": Vector2((mcols - 16.5) * TILE, (mrows - 8.5) * TILE), "wait": 0.0}]
		return
	if map_name in FULL_MAPS or (plant and ROUND_MAPS.has(map_name)):   # round maps: one in each long lane
		potions = [{"pos": _free_near(Vector2(x + 0.5 * TILE, 5.5 * TILE)), "wait": 0.0},
				{"pos": _free_near(Vector2(x + 0.5 * TILE, (mrows - 5.5) * TILE)), "wait": 0.0}]
		return
	potions = [{"pos": Vector2(x, 2.5 * TILE), "wait": 0.0},
			{"pos": Vector2(x, (mrows - 2.5) * TILE), "wait": 0.0}]


## The centre of the free tile closest to p (p itself if it's free).
func _free_near(p: Vector2) -> Vector2:
	var c := cell_of(p)
	for r in 12:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var n := c + Vector2i(dx, dy)
				if astar.is_in_boundsv(n) and not astar.is_point_solid(n):
					return (Vector2(n) + Vector2(0.5, 0.5)) * TILE
	return p


func _update_potions(delta: float) -> void:
	for p in potions:
		if p.wait > 0:
			p.wait = maxf(0.0, p.wait - delta)
			continue
		for u in units:
			if u.alive and not u.gone and u.hp < u.max_hp() \
					and u.global_position.distance_to(p.pos) < 22:
				u.hp = mini(u.max_hp(), u.hp + POTION_HEAL)
				u.queue_redraw()
				p.wait = POTION_TIME
				break
	queue_redraw()


func _draw_potions() -> void:
	for p in potions:
		var c: Vector2 = p.pos
		if p.wait > 0:
			# Empty spot with a clock showing when it comes back.
			draw_circle(c, 13, Color(1, 1, 1, 0.06))
			draw_arc(c, 13, -PI / 2, -PI / 2 + TAU * (1.0 - p.wait / POTION_TIME), 32, Color(1, 0.4, 0.5, 0.7), 3)
			continue
		var glow := 0.25 + 0.15 * sin(Time.get_ticks_msec() / 250.0)
		draw_circle(c, 17, Color(1, 0.3, 0.4, glow))
		draw_circle(c + Vector2(0, 3), 9, Color(0.95, 0.15, 0.25))        # bottle
		draw_rect(Rect2(c + Vector2(-3, -10), Vector2(6, 7)), Color(0.85, 0.9, 1.0))   # neck
		draw_rect(Rect2(c + Vector2(-4, -13), Vector2(8, 4)), Color(0.55, 0.35, 0.2))  # cork
		draw_rect(Rect2(c + Vector2(-1, 0), Vector2(2, 7)), Color.WHITE)               # cross
		draw_rect(Rect2(c + Vector2(-4, 2.5), Vector2(8, 2)), Color.WHITE)


## Bots: a ready potion close to this spot, or null.
func potion_near(pos: Vector2, max_dist: float):
	for p in potions:
		if p.wait <= 0 and pos.distance_to(p.pos) < max_dist:
			return p.pos
	return null


func _draw() -> void:
	draw_rect(Rect2(0, 0, mcols * TILE, mrows * TILE), Color(0.24, 0.1, 0.08))
	for x in range(0, mcols + 1, 2):
		draw_line(Vector2(x * TILE, 0), Vector2(x * TILE, mrows * TILE), Color(1, 0.8, 0.3, 0.07))
	for y in range(0, mrows + 1, 2):
		draw_line(Vector2(0, y * TILE), Vector2(mcols * TILE, y * TILE), Color(1, 0.8, 0.3, 0.07))
	draw_line(Vector2(mcols * TILE / 2.0, 0), Vector2(mcols * TILE / 2.0, mrows * TILE), Color(1, 1, 1, 0.08), 2)
	for t in team_count():
		var c: Color = TEAM_COLORS[t]
		draw_circle(base_pos[t], 40, Color(c, 0.18))
		draw_arc(base_pos[t], 40, 0, TAU, 48, Color(c, 0.8), 3)
	var gold := Color(0.95, 0.75, 0.25)
	for y in mrows:
		for x in mcols:
			if grid[y][x] == "#":
				var r := Rect2(x * TILE, y * TILE, TILE, TILE)
				draw_rect(r, Color(0.45, 0.06, 0.05))
				draw_rect(r.grow(-2), Color(0.72, 0.12, 0.1))
				draw_rect(r.grow(-5), Color(gold, 0.85), false, 1.5)
				if x > 0 and x < mcols - 1 and y > 0 and y < mrows - 1:
					# gold diamond on the inside walls
					var c := r.get_center()
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(6, 0), c + Vector2(0, 6), c + Vector2(-6, 0)]), gold)
	# red lanterns along the top and bottom walls
	for x in range(2, mcols - 1, 4):
		for yy in [TILE * 0.9, mrows * TILE - TILE * 0.9]:
			var lc := Vector2(x * TILE + TILE / 2.0, yy)
			draw_line(lc + Vector2(0, -12 if yy < 100 else 12), lc, gold, 1.5)
			draw_set_transform(lc, 0, Vector2(1, 1.25))
			draw_circle(Vector2.ZERO, 8, Color(0.95, 0.15, 0.1))
			draw_circle(Vector2.ZERO, 4, Color(1, 0.6, 0.25, 0.7))
			draw_set_transform(Vector2.ZERO)
			draw_rect(Rect2(lc + Vector2(-4, -11), Vector2(8, 3)), gold)
			draw_rect(Rect2(lc + Vector2(-4, 8), Vector2(8, 3)), gold)
	_draw_potions()


func is_free(pos: Vector2) -> bool:
	if in_arena_pos(pos):
		return _arena_free(pos)
	var c := cell_of(pos)
	return astar.is_in_boundsv(c) and not astar.is_point_solid(c)


func cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / TILE), floori(pos.y / TILE))


## Returns a list of points to walk through, avoiding walls.
func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	if cars_on() and island_of(from) != island_of(to):   # the other island: go to the cable car first
		to = nearest_dock(from)
	var a := cell_of(from)
	var b := cell_of(to)
	if not is_free(from) or not is_free(to):
		return PackedVector2Array([to])
	var p := astar.get_point_path(a, b)
	if p.size() > 0:
		p.remove_at(0)
	p.append(to)
	return p


func spawn_point(team: int) -> Vector2:
	return base_pos[team] + Vector2(randf_range(-40, 40), randf_range(-60, 60))


func nearest_visible_enemy(u, max_dist: float):
	var pz := pollen_team_at(u.global_position)
	if pz != -1 and pz != u.team:
		return null   # inside an enemy pollen cloud: can't see
	if u.blind_t > 0:
		return null   # blinded by REX's flash
	if in_smoke(u.global_position):
		return null   # inside THANATOS's smoke: can't see
	var best = null
	var best_d := max_dist
	var space := get_world_2d().direct_space_state
	for e in units:
		if e.team == u.team or not e.alive or e.ghost_t > 0 or e.sub_t > 0:   # bots can't see a ghost or KIFF under the ground
			continue
		if pollen_team_at(e.global_position) != -1:   # hidden in a pollen cloud
			continue
		if smoke_blocks(u.global_position, e.global_position):   # smoke in between
			continue
		var d: float = u.global_position.distance_to(e.global_position)
		if d < best_d:
			var q := PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)
			if space.intersect_ray(q).is_empty():
				best = e
				best_d = d
	return best


func _spawn(team: int, is_player: bool, role: String):
	var u = Unit.new()
	u.game = self
	u.team = team
	u.is_player = is_player
	u.role = role
	u.color = TEAM_COLORS[team]
	u.position = spawn_point(team)
	add_child(u)
	units.append(u)
	if is_player:
		u.board_name = "You"
		u.avatar = Profile.texture_from_bytes(Profile.my_avatar_bytes())
		u.ability = Abilities.my_ability()
	else:
		bot_count[team] += 1
		u.board_name = "Bot %d" % bot_count[team]
	return u


# ---------- flags and score ----------

func _physics_process(delta: float) -> void:
	if picking:
		_pick_tick(delta)
		return
	if together:
		net_wait -= delta   # give every computer a moment to load the map
		if net_wait > 0:
			return
		if not is_host:
			_client_tick()
			return
		_send_state()
	if game_over:
		return
	if plant:   # STORM FLAG rounds
		_update_potions(delta)
		_sf_update(delta)
		hint_label.text = _my_hint()
		return
	match_time = maxf(match_time - delta, 0.0)
	if match_time <= 0:
		# time is up and nobody reached 10: everyone votes DRAW or CONTINUE
		if vote_t <= 0:
			_start_vote()
		_update_vote(delta)
		if game_over:
			return
	_update_potions(delta)
	_update_cars()
	if swd and (is_host or not together):
		_g_update(delta)
	for f in flags:
		if f.state == "dropped":
			f.return_t -= delta
			if f.return_t <= 0:
				_return_flag(f)
				show_msg("%s flag went back home." % TEAM_NAMES[f.team])

	for u in units:
		u.hint = ""
		if obo:   # 1 vs 1: no flags, only kills count
			continue
		if not u.alive:
			u.take_t = 0.0
			u.score_t = 0.0
			continue
		var taking := false
		for f in flags:
			if not f.visible:   # SWORDSMAN: a team nobody plays has no flag
				continue
			if swd and f.team != u.team and g_opp[u.team] != f.team:   # only the team you fight now
				continue
			var d: float = u.global_position.distance_to(f.global_position)
			if f.team != u.team:
				# Taking the enemy flag: hold E for 2 seconds (bots wait 2 seconds too).
				if f.state != "carried" and not u.carrying and d < 40:
					taking = true
					if u.is_player:
						u.hint = "Hold E to take the flag"
					if not u.is_player or u.take_key_down():
						u.take_t += delta
					else:
						u.take_t = 0.0
					if u.take_t >= HOLD_TIME:
						u.take_t = 0.0
						f.state = "carried"
						f.carrier = u
						u.carrying = f
						if not u.is_player:
							u.pick_lane()
						if u.is_player:
							if together:
								show_msg("%s has the %s flag!" % [u.pname, TEAM_NAMES[f.team]])
							else:
								show_msg("You have the %s flag! Run home!" % TEAM_NAMES[f.team])
						else:
							show_msg("%s team took the %s flag!" % [TEAM_NAMES[u.team], TEAM_NAMES[f.team]])
			elif f.state == "dropped" and d < 26:
				_return_flag(f)
				show_msg("%s flag saved!" % TEAM_NAMES[f.team])
		if not taking:
			u.take_t = 0.0

		# Scoring: at home with the enemy flag, hold Q for 2 seconds.
		if u.carrying and u.global_position.distance_to(base_pos[u.team]) < 40:
			if flags[u.team].state != "base":
				u.score_t = 0.0
				if u.is_player:
					u.hint = "Your flag must be home to score!"
			else:
				if u.is_player:
					u.hint = "Hold Q to score"
				if not u.is_player or u.score_key_down():
					u.score_t += delta
				else:
					u.score_t = 0.0
				if u.score_t >= HOLD_TIME:
					u.score_t = 0.0
					_score(u)
		else:
			u.score_t = 0.0
	hint_label.text = _my_hint()


func _my_hint() -> String:
	for u in units:
		if u.is_player and u.is_local():
			if u.hint == "" and cars_on() and u.alive:
				if ride_pos(u) != null:
					return "Riding the cable car..."
				for line in 2:
					var st := car_state(line)
					if not st[1] and u.global_position.distance_to(st[0]) < 120.0:
						return "Stand in the cable car: it leaves soon"
			return u.hint
	return ""


func _score(u) -> void:
	var f = u.carrying
	u.carrying = null
	_return_flag(f)
	score[u.team] += 1
	u.caps += 1
	_update_score()
	if swd:   # the tournament checks the fight in _g_update
		show_msg("%s team steals a flag! (%d / %d)" % [TEAM_NAMES[u.team], score[u.team], G_CAPS])
	elif score[u.team] >= win_score:
		_end_match(u.team)
	else:
		show_msg("%s team scores!" % TEAM_NAMES[u.team])


## The match is over: a team reached 10 points (win), or the 10 minutes ran out (draw).
func _end_match(w: int) -> void:
	if game_over:
		return
	game_over = true
	winner = w
	_ranked_result(w)
	_show_end()


## Everyone (host and friends): show VICTORY / DEFEAT / DRAW and play the sound.
func _show_end() -> void:
	end_t = 0.0
	var mine := _my_team()
	var word := "DRAW"
	var color := Color(0.85, 0.85, 0.85)
	if winner != -1:
		if winner == mine:
			word = "VICTORY"
			color = Color(0.3, 0.95, 0.7)
		else:
			word = "DEFEAT"
			color = Color(1.0, 0.3, 0.3)
	sfx.play("defeat" if word == "DEFEAT" else "victory")
	banner.set_meta("word", word)
	banner.set_meta("color", color)
	msg_label.text = ""
	msg_timer = 0.0
	end_step = 0
	next_btn.visible = true
	leave_btn.visible = true
	_record_stats(word)


## Profile stats: add this match to my account (once per match).
func _record_stats(word: String) -> void:
	for u in units:
		if u.is_player and u.is_local():
			var pair := _mvp_pair()
			var result: String = {"VICTORY": "win", "DEFEAT": "loss"}.get(word, "draw")
			Profile.record_match(result, u.kills, u.deaths, u.assists, u.caps, pair[0] == u, pair[1] == u)
			_give_sf(result)
			return


## NEXT button (or Enter): VICTORY -> MVP / SMVP -> kill board.
func _on_next() -> void:
	if not game_over:
		return
	end_step = mini(end_step + 1, 2)
	end_t = maxf(end_t, 1.0)
	banner.queue_redraw()
	if end_step >= 2:
		next_btn.visible = false
		show_msg("R = find a new match   L = leave   Esc = menu", 9999.0)


## [mvp, smvp]: best player on the winning (or leading) team, best on the other team.
func _mvp_pair() -> Array:
	var lead := _lead_team()
	if game_over and winner != -1:
		lead = winner
	var mvp = null
	var smvp = null
	for u in units:
		if u.gone:
			continue
		if u.team == lead and (mvp == null or board_points(u) > board_points(mvp)):
			mvp = u
		if u.team != lead and (smvp == null or board_points(u) > board_points(smvp)):
			smvp = u
	return [mvp, smvp]


func _my_team() -> int:
	for u in units:
		if u.is_player and u.is_local():
			return u.team
	return 0


func _draw_banner() -> void:
	if not game_over:
		return
	var word: String = banner.get_meta("word", "")
	var c: Color = banner.get_meta("color", Color.WHITE)
	var w := COLS * TILE
	var cy := ROWS * TILE / 2.0
	var grow := clampf(end_t / 0.35, 0.0, 1.0)              # the band opens from the middle
	if end_step == 1:
		_draw_mvp()
		return
	if end_step >= 2:
		return
	var fade := 1.0
	banner.draw_rect(Rect2(0, 0, w, ROWS * TILE), Color(0, 0, 0, 0.45 * fade))
	var half := 560.0 * grow
	var band := Rect2(w / 2.0 - half, cy - 70, half * 2, 140)
	banner.draw_rect(band, Color(c.darkened(0.75), 0.85 * fade))
	for i in 6:   # soft glow, brighter in the middle
		var gw := half * (1.0 - i * 0.15)
		banner.draw_rect(Rect2(w / 2.0 - gw, cy - 70, gw * 2, 140), Color(c, 0.04 * fade))
	var line := Color(1, 1, 1, 0.8 * fade)
	banner.draw_line(band.position, band.position + Vector2(band.size.x, 0), line, 2)
	banner.draw_line(band.end - Vector2(band.size.x, 0), band.end, line, 2)
	for x in [band.position.x, band.end.x]:
		for y in [band.position.y, band.end.y]:
			banner.draw_rect(Rect2(x - 8, y - 3, 16, 6), line)
	if grow >= 1.0:
		var f := ThemeDB.fallback_font
		var a := clampf((end_t - 0.35) / 0.3, 0.0, 1.0) * fade
		banner.draw_string(f, Vector2(0, cy + 34), word, HORIZONTAL_ALIGNMENT_CENTER, w, 96, Color(c.lightened(0.5), a))
		banner.draw_string(f, Vector2(0, cy + 115), _score_line(), HORIZONTAL_ALIGNMENT_CENTER, w, 28, Color(1, 1, 1, 0.85 * a))
		banner.draw_string(f, Vector2(0, cy + 160), "NEXT = see MVP     R = find a new match     L = leave     Esc = menu", HORIZONTAL_ALIGNMENT_CENTER, w, 22, Color(1, 1, 1, 0.7 * a))



## Second end screen: two cards, MVP (gold) and SMVP (silver).
func _draw_mvp() -> void:
	var w := COLS * TILE
	var h := ROWS * TILE
	var f := ThemeDB.fallback_font
	banner.draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, 0.6))
	banner.draw_string(f, Vector2(0, 120), "BEST PLAYERS", HORIZONTAL_ALIGNMENT_CENTER, w, 44, Color(1, 1, 1, 0.95))
	var pair := _mvp_pair()
	var kinds := [["MVP", Color(1, 0.82, 0.25), "best of the winning team"], ["SMVP", Color(0.7, 0.82, 1.0), "best of the other team"]]
	if winner == -1:
		kinds[0][2] = "best of the leading team"
	for i in 2:
		var u = pair[i]
		var gold: Color = kinds[i][1]
		var cx := w / 2.0 + (i * 2 - 1) * 210.0
		var card := Rect2(cx - 180, 160, 360, 400)
		banner.draw_rect(card, Color(gold.darkened(0.8), 0.92))
		banner.draw_rect(card, gold, false, 3)
		banner.draw_rect(Rect2(card.position, Vector2(card.size.x, 70)), Color(gold, 0.85))
		banner.draw_string(f, Vector2(card.position.x, card.position.y + 52), kinds[i][0], HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 46, Color(0.08, 0.08, 0.1))
		banner.draw_string(f, Vector2(card.position.x, card.position.y + 98), kinds[i][2], HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 16, Color(1, 1, 1, 0.7))
		if u == null:
			banner.draw_string(f, Vector2(card.position.x, card.position.y + 230), "nobody", HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 30, Color(1, 1, 1, 0.5))
			continue
		# soldier: team-colored circle with a gold ring
		var head := Vector2(cx, card.position.y + 165)
		banner.draw_circle(head, 44, gold)
		banner.draw_circle(head, 38, TEAM_COLORS[u.team])
		var pic: Texture2D = _pic_of(u)
		if pic:
			banner.draw_texture_rect(pic, Rect2(head - Vector2(40, 40), Vector2(80, 80)), false)
		else:
			banner.draw_rect(Rect2(head.x + 18, head.y - 7, 34, 14), Color(0.15, 0.15, 0.18))
		var me: bool = u.is_player and u.is_local()
		var nc: Color = Color(1, 0.95, 0.5) if me else Color.WHITE
		banner.draw_string(f, Vector2(card.position.x, card.position.y + 250), u.board_name, HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 32, nc)
		banner.draw_string(f, Vector2(card.position.x, card.position.y + 280), TEAM_NAMES[u.team], HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 18, TEAM_COLORS[u.team])
		banner.draw_string(f, Vector2(card.position.x, card.position.y + 330), "K %d    D %d    A %d" % [u.kills, u.deaths, u.assists], HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 24, Color.WHITE)
		banner.draw_string(f, Vector2(card.position.x, card.position.y + 368), "Flags %d    Points %d" % [u.caps, board_points(u)], HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 20, Color(1, 1, 1, 0.8))



## The unit this computer plays (null if none).
func _local_unit():
	for u in units:
		if u.is_player and u.is_local():
			return u
	return null


func on_ability_used(_u) -> void:
	pass


## KAI: E only takes the flag when you are next to the enemy flag (else E = dash).
func can_take_flag(u) -> bool:
	if u.carrying or u.sub_t > 0 or u.reb_busy():
		return false
	if in_enemy_sanctum(u.global_position, u.team):   # AZRAEL's sanctum: enemies can't take a flag inside
		return false
	for f in flags:
		if f.team != u.team and f.state != "carried" and u.global_position.distance_to(f.global_position) < 40:
			return true
	return false


## KAI: Q only scores when you are home with the enemy flag (else Q = wind).
func can_score(u) -> bool:
	return u.carrying != null and u.global_position.distance_to(base_pos[u.team]) < 40


## Middle of the screen: a timeline that fills while you hold E (steal the flag)
## or Q (plant it at home). Let go and it starts again.
func _draw_flag_timeline(u) -> void:
	var t: float = maxf(u.take_t, u.score_t)
	if t <= 0.0:
		return
	var stealing: bool = u.take_t > 0
	var k := clampf(t / HOLD_TIME, 0.0, 1.0)
	var inv := skill_box.get_global_transform_with_canvas().affine_inverse()
	var vs := get_viewport().get_visible_rect().size
	var w := 360.0
	var pos: Vector2 = inv * Vector2(vs.x / 2 - w / 2, vs.y / 2 + 70)
	var col := Color(1.0, 0.85, 0.2) if stealing else Color(0.35, 1.0, 0.45)
	var f := ThemeDB.fallback_font
	var title := "STEALING THE FLAG" if stealing else "PLANTING THE FLAG"
	skill_box.draw_string_outline(f, pos + Vector2(0, -10), title, HORIZONTAL_ALIGNMENT_CENTER, w, 20, 5, Color.BLACK)
	skill_box.draw_string(f, pos + Vector2(0, -10), title, HORIZONTAL_ALIGNMENT_CENTER, w, 20, col)
	skill_box.draw_rect(Rect2(pos, Vector2(w, 18)), Color(0, 0, 0, 0.7))
	skill_box.draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4) * k, 14)), col)
	for i in range(1, 4):   # small marks every half second
		var x: float = pos.x + w * i / 4.0
		skill_box.draw_line(Vector2(x, pos.y + 2), Vector2(x, pos.y + 16), Color(0, 0, 0, 0.5), 2)
	skill_box.draw_rect(Rect2(pos, Vector2(w, 18)), Color(1, 1, 1, 0.8), false, 2)
	var left := "%.1f s" % maxf(HOLD_TIME - t, 0.0)
	skill_box.draw_string_outline(f, pos + Vector2(0, 40), left, HORIZONTAL_ALIGNMENT_CENTER, w, 16, 4, Color.BLACK)
	skill_box.draw_string(f, pos + Vector2(0, 40), left, HORIZONTAL_ALIGNMENT_CENTER, w, 16, Color.WHITE)


## Bottom: "F  SHIELD" with the cooldown filling up.
func _draw_skill_box() -> void:
	var u = _local_unit()
	if u == null or u.ability == "" or not u.alive or game_over:
		return
	_draw_flag_timeline(u)
	if swd:   # SWORDSMAN: no skills to show
		return
	if u.lock_t > 0:   # hit by an air blast
		var lt := ("FROZEN + " if u.stun_t > 0 else "") + "GUN LOCKED  %ds" % ceili(u.lock_t)
		var lf := ThemeDB.fallback_font
		skill_box.draw_string_outline(lf, Vector2(0, -52), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
		skill_box.draw_string(lf, Vector2(0, -52), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.6, 0.95, 1.0))
	if cam_view() != null:
		var cf := ThemeDB.fallback_font
		skill_box.draw_string_outline(cf, Vector2(0, -52), "CAMERA EYE  -  Q to close", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
		skill_box.draw_string(cf, Vector2(0, -52), "CAMERA EYE  -  Q to close", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.8, 0.35))
	elif u.lock_t <= 0 and in_arena_pos(u.global_position):
		var at := "OCULAR ARENA  -  " + ("win to get out" if u.ability == "eyes" else "beat Assox to get out")
		if arena_center_at(u.global_position) == rift_center:
			at = "RIFT PRISON  -  " + ("win the duel to get out" if u.ability == "void" else "beat Nexus to get out")
		elif arena_center_at(u.global_position) == forest_center:
			at = "FOREST DOMAIN  %ds  -  " % ceili(arena.get("time", 0.0)) + ("X: bring a teammate" if forest_ally_ready(u) else ("fight!" if u.team == arena.get("team", -1) else "beat the kitsune to get out"))
		var df := ThemeDB.fallback_font
		skill_box.draw_string_outline(df, Vector2(0, -52), at, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
		skill_box.draw_string(df, Vector2(0, -52), at, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.75, 0.3))
	elif u.bleed_t > 0:   # FENIR's savage rend
		var bf := ThemeDB.fallback_font
		skill_box.draw_string_outline(bf, Vector2(0, -52), "BLEEDING", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
		skill_box.draw_string(bf, Vector2(0, -52), "BLEEDING", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.25, 0.25))
	elif u.lock_t <= 0 and (u.stun_t > 0 or u.slow_t > 0 or in_roots(u.global_position, u.team)):   # NAYAR's animals / roots
		var st := ("SNARED  %.1fs" % u.stun_t) if u.stun_t > 0 else "SLOWED"
		var sf := ThemeDB.fallback_font
		skill_box.draw_string_outline(sf, Vector2(0, -52), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
		skill_box.draw_string(sf, Vector2(0, -52), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.7, 1.0, 0.4))
	var a: Dictionary = Abilities.LIST[u.ability]
	if a.get("keys", false):
		# KAI / BRUNO: three boxes, F, Q and X
		var bruno: bool = u.ability == "shield"
		var mia: bool = u.ability == "heal"
		var rex: bool = u.ability == "rapid"
		var shade: bool = u.ability == "ghost"
		var kiff: bool = u.ability == "water"
		var nayar: bool = u.ability == "nature"
		var assox: bool = u.ability == "eyes"
		var fenir: bool = u.ability == "wolf"
		var annie: bool = u.ability == "ninja"
		var bastion: bool = u.ability == "steel"
		var vex: bool = u.ability == "scan"
		var reel: bool = u.ability == "chain"
		var rio: bool = u.ability == "grav"
		var migu: bool = u.ability == "volt"
		var nexus: bool = u.ability == "void"
		var heza: bool = u.ability == "toxic"
		var astrat: bool = u.ability == "fox"
		for fz in zones:   # a teammate's foxfire found an enemy
			if fz[1] == "foxalert" and fz[2] == u.team:
				var ft := "FOXFIRE: ENEMY SPOTTED!"
				var ff := ThemeDB.fallback_font
				skill_box.draw_string_outline(ff, Vector2(0, -200), ft, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 6, Color.BLACK)
				skill_box.draw_string(ff, Vector2(0, -200), ft, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.6, 0.2))
				break
		if astrat and u.wolf_t > 0:   # ASTRAT is the kitsune
			var kt := "KITSUNE - click: claws"
			var kf := ThemeDB.fallback_font
			skill_box.draw_string_outline(kf, Vector2(0, -76), kt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(kf, Vector2(0, -76), kt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.6, 0.25))
		if u.corrode_t > 0:   # HEZA's acid trap got me
			var ctx2 := "CORRODED: +15%% damage taken, you are seen  %.1fs" % u.corrode_t
			var cfn2 := ThemeDB.fallback_font
			skill_box.draw_string_outline(cfn2, Vector2(0, -172), ctx2, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(cfn2, Vector2(0, -172), ctx2, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.55, 1.0, 0.3))
		if u.shock_t > 0:   # MIGU's wire got me
			var stx2 := ("SHOCKED: stunned %.1fs" % (u.shock_t - WIRE_SLOW)) if u.shock_t > WIRE_SLOW else ("SHOCKED: slowed %.1fs" % u.shock_t)
			var sfn2 := ThemeDB.fallback_font
			skill_box.draw_string_outline(sfn2, Vector2(0, -148), stx2, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(sfn2, Vector2(0, -148), stx2, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.4, 0.9, 1.0))
		if u.volt_t > 0:   # MIGU's speed boost: the meter
			var vr := Rect2(0, -84, skill_box.size.x * 2.0 / 3.0 - 6, 12)
			skill_box.draw_rect(vr, Color(0, 0, 0, 0.7))
			skill_box.draw_rect(Rect2(vr.position, Vector2(vr.size.x * u.volt_t / Unit.VOLT_TIME, vr.size.y)), Color(0.3, 0.85, 1.0))
			skill_box.draw_rect(vr, Color(1, 1, 1, 0.7), false, 1)
			var vfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(vfn, Vector2(0, -90), "HIGH SPEED  (F: stop)", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color.BLACK)
			skill_box.draw_string(vfn, Vector2(0, -90), "HIGH SPEED  (F: stop)", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.5, 0.9, 1.0))
		if u.damp_t > 0:   # RIO's dampen field hit me
			var dtx := "GRAVITY DAMPENED: no jump, run or dash  %.1fs" % u.damp_t
			var dfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(dfn, Vector2(0, -124), dtx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(dfn, Vector2(0, -124), dtx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.7, 0.6, 1.0))
		var tw := skill_box.size.x / 3.0 - 4
		if u.ability == "anubis" and (u.reb_phase > 0 or u.leap_buff_t > 0):   # NEKHBET's state
			var ntx := ""
			var ncol := Color(0.95, 0.8, 0.45)
			if u.reb_phase == 1:
				ntx = "RISING FROM THE SAND..."
			elif u.reb_phase == 2:
				ntx = "SAND FORM: can't be hurt  %.1fs" % u.reb_t + ("   (X: come back)" if u.reb_t <= Unit.REB_ETHER - Unit.REB_ETHER_MIN else "")
			elif u.reb_phase == 3:
				ntx = "JUDGEMENT: get a kill or assist  %ds" % ceili(u.reb_t)
				ncol = Color(1.0, 0.45, 0.3)
			else:
				ntx = "EMPOWERED SHOT READY"
			var nfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(nfn, Vector2(0, -205), ntx, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 5, Color.BLACK)
			skill_box.draw_string(nfn, Vector2(0, -205), ntx, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ncol)
		if u.sand_t > 0:   # NEKHBET's sandstorm hit me
			var stx := "SANDSTORM: slowed  %.1fs" % u.sand_t
			var sfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(sfn, Vector2(0, -229), stx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(sfn, Vector2(0, -229), stx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 0.75, 0.4))
		if u.mute_t > 0:   # VEX's mute wave hit me
			var mtx := "SKILLS MUTED  %ds" % ceili(u.mute_t)
			var mfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(mfn, Vector2(0, -100), mtx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(mfn, Vector2(0, -100), mtx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.85, 0.5, 1.0))
		if bastion and u.charge_t > 0:   # BASTION: charging the blast
			var ctx := "CHARGING STEEL-FIST BLAST..."
			var cfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(cfn, Vector2(0, -76), ctx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(cfn, Vector2(0, -76), ctx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.6, 0.2))
		if annie and u.step_t > 0:   # ANNIE: dark step time left
			var stx := "DARK STEP %ds   (Q: stop)" % ceili(u.step_t)
			var sfn := ThemeDB.fallback_font
			skill_box.draw_string_outline(sfn, Vector2(0, -76), stx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(sfn, Vector2(0, -76), stx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.65, 0.6, 1.0))
		if fenir and (u.wolf_t > 0 or u.frenzy_t > 0 or u.scent_t > 0):   # FENIR: wolf form / frenzy / scent status
			var parts := []
			if u.wolf_t > 0:
				parts.append("APEX WOLF - click: claws")
			if u.frenzy_t > 0:
				parts.append("BLOOD FRENZY %ds" % ceili(u.frenzy_t))
			if u.scent_t > 0:
				parts.append("BLOOD SCENT %ds" % ceili(u.scent_t))
			var wt := "   ".join(parts)
			var wf := ThemeDB.fallback_font
			skill_box.draw_string_outline(wf, Vector2(0, -76), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color.BLACK)
			skill_box.draw_string(wf, Vector2(0, -76), wt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.45, 0.3))
		_draw_skill_slot(Rect2(0, 0, tw, skill_box.size.y), "F", ("UP %ds" % ceili(u.sub_t)) if u.sub_t > 0 else ("FERAL LEAP" if fenir and u.wolf_t > 0 else ("TAIL BIND" if astrat and u.wolf_t > 0 else ("SCYTHE CHARGE" if u.ability == "reaper" and u.wolf_t > 0 else a.f_name))), (0.0 if (reel or heza) and u.f_charges > 0 else u.skill_cd), Unit.LEAP_CD if fenir and u.wolf_t > 0 else (Unit.BIND_CD if astrat and u.wolf_t > 0 else (Unit.REAP_CD if u.ability == "reaper" and u.wolf_t > 0 else a.cd)), a.color, "crows" if shade else (("leap" if u.wolf_t > 0 else "frenzy") if fenir else u.ability))
		var qcol := Color(0.75, 0.85, 0.5) if bruno else (Color(1.0, 0.65, 0.85) if mia else (Color(1.0, 0.5, 0.2) if rex else (Color(0.7, 0.5, 1.0) if shade else (Color(0.35, 0.75, 1.0) if kiff else (Color(0.75, 1.0, 0.35) if nayar else (Color(1.0, 0.8, 0.35) if assox else (Color(1.0, 0.85, 0.2) if fenir else (Color(0.6, 0.55, 1.0) if annie else (Color(1.0, 0.6, 0.2) if bastion else (Color(0.3, 0.95, 0.95) if vex else (Color(1.0, 0.6, 0.2) if reel else (Color(0.65, 0.55, 1.0) if rio else (Color(0.4, 0.9, 1.0) if migu else (Color(0.8, 0.5, 1.0) if nexus else (Color(0.55, 1.0, 0.3) if heza else (Color(1.0, 0.65, 0.2) if astrat else Color(0.7, 0.95, 1.0)))))))))))))))))
		_draw_skill_slot(Rect2(tw + 6, 0, tw, skill_box.size.y), "Q", "SAVAGE REND" if fenir and u.wolf_t > 0 else ("NINE-TAILS FIRE" if astrat and u.wolf_t > 0 else (portal_label(u) if nexus else a.q_name)), (0.0 if reel and u.q_charges > 0 else u.skill2_cd), (Unit.NINE_CD if astrat and u.wolf_t > 0 else a.cd2), qcol, "grenade" if bruno else ("pollen" if mia else ("bow" if rex else ("ghost" if shade else ("tide" if kiff else ("shroom" if nayar else ("camera" if assox else (("rend" if u.wolf_t > 0 else "scent") if fenir else ("darkstep" if annie else ("slam" if bastion else ("ping" if vex else ("chain" if reel else ("anchor" if rio else ("wire" if migu else ("portal" if nexus else ("miasma" if heza else ("foxfire" if astrat else ("sweep" if u.ability == "reaper" else ("ward" if u.ability == "angel" else ("sand" if u.ability == "anubis" else "wind"))))))))))))))))))))
		if heza:   # HEZA: 2 trap charges under F
			_draw_charges(Rect2(0, 0, tw, skill_box.size.y), u.f_charges, u.skill_cd, a.cd, a.color)
		if reel:   # REEL: 2 charges each, shown as 2 little bars under F and Q
			_draw_charges(Rect2(0, 0, tw, skill_box.size.y), u.f_charges, u.skill_cd, a.cd, a.color)
			_draw_charges(Rect2(tw + 6, 0, tw, skill_box.size.y), u.q_charges, u.skill2_cd, a.cd2, qcol)
		# X: air blast, charged by kills
		var xr := Rect2(tw * 2 + 12, 0, tw, skill_box.size.y)
		var xready: bool = u.ult_kills >= ULT_KILLS or u.orbs > 0
		var foxx: bool = astrat and u.wolf_t > 0   # kitsune: X is the forest domain (3 kills as the fox)
		if foxx:
			xready = u.fox_kills >= Unit.FOX_KILLS or forest_ally_ready(u)
		var deathx: bool = u.ability == "reaper" and u.wolf_t > 0   # THANATOS as Death has no X
		if deathx:
			xready = false
		var xc := Color(0.55, 0.85, 1.0) if bruno else (Color(0.5, 1.0, 0.75) if mia else (Color(1.0, 0.9, 0.4) if rex else (Color(0.75, 0.5, 1.0) if shade else (Color(0.6, 1.0, 0.4) if nayar else (Color(1.0, 0.8, 0.3) if assox else (Color(1.0, 0.45, 0.3) if fenir else (Color(1.0, 0.6, 0.2) if bastion else (Color(0.85, 0.4, 1.0) if vex else (Color(1.0, 0.8, 0.3) if reel else (Color(0.7, 0.5, 1.0) if rio else (Color(0.4, 0.85, 1.0) if migu else (Color(0.8, 0.45, 1.0) if nexus else (Color(0.5, 1.0, 0.3) if heza else (Color(1.0, 0.55, 0.2) if astrat else Color(0.6, 1.0, 1.0)))))))))))))))
		skill_box.draw_rect(xr, Color(0, 0, 0, 0.65))
		var xfill: float = (1.0 if forest_ally_ready(u) else u.fox_kills / float(Unit.FOX_KILLS)) if foxx else (0.0 if deathx else u.ult_kills / float(ULT_KILLS))
		skill_box.draw_rect(Rect2(xr.position, Vector2(xr.size.x * xfill, xr.size.y)), Color(xc, 0.45 if xready else 0.25))
		skill_box.draw_rect(xr, xc if xready else Color(1, 1, 1, 0.4), false, 3 if xready else 2)
		if bruno:
			ShopScreen.draw_ability_icon(skill_box, "shield", xr.position + Vector2(16, xr.size.y / 2), xc if xready else Color(0.6, 0.6, 0.6), 0.45)
		elif rex:   # sun beam
			var bc := xr.position + Vector2(16, xr.size.y / 2)
			var bcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_line(bc + Vector2(-9, 7), bc + Vector2(10, -8), Color(bcol, 0.4), 8)
			skill_box.draw_line(bc + Vector2(-9, 7), bc + Vector2(10, -8), bcol, 3)
		elif assox:   # ocular domain: an eye in a ring
			var dcn := xr.position + Vector2(16, xr.size.y / 2)
			var dcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_arc(dcn, 11, 0, TAU, 20, dcol, 2)
			ShopScreen.draw_ability_icon(skill_box, "eyes", dcn, dcol, 0.3)
		elif vex:   # glitch wave: broken bars
			var gc2 := xr.position + Vector2(16, xr.size.y / 2)
			var gcol2 := xc if xready else Color(0.6, 0.6, 0.6)
			for k in 4:
				skill_box.draw_rect(Rect2(gc2 + Vector2(-10 + (k % 2) * 4, -9 + k * 5), Vector2(16, 3)), gcol2 if k % 2 == 0 else Color(0.3, 1.0, 1.0) if xready else gcol2)
		elif migu:   # electric orbs: three little blue balls
			var oc := xr.position + Vector2(16, xr.size.y / 2)
			var ocol := xc if xready else Color(0.6, 0.6, 0.6)
			for k in 3:
				var filled: bool = u.orbs == 0 or k < u.orbs
				skill_box.draw_circle(oc + Vector2(-8 + k * 8, (k % 2) * 4 - 2), 4, ocol if filled else Color(ocol, 0.25))
		elif astrat:   # kitsune: a fox head
			var fc := xr.position + Vector2(16, xr.size.y / 2)
			var fcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_colored_polygon(PackedVector2Array([fc + Vector2(-9, -9), fc + Vector2(-4, -3), fc + Vector2(4, -3), fc + Vector2(9, -9), fc + Vector2(8, 2), fc + Vector2(0, 9), fc + Vector2(-8, 2)]), fcol)
		elif heza:   # biohazard: the three-ring hazard sign, + bonus kills
			var hc := xr.position + Vector2(16, xr.size.y / 2)
			var hcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_circle(hc, 3, hcol)
			for k in 3:
				var hn := k * TAU / 3.0 - PI / 2
				skill_box.draw_arc(hc + Vector2(cos(hn), sin(hn)) * 6, 5, 0, TAU, 10, hcol, 2)
			if u.bio_bonus > 0:
				skill_box.draw_string(ThemeDB.fallback_font, xr.position + Vector2(xr.size.x - 34, xr.size.y - 6), "+%d" % u.bio_bonus, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, hcol)
		elif nexus:   # rift prison: a purple tear in a diamond
			var nc := xr.position + Vector2(16, xr.size.y / 2)
			var ncol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_polyline(PackedVector2Array([nc + Vector2(0, -12), nc + Vector2(10, 0), nc + Vector2(0, 12), nc + Vector2(-10, 0), nc + Vector2(0, -12)]), ncol, 2)
			skill_box.draw_line(nc + Vector2(-2, -7), nc + Vector2(2, 7), Color(0.1, 0.03, 0.2), 4)
			skill_box.draw_line(nc + Vector2(-2, -7), nc + Vector2(2, 7), ncol, 1.5)
		elif rio:   # singularity well: a dark core with rings
			var wc := xr.position + Vector2(16, xr.size.y / 2)
			var wcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_circle(wc, 5, Color(0.05, 0.02, 0.1))
			for k in 3:
				skill_box.draw_arc(wc, 7 + k * 3.5, k * 1.1, k * 1.1 + 4.0, 12, wcol, 1.8)
		elif reel:   # binding chain: gold links in a loop
			var rc := xr.position + Vector2(16, xr.size.y / 2)
			var rcol := Color(1.0, 0.8, 0.3) if xready else Color(0.6, 0.6, 0.6)
			for k in 5:
				var an := k * TAU / 5.0
				skill_box.draw_arc(rc + Vector2(cos(an), sin(an)) * 7, 3, 0, TAU, 8, rcol, 2)
		elif bastion:   # steel-fist blast: a fist with a blast line
			var bc2 := xr.position + Vector2(16, xr.size.y / 2)
			var bcol2 := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_line(bc2, bc2 + Vector2(14, 0), Color(bcol2, 0.5), 8)
			skill_box.draw_rect(Rect2(bc2 + Vector2(-9, -7), Vector2(12, 14)), bcol2)
			for k in 3:
				skill_box.draw_line(bc2 + Vector2(-9, -3 + k * 4), bc2 + Vector2(3, -3 + k * 4), Color(0.2, 0.2, 0.2), 1)
		elif fenir:   # wolf form: a wolf head (ears + snout)
			var fc := xr.position + Vector2(16, xr.size.y / 2)
			var fcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_circle(fc, 7, fcol)
			skill_box.draw_colored_polygon(PackedVector2Array([fc + Vector2(-7, -3), fc + Vector2(-5, -13), fc + Vector2(-1, -5)]), fcol)
			skill_box.draw_colored_polygon(PackedVector2Array([fc + Vector2(7, -3), fc + Vector2(5, -13), fc + Vector2(1, -5)]), fcol)
			skill_box.draw_circle(fc + Vector2(-3, -1), 1.5, Color(1, 0.3, 0.1))
			skill_box.draw_circle(fc + Vector2(3, -1), 1.5, Color(1, 0.3, 0.1))
		elif nayar:   # ancient grove: a tree
			var gc := xr.position + Vector2(16, xr.size.y / 2)
			var gcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_rect(Rect2(gc + Vector2(-2, 0), Vector2(4, 11)), gcol.darkened(0.4))
			skill_box.draw_circle(gc + Vector2(0, -4), 8, gcol)
		elif kiff:   # tsunami: a curling wave
			var wc := xr.position + Vector2(16, xr.size.y / 2)
			var wcol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_arc(wc + Vector2(2, 2), 9, PI * 0.9, TAU + 0.3, 16, wcol, 3)
			skill_box.draw_line(wc + Vector2(-12, 8), wc + Vector2(12, 8), wcol, 3)
		elif shade:   # shadow step: a dark swirl
			var sc := xr.position + Vector2(16, xr.size.y / 2)
			var scol := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_circle(sc, 9, Color(0.15, 0.05, 0.25))
			skill_box.draw_arc(sc, 9, 0.3, TAU - 0.9, 16, scol, 2.5)
			skill_box.draw_arc(sc, 4.5, 2.0, TAU + 0.6, 12, scol, 2)
		elif mia:   # recall: arrow coming back
			var ic := xr.position + Vector2(16, xr.size.y / 2)
			var cc := xc if xready else Color(0.6, 0.6, 0.6)
			skill_box.draw_arc(ic, 8, 0.6, TAU - 0.4, 16, cc, 2.5)
			skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(8, -2), ic + Vector2(12, 4), ic + Vector2(3, 4)]), cc)
		else:
			Bullet.draw_air(skill_box, xr.position + Vector2(16, xr.size.y / 2), Time.get_ticks_msec() / 1000.0 if xready else 0.0)
		var f := ThemeDB.fallback_font
		var xt: String = ("X  ORB  %d left" % u.orbs) if u.orbs > 0 else ("X  " + a.x_name) if xready else "%s  %d/%d kills" % [a.x_short, u.ult_kills, ULT_KILLS]
		if foxx:
			xt = "X  BRING A TEAMMATE" if forest_ally_ready(u) else ("X  FOREST DOMAIN" if xready else "FOREST  %d/%d fox kills" % [u.fox_kills, Unit.FOX_KILLS])
		skill_box.draw_string_outline(f, xr.position + Vector2(32, 23), xt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color.BLACK)
		skill_box.draw_string(f, xr.position + Vector2(32, 23), xt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE if xready else Color(0.75, 0.75, 0.75))
		return
	var col: Color = a.color
	var r := Rect2(Vector2.ZERO, skill_box.size)
	var is_ready: bool = u.skill_cd <= 0
	skill_box.draw_rect(r, Color(0, 0, 0, 0.65))
	if not is_ready:
		skill_box.draw_rect(Rect2(0, 0, r.size.x * (1.0 - u.skill_cd / a.cd), r.size.y), Color(col, 0.3))
	skill_box.draw_rect(r, col if is_ready else Color(1, 1, 1, 0.4), false, 2)
	ShopScreen.draw_ability_icon(skill_box, u.ability, Vector2(18, 17), col if is_ready else Color(0.6, 0.6, 0.6), 0.55)
	var f := ThemeDB.fallback_font
	var t: String = ("F  " + a.name) if is_ready else ("%s  %ds" % [a.name, ceili(u.skill_cd)])
	skill_box.draw_string_outline(f, Vector2(36, 23), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color.BLACK)
	skill_box.draw_string(f, Vector2(36, 23), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE if is_ready else Color(0.75, 0.75, 0.75))


var gun_box: Control


func _draw_gun_box() -> void:
	var u = _local_unit()
	if u == null or not u.alive or game_over:
		return
	var f := ThemeDB.fallback_font
	if swd:   # SWORDSMAN: only the sword
		var r0 := Rect2(Vector2.ZERO, gun_box.size)
		gun_box.draw_rect(r0, Color(0, 0, 0, 0.7))
		gun_box.draw_rect(r0, Color(0.6, 0.9, 1.0), false, 2)
		gun_box.draw_string(f, Vector2(10, 23), "SWORD  -  click to swing", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
		return
	var ids := [Guns.slot_gun(0), Guns.slot_gun(1), "knife"]
	var w := (gun_box.size.x - 12) / 3.0
	for i in 3:
		var r := Rect2(i * (w + 6), 0, w, gun_box.size.y)
		var on: bool = Unit.gun_slot == i
		gun_box.draw_rect(r, Color(0, 0, 0, 0.7 if on else 0.45))
		gun_box.draw_rect(r, Color(1, 0.85, 0.3) if on else Color(1, 1, 1, 0.3), false, 2 if on else 1)
		var t := "%d  %s" % [i + 1, Guns.get_gun(ids[i]).name]
		if plant and i == 0 and Guns.round_big == "":   # STORM FLAG: no big gun bought
			t = "1  (B: buy)"
		gun_box.draw_string_outline(f, r.position + Vector2(10, 23), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color.BLACK)
		gun_box.draw_string(f, r.position + Vector2(10, 23), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE if on else Color(0.7, 0.7, 0.7))
	# ammo of the gun in my hands, above the boxes: "23 / 30", or a RELOADING bar
	if Guns.LIST.has(u.cur_gun):
		var mg: int = Guns.mag(u.cur_gun)
		var left: int = u.ammo_left()
		var ar := Rect2(Vector2(gun_box.size.x - 200, -40), Vector2(200, 34))
		gun_box.draw_rect(ar, Color(0, 0, 0, 0.6))
		if u.reload_t > 0:
			var k: float = 1.0 - u.reload_t / Guns.reload_time(u.cur_gun)
			gun_box.draw_rect(Rect2(ar.position, Vector2(ar.size.x * clampf(k, 0.0, 1.0), ar.size.y)), Color(1, 0.85, 0.3, 0.45))
			gun_box.draw_string(f, ar.position + Vector2(12, 24), "RELOADING...", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		else:
			var col := Color(1, 0.3, 0.25) if left <= int(mg * 0.25) else Color.WHITE
			gun_box.draw_string_outline(f, ar.position + Vector2(12, 26), "%d / %d" % [left, mg], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 4, Color.BLACK)
			gun_box.draw_string(f, ar.position + Vector2(12, 26), "%d / %d" % [left, mg], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
			if left <= 0:
				gun_box.draw_string(f, ar.position + Vector2(108, 24), "R reload", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 0.85, 0.3))
		gun_box.draw_rect(ar, Color(1, 1, 1, 0.4), false, 1)


## Two little bars under a skill: full = a charge ready, the next one fills as it comes back.
func _draw_charges(r: Rect2, n: int, cd: float, full: float, col: Color) -> void:
	for k in 2:
		var br := Rect2(r.position + Vector2(r.size.x / 2.0 - 34 + k * 36, r.size.y + 3), Vector2(32, 7))
		skill_box.draw_rect(br, Color(0, 0, 0, 0.7))
		if k < n:
			skill_box.draw_rect(br, col)
		elif k == n and cd > 0:
			skill_box.draw_rect(Rect2(br.position, Vector2(br.size.x * (1.0 - cd / full), br.size.y)), Color(col, 0.5))
		skill_box.draw_rect(br, Color(1, 1, 1, 0.6), false, 1)


func _draw_skill_slot(r: Rect2, key: String, nm: String, cd: float, full: float, col: Color, icon: String) -> void:
	var is_ready := cd <= 0
	skill_box.draw_rect(r, Color(0, 0, 0, 0.65))
	if not is_ready:
		skill_box.draw_rect(Rect2(r.position, Vector2(r.size.x * (1.0 - cd / full), r.size.y)), Color(col, 0.3))
	skill_box.draw_rect(r, col if is_ready else Color(1, 1, 1, 0.4), false, 2)
	var ic := r.position + Vector2(16, r.size.y / 2)
	var ic_col := col if is_ready else Color(0.6, 0.6, 0.6)
	if icon == "wind":
		for i in 3:
			skill_box.draw_arc(ic + Vector2(-8, 0), 6.0 + i * 4, -0.8, 0.8, 8, ic_col, 2)
	elif icon == "pollen":
		for i in 5:
			skill_box.draw_circle(ic + Vector2.from_angle(i * TAU / 5) * 6, 4, ic_col)
		skill_box.draw_circle(ic, 3, Color(1, 0.9, 0.4) if is_ready else ic_col.darkened(0.3))
	elif icon == "bow":
		skill_box.draw_arc(ic + Vector2(4, 0), 11, PI * 0.6, PI * 1.4, 12, ic_col, 2.5)
		skill_box.draw_line(ic + Vector2(-8, 0), ic + Vector2(10, 0), ic_col, 2)
		skill_box.draw_circle(ic + Vector2(10, 0), 2.5, Color(1.0, 0.4, 0.1) if is_ready else ic_col)
	elif icon == "crows":
		for i in 3:
			var cp := ic + Vector2(-7 + i * 7, -4 + (i % 2) * 7)
			skill_box.draw_polyline(PackedVector2Array([cp + Vector2(-5, -3), cp, cp + Vector2(5, -3)]), ic_col, 2.5)
	elif icon == "tide":   # KIFF's water wall
		for i in 3:
			skill_box.draw_line(ic + Vector2(-10, -8 + i * 7), ic + Vector2(10, -8 + i * 7), ic_col, 3)
	elif icon == "frenzy":   # FENIR's blood frenzy: a blood drop
		skill_box.draw_circle(ic + Vector2(0, 3), 7, ic_col)
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(-6, 1), ic + Vector2(0, -11), ic + Vector2(6, 1)]), ic_col)
	elif icon == "scent":   # FENIR's blood scent: two footprints
		for f in [Vector2(-5, 4), Vector2(5, -4)]:
			skill_box.draw_circle(ic + f, 4, ic_col)
			for t in 3:
				skill_box.draw_circle(ic + f + Vector2(-3 + t * 3, -6), 1.5, ic_col)
	elif icon == "leap":   # FENIR wolf leap: an arc with an arrow
		skill_box.draw_arc(ic + Vector2(0, 6), 10, PI, TAU, 10, ic_col, 2.5)
		skill_box.draw_line(ic + Vector2(10, 6), ic + Vector2(6, 1), ic_col, 2.5)
	elif icon == "ping":   # VEX's ping disc: a disc with scan rings
		skill_box.draw_circle(ic, 4, ic_col)
		skill_box.draw_arc(ic, 8, 0, TAU, 14, ic_col, 1.5)
		skill_box.draw_arc(ic, 12, -0.8, 0.8, 8, ic_col, 1.5)
		skill_box.draw_arc(ic, 12, PI - 0.8, PI + 0.8, 8, ic_col, 1.5)
	elif icon == "chain" or icon == "chain_dash":   # REEL: chain links with a hook
		for k in 3:
			skill_box.draw_arc(ic + Vector2(-9 + k * 7, -5 + k * 4), 4, 0, TAU, 10, ic_col, 2)
		skill_box.draw_line(ic + Vector2(7, 5), ic + Vector2(12, 11), ic_col, 2)
		skill_box.draw_arc(ic + Vector2(9, 12), 4, 0.3, PI + 0.6, 8, ic_col, 2)
	elif icon == "volt":   # MIGU's high speed: a lightning bolt
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(3, -12), ic + Vector2(-6, 1), ic + Vector2(0, 1), ic + Vector2(-3, 12), ic + Vector2(6, -2), ic + Vector2(0, -2)]), ic_col)
	elif icon == "wire":   # MIGU's shock wire: two posts and a zigzag
		skill_box.draw_line(ic + Vector2(-11, -6), ic + Vector2(-11, 8), ic_col, 3)
		skill_box.draw_line(ic + Vector2(11, -6), ic + Vector2(11, 8), ic_col, 3)
		skill_box.draw_polyline(PackedVector2Array([ic + Vector2(-11, -2), ic + Vector2(-5, 2), ic + Vector2(0, -3), ic + Vector2(5, 2), ic + Vector2(11, -2)]), ic_col, 2)
	elif icon == "fox":   # ASTRAT's mirage step: an arrow and a fox ghost behind it
		skill_box.draw_line(ic + Vector2(-2, 0), ic + Vector2(11, 0), ic_col, 3)
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(12, 0), ic + Vector2(6, -5), ic + Vector2(6, 5)]), ic_col)
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(-12, -7), ic + Vector2(-9, -2), ic + Vector2(-5, -7), ic + Vector2(-5, 3), ic + Vector2(-9, 7), ic + Vector2(-13, 3)]), Color(ic_col, 0.55))
	elif icon == "reaper":   # THANATOS's smoke grenade: a can and gray puffs
		skill_box.draw_rect(Rect2(ic + Vector2(-11, -2), Vector2(7, 12)), ic_col)
		skill_box.draw_circle(ic + Vector2(3, -3), 6, Color(0.75, 0.77, 0.8, 0.9))
		skill_box.draw_circle(ic + Vector2(9, 2), 5, Color(0.75, 0.77, 0.8, 0.8))
	elif icon == "angel":   # AZRAEL's wing jump: two little wings and an up arrow
		for sd in [-1, 1]:
			for k in 3:
				skill_box.draw_line(ic + Vector2(sd * 3, 2), ic + Vector2(sd * (9 + k * 2), -6 + k * 5), ic_col, 2)
		skill_box.draw_line(ic + Vector2(0, 8), ic + Vector2(0, -10), ic_col, 2)
	elif icon == "anubis":   # NEKHBET's jackal leap: an arc with sand grains
		skill_box.draw_arc(ic + Vector2(0, 8), 12, PI, TAU, 12, ic_col, 2)
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(12, 8), ic + Vector2(8, 2), ic + Vector2(15, 3)]), ic_col)
		for k in 3:
			skill_box.draw_circle(ic + Vector2(-12 + k * 4, 10 - k), 1.5, Color(ic_col, 0.7))
	elif icon == "sand":   # NEKHBET's sandstorm: wavy sand lines in a cone
		for k in 3:
			var y := -7.0 + k * 7.0
			var pts := PackedVector2Array()
			for j in 7:
				pts.append(ic + Vector2(-12 + j * 4, y + sin(j * 1.3 + k) * 2.0))
			skill_box.draw_polyline(pts, ic_col, 2)
	elif icon == "ward":   # AZRAEL's beacon: a golden dome with a light on top
		skill_box.draw_arc(ic + Vector2(0, 6), 11, PI, TAU, 14, ic_col, 2)
		skill_box.draw_line(ic + Vector2(-12, 6), ic + Vector2(12, 6), ic_col, 2)
		skill_box.draw_circle(ic + Vector2(0, -8), 3, ic_col)
	elif icon == "sweep":   # THANATOS's suppressive sweep: a short fan of shots
		for k in 3:
			var ang := -0.35 + k * 0.35
			skill_box.draw_line(ic + Vector2(-10, 0), ic + Vector2(-10, 0) + Vector2.from_angle(ang) * 22, ic_col, 2)
	elif icon == "foxfire":   # ASTRAT's foxfire: a flame
		skill_box.draw_circle(ic + Vector2(0, 3), 7, ic_col)
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(-6, 1), ic + Vector2(0, -12), ic + Vector2(6, 1)]), ic_col)
		skill_box.draw_circle(ic + Vector2(0, 4), 3, Color(1, 1, 0.7))
	elif icon == "toxic":   # HEZA's acid trap: a plate with a green drop
		skill_box.draw_rect(Rect2(ic + Vector2(-11, 5), Vector2(22, 5)), ic_col)
		skill_box.draw_colored_polygon(PackedVector2Array([ic + Vector2(0, -11), ic + Vector2(6, 0), ic + Vector2(0, 4), ic + Vector2(-6, 0)]), ic_col)
	elif icon == "miasma":   # HEZA's gas: a canister and a cloud
		skill_box.draw_rect(Rect2(ic + Vector2(-10, -4), Vector2(7, 14)), ic_col)
		skill_box.draw_circle(ic + Vector2(4, -4), 5, Color(ic_col, 0.7))
		skill_box.draw_circle(ic + Vector2(9, 1), 4, Color(ic_col, 0.7))
		skill_box.draw_circle(ic + Vector2(3, 3), 4, Color(ic_col, 0.7))
	elif icon == "void":   # NEXUS's black hole: a dark core with swirls
		skill_box.draw_circle(ic, 5, Color(0.03, 0.0, 0.08))
		skill_box.draw_arc(ic, 6, 0, TAU, 12, ic_col, 1.5)
		for k in 2:
			skill_box.draw_arc(ic, 9 + k * 3, k * 2.0, k * 2.0 + 3.0, 12, ic_col, 2)
	elif icon == "portal":   # NEXUS's spatial link: two portals
		skill_box.draw_arc(ic + Vector2(-7, 0), 6, 0, TAU, 12, ic_col, 2)
		skill_box.draw_arc(ic + Vector2(7, 0), 6, 0, TAU, 12, ic_col, 2)
		skill_box.draw_line(ic + Vector2(-3, -2), ic + Vector2(3, 2), ic_col, 1.5)
	elif icon == "grav":   # RIO's dampen field: a pulse pressing down
		for k in 3:
			skill_box.draw_arc(ic + Vector2(-6 + k * 5, 0), 6.0 + k * 2, -0.9, 0.9, 8, ic_col, 2)
		skill_box.draw_line(ic + Vector2(-10, 10), ic + Vector2(12, 10), ic_col, 2)
	elif icon == "anchor":   # RIO's grav anchor: rings around a dot
		skill_box.draw_circle(ic, 3, ic_col)
		for k in 2:
			skill_box.draw_arc(ic, 6 + k * 5, k * 1.5, k * 1.5 + 4.2, 12, ic_col, 2)
	elif icon == "slam":   # BASTION's leap-slam: a fist hitting the ground
		skill_box.draw_rect(Rect2(ic + Vector2(-6, -12), Vector2(12, 12)), ic_col)
		skill_box.draw_line(ic + Vector2(-12, 6), ic + Vector2(12, 6), ic_col, 3)
		for k in [-1, 1]:
			skill_box.draw_line(ic + Vector2(k * 8, 2), ic + Vector2(k * 13, -4), ic_col, 2)
	elif icon == "darkstep":   # ANNIE's dark step: speed lines and a shadow
		skill_box.draw_circle(ic + Vector2(5, 0), 6, ic_col)
		for i in 3:
			skill_box.draw_line(ic + Vector2(-12, -6 + i * 6), ic + Vector2(-2, -6 + i * 6), ic_col, 2.5)
	elif icon == "rend":   # FENIR wolf: three claw marks
		for i in 3:
			skill_box.draw_line(ic + Vector2(-8 + i * 6, -9), ic + Vector2(-4 + i * 6, 9), ic_col, 2.5)
	elif icon == "howl":   # FENIR's howl: sound rings
		skill_box.draw_circle(ic + Vector2(-6, 0), 3, ic_col)
		for i in 3:
			skill_box.draw_arc(ic + Vector2(-6, 0), 6.0 + i * 4, -0.9, 0.9, 8, ic_col, 2)
	elif icon == "camera":   # ASSOX's camera eye
		skill_box.draw_arc(ic, 10, 0, TAU, 18, ic_col, 2)
		ShopScreen.draw_ability_icon(skill_box, "eyes", ic, ic_col, 0.3)
	elif icon == "shroom":   # NAYAR's toxic mushroom
		skill_box.draw_rect(Rect2(ic + Vector2(-3, -1), Vector2(6, 10)), Color(0.95, 0.95, 0.85) if is_ready else ic_col)
		skill_box.draw_circle(ic + Vector2(0, -2), 9, Color(0.6, 0.25, 0.7) if is_ready else ic_col.darkened(0.2))
		skill_box.draw_circle(ic + Vector2(-3, -5), 2, Color(0.8, 1.0, 0.3))
		skill_box.draw_circle(ic + Vector2(4, -3), 2, Color(0.8, 1.0, 0.3))
	elif icon == "grenade":
		skill_box.draw_circle(ic, 7, ic_col.darkened(0.4))
		skill_box.draw_rect(Rect2(ic + Vector2(-2, -11), Vector2(4, 5)), ic_col)
	else:
		ShopScreen.draw_ability_icon(skill_box, icon, ic, ic_col, 0.45)
	var f := ThemeDB.fallback_font
	var t: String = ("%s  %s" % [key, nm]) if is_ready else ("%s  %ds" % [nm, ceili(cd)])
	skill_box.draw_string_outline(f, r.position + Vector2(32, 23), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color.BLACK)
	skill_box.draw_string(f, r.position + Vector2(32, 23), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE if is_ready else Color(0.75, 0.75, 0.75))


# ---------- first-person view (V) ----------

func _fps_wanted() -> bool:
	return true   # person: no more 2D top-down view, always first person


func _apply_view() -> void:
	var on := _fps_wanted()
	if on and view3d == null:
		view3d = View3D.new()
		add_child(view3d)
		view3d.setup(self)
	if view3d:
		view3d.visible = on
	if on and not Unit.fps:
		var me = _local_unit()
		if me:
			Unit.fps_yaw = me.aim_dir.angle()
	Unit.fps = on
	crosshair.visible = on
	visible = not on   # the old 2D map is hidden behind the 3D view: don't draw it (much faster)
	if fps_check:
		fps_check.set_pressed_no_signal(on)


## Every frame: move the 3D camera, and keep the mouse locked while you play.
func _update_view() -> void:
	if cam2d:   # top-down: follow you (or the teammate you watch)
		var fu = spectate_target()
		if fu == null:
			fu = _local_unit()
		if fu:
			cam2d.position = fu.global_position
	if Unit.fps and not _fps_wanted():   # a touch screen was used: back to top-down
		_apply_view()
	if not Unit.fps:
		spec_label.visible = false
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	view3d.refresh()
	_update_spectate()
	mouse_check_t -= get_process_delta_time()
	if mouse_check_t <= 0:   # the Mouse slider in the Esc MENU
		mouse_check_t = 0.5
		mouse_mult = maxf(Settings.get_value("mouse", 50), 5) / 50.0
	var lock := not picking and not settings.visible and not game_over and DisplayServer.window_is_focused() and not recall_ui_open() and not sf_buy_open() and not Unit.chatting
	var want := Input.MOUSE_MODE_CAPTURED if lock else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != want:
		Input.mouse_mode = want
	var me_s = _local_unit()
	var was := scoped
	scoped = lock and me_s != null and me_s.alive and me_s.sub_t <= 0 and spectate_target() == null \
			and Guns.get_gun(Guns.slot_gun(Unit.gun_slot)).get("scope", false) \
			and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var was_ads := ads
	ads = lock and me_s != null and me_s.alive and me_s.sub_t <= 0 and spectate_target() == null \
			and Guns.get_gun(Guns.slot_gun(Unit.gun_slot)).get("ads", false) and me_s.reload_t <= 0 \
			and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var was_aim := aim
	aim = lock and me_s != null and me_s.alive and me_s.sub_t <= 0 and spectate_target() == null \
			and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and me_s.aiming({"scope": true})
	if Engine.has_meta("force_aim") and me_s != null:   # test hook
		aim = me_s.aiming({"scope": true})
	if was_aim != aim:
		crosshair.queue_redraw()
	if Engine.has_meta("force_ads") and me_s != null:   # test hook
		ads = Guns.get_gun(Guns.slot_gun(Unit.gun_slot)).get("ads", false)
	if was != scoped or was_ads != ads:
		crosshair.queue_redraw()
	crosshair.visible = lock and spectate_target() == null


## While you are dead: the living teammate the camera follows (null if none).
func spectate_target():
	var me = _local_unit()
	if me == null or me.alive or game_over:
		return null
	var mates := []
	for u in units:
		if u != me and u.team == me.team and u.alive and not u.gone:
			mates.append(u)
	if mates.is_empty():
		return null
	return mates[posmod(spec_idx, mates.size())]


func _update_spectate() -> void:
	var w = spectate_target() if Unit.fps else null
	var me0 = _local_unit()
	var reb: bool = me0 != null and not me0.alive and me0.reb_window > 0 and not game_over
	spec_label.visible = w != null or reb
	if reb and w == null:
		spec_label.text = "PRESS X: SANDS OF REBIRTH  (%.1fs)" % me0.reb_window
	if w:
		var me = _local_unit()
		spec_label.text = ("PRESS X: SANDS OF REBIRTH  (%.1fs)\n" % me.reb_window if reb else "") + ((("WATCHING  %s     back next round\nclick: next teammate" % w.board_name) if plant else ("WATCHING  %s     revive in %ds\nclick: next teammate" % [w.board_name, ceili(maxf(me.respawn_t, 0.0))])))


func _input(event: InputEvent) -> void:
	# guns: 1 = big gun, 2 = small gun, mouse wheel = switch
	if not recall_ui_open() and not picking and not settings.visible and not Unit.chatting:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode == KEY_1:
				Unit.gun_slot = 0
			elif event.physical_keycode == KEY_2:
				Unit.gun_slot = 1
			elif event.physical_keycode == KEY_3:
				Unit.gun_slot = 2
		if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED \
				and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			Unit.gun_slot = (Unit.gun_slot + (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else 2)) % 3
	if event is InputEventMouseButton and event.pressed and spectate_target() != null:
		if event.button_index == MOUSE_BUTTON_LEFT:
			spec_idx += 1
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			spec_idx -= 1
	if Unit.fps and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var ms := MOUSE_SPEED * mouse_mult * (0.3 if scoped else (0.65 if ads else (0.8 if aim else 1.0)))   # slower turning in the scope
		Unit.fps_yaw = wrapf(Unit.fps_yaw + event.relative.x * ms, -PI, PI)
		Unit.fps_pitch = clampf(Unit.fps_pitch - event.relative.y * ms, deg_to_rad(-75), deg_to_rad(80))


func _exit_tree() -> void:
	Unit.chatting = false
	Unit.fps = false
	Guns.round_on = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _draw_energy() -> void:
	for u in units:
		if u.is_player and u.is_local():
			if not u.alive or game_over:
				return
			var r := Rect2(Vector2.ZERO, energy_bar.size)
			var c := Color(0.55, 0.55, 0.6) if u.tired else Color(1, 0.8, 0.15)
			energy_bar.draw_rect(r, Color(0, 0, 0, 0.6))
			energy_bar.draw_rect(Rect2(r.position, Vector2(r.size.x * u.energy, r.size.y)), c)
			energy_bar.draw_rect(r, Color(1, 1, 1, 0.7), false, 2)
			var f := ThemeDB.fallback_font
			var t := "ENERGY (Shift)" if not u.tired else "TIRED..."
			energy_bar.draw_string_outline(f, Vector2(0, 15), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, 4, Color.BLACK)
			energy_bar.draw_string(f, Vector2(0, 15), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, Color.WHITE)
			return



## Health bar: green when healthy, yellow, then red and blinking when low.
func _draw_health() -> void:
	var u = _local_unit()
	if u == null or not u.alive or game_over:
		hp_shown = u.max_hp()
		return
	var dt := get_process_delta_time()
	var ratio := clampf(float(u.hp) / u.max_hp(), 0.0, 1.0)
	if u.hp < hp_shown - 0.5:
		hp_flash = 0.25 if hp_shown - u.hp > 1 else hp_flash
	hp_shown = maxf(u.hp, hp_shown - 60.0 * dt) if u.hp < hp_shown else float(u.hp)
	hp_flash = maxf(0.0, hp_flash - dt)
	var r := Rect2(Vector2(34, 0), health_bar.size - Vector2(34, 0))
	var col := Color(0.3, 0.9, 0.35) if ratio > 0.6 else (Color(1.0, 0.8, 0.2) if ratio > 0.3 else Color(1.0, 0.25, 0.25))
	if ratio <= 0.3 and fmod(Time.get_ticks_msec() / 1000.0, 0.6) < 0.3:
		col = col.lightened(0.35)
	health_bar.draw_rect(r, Color(0, 0, 0, 0.65))
	health_bar.draw_rect(Rect2(r.position, Vector2(r.size.x * minf(hp_shown / u.max_hp(), 1.0), r.size.y)), Color(1, 1, 1, 0.75))
	health_bar.draw_rect(Rect2(r.position, Vector2(r.size.x * ratio, r.size.y)), col)
	for i in range(1, 4):   # ticks every 25 HP
		var x := r.position.x + r.size.x * i / 4.0
		health_bar.draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color(0, 0, 0, 0.35), 2)
	if hp_flash > 0:
		health_bar.draw_rect(r, Color(1, 0.2, 0.2, hp_flash * 2.4), false, 4)
	health_bar.draw_rect(r, Color(1, 1, 1, 0.8), false, 2)
	if u.armor > 0:   # BRUNO's shields: blue blocks above the bar, 50 HP each
		var n := ceili(u.armor / 50.0)
		var sw := 46.0
		for i in n:
			var part: float = clampf((u.armor - i * 50.0) / 50.0, 0.0, 1.0)
			var sr := Rect2(r.position.x + i * (sw + 4), r.position.y - 12, sw, 8)
			health_bar.draw_rect(sr, Color(0, 0, 0, 0.6))
			health_bar.draw_rect(Rect2(sr.position, Vector2(sw * part, 8)), Color(0.5, 0.85, 1.0))
			health_bar.draw_rect(sr, Color(1, 1, 1, 0.7), false, 1)
	# red cross icon
	health_bar.draw_rect(Rect2(4, 4, 26, 24), Color(0, 0, 0, 0.65))
	health_bar.draw_rect(Rect2(13, 7, 8, 18), Color(1, 0.3, 0.3))
	health_bar.draw_rect(Rect2(8, 12, 18, 8), Color(1, 0.3, 0.3))
	var f := ThemeDB.fallback_font
	var t := "%d / %d" % [u.hp, u.max_hp()] + ("   +%d shield" % ceili(u.armor) if u.armor > 0 else "")
	health_bar.draw_string_outline(f, Vector2(r.position.x, 23), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, 5, Color.BLACK)
	health_bar.draw_string(f, Vector2(r.position.x, 23), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, Color.WHITE)


## Top bar: each team's players (picture, name, revive time when dead),
## with the score and the time in the middle.
func _draw_top_bar() -> void:
	var f := ThemeDB.fallback_font
	var cx := COLS * TILE / 2.0
	var t := int(ceil(maxf(match_time, 0.0)))
	if swd:   # SWORDSMAN: 8 team boxes instead
		_draw_swd_bar(cx, f)
		if vote_t > 0 and not game_over:
			_draw_vote_panel(cx)
		return
	# middle box: blue score | time | red score
	var box := Rect2(cx - 105, 2, 210, 50)
	top_bar.draw_rect(box, Color(0.04, 0.05, 0.09, 0.85))
	top_bar.draw_rect(Rect2(box.position, Vector2(4, box.size.y)), TEAM_COLORS[0])
	top_bar.draw_rect(Rect2(box.end.x - 4, box.position.y, 4, box.size.y), TEAM_COLORS[1])
	top_bar.draw_string(f, Vector2(box.position.x + 8, 38), str(score[0]), HORIZONTAL_ALIGNMENT_CENTER, 50, 30, TEAM_COLORS[0].lightened(0.3))
	top_bar.draw_string(f, Vector2(box.end.x - 58, 38), str(score[1]), HORIZONTAL_ALIGNMENT_CENTER, 50, 30, TEAM_COLORS[1].lightened(0.3))
	top_bar.draw_string(f, Vector2(cx - 50, 30), "%d:%02d" % [t / 60, t % 60], HORIZONTAL_ALIGNMENT_CENTER, 100, 24, Color.WHITE)
	top_bar.draw_string(f, Vector2(cx - 50, 46), ("first to %d kills" if obo else "first to %d") % win_score, HORIZONTAL_ALIGNMENT_CENTER, 100, 11, Color(1, 1, 1, 0.6))
	if vote_t > 0 and not game_over:
		_draw_vote_panel(cx)
	for team in 2:
		var list := units.filter(func(u): return u.team == team and not u.gone)
		for i in list.size():
			var u = list[i]
			var x: float = cx - 145 - i * 64 if team == 0 else cx + 145 + i * 64
			_draw_portrait(u, Vector2(x, 0), f)
	if plant and not game_over:
		_draw_sf_hud(top_bar)


## The picture on the top board and the MVP card: the player's own avatar,
## or (if they never chose one) the mini face of the character they play.
var _faces := {}
func _pic_of(u) -> Texture2D:
	if u.avatar:
		return u.avatar
	var ch: String = Abilities.char_of(u.ability, u.board_name)
	if not _faces.has(ch):
		var path: String = ShopScreen.FACES.get(ch, "")
		_faces[ch] = load(path) if path != "" and ResourceLoader.exists(path) else null
	return _faces[ch]


func _draw_portrait(u, top: Vector2, f: Font) -> void:
	var dead: bool = not u.alive
	var card := Rect2(top.x - 30, top.y + 2, 60, 68)
	top_bar.draw_rect(card, Color(0.04, 0.05, 0.09, 0.8))
	var tc: Color = TEAM_COLORS[u.team]
	top_bar.draw_rect(Rect2(card.position.x, card.end.y - 3, card.size.x, 3), tc.darkened(0.6) if dead else tc)
	# picture: the soldier, like on the map
	var c := Vector2(top.x, top.y + 22)
	var body: Color = tc.darkened(0.7) if dead else tc
	var pic: Texture2D = _pic_of(u)
	if pic:
		top_bar.draw_circle(c, 17, body)
		top_bar.draw_texture_rect(pic, Rect2(c - Vector2(15, 15), Vector2(30, 30)), false, Color(0.3, 0.3, 0.3) if dead else Color.WHITE)
	else:
		top_bar.draw_circle(c, 15, body)
		top_bar.draw_line(c, c + Vector2(22, 0) if u.team == 0 else c + Vector2(-22, 0), Color(0.12, 0.12, 0.12, 0.6 if dead else 1.0), 5)
	if u.is_player and u.is_local():
		top_bar.draw_arc(c, 18, 0, TAU, 32, Color(1, 1, 1, 0.5 if dead else 1.0), 2)
	if dead:
		top_bar.draw_line(c + Vector2(-8, -8), c + Vector2(8, 8), Color(0, 0, 0, 0.7), 3)
		top_bar.draw_line(c + Vector2(8, -8), c + Vector2(-8, 8), Color(0, 0, 0, 0.7), 3)
	var name: String = u.board_name
	if name.length() > 8:
		name = name.substr(0, 7) + "."
	var nc := Color(0.5, 0.5, 0.55) if dead else Color.WHITE
	top_bar.draw_string(f, Vector2(card.position.x, top.y + 52), name, HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 12, nc)
	if dead and not game_over:
		top_bar.draw_string(f, Vector2(card.position.x, top.y + 66), ("OUT" if plant else "%ds" % int(ceil(maxf(u.respawn_t, 0.0)))), HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 13, Color(1, 0.45, 0.4))
	else:
		var ri: Dictionary = Abilities.role_of(u.role)
		top_bar.draw_string(f, Vector2(card.position.x, top.y + 65), ri.short, HORIZONTAL_ALIGNMENT_CENTER, card.size.x, 11, ri.color.darkened(0.5) if dead else ri.color)


func _return_flag(f) -> void:
	if f.carrier:
		f.carrier.carrying = null
	f.carrier = null
	f.state = "base"
	f.global_position = f.home


func drop_flag(f, pos: Vector2) -> void:
	f.carrier = null
	f.state = "dropped"
	f.return_t = 12.0
	f.global_position = pos
	show_msg("%s flag dropped!" % TEAM_NAMES[f.team])


func on_unit_died(u, killer = null) -> void:
	if plant and (is_host or not together) and not game_over:
		_sf_on_death(u, killer)
	# ONE BY ONE: every kill is a point, first to 20 wins.
	if obo and (is_host or not together) and not game_over and killer and is_instance_valid(killer) \
			and killer.team != u.team:
		score[killer.team] += 1
		_update_score()
		if score[killer.team] >= win_score:
			_end_match(killer.team)
	if killer and is_instance_valid(killer) and killer != u:
		# Double / triple kill: kills less than 4 seconds apart.
		var now := Time.get_ticks_msec()
		var streak: int = killer.get_meta("streak", 0)
		streak = streak + 1 if now - int(killer.get_meta("streak_ms", -99999)) < 4000 else 1
		killer.set_meta("streak", streak)
		killer.set_meta("streak_ms", now)
		_add_feed(units.find(killer), units.find(u), streak)
		if together and is_host:
			net_feed.rpc(units.find(killer), units.find(u), streak)
	if u.is_player:
		if together:
			show_msg("%s was hit!" % u.pname, 2.0)
		else:
			show_msg("You are down until the next round." if plant else "You were hit! Back in %d seconds..." % u.RESPAWN_TIME, 2.5)


const STREAK_NAMES := {2: "DOUBLE KILL!", 3: "TRIPLE KILL!", 4: "QUAD KILL!"}


## 2 double, 3 triple, 4 quad, 5 mega, 6 ace, 7 = ACE 1, 8 = ACE 2 ... up to ACE 100.
func _streak_name(n: int) -> String:
	if n == 5:
		return "MEGA KILL!"
	if n == 6:
		return "ACE!"
	if n >= 7:
		return "ACE %d!" % mini(n - 6, 100)
	return STREAK_NAMES.get(n, "")


func _add_feed(ki: int, vi: int, streak: int) -> void:
	if ki < 0 or vi < 0 or ki >= units.size() or vi >= units.size():
		return
	var k = units[ki]
	var v = units[vi]
	feed.append({"k": k.board_name, "kt": k.team, "v": v.board_name, "vt": v.team,
			"tag": _streak_name(streak), "t": 6.0})
	if feed.size() > 5:
		feed.pop_front()
	if k.is_player and k.is_local() and streak >= 2:
		streak_label.text = _streak_name(streak)
		streak_t = STREAK_WINDOW   # the line starts full again
		sfx.play("score")



## The 4-second line under DOUBLE KILL: kill again before it is empty.
func _draw_streak_bar() -> void:
	if streak_t <= 0:
		return
	var a := clampf(streak_t * 3.0, 0.0, 1.0)
	var r := Rect2(Vector2.ZERO, streak_bar.size)
	streak_bar.draw_rect(r, Color(0, 0, 0, 0.6 * a))
	var w := r.size.x * streak_t / STREAK_WINDOW
	streak_bar.draw_rect(Rect2((r.size.x - w) / 2.0, 0, w, r.size.y), Color(1, 0.85, 0.25, a))
	streak_bar.draw_rect(r, Color(1, 1, 1, 0.8 * a), false, 2)


## Friend: the host says someone got a kill.
@rpc("authority", "reliable")
func net_feed(ki: int, vi: int, streak: int) -> void:
	_add_feed(ki, vi, streak)


func _draw_feed() -> void:
	var f := ThemeDB.fallback_font
	var y := 0.0
	for e in feed:
		var a := clampf(e.t, 0.0, 1.0)
		var line: String = "%s  >  %s" % [e.k, e.v]
		var w := f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 16
		if e.tag != "":
			w += f.get_string_size("  " + e.tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var x := feed_view.size.x - w
		feed_view.draw_rect(Rect2(x, y, w, 24), Color(0, 0, 0, 0.55 * a))
		var kx := x + 8
		feed_view.draw_string(f, Vector2(kx, y + 17), e.k, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(TEAM_COLORS[e.kt].lightened(0.25), a))
		kx += f.get_string_size(e.k, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		feed_view.draw_string(f, Vector2(kx, y + 17), "  >  ", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.8 * a))
		kx += f.get_string_size("  >  ", HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		feed_view.draw_string(f, Vector2(kx, y + 17), e.v, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(TEAM_COLORS[e.vt].lightened(0.25), a))
		kx += f.get_string_size(e.v, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		if e.tag != "":
			feed_view.draw_string(f, Vector2(kx, y + 17), "  " + e.tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.85, 0.25, a))
		y += 28


# ---------- mini-map (top left): walls, flags, your team ----------

func _draw_minimap() -> void:
	if grid.is_empty():
		return
	var sc := minimap.size.x / mcols
	if minimap_tex == null:
		var img := Image.create(mcols, mrows, false, Image.FORMAT_RGBA8)
		for y in mrows:
			for x in mcols:
				img.set_pixel(x, y, Color(0.55, 0.55, 0.6, 0.9) if grid[y][x] == "#" else Color(0.05, 0.06, 0.1, 0.7))
		minimap_tex = ImageTexture.create_from_image(img)
	minimap.draw_texture_rect(minimap_tex, Rect2(Vector2.ZERO, minimap.size), false)
	minimap.draw_rect(Rect2(Vector2.ZERO, minimap.size), Color(1, 1, 1, 0.5), false, 1)
	var gme = _local_unit()
	if gme and gme.alive and (grav_hides_map(gme) or in_forest_lost(gme)):   # RIO's gravity / ASTRAT's forest: my mini-map goes dark
		minimap.draw_rect(Rect2(Vector2.ZERO, minimap.size), Color(0.08, 0.04, 0.16, 0.92))
		var grng := RandomNumberGenerator.new()
		grng.seed = Time.get_ticks_msec() / 80
		for i in 40:
			minimap.draw_rect(Rect2(Vector2(grng.randf() * minimap.size.x, grng.randf() * minimap.size.y), Vector2(grng.randf_range(4, 18), 2)), Color(0.6, 0.5, 1.0, 0.35))
		var gfn := ThemeDB.fallback_font
		minimap.draw_string(gfn, Vector2(6, minimap.size.y / 2 + 5), "NO SIGNAL", HORIZONTAL_ALIGNMENT_CENTER, minimap.size.x - 12, 14, Color(0.75, 0.65, 1.0))
		return
	var k := sc / TILE
	for i in flags.size():
		if not flags[i].visible:
			continue
		var fp: Vector2 = flags[i].global_position * k
		minimap.draw_rect(Rect2(fp - Vector2(4, 4), Vector2(8, 8)), Color.BLACK)
		minimap.draw_rect(Rect2(fp - Vector2(3, 3), Vector2(6, 6)), TEAM_COLORS[i].lightened(0.2))
	if plant and (PLANT_SITES.has(map_name) or ROUND_SITES.has(map_name)):   # FLAG PLANT: the A / B spots
		var sfn := ThemeDB.fallback_font
		for sk in 2:
			var sp: Vector2 = site_pos(sk) * k
			minimap.draw_arc(sp, SITE_R * TILE * k, 0, TAU, 24, Color(1, 0.85, 0.3, 0.9), 1.5)
			minimap.draw_string(sfn, sp + Vector2(-4, 5), "AB"[sk], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.9, 0.4))
		_draw_sf_minimap(k, _my_team())
	for p in potions:   # healing potions: green +
		if p.wait <= 0:
			var pp: Vector2 = p.pos * k
			minimap.draw_rect(Rect2(pp - Vector2(1.5, 4), Vector2(3, 8)), Color(0.4, 1, 0.5))
			minimap.draw_rect(Rect2(pp - Vector2(4, 1.5), Vector2(8, 3)), Color(0.4, 1, 0.5))
	var mine := _my_team()
	for u in units:
		if u.team != mine or not u.alive or u.gone:
			continue
		var p: Vector2 = u.global_position * k
		if u.is_player and u.is_local():
			minimap.draw_circle(p, 4.5, Color.WHITE)
			minimap.draw_circle(p, 3, TEAM_COLORS[mine])
		else:
			minimap.draw_circle(p, 3, TEAM_COLORS[mine].lightened(0.3))
	_draw_spotted(k, mine)


# ---------- MINI-MAP VISION ----------
# An enemy shows on the mini-map only while someone on my team can see them.
# When they are lost, a "?" stays where they were last seen for a few seconds.
const SPOT_RANGE := 800.0
const LOST_TIME := 3.0
var last_seen := {}   # enemy unit -> [last seen position, seconds since lost]


func _team_sees(e, team: int) -> bool:
	if not e.alive or e.gone or e.ghost_t > 0 or e.sub_t > 0:
		return false
	if e.reveal_t > 0 and e.team != team:   # VEX's ping disc found them
		return true
	var space := get_world_2d().direct_space_state
	for u in units:
		if u.team != team or not u.alive or u.gone or u.blind_t > 0:
			continue
		if u.global_position.distance_to(e.global_position) > SPOT_RANGE:
			continue
		var q := PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)
		if space.intersect_ray(q).is_empty():
			return true
	return false


func _draw_spotted(k: float, mine: int) -> void:
	var dt := get_process_delta_time()
	var f := ThemeDB.fallback_font
	var red: Color = TEAM_COLORS[1 - mine].lightened(0.25)
	for e in units:
		if e.team == mine:
			continue
		if _team_sees(e, mine):
			last_seen[e] = [e.global_position, 0.0]
			var p: Vector2 = e.global_position * k
			minimap.draw_circle(p, 4, Color.BLACK)
			minimap.draw_circle(p, 3, red)
		elif last_seen.has(e):
			last_seen[e][1] += dt
			if last_seen[e][1] > LOST_TIME or not e.alive:
				last_seen.erase(e)
				continue
			var a: float = 1.0 - float(last_seen[e][1]) / LOST_TIME * 0.6
			var lp: Vector2 = last_seen[e][0] * k
			minimap.draw_string_outline(f, lp + Vector2(-4, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0, 0, 0, a))
			minimap.draw_string(f, lp + Vector2(-4, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(red, a))


# ---------- HUD ----------

func _make_label(size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(COLS * TILE, 40)
	return l


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2   # above the first-person 3D view
	add_child(layer)
	crosshair = Control.new()
	crosshair.set_anchors_preset(Control.PRESET_FULL_RECT)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crosshair.draw.connect(func():
		var c := Vector2(COLS * TILE / 2.0, ROWS * TILE / 2.0)
		if ads:   # NOVA's scope (person: like a rifle scope): a round lens, dark rim, thin cross and a red dot
			var k: float = view3d.vm_ads if view3d else 1.0
			if k < 0.9:   # still raising the gun to the eye
				crosshair.draw_circle(c, 2.5, Color(1.0, 0.2, 0.15))
				return
			var rr := 250.0
			crosshair.draw_arc(c, rr + 600, 0, TAU, 96, Color(0.02, 0.02, 0.03, 0.97), 1200)
			crosshair.draw_arc(c, rr + 6, 0, TAU, 96, Color(0.15, 0.15, 0.17), 14)
			crosshair.draw_arc(c, rr - 2, 0, TAU, 96, Color(0.5, 0.75, 0.9, 0.35), 3)
			crosshair.draw_circle(c, rr - 4, Color(0.55, 0.8, 1.0, 0.05))   # a faint blue lens glint
			var ylw := Color(1.0, 0.88, 0.15)   # person: yellow crosshair when aiming (NOVA, HAWK)
			for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				crosshair.draw_line(c + d * 12, c + d * (rr - 4), ylw, 1.5)
				crosshair.draw_line(c + d * (rr - 60), c + d * (rr - 4), ylw, 4)
			crosshair.draw_circle(c, 2.5, ylw)
			return
		if scoped:   # sniper scope: dark around a round lens, thin lines, red dot
			var rr := 300.0
			var hk: bool = Guns.slot_gun(Unit.gun_slot) == "hawk"
			var lc := Color(1.0, 0.88, 0.15) if hk else Color(0, 0, 0, 0.85)   # person: HAWK's cross is yellow
			crosshair.draw_arc(c, rr + 600, 0, TAU, 96, Color.BLACK, 1200)
			crosshair.draw_arc(c, rr, 0, TAU, 96, Color(0.1, 0.1, 0.1), 6)
			crosshair.draw_line(c + Vector2(-rr, 0), c + Vector2(rr, 0), lc, 1.5)
			crosshair.draw_line(c + Vector2(0, -rr), c + Vector2(0, rr), lc, 1.5)
			for k in [-2, -1, 1, 2]:
				crosshair.draw_line(c + Vector2(k * 40, -6), c + Vector2(k * 40, 6), lc if hk else Color.BLACK, 1.5)
			crosshair.draw_circle(c, 2.5, lc if hk else Color(1, 0.15, 0.15))
			return
		if aim:   # aiming without a scope (person): a small red-dot reticle, no zoom lens
			crosshair.draw_arc(c, 11, 0, TAU, 32, Color(0, 0, 0, 0.7), 4)
			crosshair.draw_arc(c, 11, 0, TAU, 32, Color(1.0, 0.25, 0.2), 2)
			for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				crosshair.draw_line(c + d * 14, c + d * 22, Color(1.0, 0.25, 0.2), 2)
			crosshair.draw_circle(c, 2.5, Color(1.0, 0.25, 0.2))
			return
		for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			crosshair.draw_line(c + d * 5, c + d * 14, Color.BLACK, 4)
			crosshair.draw_line(c + d * 5, c + d * 14, Color.WHITE, 2)
		crosshair.draw_circle(c, 2, Color.WHITE))
	crosshair.visible = false
	layer.add_child(crosshair)
	spec_label = _make_label(20)
	spec_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spec_label.size = Vector2(COLS * TILE, 60)
	spec_label.position = Vector2(0, ROWS * TILE - 150)
	spec_label.visible = false
	layer.add_child(spec_label)
	score_label = _make_label(26)
	score_label.position = Vector2(0, -4)
	score_label.visible = false   # the top bar draws the score now
	layer.add_child(score_label)
	top_bar = Control.new()
	top_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.draw.connect(_draw_top_bar)
	layer.add_child(top_bar)

	msg_label = _make_label(30)
	msg_label.size = Vector2(COLS * TILE, 120)
	msg_label.position = Vector2(0, 90)
	layer.add_child(msg_label)

	hint_label = _make_label(22)
	hint_label.position = Vector2(0, ROWS * TILE / 2.0 + 120)   # under the flag timeline, not over the energy bar
	hint_label.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	layer.add_child(hint_label)

	rp_label = _make_label(26)
	rp_label.size = Vector2(COLS * TILE, 80)
	rp_label.position = Vector2(0, 220)
	layer.add_child(rp_label)

	var help := _make_label(16)
	help_label = help
	help.position = Vector2(0, ROWS * TILE - 38)
	_update_help(Abilities.my_ability())
	layer.add_child(help)
	feed_view = Control.new()
	feed_view.position = Vector2(COLS * TILE - 470, 124)
	feed_view.size = Vector2(460, 150)
	feed_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feed_view.draw.connect(_draw_feed)
	layer.add_child(feed_view)
	streak_label = _make_label(44)
	streak_label.position = Vector2(0, 200)
	streak_label.add_theme_color_override("font_color", Color(1, 0.85, 0.25))
	layer.add_child(streak_label)
	streak_bar = Control.new()
	streak_bar.position = Vector2(COLS * TILE / 2.0 - 150, 258)
	streak_bar.size = Vector2(300, 12)
	streak_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	streak_bar.draw.connect(_draw_streak_bar)
	layer.add_child(streak_bar)
	minimap = Control.new()
	minimap.position = Vector2(8, 78)
	minimap.size = Vector2(mcols, mrows) * 3.0
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.draw.connect(_draw_minimap)
	layer.add_child(minimap)
	skill_box = Control.new()
	skill_box.position = Vector2(COLS * TILE / 2.0 + 122, ROWS * TILE - 76)
	skill_box.size = Vector2(450, 34)
	skill_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skill_box.draw.connect(_draw_skill_box)
	layer.add_child(skill_box)
	# your two guns, above the skills: 1 big, 2 small (the one in your hands is lit)
	gun_box = Control.new()
	gun_box.position = Vector2(COLS * TILE - 380, ROWS * TILE - 118)
	gun_box.size = Vector2(368, 34)
	gun_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_box.draw.connect(_draw_gun_box)
	layer.add_child(gun_box)
	energy_bar = Control.new()
	energy_bar.position = Vector2(COLS * TILE / 2.0 - 110, ROWS * TILE - 64)
	energy_bar.size = Vector2(220, 20)
	energy_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	energy_bar.draw.connect(_draw_energy)
	layer.add_child(energy_bar)
	health_bar = Control.new()
	health_bar.position = Vector2(COLS * TILE / 2.0 - 362, ROWS * TILE - 74)
	health_bar.size = Vector2(240, 32)
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_bar.draw.connect(_draw_health)
	layer.add_child(health_bar)
	_build_settings(layer)
	banner = Control.new()
	banner.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.draw.connect(_draw_banner)
	layer.add_child(banner)
	layer.move_child(banner, settings.get_index())   # under the Esc menu
	next_btn = _menu_button("NEXT", Color(1, 0.85, 0.3))
	next_btn.position = Vector2(COLS * TILE / 2.0 - 95, ROWS * TILE - 120)
	next_btn.visible = false
	next_btn.pressed.connect(_on_next)
	layer.add_child(next_btn)
	layer.move_child(next_btn, settings.get_index())   # under the Esc menu
	leave_btn = _menu_button("LEAVE (L)", Color(1, 0.45, 0.4))
	leave_btn.position = Vector2(COLS * TILE - 230, ROWS * TILE - 120)
	leave_btn.visible = false
	leave_btn.pressed.connect(_leave_match)
	layer.add_child(leave_btn)
	layer.move_child(leave_btn, settings.get_index())
	sfx = Sfx.new()
	add_child(sfx)

	board = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.03, 0.04, 0.08, 0.88)
	st.border_color = Color(1, 0.95, 0.5)
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(18)
	board.add_theme_stylebox_override("panel", st)
	board.visible = false
	layer.add_child(board)


func _update_score() -> void:
	var t := int(ceil(match_time))
	score_label.text = "%s      %d:%02d      (first to %d)" % [_score_line(), t / 60, t % 60, win_score]


func show_msg(text: String, secs := 2.5) -> void:
	print(text.replace("\n", " "))
	msg_label.text = text
	msg_timer = secs
	if together and is_host:
		net_msg.rpc(text, secs)


func _process(delta: float) -> void:
	_chat_tick(delta)
	if plant:
		_sf_process(delta)
	if fx_layer == null:
		fx_layer = Node2D.new()
		fx_layer.z_index = 6
		fx_layer.draw.connect(_draw_blasts)
		fx_layer.draw.connect(_draw_chains)
		add_child(fx_layer)
	for b in blasts:
		b[1] += delta
	blasts = blasts.filter(func(b): return b[1] < 0.45)
	_update_zones(delta)
	_update_critters(delta)
	_update_arena()
	_update_waves(delta)
	_update_souls(delta)
	for t in tracers:
		t[4] -= delta
	tracers = tracers.filter(func(t): return t[4] > 0)
	_update_chains(delta)
	_update_recall_ui(delta)
	fx_layer.queue_redraw()
	_update_view()
	top_bar.queue_redraw()
	skill_box.queue_redraw()
	if gun_box:
		gun_box.queue_redraw()
	minimap.queue_redraw()
	for e in feed:
		e.t -= delta
	feed = feed.filter(func(e): return e.t > 0)
	feed_view.queue_redraw()
	if streak_t > 0:
		streak_t -= delta
		streak_label.modulate.a = clampf(streak_t * 3.0, 0.0, 1.0)
		if streak_t <= 0:   # no kill in time: the streak starts again
			streak_label.text = ""
		streak_bar.queue_redraw()
	energy_bar.queue_redraw()
	health_bar.queue_redraw()
	# Kill board: show while Tab is held, and at the end of the match.
	_update_score()
	_sounds()
	if game_over:
		end_t += delta
		banner.queue_redraw()
		if Input.is_action_just_pressed("ui_accept") and end_step < 2 and not settings.visible:
			_on_next()
	var show_board: bool = Input.is_physical_key_pressed(KEY_TAB) or TouchControls.state.board \
			or (game_over and end_step >= 2)
	if show_board:
		board_t -= delta
		if board_t <= 0 or not board.visible:
			board_t = 0.25
			_fill_board()
	board.visible = show_board
	if msg_timer > 0:
		msg_timer -= delta
		if msg_timer <= 0:
			msg_label.text = ""


# ---------- sounds ----------
# A sound plays when something changes, so friends hear the same as the host.
var snd_hp := {}
var snd_flags := ["base", "base", "base", "base", "base", "base", "base", "base"]
var snd_score := [0, 0]
var snd_bullets := 0
var snd_red := 0
var snd_shots := 0
var snd_red_shots := 0
var snd_sun := 0
var snd_sun_shots := 0
var snd_pots := [0.0, 0.0]

func _sounds() -> void:
	var bl: Array = net_bullets if (together and not is_host) else get_tree().get_nodes_in_group("bullets")
	var bullets: int = bl.size()
	var red := 0   # DEATH skin bullets: they get the reaper sound
	var sun := 0   # HYDROX skin bullets: the pyramid echo
	for b in bl:
		var tn: String = (b[9] if b is Array and b.size() > 9 else (b.tint if b is Node else ""))
		if tn == "red":
			red += 1
		elif tn == "sun":
			sun += 1
	var shots: int = tracers.size()   # sniper shots (instant, no bullet)
	var red_shots := 0
	var sun_shots := 0
	for t in tracers:
		if t.size() > 5 and t[5] == "red":
			red_shots += 1
		elif t.size() > 5 and t[5] == "sun":
			sun_shots += 1
	if red > snd_red or (shots > snd_shots and red_shots > snd_red_shots):
		sfx.play("reap")
	elif sun > snd_sun or (shots > snd_shots and sun_shots > snd_sun_shots):
		sfx.play("pyramid")
	elif bullets > snd_bullets or shots > snd_shots:
		sfx.play("shoot")
	snd_bullets = bullets
	snd_red = red
	snd_shots = shots
	snd_red_shots = red_shots
	snd_sun = sun
	snd_sun_shots = sun_shots
	var hurt := false
	for u in units:
		var old: int = snd_hp.get(u, u.hp)
		if u.hp < old:
			hurt = true
		snd_hp[u] = u.hp
	if hurt:
		sfx.play("hit")
	var me = _local_unit()
	if me and (me.skill_cd > snd_skill_cd + 0.5 or me.skill2_cd > snd_skill2_cd + 0.5):
		sfx.play("potion")   # I used my ability
	if me:
		snd_skill_cd = me.skill_cd
		snd_skill2_cd = me.skill2_cd
	for i in flags.size():
		if flags[i].state == "carried" and snd_flags[i] != "carried":
			sfx.play("take")
		snd_flags[i] = flags[i].state
	if score != snd_score and not game_over:
		sfx.play("score")
	snd_score = score.duplicate()
	for i in potions.size():
		if potions[i].wait > snd_pots[i] + 1.0:
			sfx.play("potion")
		snd_pots[i] = potions[i].wait


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_ENTER or event.physical_keycode == KEY_KP_ENTER) \
			and not Unit.chatting and not settings.visible and not picking:
		_chat_open(event.shift_pressed)   # person: Enter = team chat, Shift + Enter = chat to everyone
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and _recall_key(event.physical_keycode):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and vote_t > 0 and my_vote == 0 and not game_over \
			and (event.physical_keycode == KEY_Y or event.physical_keycode == KEY_N):
		_cast_vote(event.physical_keycode == KEY_Y)
		get_viewport().set_input_as_handled()
		return
	if plant and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_C and not game_over:
		sf_c_key()   # STORM FLAG: C = take the flag in my hands / put it away
		get_viewport().set_input_as_handled()
		return
	if plant and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V and not game_over:
		sf_v_key()   # STORM FLAG: V = drop / pick up a gun
		get_viewport().set_input_as_handled()
		return
	if plant and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_B and not game_over:
		_sf_toggle_buy()   # STORM FLAG: B = buy menu
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_Y and not game_over and view3d != null:
		view3d.inspect()   # Y: inspect your weapon
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		# R works only when the game is over.
		if event.physical_keycode == KEY_R and game_over:
			if not together:
				get_tree().reload_current_scene()   # new match: new map, new bots
			elif Engine.get_meta("ranked", false) or Engine.get_meta("normal", false):
				# Ranked / Normal: look for a NEW match with new enemies.
				Engine.set_meta("auto_search", true)
				multiplayer.multiplayer_peer.close()
				multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
				get_tree().change_scene_to_file("res://party.tscn")
			else:
				# Together: back to the room screen to host or join a new room.
				multiplayer.multiplayer_peer.close()
				multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
				get_tree().change_scene_to_file("res://lobby.tscn")
		elif event.physical_keycode == KEY_L and game_over:
			_leave_match()
		elif event.physical_keycode == KEY_ESCAPE:
			_toggle_settings()


# ---------- settings menu (Esc) ----------
var settings: PanelContainer
var feed := []             # kill feed: [{k, kt, v, vt, tag, t}], newest last
var feed_view: Control
var streak_label: Label    # big "DOUBLE KILL!" for your own kills
var streak_t := 0.0      # seconds left to get the next kill (4 s line)
var streak_bar: Control
const STREAK_WINDOW := 4.0
var minimap: Control
var view3d = null           # first-person 3D view (V)
var crosshair: Control
var spec_label: Label
var spec_idx := 0
const MOUSE_SPEED := 0.0035
var mouse_mult := 1.0
var mouse_check_t := 0.0
var skill_box: Control      # F ability and its cooldown, bottom of the screen
var snd_skill_cd := 0.0
var snd_skill2_cd := 0.0
var minimap_tex: ImageTexture
var settings_note: Label
var fps_check: CheckButton


func _build_settings(layer: CanvasLayer) -> void:
	settings = PanelContainer.new()
	settings.process_mode = Node.PROCESS_MODE_ALWAYS   # works while Single is paused
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.07, 0.12, 0.96)
	st.border_color = Color(1, 0.95, 0.5)
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(28)
	settings.add_theme_stylebox_override("panel", st)
	settings.custom_minimum_size = Vector2(460, 0)
	settings.position = Vector2(COLS * TILE / 2.0 - 230, 100)
	settings.visible = false
	layer.add_child(settings)
	# While Single is paused this game node sleeps, so Esc is caught here instead.
	var esc := EscCatcher.new()
	esc.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	esc.pressed.connect(_toggle_settings)
	layer.add_child(esc)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	settings.add_child(v)
	var title := _make_label(36)
	title.text = "MENU"
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	v.add_child(title)
	settings_note = _make_label(17)
	settings_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(settings_note)
	v.add_child(_slider_row("Sound", "sound", 80))
	v.add_child(_slider_row("Music", "music", 60))
	v.add_child(_slider_row("Mouse", "mouse", 50))
	if not OS.has_feature("web"):
		var fs := CheckButton.new()
		fs.text = "Fullscreen"
		fs.add_theme_font_size_override("font_size", 22)
		fs.button_pressed = Settings.get_value("fullscreen", false)
		fs.toggled.connect(func(on): Settings.set_value("fullscreen", on))
		v.add_child(fs)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var leave := _menu_button("LEAVE", Color(1, 0.35, 0.35))
	leave.pressed.connect(_exit_game)
	row.add_child(leave)
	var stay := _menu_button("STAY", Color(0.3, 0.85, 0.4))
	stay.pressed.connect(_toggle_settings)
	row.add_child(stay)


## A "Sound 80%" slider row for the Esc MENU.
func _slider_row(text: String, key: String, default: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(90, 0)
	l.add_theme_font_size_override("font_size", 22)
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = 0
	sl.max_value = 100
	sl.step = 5
	sl.value = Settings.get_value(key, default)
	sl.custom_minimum_size = Vector2(220, 30)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sl)
	var pct := Label.new()
	pct.text = "%d%%" % sl.value
	pct.add_theme_font_size_override("font_size", 20)
	row.add_child(pct)
	sl.value_changed.connect(func(val):
		pct.text = "%d%%" % val
		Settings.set_value(key, int(val)))
	return row


class EscCatcher extends Node:
	signal pressed
	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			pressed.emit()


func _menu_button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(190, 64)
	b.add_theme_font_size_override("font_size", 28)
	for s in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(color, 0.35 if s == "normal" else 0.6)
		sb.border_color = color
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(8)
		b.add_theme_stylebox_override(s, sb)
	return b


## Esc on a computer, MENU on a phone: open or close the settings menu.
func _toggle_settings() -> void:
	settings.visible = not settings.visible
	if settings.visible:
		if together and Engine.get_meta("ranked", false) and not game_over:
			settings_note.text = "Leaving a ranked match before it ends gives you a ranked ban!"
		elif together:
			settings_note.text = "The game keeps going while this menu is open."
		else:
			settings_note.text = "The game is paused."
	# Single: pause the game while the menu is open.
	if not together:
		get_tree().paused = settings.visible
	# Free the mouse right away so you can click the menu (Single pauses the frame update).
	if settings.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		crosshair.visible = false


## L (or the LEAVE button) after the match: leave the room and go back to the main menu.
func _leave_match() -> void:
	if not game_over:
		return
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if together:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		Engine.set_meta("menu_msg", "")
	get_tree().change_scene_to_file("res://menu.tscn")


func _exit_game() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if together:
		_leave("")
	else:
		get_tree().change_scene_to_file("res://menu.tscn")


# ---------- Together (online with friends) ----------
# The host's computer runs the whole game. Each friend sends their keys to the
# host, and the host sends back where everything is, 60 times a second.

## Friend: send my keys to the host.
func _client_tick() -> void:
	for u in units:
		if u.is_local():
			var inp: Dictionary = Unit.read_local_input(u.global_position, get_global_mouse_position())
			net_input.rpc_id(1, inp)
			hint_label.text = u.hint


## Host: a friend's keys arrive.
@rpc("any_peer", "unreliable_ordered")
func net_input(inp: Dictionary) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for u in units:
		if u.peer_id == id:
			u.net_in = inp


## Host: tell every friend where everything is.
func _send_state() -> void:
	var us := []
	for u in units:
		us.append([u.global_position, u.aim_dir, u.hp, u.alive and not u.gone, u.take_t, u.score_t, u.hint,
				u.kills, u.deaths, u.assists, u.caps, u.energy, u.tired, u.respawn_t,
				u.ability, u.skill_cd, u.dash_t, u.shield_t, u.ghost_t, u.rapid_t, u.skill2_cd, u.wind_t,
				u.ult_kills, u.lock_t, u.crouching, u.jump_t, u.armor, u.blind_t, u.burn_t, u.beam_t, u.tp_t, u.stun_t, u.sub_t, u.wolf_t, u.claw_t, u.frenzy_t, u.scent_t, u.bleed_t, u.leap_t, u.step_t, u.reveal_t, u.mute_t, u.glitch_t, u.f_charges, u.q_charges, u.damp_t, u.shock_t, u.volt_t, u.orbs, u.corrode_t, u.bio_bonus, u.fox_kills, u.gather_t, u.cur_gun, u.cur_skin, u.ammo_left(), u.reload_t, Guns.mag(u.cur_gun), u.cur_buddy, u.fire_cd, u.rise_t, u.plant_t, u.sf_credits, u.sf_big, u.sf_small, u.sand_t, u.reb_phase, u.reb_t, u.reb_window])
	var fs := []
	for f in flags:
		fs.append([f.global_position, f.state, f.return_t])
	var bs := []
	for b in get_tree().get_nodes_in_group("bullets"):
		bs.append([b.global_position, b.team, b.air, b.grenade, b.h, b.lob, b.arrow, b.dir, b.crow, b.tint])
	var ps := []
	for p in potions:
		ps.append(p.wait)
	var wv := []
	for w in waves:
		wv.append([w[0], w[1], w[2], w[3], w[6]])
	net_state.rpc([us, fs, bs, score, game_over, ps, match_time, winner, blasts, zones, wv, critters, [vote_t, vote_draw, vote_cont, vote_round], chain_view(), [g_round, g_round_t, g_out, g_duels, g_opp], tracers, souls, _sf_net() if plant else []])


## Friend: draw what the host sent.
@rpc("authority", "unreliable_ordered")
func net_state(st: Array) -> void:
	var us: Array = st[0]
	for i in mini(us.size(), units.size()):
		var u = units[i]
		var d: Array = us[i]
		u.global_position = d[0]
		u.aim_dir = d[1]
		u.hp = d[2]
		u.alive = d[3]
		u.visible = d[3]
		u.take_t = d[4]
		u.score_t = d[5]
		u.hint = d[6]
		u.kills = d[7]
		u.deaths = d[8]
		u.assists = d[9]
		u.caps = d[10]
		u.energy = d[11]
		u.tired = d[12]
		u.respawn_t = d[13]
		u.ability = d[14]
		u.skill_cd = d[15]
		u.dash_t = d[16]
		u.shield_t = d[17]
		u.ghost_t = d[18]
		u.rapid_t = d[19]
		u.skill2_cd = d[20]
		u.wind_t = d[21]
		u.ult_kills = d[22]
		u.lock_t = d[23]
		u.crouching = d[24]
		u.jump_t = d[25]
		if d.size() > 26:
			u.armor = d[26]
		if d.size() > 29:
			u.blind_t = d[27]
			u.burn_t = d[28]
			u.beam_t = d[29]
		if d.size() > 30:
			u.tp_t = d[30]
		if d.size() > 31:
			u.stun_t = d[31]
		if d.size() > 32:
			u.sub_t = d[32]
		if d.size() > 34:
			u.wolf_t = d[33]
			u.claw_t = d[34]
		if d.size() > 36:
			u.frenzy_t = d[35]
			u.scent_t = d[36]
		if d.size() > 38:
			u.bleed_t = d[37]
			u.leap_t = d[38]
			if d.size() > 39:
				u.step_t = d[39]
			if d.size() > 42:
				u.reveal_t = d[40]
				u.mute_t = d[41]
				u.glitch_t = d[42]
			if d.size() > 44:
				u.f_charges = d[43]
				u.q_charges = d[44]
			if d.size() > 45:
				u.damp_t = d[45]
			if d.size() > 46:
				u.shock_t = d[46]
			if d.size() > 47:
				u.volt_t = d[47]
			if d.size() > 48:
				u.orbs = d[48]
				if d.size() > 50:
					u.corrode_t = d[49]
					u.bio_bonus = d[50]
				if d.size() > 52:
					u.fox_kills = d[51]
					u.gather_t = d[52]
				if d.size() > 53:
					u.cur_gun = d[53]   # the weapon in their hands, so everyone sees it
				if d.size() > 54:
					u.cur_skin = d[54]
				if d.size() > 56:
					u.ammo[u.cur_gun] = d[55]
					u.reload_t = d[56]
					u.reload_gun = u.cur_gun
				if d.size() > 58:
					u.cur_buddy = d[58]
				if d.size() > 59:
					u.fire_cd = d[59]   # so everyone sees their shots (recoil + flash on their model)
				if d.size() > 60:
					u.rise_t = d[60]
				if d.size() > 64:   # STORM FLAG
					u.plant_t = d[61]
					u.sf_credits = d[62]
					u.sf_big = d[63]
					u.sf_small = d[64]
				if d.size() > 68:   # NEKHBET
					u.sand_t = d[65]
					u.reb_phase = d[66]
					u.reb_t = d[67]
					u.reb_window = d[68]
	for i in 2:
		var d: Array = st[1][i]
		flags[i].global_position = d[0]
		flags[i].state = d[1]
		flags[i].return_t = d[2]
	net_bullets = st[2]
	if st.size() > 8:
		blasts = st[8]
	if st.size() > 9:
		zones = st[9]
	if st.size() > 10:
		waves = st[10]
	if st.size() > 13:
		net_chains = st[13]
	if st.size() > 15:
		tracers = st[15]   # sniper lines the host made
	if st.size() > 16:
		souls = st[16]
	if plant and st.size() > 17 and not st[17].is_empty():
		_sf_from_net(st[17])
	if st.size() > 11:
		critters = st[11]
	if st.size() > 12:
		vote_t = st[12][0]
		vote_draw = st[12][1]
		vote_cont = st[12][2]
		if st[12][3] != vote_round:   # a new vote started: I can vote again
			vote_round = st[12][3]
			my_vote = 0
	for i in mini(potions.size(), st[5].size()):
		potions[i].wait = st[5][i]
	queue_redraw()
	bullet_layer.queue_redraw()
	if score != st[3]:
		score = st[3]
		_update_score()
	match_time = st[6]
	if st.size() > 14:   # SWORDSMAN tournament
		g_round = st[14][0]
		g_round_t = st[14][1]
		g_out = st[14][2]
		g_duels = st[14][3]
		g_opp = st[14][4]
	if st[4] and not game_over:
		game_over = true
		winner = st[7]
		_ranked_result(winner)
		_show_end()


var net_bullets := []
var net_wait := 0.6

## Grenade explosions: [position, age in seconds]. Drawn in 2D here and in 3D by view3d.
var blasts := []
var fx_layer: Node2D = null

func add_blast(p: Vector2) -> void:
	blasts.append([p, 0.0])


func _draw_blasts() -> void:
	_draw_zones()
	for b in blasts:
		var k: float = clampf(b[1] / 0.45, 0.0, 1.0)
		var r: float = lerpf(20.0, Bullet.GREN_RADIUS, sqrt(k))
		fx_layer.draw_circle(b[0], r, Color(1.0, 0.6, 0.15, 0.45 * (1.0 - k)))
		fx_layer.draw_circle(b[0], r * 0.55, Color(1.0, 0.9, 0.5, 0.6 * (1.0 - k)))
		fx_layer.draw_arc(b[0], r, 0, TAU, 40, Color(1.0, 0.75, 0.3, 1.0 - k), 3)

func _draw_net_bullets() -> void:
	for b in net_bullets:
		if b.size() > 5 and b[5] != "":
			Bullet.draw_lob(bullet_layer, b[0], b[5])
			continue
		if b.size() > 3 and b[3]:
			Bullet.draw_grenade(bullet_layer, b[0], Time.get_ticks_msec() / 1000.0)
			continue
		if b.size() > 2 and b[2]:
			Bullet.draw_air(bullet_layer, b[0], Time.get_ticks_msec() / 1000.0)
			continue
		if b.size() > 8 and b[8]:
			Bullet.draw_crows(bullet_layer, b[0], b[7], Time.get_ticks_msec() / 1000.0)
			continue
		if b.size() > 6 and b[6]:
			Bullet.draw_arrow(bullet_layer, b[0], b[7] if b.size() > 7 else Vector2.RIGHT)
			continue
		bullet_layer.draw_circle(b[0], 3.5, Color(1, 0.95, 0.5) if b[1] == 0 else Color(1, 0.7, 0.3))


@rpc("authority", "reliable")
func net_msg(text: String, secs: float) -> void:
	print(text.replace("\n", " "))
	msg_label.text = text
	msg_timer = secs


@rpc("authority", "reliable", "call_local")
func net_restart(new_map: String) -> void:
	Engine.set_meta("map_name", new_map)
	get_tree().reload_current_scene()


## Ranking mode: win = +RP, lose = -RP, saved to your account.
func _ranked_result(win_team: int) -> void:
	if rank_done or not together or not Engine.get_meta("ranked", false):
		return
	rank_done = true
	Ranks.set_in_match(false)
	var my_team := -1
	for u in units:
		if u.is_player and u.is_local():
			my_team = u.team
	var before := Ranks.my_rank()
	var won := my_team == win_team
	var change := 0 if win_team == -1 else (Ranks.WIN_RP if won else -Ranks.LOSE_RP)
	var rp := Ranks.add_my_rp(change)
	var after := Ranks.rank_of(rp)
	var text := "Draw: +0 RP" if win_team == -1 else (("+%d RP" % Ranks.WIN_RP) if won else ("-%d RP" % Ranks.LOSE_RP))
	text += "   (%s, %d RP)" % [Ranks.NAMES[after], rp]
	if after > before:
		text += "\nRANK UP!"
	elif after < before:
		text += "\nRank down..."
	rp_label.text = text
	rp_label.add_theme_color_override("font_color", Ranks.color_of(after))


func _on_friend_left(id: int) -> void:
	if not is_host:
		return
	for u in units:
		if u.peer_id == id and not u.gone:
			u.gone = true
			if u.alive:
				u.take_hit(9999)
			show_msg("%s left the game." % u.pname)


func _on_host_left() -> void:
	if Engine.get_meta("ranked", false):
		Ranks.set_in_match(false)   # not your fault: no ban
	if game_over:
		_leave("")   # match was over anyway
		return
	_leave("The host left the game.")


func _leave(why: String) -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	Engine.set_meta("menu_msg", why)
	get_tree().change_scene_to_file("res://ranking.tscn" if Engine.get_meta("ranked", false) else "res://menu.tscn")


# ---------- kill board (hold Tab) ----------
# Points for MVP: kill = 2, assist = 1, flag brought home = 3, death = -1.
# MVP = best player on the winning (or leading) team.
# SMVP = best player on the other team.

func board_points(u) -> int:
	return u.kills * 2 + u.assists + u.caps * 3 - u.deaths


func _fill_board() -> void:
	for c in board.get_children():
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	board.add_child(v)

	var pair := _mvp_pair()
	var mvp = pair[0]
	var smvp = pair[1]
	var lead := _lead_team()
	if game_over and winner != -1:
		lead = winner

	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	for h in ["", "NAME", "ROLE", "K", "D", "A", "FLAGS", "POINTS"]:
		grid.add_child(_cell(h, Color(0.7, 0.7, 0.75), 16))
	var order: Array = [lead, 1 - lead]
	if swd:   # 8 teams: the best team first
		order = _team_order()
		order.erase(lead)
		order.push_front(lead)
	var fs := 16 if swd else 20   # 16 players: smaller rows
	for t in order:
		var list := units.filter(func(u): return u.team == t and not u.gone)
		list.sort_custom(func(a, b): return board_points(a) > board_points(b))
		grid.add_child(_cell(TEAM_NAMES[t] + ("  %d" % score[t] if swd else ""), TEAM_COLORS[t], fs))
		for i in 7:
			grid.add_child(_cell("", Color.WHITE, 4 if swd else 8))
		for u in list:
			var badge := ""
			var badge_color := Color.WHITE
			if u == mvp:
				badge = "MVP"
				badge_color = Color(1, 0.85, 0.2)
			elif u == smvp:
				badge = "SMVP"
				badge_color = Color(0.75, 0.85, 1.0)
			var me: bool = u.is_player and u.is_local()
			var nc: Color = Color(1, 0.95, 0.5) if me else Color.WHITE
			grid.add_child(_cell(badge, badge_color, fs - 2))
			grid.add_child(_cell(u.board_name, nc, fs))
			var ri: Dictionary = Abilities.role_of(u.role)
			grid.add_child(_cell(ri.name, ri.color, fs - 4))
			grid.add_child(_cell(str(u.kills), nc, fs))
			grid.add_child(_cell(str(u.deaths), nc, fs))
			grid.add_child(_cell(str(u.assists), nc, fs))
			grid.add_child(_cell(str(u.caps), nc, fs))
			grid.add_child(_cell(str(board_points(u)), nc, fs))
	var tip := _cell("K = kills   D = deaths   A = assists   MVP: best of the %s team   SMVP: best of the other team" % ("winning" if game_over else "leading"), Color(0.7, 0.7, 0.75), 13)
	v.add_child(tip)
	board.reset_size()
	board.position = (Vector2(COLS * TILE, ROWS * TILE) - board.size) / 2.0 + Vector2(0, 40)
	if game_over:
		board.position.y = maxf(board.position.y, 290)   # below the "WINS!" text


func _cell(text: String, color: Color, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l



# ---------- MIA: potion and pollen areas, X recall ----------
## Areas on the ground: [position, kind, team, seconds left, next heal tick].
var zones := []
const POLLEN_R := 95.0
const POTION_R := 70.0
var pollen_fog: ColorRect = null


func add_zone(kind: String, p: Vector2, team: int, who = null) -> void:
	if kind == "miasma":   # HEZA's gas cloud
		zones.append([p, kind, team, MIASMA_TIME, 0.0, units.find(who) if who else -1])
		return
	if kind == "orb":   # MIGU's electric orb
		zones.append([p, kind, team, ORB_TIME, 0.0])
		return
	if kind == "smoke":   # THANATOS's smoke: blocks sight for everyone
		zones.append([p, kind, team, SMOKE_TIME, 99.0])
		return
	if kind == "ping":   # VEX's disc: sweeps now and again after 1.6 s
		zones.append([p, kind, team, PING_TIME, 0.0])
		return
	if kind == "sandstorm" or kind == "sanddust" or kind == "sandmound":   # NEKHBET's sand (just a look, no healing)
		zones.append([p, kind, team, 1.6 if kind == "sandstorm" else 1.1, 99.0])
		return
	zones.append([p, kind, team, 5.0 if kind == "pollen" else 2.0, 0.0])


func zone_radius(kind: String) -> float:
	if kind == "ward":
		return WARD_R
	if kind == "holy":
		return HOLY_R
	if kind == "judge" or kind == "sanctum" or kind == "judgeblast":
		return JUDGE_R
	if kind == "smoke":
		return SMOKE_R
	if kind == "trail":
		return 14.0
	if kind == "darkstep":
		return 22.0
	if kind == "tide":
		return TIDE_LEN / 2.0
	if kind == "steel":
		return STEEL_LEN / 2.0
	if kind == "ping":
		return PING_R
	if kind == "mute":
		return MUTE_RANGE
	if kind == "glitch":
		return GLITCH_R
	if kind == "eclipse":
		return ECLIPSE_R
	if kind == "roots":
		return ROOT_R
	if kind == "shroom":
		return SHROOM_R
	if kind == "spores":
		return SPORE_R
	if kind == "grove":
		return 40.0
	if kind == "domain":
		return DOMAIN_R
	if kind == "anchor":
		return ANCHOR_R
	if kind == "orb":
		return ORB_R
	if kind == "well":
		return WELL_R
	if kind == "damp":
		return DAMP_RANGE
	if kind == "portal":
		return PORTAL_R
	if kind == "shear":
		return SHEAR_R
	if kind == "blackhole":
		return BH_R
	if kind == "miasma":
		return MIASMA_R
	if kind == "foxfire":
		return FOX_SCAN_R
	if kind == "ninefire":
		return NINE_R
	if kind == "tailbind":
		return 20.0
	if kind == "acid":
		return ACID_TRIGGER
	if kind == "acidburst":
		return ACID_R
	if kind == "biohazard":
		return BIO_R
	if kind == "sandstorm":
		return 110.0
	if kind == "sanddust" or kind == "sandmound":
		return 42.0
	return POLLEN_R if kind == "pollen" else (FLASH_R if kind == "flash" else (45.0 if kind == "shadow" else POTION_R))


## REX's F: the ball of sunlight bursts. Enemies who can see it are blinded
## (2 s if they look at it, a short blink if they look away), like a flashbang.
const FLASH_R := 60.0
func flash_at(p: Vector2, team: int) -> void:
	zones.append([p, "flash", team, 0.35, 99.0])
	var space := get_world_2d().direct_space_state
	for u in units:
		if u.team == team or not u.alive or u.gone:
			continue
		var to: Vector2 = p - u.global_position
		if to.length() > Bullet.FLASH_RANGE:
			continue
		var q := PhysicsRayQueryParameters2D.create(u.global_position, p, 2)
		if not space.intersect_ray(q).is_empty():
			continue   # behind a wall
		var looking: bool = to.length() < 40 or u.aim_dir.dot(to.normalized()) > 0.2
		u.blind_t = maxf(u.blind_t, Unit.BLIND_TIME if looking else 0.5)


## The team whose pollen cloud covers this spot (-1 if none).
func pollen_team_at(p: Vector2) -> int:
	for z in zones:
		if z[1] == "pollen" and p.distance_to(z[0]) < POLLEN_R:
			return z[2]
	return -1


func _update_zones(delta: float) -> void:
	if not (together and not is_host):   # the host (or Single) heals; friends only draw
		for z in zones:
			z[3] -= delta
			z[4] -= delta
			if z[1] == "smoke":
				continue
			if z[1] == "roots" or z[1] == "shroom" or z[1] == "spores" or z[1] == "grove" or z[1] == "domain" or z[1] == "darkstep":
				_nayar_zone(z)
				continue
			if z[1] == "ping":
				if z[4] <= 0:
					z[4] = PING_EVERY
					_ping_sweep(z[0], z[2])
				continue
			if z[1] == "mute" or z[1] == "glitch" or z[1] == "anchor" or z[1] == "well" or z[1] == "damp" or z[1] == "orb" or z[1] == "shear" or z[1] == "blackhole" or z[1] == "acidburst" or z[1] == "foxalert" or z[1] == "tailbind" or z[1] == "ninefire":
				continue
			if z[1] == "foxfire":
				_foxfire_tick(z, delta)
				continue
			if z[1] == "eclipse":
				_eclipse_tick(z)
				continue
			if z[1] == "ward" or z[1] == "holy" or z[1] == "judge" or z[1] == "sanctum" or z[1] == "judgeblast":
				_azrael_zone(z)
				continue
			if z[1] == "miasma" or z[1] == "acid" or z[1] == "biohazard":
				_heza_zone(z)
				continue
			if z[1] == "portal":
				if z[3] <= 0:
					_portal_closed(z)
				continue
			if z[4] <= 0:
				# pollen: +5 HP every second; potion: +10 HP every second (as +5 twice a second)
				z[4] = 1.0 if z[1] == "pollen" else 0.5
				for u in units:
					if z[1] == "flash" or z[1] == "shadow" or z[1] == "trail" or z[1] == "tide" or z[1] == "steel":
						break
					if u.team == z[2] and u.alive and not u.gone and u.global_position.distance_to(z[0]) < zone_radius(z[1]):
						u.hp = mini(u.max_hp(), u.hp + 5)
		zones = zones.filter(func(z): return z[3] > 0)
		zones.append_array(zones_new)
		zones_new.clear()
		_portal_walk()
	_sync_steel_walls()
	# pink fog on your screen when you stand in a pollen cloud (thick if it is the enemy's)
	if pollen_fog == null:
		pollen_fog = ColorRect.new()
		pollen_fog.set_anchors_preset(Control.PRESET_FULL_RECT)
		pollen_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fl := CanvasLayer.new()
		fl.layer = 1   # over the 3D view, under the HUD
		add_child(fl)
		fl.add_child(pollen_fog)
	var me = _local_unit()
	var pt := pollen_team_at(me.global_position) if me and me.alive else -1
	var blind: float = me.blind_t if me and me.alive else 0.0
	var tp: float = me.tp_t if me and me.alive else 0.0
	pollen_fog.visible = pt != -1 or blind > 0 or tp > 0
	var sub: float = me.sub_t if me and me.alive else 0.0
	pollen_fog.visible = pollen_fog.visible or sub > 0
	var lost: bool = me != null and me.alive and in_forest_lost(me)
	pollen_fog.visible = pollen_fog.visible or lost
	var smoked: bool = me != null and me.alive and in_smoke(me.global_position)
	pollen_fog.visible = pollen_fog.visible or smoked
	var sanded: float = me.sand_t if me and me.alive else 0.0   # NEKHBET's sandstorm
	var sandform: bool = me != null and me.alive and me.reb_busy()
	pollen_fog.visible = pollen_fog.visible or sanded > 0 or sandform
	_update_glitch(me)
	_update_eclipse(me)
	_update_grav_view(me)
	if sub > 0:   # KIFF under the ground: deep blue water screen
		pollen_fog.color = Color(0.02, 0.25, 0.45, 0.5 + 0.05 * sin(Time.get_ticks_msec() / 250.0))
	elif tp > 0:   # SHADE's shadow step: the screen goes dark purple, then you are there
		pollen_fog.color = Color(0.12, 0.02, 0.2, clampf(1.0 - tp / 1.2, 0.3, 0.92))
	elif blind > 0:   # blinded by REX's flash: white screen that fades
		pollen_fog.color = Color(1.0, 1.0, 0.95, clampf(blind / 0.8, 0.0, 1.0) * 0.98)
	elif sanded > 0:   # NEKHBET's sandstorm: thick sand that thins out
		pollen_fog.color = Color(0.78, 0.6, 0.35, 0.55 + 0.33 * clampf(sanded / Unit.SAND_TIME, 0.0, 1.0) + 0.03 * sin(Time.get_ticks_msec() / 160.0))
	elif sandform:   # NEKHBET herself as sand: a light golden haze
		pollen_fog.color = Color(0.9, 0.72, 0.4, 0.22 + 0.04 * sin(Time.get_ticks_msec() / 200.0))
	elif smoked:   # inside THANATOS's smoke: thick gray
		pollen_fog.color = Color(0.55, 0.57, 0.6, 0.93 + 0.03 * sin(Time.get_ticks_msec() / 380.0))
	elif lost:   # ASTRAT's forest: thick drifting mist
		pollen_fog.color = Color(0.85, 0.9, 0.88, 0.62 + 0.08 * sin(Time.get_ticks_msec() / 420.0))
	elif pt != -1:
		var wob := 0.04 * sin(Time.get_ticks_msec() / 300.0)
		pollen_fog.color = Color(1.0, 0.72, 0.85, (0.88 if pt != me.team else 0.28) + wob)


func _draw_zones() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for z in zones:
		var r := zone_radius(z[1])
		var a := clampf(z[3] / 0.4, 0.0, 1.0)   # fade out at the end
		if z[1] == "flash":
			var k: float = 1.0 - z[3] / 0.35
			fx_layer.draw_circle(z[0], lerpf(15.0, Bullet.FLASH_RANGE * 0.5, k), Color(1.0, 1.0, 0.8, 0.6 * (1.0 - k)))
			fx_layer.draw_circle(z[0], 14, Color(1, 1, 1, 1.0 - k))
		elif z[1] == "shadow":   # SHADE's shadow step: dark swirl where she leaves and arrives
			fx_layer.draw_circle(z[0], r, Color(0.2, 0.05, 0.35, 0.55 * a))
			for i in 3:
				var sa := t * 4.0 + i * TAU / 3
				fx_layer.draw_arc(z[0], r - 6 - i * 8, sa, sa + 2.4, 14, Color(0.7, 0.4, 1.0, 0.9 * a), 3)
		elif z[1] == "trail":
			fx_layer.draw_circle(z[0], r, Color(0.3, 0.75, 1.0, 0.5 * clampf(z[3], 0.0, 1.0)))
		elif z[1] == "darkstep":
			fx_layer.draw_circle(z[0], r, Color(0.08, 0.05, 0.2, 0.6 * clampf(z[3], 0.0, 1.0)))
		elif z[1] == "ping" or z[1] == "mute" or z[1] == "glitch" or z[1] == "damp":
			pass   # drawn in 3D
		elif z[1] == "portal":   # NEXUS's portal: a purple ring
			fx_layer.draw_circle(z[0], r, Color(0.3, 0.1, 0.5, 0.6))
			fx_layer.draw_arc(z[0], r, t * 3.0, t * 3.0 + 5.0, 16, Color(0.8, 0.5, 1.0), 3)
		elif z[1] == "ward" or z[1] == "sanctum" or z[1] == "holy":   # AZRAEL: golden light
			fx_layer.draw_circle(z[0], r, Color(1.0, 0.85, 0.4, (0.15 if z[1] == "holy" else 0.22) * a))
			if z[1] != "holy":
				fx_layer.draw_arc(z[0], r, 0, TAU, 40, Color(1.0, 0.9, 0.5, 0.9 * a), 3)
		elif z[1] == "judge" or z[1] == "judgeblast":   # AZRAEL's beam: target ring, then the blast
			fx_layer.draw_arc(z[0], r, t * 2.0, t * 2.0 + 5.0, 40, Color(1.0, 0.9, 0.5, 0.9), 3)
			fx_layer.draw_circle(z[0], 12, Color(1.0, 0.95, 0.7, 0.9))
		elif z[1] == "ninefire":   # ASTRAT kitsune's fire blast
			fx_layer.draw_circle(z[0], NINE_R, Color(1.0, 0.5, 0.15, 0.4 * a))
		elif z[1] == "tailbind":
			fx_layer.draw_line(z[0], z[6], Color(1.0, 0.8, 0.6, 0.8), 6)
		elif z[1] == "foxfire":   # ASTRAT's fox spirit flame
			fx_layer.draw_circle(z[0], 10, Color(1.0, 0.6, 0.2, 0.9))
			fx_layer.draw_arc(z[0], FOX_SCAN_R, 0, TAU, 32, Color(1.0, 0.6, 0.2, 0.35), 2)
		elif z[1] == "miasma" or z[1] == "biohazard" or z[1] == "acidburst":   # HEZA: green toxic gas
			var hr: float = z[6] if z[1] == "biohazard" else r
			fx_layer.draw_circle(z[0], hr, Color(0.35, 0.85, 0.2, 0.35 * a))
			fx_layer.draw_arc(z[0], hr, 0, TAU, 32, Color(0.6, 1.0, 0.3, 0.8 * a), 2)
		elif z[1] == "acid":   # HEZA's trap: only her team can see it
			if z[2] == _my_team():
				fx_layer.draw_circle(z[0], 10, Color(0.4, 0.9, 0.2, 0.7))
		elif z[1] == "blackhole":   # NEXUS's black hole: a dark core with a pull ring
			fx_layer.draw_circle(z[0], r, Color(0.2, 0.1, 0.4, 0.18 * a))
			fx_layer.draw_arc(z[0], r, -t * 2.0, -t * 2.0 + 5.0, 24, Color(0.75, 0.5, 1.0, 0.7 * a), 2)
			fx_layer.draw_circle(z[0], 14, Color(0.02, 0.0, 0.05, a))
		elif z[1] == "shear":   # NEXUS's void shear: a purple slash
			var sa2: float = z[5]
			fx_layer.draw_arc(z[0], r * 0.8, sa2 - 0.9, sa2 + 0.9, 16, Color(0.8, 0.5, 1.0, 0.9 * clampf(z[3] / 0.3, 0.0, 1.0)), 6)
		elif z[1] == "orb":   # MIGU's electric orb
			fx_layer.draw_circle(z[0], r, Color(0.35, 0.75, 1.0, 0.25 * a))
			fx_layer.draw_arc(z[0], r, 0, TAU, 32, Color(0.6, 0.9, 1.0, 0.8 * a), 2)
		elif z[1] == "anchor" or z[1] == "well":   # RIO: purple gravity rings
			fx_layer.draw_circle(z[0], r, Color(0.25, 0.15, 0.5, (0.3 if z[1] == "well" else 0.18) * a))
			for i in 3:
				var ga := -t * 2.0 + i * TAU / 3
				fx_layer.draw_arc(z[0], r * (0.35 + 0.25 * i), ga, ga + 2.2, 16, Color(0.6, 0.55, 1.0, 0.8 * a), 3)
		elif z[1] == "steel":
			var sd := Vector2.from_angle(z[5]) * STEEL_LEN / 2.0
			fx_layer.draw_line(z[0] - sd, z[0] + sd, Color(0.55, 0.57, 0.6, a), STEEL_THICK)
		elif z[1] == "tide":
			var wd := Vector2.from_angle(z[5]) * TIDE_LEN / 2.0
			fx_layer.draw_line(z[0] - wd, z[0] + wd, Color(0.3, 0.7, 1.0, 0.7 * a), TIDE_THICK * 2.0)
		elif z[1] == "roots" or z[1] == "shroom" or z[1] == "spores" or z[1] == "grove" or z[1] == "domain":
			fx_layer.draw_circle(z[0], r, Color(0.4, 0.7, 0.2, 0.35 * a))
		elif z[1] == "pollen":
			fx_layer.draw_circle(z[0], r, Color(1.0, 0.75, 0.86, 0.82 * a))
			for i in 10:
				var pp: Vector2 = z[0] + Vector2.from_angle(i * 0.63 + t * 0.4) * r * (0.3 + 0.06 * (i % 5))
				fx_layer.draw_circle(pp, 6, Color(1.0, 0.55, 0.75, 0.9 * a))
				fx_layer.draw_circle(pp, 2.5, Color(1, 0.9, 0.4, a))
		else:
			fx_layer.draw_circle(z[0], r, Color(0.35, 1.0, 0.5, 0.22 * a))
			fx_layer.draw_arc(z[0], r, 0, TAU, 40, Color(0.5, 1.0, 0.6, 0.9 * a), 3)
			fx_layer.draw_rect(Rect2(z[0] + Vector2(-4, -14), Vector2(8, 28)), Color(0.6, 1.0, 0.7, 0.8 * a))
			fx_layer.draw_rect(Rect2(z[0] + Vector2(-14, -4), Vector2(28, 8)), Color(0.6, 1.0, 0.7, 0.8 * a))


# ---------- NAYAR: roots (F), toxic mushroom (Q), ancient grove (X) ----------
const ROOT_R := 70.0
const ROOT_TIME := 10.0
const ROOT_DAMAGE := 7      # every second
const ROOT_SLOW := 0.5
const SHROOM_R := 55.0      # an enemy this close sets the mushroom off
const SPORE_R := 90.0
const SPORE_TIME := 2.0
const SPORE_DAMAGE := 5     # every 0.5 s while the spores spray
const SHROOM_LIFE := 90.0
const GROVE_TIME := 12.0
const GROVE_EVERY := 2.0
const CRITTER_HP := 50
const CRITTER_LIFE := 10.0
const CRITTER_SPEED := 170.0
const CRITTER_SIGHT := 520.0
## Animals from Nayar's tree: [position, kind, team, hp, owner index, attack wait, life left]
var critters := []


## A spot in front of Nayar that is not inside a wall.
func ahead_spot(u, dist: float) -> Vector2:
	var p: Vector2 = u.global_position
	var d: float = dist
	while d > 0:
		var q: Vector2 = u.global_position + u.aim_dir * d
		if is_free(q):
			return q
		d -= 16.0
	return p


func nayar_roots(u) -> void:
	if together and not is_host:
		return
	zones.append([ahead_spot(u, 150.0), "roots", u.team, ROOT_TIME, 1.0, units.find(u)])
	on_ability_used(u)


## Nayar can only have one mushroom at a time.
func has_shroom(u) -> bool:
	var i := units.find(u)
	for z in zones:
		if (z[1] == "shroom" or z[1] == "spores") and z[5] == i:
			return true
	return false


func nayar_shroom(u) -> void:
	if together and not is_host:
		return
	zones.append([ahead_spot(u, 60.0), "shroom", u.team, SHROOM_LIFE, 0.0, units.find(u)])
	on_ability_used(u)


func nayar_grove(u) -> void:
	if together and not is_host:
		return
	zones.append([ahead_spot(u, 110.0), "grove", u.team, GROVE_TIME, 0.3, units.find(u), 0])
	on_ability_used(u)


## Is this spot inside enemy roots?
func in_roots(p: Vector2, team: int) -> bool:
	for z in zones:
		if z[1] == "roots" and z[2] != team and p.distance_to(z[0]) < ROOT_R:
			return true
	return false


func _owner_of(z: Array):
	var i: int = z[5]
	return units[i] if i >= 0 and i < units.size() else null


func _enemies_in(p: Vector2, team: int, r: float) -> Array:
	var out := []
	for u in units:
		if u.team != team and u.alive and not u.gone and u.sub_t <= 0 and u.global_position.distance_to(p) < r:
			out.append(u)
	return out


## Host: what Nayar's areas do each frame.
func _nayar_zone(z: Array) -> void:
	match z[1]:
		"roots":
			if z[4] <= 0:
				z[4] = 1.0
				for u in _enemies_in(z[0], z[2], ROOT_R):
					u.take_hit(ROOT_DAMAGE, _owner_of(z))
		"shroom":
			if not _enemies_in(z[0], z[2], SHROOM_R).is_empty():
				z[1] = "spores"   # an enemy stepped close: spray!
				z[3] = SPORE_TIME
				z[4] = 0.0
		"spores":
			if z[4] <= 0:
				z[4] = 0.5
				for u in _enemies_in(z[0], z[2], SPORE_R):
					u.take_hit(SPORE_DAMAGE, _owner_of(z))
		"darkstep":   # ANNIE's shadow trail: an enemy who touches it loses 25 HP (once each dark step)
			var who = _owner_of(z)
			if who:
				for u in _enemies_in(z[0], z[2], zone_radius("darkstep")):
					if not u in who.step_hit:
						who.step_hit.append(u)
						u.take_hit(Unit.STEP_DMG, who)
		"domain":   # ASSOX: the eyes blind everyone inside, again and again
			if z[4] <= 0:
				z[4] = DOMAIN_BLIND_EVERY
				for u in _enemies_in(z[0], z[2], DOMAIN_R):
					u.blind_t = maxf(u.blind_t, DOMAIN_BLIND)
		"grove":
			if z[4] <= 0:
				z[4] = GROVE_EVERY
				var kinds := ["wolf", "fox", "rabbit"]
				var off := Vector2.from_angle(z[6] * 2.1) * 40.0
				var sp: Vector2 = z[0] + off if is_free(z[0] + off) else z[0]
				critters.append([sp, kinds[z[6] % 3], z[2], CRITTER_HP, z[5], 0.5, CRITTER_LIFE])
				z[6] += 1


## Host: the animals run at the nearest enemy and attack.
## Wolf bites (12), fox slows (2 s), rabbit snares (can't move 1.2 s).
func _update_critters(delta: float) -> void:
	if together and not is_host:
		return
	for c in critters:
		c[5] = maxf(c[5] - delta, 0.0)
		c[6] -= delta
		if c[1] == "decoy":   # ANNIE's ghostly decoys: stand, then dart a little
			_decoy_tick(c, delta)
			continue
		if c[1] == "wire":   # MIGU's electric wire: waits for an enemy to walk through
			_wire_tick(c)
			continue
		if c[1] == "foxdecoy":   # ASTRAT's fox decoy just stands there
			continue
		if c[1] == "siphon" or c[1] == "camera" or c[1] == "clone":   # ASSOX's eyes and ANNIE's clones stay where they are
			_eye_tick(c)
			continue
		var best = null
		var bd := CRITTER_SIGHT
		for u in units:
			if u.team == c[2] or not u.alive or u.gone or u.sub_t > 0 or u.ghost_t > 0:
				continue
			var dd: float = u.global_position.distance_to(c[0])
			if dd < bd:
				bd = dd
				best = u
		if best == null:
			continue
		var to: Vector2 = best.global_position - c[0]
		if to.length() > 24.0:
			var step: Vector2 = to.normalized() * CRITTER_SPEED * (1.25 if c[1] == "wolf" else 1.0) * delta
			var np: Vector2 = c[0]
			if is_free(np + Vector2(step.x, 0)):
				np.x += step.x
			if is_free(np + Vector2(0, step.y)):
				np.y += step.y
			c[0] = np
		elif c[5] <= 0:
			var owner = units[c[4]] if c[4] >= 0 and c[4] < units.size() else null
			match c[1]:
				"wolf":
					best.take_hit(12, owner)
					c[5] = 0.8
				"fox":
					best.take_hit(5, owner)
					best.slow_t = maxf(best.slow_t, 2.0)
					c[5] = 1.2
				"rabbit":
					best.take_hit(3, owner)
					best.stun_t = maxf(best.stun_t, 1.2)
					c[5] = 2.5
	for c in critters:   # ANNIE's clone was shot: it explodes and blinds the enemies around it
		if c[1] == "clone" and c[3] <= 0:
			_clone_burst(c)
	for c in critters:   # a destroyed camera: Assox waits 10 s for a new one
		if c[1] == "camera" and c[3] <= 0 and c[4] >= 0 and c[4] < units.size():
			units[c[4]].skill2_cd = CAM_CD
	critters = critters.filter(func(c): return c[3] > 0 and c[6] > 0)


## Host: did this bullet hit one of the animals? (They can be shot, 50 HP.)
func hit_critter(p: Vector2, h: float, team: int, dmg: int, shooter = null) -> bool:
	if together and not is_host:
		return false
	for c in critters:
		if c[1] == "camera" and not c[7]:
			continue   # a closed camera is hidden
		var top := 2.2 if (c[1] == "siphon" or c[1] == "camera" or c[1] == "clone" or c[1] == "decoy" or c[1] == "foxdecoy") else 1.0
		if h > top:
			continue
		if c[1] == "wire":   # the wire can be shot anywhere along it
			if c[2] != team and c[3] > 0 and wire_dist(c, p) < 16.0:
				c[3] -= dmg
				return true
			continue
		if c[2] != team and c[3] > 0 and p.distance_to(c[0]) < 16.0:
			c[3] -= dmg
			if c[1] == "clone" and shooter != null:
				c[8] = units.find(shooter)   # who shot it: blinded too, wherever they are
			return true
	return false


# ---------- MIGU: electric wire (Q) ----------
const ORB_R := 100.0
const ORB_TIME := 7.0
const ORB_SLOW := 0.34       # 3 times slower


## Inside an enemy's electric orb field?
func in_orb(p: Vector2, team: int) -> bool:
	for z in zones:
		if z[1] == "orb" and z[2] != team and p.distance_to(z[0]) < ORB_R:
			return true
	return false


const WIRE_HP := 5
const WIRE_REACH := 220.0    # how far each end can stretch to the wall
const WIRE_STUN := 5.0
const WIRE_SLOW := 5.0       # slowed for 5 s more after the stun
const WIRE_DMG := 5          # every second while stunned and slowed


## Q: stretch an electric wire across the way in front of Migu, from wall to wall.
## In the critters list: [middle, "wire", team, hp, owner, -, life, angle, half length]
func migu_wire(u) -> void:
	if together and not is_host:
		return
	var i := units.find(u)
	var c0 := ahead_spot(u, 50.0)
	var side: Vector2 = u.aim_dir.orthogonal()
	var ends := []
	for sgn in [-1.0, 1.0]:
		var d := 0.0
		while d < WIRE_REACH and is_free(c0 + side * sgn * (d + 8.0)):
			d += 8.0
		ends.append(c0 + side * sgn * d)
	var mid: Vector2 = (ends[0] + ends[1]) / 2.0
	var half: float = maxf(ends[0].distance_to(ends[1]) / 2.0, 16.0)
	critters.append([mid, "wire", u.team, WIRE_HP, i, 0.0, 99999.0, side.angle(), half])
	on_ability_used(u)


func wire_dist(c: Array, p: Vector2) -> float:
	var dv := Vector2.from_angle(c[7]) * float(c[8])
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, c[0] - dv, c[0] + dv))


## Host: an enemy walks into the wire -> stunned 5 s, then slowed 5 s, 5 damage every second.
func _wire_tick(c: Array) -> void:
	var owner = units[c[4]] if c[4] >= 0 and c[4] < units.size() else null
	for u in units:
		if u.team == c[2] or not u.alive or u.gone or u.sub_t > 0 or u.shock_t > 0:
			continue
		if wire_dist(c, u.global_position) < 16.0:
			u.stun_t = maxf(u.stun_t, WIRE_STUN)
			u.slow_t = maxf(u.slow_t, WIRE_STUN + WIRE_SLOW)
			u.shock_t = WIRE_STUN + WIRE_SLOW
			u.shock_tick = 1.0
			u.shock_from = owner
			u.take_hit(WIRE_DMG, owner)
			add_blast(u.global_position)


# ---------- ANNIE: clone (F), dark step (Q) ----------
const CLONE_MAX := 3          # at most 3 clones of one Annie; a new one replaces the oldest
const CLONE_BLIND_R := 170.0  # enemies this close to the clone when it explodes are blinded
const CLONE_BLIND := 2.5
## A clone lives in the critters list (so it syncs and can be shot):
## [position, "clone", team, hp, owner index, tick, life, look angle, shooter index]


func annie_clone(u) -> void:
	if together and not is_host:
		return
	var i := units.find(u)
	var mine := critters.filter(func(c): return c[1] == "clone" and c[4] == i)
	if mine.size() >= CLONE_MAX:
		critters.erase(mine[0])
	critters.append([ahead_spot(u, 40.0), "clone", u.team, 1, i, 0.0, 99999.0, u.aim_dir.angle(), -1])
	on_ability_used(u)


func _clone_burst(c: Array) -> void:
	zones.append([c[0], "flash", c[2], 0.35, 99.0])
	var shooter: int = c[8]
	for k in units.size():
		var u = units[k]
		if u.team == c[2] or not u.alive or u.gone:
			continue
		if k == shooter or u.global_position.distance_to(c[0]) < CLONE_BLIND_R:
			u.blind_t = maxf(u.blind_t, CLONE_BLIND)


## ANNIE's X: ghostly decoys appear around her to bait fire.
## [position, "decoy", team, hp, owner index, next move timer, life, look angle, dart time left]
const DECOY_COUNT := 6
const DECOY_LIFE := 10.0
const DECOY_DART := 320.0     # px/s when a decoy darts


func annie_decoys(u) -> void:
	if together and not is_host:
		return
	var i := units.find(u)
	critters = critters.filter(func(c): return not (c[1] == "decoy" and c[4] == i))
	var made := 0
	var tries := 0
	while made < DECOY_COUNT and tries < 60:
		tries += 1
		var p: Vector2 = u.global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(70.0, 230.0)
		if not is_free(p):
			continue
		critters.append([p, "decoy", u.team, 1, i, randf_range(0.3, 1.5), DECOY_LIFE, u.aim_dir.angle() + randf_range(-0.8, 0.8), 0.0])
		made += 1
	zones.append([u.global_position, "flash", u.team, 0.3, 99.0])
	on_ability_used(u)


func _decoy_tick(c: Array, delta: float) -> void:
	if c[8] > 0:   # darting
		c[8] -= delta
		var step: Vector2 = Vector2.RIGHT.rotated(c[7]) * DECOY_DART * delta
		if is_free(c[0] + step):
			c[0] += step
		else:
			c[8] = 0.0
	elif c[5] <= 0:   # pick the next move: dart across, or stand still and look around
		if randf() < 0.55:
			c[7] = randf() * TAU
			c[8] = randf_range(0.3, 0.6)
		else:
			c[7] += randf_range(-1.2, 1.2)
		c[5] = randf_range(0.8, 1.8)


## Bots: the closest clone or decoy of the other team they would shoot at (or null).
func nearest_decoy(u, max_dist: float):
	if u.blind_t > 0:
		return null
	var best = null
	var bd := max_dist
	for c in critters:
		if (c[1] == "clone" or c[1] == "decoy" or c[1] == "foxdecoy") and c[2] != u.team and c[3] > 0:
			var d: float = u.global_position.distance_to(c[0])
			if d < bd and get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(u.global_position, c[0], 2)).is_empty():
				bd = d
				best = c[0]
	return best


## ANNIE's Q: a piece of the shadow trail. [position, "darkstep", team, life, tick, owner index]
func add_dark_step(p: Vector2, team: int, owner: int) -> void:
	if together and not is_host:
		return
	zones.append([p, "darkstep", team, 1.2, 0.0, owner])


# ---------- ASSOX: draining eye (F), camera eye (Q), ocular domain (X) ----------
const SIPHON_HP := 100
const SIPHON_TIME := 5.0
const SIPHON_RANGE := 420.0
const SIPHON_DAMAGE := 5     # every second, to each enemy the eye can see
const CAM_HP := 25
const CAM_CD := 10.0         # wait this long after the camera is destroyed
const DOMAIN_R := 220.0
const DOMAIN_TIME := 6.0
const DOMAIN_PULL := 160.0
const DOMAIN_BLIND_EVERY := 1.5
const DOMAIN_BLIND := 2.0
## Eyes live in the critters list too (so they sync and can be shot):
## [position, "siphon"/"camera", team, hp, owner index, tick, life left, open]


func assox_siphon(u) -> void:
	if together and not is_host:
		return
	critters.append([ahead_spot(u, 70.0), "siphon", u.team, SIPHON_HP, units.find(u), 1.0, SIPHON_TIME, true])
	on_ability_used(u)


func my_camera(u) -> Variant:
	var i := units.find(u)
	for c in critters:
		if c[1] == "camera" and c[4] == i and c[3] > 0:
			return c
	return null


## Q: no camera yet -> place one (closed). Camera placed -> open / close its view.
func assox_camera_key(u) -> void:
	if together and not is_host:
		return
	var c = my_camera(u)
	if c == null:
		if u.skill2_cd <= 0:
			critters.append([ahead_spot(u, 40.0), "camera", u.team, CAM_HP, units.find(u), 0.0, 99999.0, false])
			on_ability_used(u)
	else:
		c[7] = not c[7]


func cam_open(u) -> bool:
	var c = my_camera(u)
	return c != null and c[7]


## Where your screen looks from while your camera eye is open (null = your own eyes).
func cam_view() -> Variant:
	var me = _local_unit()
	if me == null or not me.alive:
		return null
	var c = my_camera(me)
	return c[0] if c != null and c[7] else null


## Middle of an enemy domain this spot is inside (null if none).
func domain_at(p: Vector2, team: int) -> Variant:
	for z in zones:
		if z[1] == "domain" and z[2] != team and p.distance_to(z[0]) < DOMAIN_R:
			return z[0]
	return null


func _can_see(a: Vector2, b: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(a, b, 2)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## Host: the draining eye hurts every enemy it can see, once a second.
func _eye_tick(c: Array) -> void:
	if c[1] != "siphon" or c[5] > 0:
		return
	c[5] = 1.0
	var owner = units[c[4]] if c[4] >= 0 and c[4] < units.size() else null
	for u in _enemies_in(c[0], c[2], SIPHON_RANGE):
		if _can_see(c[0], u.global_position):
			u.take_hit(SIPHON_DAMAGE, owner)


# ---------- ASSOX's X: the ocular arena ----------
# Assox and every enemy near him are taken to an arena far away from the map.
# They all come back to where they were when Assox dies, or when all of those enemies die.
const ARENA_HALF := 9            # the arena is 18 x 18 tiles
const ARENA_SLOW := 0.5          # Assox's enemies move at half speed in the arena
const ARENA_FLASH_EVERY := 4.0   # the eyes flash every 4 s ...
const ARENA_BLIND := 2.0         # ... and blind his enemies for 2 s
var arena_center := Vector2.ZERO
var rift_center := Vector2.ZERO
var forest_center := Vector2.ZERO
var arena := {}                  # {"owner": index, "victims": [indexes], "back": {index: position}}


## Far to the right of the map (the same spot on every computer).
func arena_spot() -> Vector2:
	return Vector2((mcols + 60) * TILE, mrows * TILE / 2.0).floor()


## NEXUS's rift room: below Assox's arena, same size, its own look.
func rift_spot() -> Vector2:
	return arena_spot() + Vector2(0, (ARENA_HALF * 2 + 30) * TILE)


## ASTRAT's Japanese forest: below Nexus's rift room.
func forest_spot() -> Vector2:
	return rift_spot() + Vector2(0, (ARENA_HALF * 2 + 30) * TILE)


func arena_center_at(p: Vector2) -> Vector2:
	var d := p - rift_center
	if absf(d.x) < ARENA_HALF * TILE and absf(d.y) < ARENA_HALF * TILE:
		return rift_center
	var d2 := p - forest_center
	if absf(d2.x) < ARENA_HALF * TILE and absf(d2.y) < ARENA_HALF * TILE:
		return forest_center
	return arena_center


func _build_arena() -> void:
	arena_center = arena_spot()
	rift_center = rift_spot()
	forest_center = forest_spot()
	_build_arena_at(arena_center)
	_build_arena_at(rift_center)
	_build_arena_at(forest_center)


func _build_arena_at(center: Vector2) -> void:
	for ty in range(-ARENA_HALF, ARENA_HALF):
		for tx in range(-ARENA_HALF, ARENA_HALF):
			var edge := tx == -ARENA_HALF or ty == -ARENA_HALF or tx == ARENA_HALF - 1 or ty == ARENA_HALF - 1
			if not edge and not _arena_pillar(tx, ty):
				continue
			var body := StaticBody2D.new()
			body.collision_layer = 2
			body.collision_mask = 0
			body.position = center + Vector2(tx * TILE + TILE / 2.0, ty * TILE + TILE / 2.0)
			var cs := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(TILE, TILE)
			cs.shape = shape
			body.add_child(cs)
			add_child(body)


## Four small pillars to hide behind.
static func _arena_pillar(tx: int, ty: int) -> bool:
	return (tx == -4 or tx == 3) and (ty == -4 or ty == 3)


## Is this unit one of Assox's enemies inside his arena? (slowed)
func arena_slowed(u) -> bool:
	return not arena.is_empty() and not arena.get("rift", false) and not arena.get("forest", false) and u.team != arena.team and in_arena_pos(u.global_position)


func in_arena_pos(p: Vector2) -> bool:
	var d := p - arena_center_at(p)
	return absf(d.x) < ARENA_HALF * TILE and absf(d.y) < ARENA_HALF * TILE


## Free floor inside the arena (for grenades, animals and eyes).
func _arena_free(pos: Vector2) -> bool:
	var ac := arena_center_at(pos)
	var tx := floori((pos.x - ac.x) / TILE)
	var ty := floori((pos.y - ac.y) / TILE)
	return tx > -ARENA_HALF and ty > -ARENA_HALF and tx < ARENA_HALF - 1 and ty < ARENA_HALF - 1 and not _arena_pillar(tx, ty)


## X: returns true if it worked (there must be enemies close to Assox).
func assox_domain(u) -> bool:
	if together and not is_host:
		return false
	if not arena.is_empty():
		return false   # an arena fight is already going on
	var near := _enemies_in(u.global_position, u.team, DOMAIN_R)
	if near.is_empty():
		return false
	var me_i := units.find(u)
	arena = {"owner": me_i, "victims": [], "back": {}, "team": u.team, "flash": 0.6}
	var all: Array = [u] + near
	for v in all:
		var i := units.find(v)
		arena.back[i] = v.global_position
		if v.carrying:   # the flag stays on the map
			drop_flag(v.carrying, v.global_position)
		v.velocity = Vector2.ZERO
		v.knock = Vector2.ZERO
		if v != u:
			arena.victims.append(i)
	zones.append([u.global_position, "shadow", u.team, 0.8, 99.0])   # a flash where they vanish
	u.global_position = arena_center + Vector2(-6 * TILE, 0)
	for k in near.size():
		near[k].global_position = arena_center + Vector2(6 * TILE, (k - (near.size() - 1) / 2.0) * 2.5 * TILE)
	on_ability_used(u)
	return true


func _update_arena() -> void:
	if arena.is_empty() or (together and not is_host):
		return
	arena.victims = arena.victims.filter(func(i): return i < units.size() and units[i].alive and not units[i].gone)
	arena.flash -= get_process_delta_time()
	if arena.flash <= 0 and not arena.get("rift", false) and not arena.get("forest", false):   # the eyes flash: everyone fighting Assox is blinded
		arena.flash = ARENA_FLASH_EVERY
		for i in arena.victims:
			units[i].blind_t = maxf(units[i].blind_t, ARENA_BLIND)
	var o = units[arena.owner] if arena.owner < units.size() else null
	if arena.get("forest", false):
		arena.time -= get_process_delta_time()
	var forest_over: bool = arena.get("forest", false) and (arena.time <= 0 or (o != null and o.wolf_t <= 0))
	if o == null or not o.alive or o.gone or arena.victims.is_empty() or game_over or forest_over:
		if arena.get("rift", false) and o != null and o.alive and not o.gone and arena.victims.is_empty():
			o.skill2_cd *= (1.0 - RIFT_Q_CUT)   # NEXUS won the duel: Q comes back sooner
		for i in arena.back:   # everyone still standing goes back to where they were
			var u = units[i]
			if u.alive and not u.gone and in_arena_pos(u.global_position):
				u.global_position = arena.back[i]
				u.velocity = Vector2.ZERO
		arena = {}


# X: SHADE opens the map, clicks a spot and teleports there after 1.2 s (like a shadow step).
var tp_map: Control = null
var tp_hover := Vector2(-1, -1)
const TP_TIME := 1.2


func _tp_rect() -> Rect2:
	var world := Vector2(mcols, mrows) * TILE
	var s := minf(1120.0 / world.x, 560.0 / world.y)
	var sz := world * s
	return Rect2(Vector2(640, 380) - sz / 2.0, sz)


func _open_tp(mode := "shade") -> void:
	tp_mode = mode
	tsu_a = Vector2(-1, -1)
	if tp_map == null:
		var l := CanvasLayer.new()
		l.layer = 4
		add_child(l)
		tp_map = Control.new()
		tp_map.size = Vector2(COLS * TILE, ROWS * TILE)
		tp_map.mouse_filter = Control.MOUSE_FILTER_STOP
		tp_map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		l.add_child(tp_map)
		tp_map.draw.connect(_draw_tp)
		tp_map.gui_input.connect(_tp_input)
	tp_map.visible = true
	tp_hover = Vector2(-1, -1)
	tp_map.queue_redraw()


func _tp_world(mp: Vector2) -> Vector2:
	var r := _tp_rect()
	return (mp - r.position) / r.size * Vector2(mcols, mrows) * TILE


func _tp_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		tp_hover = ev.position
		tp_map.queue_redraw()
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_RIGHT:
			tp_map.visible = false
			return
		if ev.button_index != MOUSE_BUTTON_LEFT:
			return
		if not _tp_rect().has_point(ev.position):
			return
		var p := _tp_world(ev.position)
		if tp_mode == "portal":
			if not is_free(p):
				show_msg("A portal can't go in a wall", 1.2)
				return
			p = (Vector2(cell_of(p)) + Vector2(0.5, 0.5)) * TILE
			if tsu_a.x < 0:
				tsu_a = p   # 1st click: the first portal
				tp_map.queue_redraw()
				return
			if p.distance_to(tsu_a) < PORTAL_R * 3:
				return
			tp_map.visible = false
			var mp = _local_unit()
			if mp == null:
				return
			if together and not is_host:
				net_portals.rpc_id(1, tsu_a, p)
			else:
				nexus_portals(units.find(mp), tsu_a, p)
			return
		if tp_mode == "judge":   # AZRAEL: where the holy beam falls
			tp_map.visible = false
			var mj = _local_unit()
			if mj == null:
				return
			if together and not is_host:
				net_judgement.rpc_id(1, p)
			else:
				azrael_judgement(units.find(mj), p)
			return
		if tp_mode == "tsunami":
			if tsu_a.x < 0:
				tsu_a = p   # 1st click: where the wave starts
				tp_map.queue_redraw()
				return
			var d := p - tsu_a   # 2nd click: which way it goes
			if d.length() < TILE:
				return
			tp_map.visible = false
			var me2 = _local_unit()
			if me2 == null:
				return
			if together and not is_host:
				net_tsunami.rpc_id(1, tsu_a, d.normalized())
			else:
				kiff_tsunami(units.find(me2), tsu_a, d.normalized())
			return
		if not is_free(p):
			show_msg("You can't go into a wall", 1.2)
			return
		p = (Vector2(cell_of(p)) + Vector2(0.5, 0.5)) * TILE
		tp_map.visible = false
		var me = _local_unit()
		if me == null:
			return
		if together and not is_host:
			net_shade_tp.rpc_id(1, p)
		else:
			shade_tp(units.find(me), p)


# ---------- KIFF: water trail, tidal barrier, tsunami ----------
var tp_mode := "shade"
var tsu_a := Vector2(-1, -1)
const TIDE_LEN := 192.0     # the water wall: 6 tiles long
const TIDE_THICK := 18.0
const TIDE_TIME := 9.0
## Tsunami waves: [position, direction, distance left, team, units already hit, who made it]
var waves := []
## Sniper shot lines: [from, to, height at start, height at end, time left]
var tracers := []
const TRACER_TIME := 0.2


func add_tracer(a: Vector2, b: Vector2, ha: float, hb: float, tint := "") -> void:
	tracers.append([a, b, ha, hb, TRACER_TIME, tint])
const WAVE_LEN := 960.0     # 30 tiles
const WAVE_W := 192.0       # 6 tiles wide
const WAVE_SPEED := 420.0
const WAVE_DAMAGE := 50


func add_trail(p: Vector2, team: int) -> void:
	if together and not is_host:
		return
	zones.append([p, "trail", team, 1.6, 99.0])


# ---------- VEX: mute wave (F), ping disc (Q), glitch wave (X) ----------
const PING_R := 420.0
const PING_TIME := 3.2
const PING_EVERY := 1.6
const PING_SHOW := 2.0      # how long a found enemy stays visible
const MUTE_RANGE := 420.0
const MUTE_TIME := 5.0
const GLITCH_R := 450.0
const GLITCH_TIME := 5.5
var glitch_rect: Control = null
var eclipse_rect: Control = null


## The disc sweeps: enemies it can see (no wall between) are shown to the whole team.
func _ping_sweep(p: Vector2, team: int) -> void:
	var space := get_world_2d().direct_space_state
	for e in units:
		if e.team == team or not e.alive or e.gone or e.sub_t > 0:
			continue
		if e.global_position.distance_to(p) > PING_R:
			continue
		var q := PhysicsRayQueryParameters2D.create(p, e.global_position, 2)
		if space.intersect_ray(q).is_empty():
			e.reveal_t = maxf(e.reveal_t, PING_SHOW)


## Sound wave in front of VEX: enemies in it (no wall between) can't use skills for 5 s.
func vex_mute(u) -> void:
	if together and not is_host:
		return
	zones.append([u.global_position, "mute", u.team, 0.6, 99.0, u.aim_dir.angle()])
	var space := get_world_2d().direct_space_state
	for e in units:
		if e.team == u.team or not e.alive or e.gone or e.sub_t > 0:
			continue
		var to: Vector2 = e.global_position - u.global_position
		if to.length() > MUTE_RANGE or (to.length() > 60 and u.aim_dir.dot(to.normalized()) < 0.5):
			continue
		var q := PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)
		if space.intersect_ray(q).is_empty():
			e.mute_t = MUTE_TIME
			e.beam_t = 0.0   # stops what they are doing
			e.step_t = 0.0
			e.rend_t = 0.0
	on_ability_used(u)


# ---------- RIO: dampen field (F), grav anchor (Q), singularity well (X) ----------
const DAMP_RANGE := 260.0
const DAMP_TIME := 1.5
const ANCHOR_R := 110.0
const ANCHOR_TIME := 8.0
const ANCHOR_PULL := 70.0
const ANCHOR_SLOW := 0.65
const WELL_R := 210.0
const WELL_TIME := 7.0
const WELL_PULL := 150.0
var grav_dark: TextureRect = null


## F: a gravity pulse in front of Rio. Enemies hit can't jump, run or dash for a moment.
func rio_dampen(u) -> void:
	if together and not is_host:
		return
	zones.append([u.global_position, "damp", u.team, 0.5, 99.0, u.aim_dir.angle()])
	var space := get_world_2d().direct_space_state
	for e in units:
		if e.team == u.team or not e.alive or e.gone or e.sub_t > 0:
			continue
		var to: Vector2 = e.global_position - u.global_position
		if to.length() > DAMP_RANGE or (to.length() > 60 and u.aim_dir.dot(to.normalized()) < 0.55):
			continue
		var q := PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)
		if space.intersect_ray(q).is_empty():
			e.damp_t = DAMP_TIME
			e.dash_t = 0.0
			e.step_t = 0.0
			e.jump_t = 0.0
	on_ability_used(u)


## Q: drop the grav anchor (only one at a time).
func rio_anchor(u) -> void:
	if together and not is_host:
		return
	var i := units.find(u)
	zones = zones.filter(func(z): return not (z[1] == "anchor" and z[5] == i))
	zones.append([ahead_spot(u, 120.0), "anchor", u.team, ANCHOR_TIME, 0.0, i])
	on_ability_used(u)


## X: the singularity well.
func rio_well(u) -> void:
	if together and not is_host:
		return
	zones.append([ahead_spot(u, 180.0), "well", u.team, WELL_TIME, 0.0, units.find(u)])
	on_ability_used(u)


## Rio's gravity at this spot for someone of this team: [centre, kind] or [] if none.
func grav_at(p: Vector2, team: int) -> Array:
	var best := []
	for z in zones:
		if (z[1] == "well" or z[1] == "anchor") and z[2] != team and p.distance_to(z[0]) < zone_radius(z[1]):
			if z[1] == "well":
				return [z[0], "well"]
			best = [z[0], "anchor"]
	return best


## Standing in an enemy anchor or well, my mini-map goes dark.
func grav_hides_map(u) -> bool:
	return not grav_at(u.global_position, u.team).is_empty()


## Inside an enemy well, the edges of my screen go black (vision is swallowed).
func _update_grav_view(me) -> void:
	if grav_dark == null:
		var gt := GradientTexture2D.new()
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 256
		gt.height = 256
		var gr := Gradient.new()
		gr.set_color(0, Color(0.05, 0.0, 0.1, 0.0))
		gr.set_color(1, Color(0.03, 0.0, 0.08, 1.0))
		gr.add_point(0.45, Color(0.05, 0.0, 0.12, 0.0))
		gr.add_point(0.75, Color(0.1, 0.03, 0.2, 0.85))
		gt.gradient = gr
		grav_dark = TextureRect.new()
		grav_dark.texture = gt
		grav_dark.stretch_mode = TextureRect.STRETCH_SCALE
		grav_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
		grav_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var gl := CanvasLayer.new()
		gl.layer = 1
		add_child(gl)
		gl.add_child(grav_dark)
	var g := grav_at(me.global_position, me.team) if me and me.alive else []
	grav_dark.visible = not g.is_empty() and g[1] == "well"
	if grav_dark.visible:
		grav_dark.modulate.a = 0.9 + 0.1 * sin(Time.get_ticks_msec() / 200.0)


## Glitch wave around VEX (through walls): enemies' screens break up. Bots lose sight for a while.
func vex_glitch(u) -> void:
	if together and not is_host:
		return
	zones.append([u.global_position, "glitch", u.team, 0.8, 99.0])
	for e in units:
		if e.team == u.team or not e.alive or e.gone or e.sub_t > 0:
			continue
		if e.global_position.distance_to(u.global_position) < GLITCH_R:
			e.glitch_t = GLITCH_TIME
			if not e.is_player:
				e.blind_t = maxf(e.blind_t, 3.0)
	on_ability_used(u)


## GALLAHAD's blackout on my screen: almost all black, a faint red edge and the seconds left.
func _update_eclipse(me) -> void:
	if eclipse_rect == null:
		eclipse_rect = Control.new()
		eclipse_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		eclipse_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		eclipse_rect.draw.connect(_draw_eclipse)
		pollen_fog.get_parent().add_child(eclipse_rect)
	var on: bool = me != null and me.alive and eclipse_dark_for(me.team) > 0
	eclipse_rect.visible = on
	if on:
		eclipse_rect.queue_redraw()


func _draw_eclipse() -> void:
	var me = _local_unit()
	if me == null:
		return
	var left: float = eclipse_dark_for(me.team)
	var sz := eclipse_rect.size
	var k: float = clampf(left / 0.5, 0.0, 1.0) * clampf((ECLIPSE_DARK - left) / 0.4, 0.0, 1.0)   # fades in and out
	eclipse_rect.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.0, 0.0, 0.0, 0.94 * k))
	for i in 8:   # dark red glow at the edges
		var w := 14.0 + i * 10.0
		eclipse_rect.draw_rect(Rect2(Vector2.ZERO, sz).grow(-i * 6.0), Color(0.6, 0.0, 0.0, 0.05 * k), false, w)
	var f := ThemeDB.fallback_font
	var t := "IRON ECLIPSE  %ds" % ceili(left)
	eclipse_rect.draw_string_outline(f, Vector2(sz.x / 2 - 120, sz.y / 2 + 90), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 6, Color.BLACK)
	eclipse_rect.draw_string(f, Vector2(sz.x / 2 - 120, sz.y / 2 + 90), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1.0, 0.25, 0.2, k))


## My screen when a glitch wave hit me: torn colour bars, static and dark patches.
func _update_glitch(me) -> void:
	if glitch_rect == null:
		glitch_rect = Control.new()
		glitch_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		glitch_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glitch_rect.draw.connect(_draw_glitch)
		pollen_fog.get_parent().add_child(glitch_rect)
	var on: bool = me != null and me.alive and me.glitch_t > 0
	glitch_rect.visible = on
	if on:
		glitch_rect.queue_redraw()


func _draw_glitch() -> void:
	var me = _local_unit()
	if me == null:
		return
	var sz := glitch_rect.size
	var k: float = clampf(me.glitch_t / 0.6, 0.0, 1.0)   # fades in the last moment
	glitch_rect.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.0, 0.02, 0.05, 0.55 * k))
	for i in 26:
		var y := randf() * sz.y
		var h := randf_range(4, 40)
		var x := randf_range(-200, sz.x * 0.6)
		var w := randf_range(120, sz.x * 0.7)
		var c: Color = [Color(0.1, 1.0, 1.0), Color(1.0, 0.15, 0.85), Color(0.05, 0.05, 0.08), Color(0.9, 0.9, 1.0)][i % 4]
		glitch_rect.draw_rect(Rect2(x, y, w, h), Color(c, randf_range(0.35, 0.85) * k))
	for i in 160:
		glitch_rect.draw_rect(Rect2(randf() * sz.x, randf() * sz.y, 3, 3), Color(1, 1, 1, 0.6 * k))
	var f := ThemeDB.fallback_font
	var t := "SIGNAL LOST  %ds" % ceili(me.glitch_t)
	glitch_rect.draw_string_outline(f, Vector2(sz.x / 2 - 110, sz.y / 2 + 70), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 6, Color.BLACK)
	glitch_rect.draw_string(f, Vector2(sz.x / 2 - 110, sz.y / 2 + 70), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(0.3, 1.0, 1.0, k))


# ---------- BASTION: steel wall (F), leap-slam (Q), steel-fist blast (X) ----------
const STEEL_LEN := 160.0    # 5 tiles long
const STEEL_THICK := 24.0
const STEEL_TIME := 10.0
const SLAM_R := 120.0
const SLAM_DAMAGE := 35
const SLAM_STUN := 1.2
const BLAST_LEN := 900.0
const BLAST_W := 90.0
const BLAST_SPEED := 1500.0
const BLAST_DAMAGE := 70
const BLAST_STUN := 1.5
const BLAST_BLIND := 1.5
var steel_bodies := {}


func bastion_wall(u) -> void:
	if together and not is_host:
		return
	var p: Vector2 = u.global_position + u.aim_dir * 70.0
	zones.append([p, "steel", u.team, STEEL_TIME, 99.0, u.aim_dir.orthogonal().angle()])
	add_blast(p)
	on_ability_used(u)


## Every computer builds a real wall (blocks soldiers, bullets and sight) for each steel wall zone.
func _sync_steel_walls() -> void:
	var keep := {}
	for z in zones:
		if z[1] != "steel":
			continue
		var key := "%d_%d_%d" % [roundi(z[0].x), roundi(z[0].y), roundi(z[5] * 100.0)]
		keep[key] = true
		if not steel_bodies.has(key):
			var b := StaticBody2D.new()
			b.collision_layer = 2
			b.collision_mask = 0
			var cs := CollisionShape2D.new()
			var rs := RectangleShape2D.new()
			rs.size = Vector2(STEEL_LEN, STEEL_THICK)
			cs.shape = rs
			b.add_child(cs)
			b.position = z[0]
			b.rotation = z[5]
			add_child(b)
			steel_bodies[key] = b
	for key in steel_bodies.keys():
		if not keep.has(key):
			steel_bodies[key].queue_free()
			steel_bodies.erase(key)


func bastion_slam(u) -> void:
	if together and not is_host:
		return
	add_blast(u.global_position)
	for e in units:
		if e.team == u.team or not e.alive or e.gone or e.sub_t > 0:
			continue
		var to: Vector2 = e.global_position - u.global_position
		if to.length() < SLAM_R:
			e.take_hit(SLAM_DAMAGE, u)
			if e.shield_t <= 0:
				e.stun_t = maxf(e.stun_t, SLAM_STUN)
			e.knock = (to.normalized() if to.length() > 1 else u.aim_dir) * 450.0


# ---------- AZRAEL: heavenly ascend (F), celestial ward (Q), divine judgement (X) ----------
const WARD_R := 128.0        # 4 m
const WARD_TIME := 4.0
const WARD_REDUCE := 0.2     # allies inside take 20% less damage
const WARD_HEAL := 3         # every 0.5 s (6 HP a second)
const WARD_SLOW := 0.85      # enemies inside 15% slower
const HOLY_R := 26.0         # the holy trail behind his wing jump
const HOLY_TIME := 3.0
const HASTE_TIME := 2.5      # allies who touch the trail: +20% speed
const JUDGE_R := 150.0       # the beam's blast + the sanctum
const JUDGE_DMG := 60
const SANCTUM_TIME := 5.0
var zones_new := []          # zones made while the zone loop runs


## Q: a sacred beacon at his feet. [pos, "ward", team, time, tick, owner]
func azrael_ward(u) -> void:
	if together and not is_host:
		return
	zones.append([u.global_position, "ward", u.team, WARD_TIME, 0.0, units.find(u)])
	on_ability_used(u)


## F (every frame of the wing jump): drop holy light every few steps.
func azrael_trail(u) -> void:
	if together and not is_host:
		return
	for z in zones:
		if z[1] == "holy" and z[2] == u.team and z[0].distance_to(u.global_position) < HOLY_R * 0.8:
			return
	zones.append([u.global_position, "holy", u.team, HOLY_TIME, 0.0, units.find(u)])


func in_ward(p: Vector2, team: int) -> bool:
	for z in zones:
		if z[1] == "ward" and z[2] == team and p.distance_to(z[0]) < WARD_R:
			return true
	return false


func in_sanctum(p: Vector2, team: int) -> bool:
	for z in zones:
		if z[1] == "sanctum" and z[2] == team and p.distance_to(z[0]) < JUDGE_R:
			return true
	return false


func in_enemy_sanctum(p: Vector2, team: int) -> bool:
	for z in zones:
		if z[1] == "sanctum" and z[2] != team and p.distance_to(z[0]) < JUDGE_R:
			return true
	return false


## X: he rises for 2 s, then the holy beam falls on the spot he clicked.
func azrael_judgement(i: int, p: Vector2) -> void:
	if i < 0 or i >= units.size():
		return
	var u = units[i]
	if not u.alive or u.gone or u.ability != "angel" or u.ult_kills < ULT_KILLS or u.rise_t > 0:
		return
	p.x = clampf(p.x, 0.0, mcols * TILE)
	p.y = clampf(p.y, 0.0, mrows * TILE)
	u.ult_kills = 0
	u.rise_t = Unit.RISE_TIME
	zones.append([p, "judge", u.team, Unit.RISE_TIME, 99.0, i])
	on_ability_used(u)


@rpc("any_peer", "reliable")
func net_judgement(p: Vector2) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			azrael_judgement(i, p)


## Host: what Azrael's areas do.
func _azrael_zone(z: Array) -> void:
	match z[1]:
		"ward":
			if z[4] <= 0:
				z[4] = 0.5
				for u in units:
					if u.team == z[2] and u.alive and not u.gone and u.global_position.distance_to(z[0]) < WARD_R:
						u.hp = mini(u.max_hp(), u.hp + WARD_HEAL)
		"holy":
			for u in units:
				if u.team == z[2] and u.alive and not u.gone and u.global_position.distance_to(z[0]) < HOLY_R:
					u.haste_t = HASTE_TIME
		"judge":
			if z[3] <= 0:   # the beam lands: damage, knock back, then the sanctum
				var o = _owner_of(z)
				add_blast(z[0])
				for e in units:
					if e.team == z[2] or not e.alive or e.gone or e.sub_t > 0:
						continue
					var to: Vector2 = e.global_position - z[0]
					if to.length() < JUDGE_R:
						e.take_hit(JUDGE_DMG, o)
						e.knock = (to.normalized() if to.length() > 1 else Vector2.RIGHT) * 650.0
				zones_new.append([z[0], "judgeblast", z[2], 0.6, 99.0, z[5]])
				zones_new.append([z[0], "sanctum", z[2], SANCTUM_TIME, 99.0, z[5]])


# ---------- GALLAHAD: sword slash (F), iron eclipse (X) ----------
const SLASH_LEN := 380.0     # about 12 m
const SLASH_SPEED := 950.0
const SLASH_W := 70.0
const SLASH_DAMAGE := 35
const ECLIPSE_SPREAD := 2.0   # the shadow wave crosses the map in 2 s
const ECLIPSE_DARK := 10.0    # then 10 s of blackout
const ECLIPSE_R := 4000.0     # big enough to cover any map


func gallahad_slash(u) -> void:
	if together and not is_host:
		return
	waves.append([u.global_position + u.aim_dir * 20.0, u.aim_dir, SLASH_LEN, u.team, [], units.find(u), "slash"])
	on_ability_used(u)


## The shadow wave: [pos, "eclipse", team, time left, tick, ...]. Enemies it reaches stay red until it ends.
func gallahad_eclipse(u) -> void:
	if together and not is_host:
		return
	zones.append([u.global_position, "eclipse", u.team, ECLIPSE_SPREAD + ECLIPSE_DARK, 99.0])
	on_ability_used(u)


func _eclipse_tick(z) -> void:
	var age: float = ECLIPSE_SPREAD + ECLIPSE_DARK - z[3]
	var r: float = ECLIPSE_R * clampf(age / ECLIPSE_SPREAD, 0.0, 1.0)
	for e in units:
		if e.team == z[2] or not e.alive or e.gone:
			continue
		if e.reveal_t > 0 or e.global_position.distance_to(z[0]) < r:
			e.reveal_t = maxf(e.reveal_t, z[3])
			if age >= ECLIPSE_SPREAD and not e.is_player:
				e.blind_t = maxf(e.blind_t, 0.3)   # bots can't see in the dark either


## Is an enemy GALLAHAD's blackout on me? (the shadow wave has finished spreading)
func eclipse_dark_for(team: int) -> float:
	var left := 0.0
	for z in zones:
		if z[1] == "eclipse" and z[2] != team and z[3] <= ECLIPSE_DARK:
			left = maxf(left, z[3])
	return left


func bastion_blast(u) -> void:
	if together and not is_host:
		return
	waves.append([u.global_position + u.aim_dir * 20.0, u.aim_dir, BLAST_LEN, u.team, [], units.find(u), "steel"])


func add_tide(p: Vector2, along: Vector2, team: int) -> void:
	if together and not is_host:
		return
	zones.append([p, "tide", team, TIDE_TIME, 99.0, along.angle()])


## Is this spot inside an enemy water wall?
func in_tide(p: Vector2, team: int) -> bool:
	for z in zones:
		if z[1] != "tide" or z[2] == team:
			continue
		var d := Vector2.from_angle(z[5])
		var to: Vector2 = p - z[0]
		if absf(to.dot(d)) < TIDE_LEN / 2.0 and absf(to.dot(d.orthogonal())) < TIDE_THICK + Unit.RADIUS * 0.5:
			return true
	return false


func kiff_tsunami(i: int, a: Vector2, d: Vector2) -> void:
	if i < 0 or i >= units.size():
		return
	var u = units[i]
	if not u.alive or u.gone or u.ability != "water" or u.ult_kills < ULT_KILLS:
		return
	u.ult_kills = 0
	waves.append([a, d, WAVE_LEN, u.team, [], i, "water"])
	on_ability_used(u)


@rpc("any_peer", "reliable")
func net_tsunami(a: Vector2, d: Vector2) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			kiff_tsunami(i, a, d.normalized())


## The wave rolls along its path (through walls). Each enemy it reaches: 50 damage and pushed along.
func _update_waves(delta: float) -> void:
	if together and not is_host:
		return
	for w in waves:
		var steel: bool = w[6] == "steel"
		var slash: bool = w[6] == "slash" or w[6] == "reap"
		var step: float = minf((BLAST_SPEED if steel else (SLASH_SPEED if slash else WAVE_SPEED)) * delta, w[2])
		var old: Vector2 = w[0]
		w[0] += w[1] * step
		w[2] -= step
		for j in units.size():
			var e = units[j]
			if e.team == w[3] or not e.alive or e.gone or j in w[4]:
				continue
			var to: Vector2 = e.global_position - old   # everything it swept past this frame
			var along: float = to.dot(w[1])
			var reach: float = 60.0 if steel else 34.0
			var width: float = BLAST_W if steel else (SLASH_W if slash else WAVE_W)
			if along > -reach and along < step + reach and absf(to.dot(w[1].orthogonal())) < width / 2.0:
				w[4].append(j)
				var from = units[w[5]] if w[5] < units.size() else null
				if slash:   # GALLAHAD's sword wave / THANATOS's scythe charge
					e.take_hit(REAP_DMG if w[6] == "reap" else SLASH_DAMAGE, from)
					continue
				if steel:   # BASTION's blast: heavy damage, stunned and blinded
					if e.sub_t <= 0:
						e.knock = w[1] * 500.0
					e.take_hit(BLAST_DAMAGE, from)
					if e.shield_t <= 0:
						e.stun_t = maxf(e.stun_t, BLAST_STUN)
						e.blind_t = maxf(e.blind_t, BLAST_BLIND)
					continue
				if e.sub_t <= 0:
					e.knock = w[1] * 950.0
				e.take_hit(WAVE_DAMAGE, from)
		if slash and not is_free(w[0]):   # the sword wave breaks on walls
			w[2] = 0.0
	waves = waves.filter(func(w): return w[2] > 0)


func shade_tp(i: int, p: Vector2) -> void:
	if i < 0 or i >= units.size():
		return
	var u = units[i]
	if not u.alive or u.gone or u.ability != "ghost" or u.ult_kills < ULT_KILLS or u.tp_t > 0 or not is_free(p):
		return
	u.ult_kills = 0
	u.tp_t = TP_TIME
	u.tp_to = p
	zones.append([u.global_position, "shadow", u.team, TP_TIME + 0.4, 99.0])
	zones.append([p, "shadow", u.team, TP_TIME + 0.4, 99.0])
	on_ability_used(u)


@rpc("any_peer", "reliable")
func net_shade_tp(p: Vector2) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			shade_tp(i, p)


func _draw_tp() -> void:
	var c := tp_map
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.03, 0.0, 0.06, 0.82))
	var f := ThemeDB.fallback_font
	var tsu := tp_mode == "tsunami"
	var por := tp_mode == "portal"
	var title := "SHADOW STEP  -  click where to go   (Esc / right click: cancel)"
	if por:
		title = ("SPATIAL LINK  -  click the first portal" if tsu_a.x < 0 else "SPATIAL LINK  -  click the second portal") + "   (Q / Esc / right click: close)"
	if tp_mode == "judge":
		title = "DIVINE JUDGEMENT  -  click where the holy beam falls   (Esc / right click: cancel)"
	if tsu:
		title = ("TSUNAMI  -  click where the wave starts" if tsu_a.x < 0 else "TSUNAMI  -  click which way it goes") + "   (Esc / right click: cancel)"
	var tcol := Color(0.45, 0.85, 1.0) if tsu or por else (Color(1.0, 0.85, 0.4) if tp_mode == "judge" else Color(0.85, 0.65, 1.0))
	c.draw_string_outline(f, Vector2(0, 62), title, HORIZONTAL_ALIGNMENT_CENTER, c.size.x, 24, 6, Color.BLACK)
	c.draw_string(f, Vector2(0, 62), title, HORIZONTAL_ALIGNMENT_CENTER, c.size.x, 24, tcol)
	var r := _tp_rect()
	if por:   # NEXUS: the map floats inside a glowing blue orb
		var oc := r.get_center()
		var orr := r.size.length() * 0.52
		for k in 6:
			c.draw_circle(oc, orr * (1.0 - k * 0.12), Color(0.1, 0.45, 1.0, 0.07 + k * 0.025))
		c.draw_arc(oc, orr, 0, TAU, 64, Color(0.5, 0.85, 1.0, 0.8), 3)
		c.draw_arc(oc, orr * 0.9, Time.get_ticks_msec() / 900.0, Time.get_ticks_msec() / 900.0 + 3.6, 40, Color(0.7, 0.4, 1.0, 0.6), 4)
		tp_map.queue_redraw()
	if minimap_tex:
		c.draw_texture_rect(minimap_tex, r, false)
	c.draw_rect(r, Color(0.75, 0.5, 1.0), false, 2)
	var k := r.size.x / (mcols * TILE)
	for i in flags.size():
		if not flags[i].visible:
			continue
		var fp: Vector2 = r.position + flags[i].global_position * k
		c.draw_rect(Rect2(fp - Vector2(7, 7), Vector2(14, 14)), Color.BLACK)
		c.draw_rect(Rect2(fp - Vector2(5, 5), Vector2(10, 10)), TEAM_COLORS[i].lightened(0.2))
	var mine := _my_team()
	for u in units:
		if u.team != mine or not u.alive or u.gone:
			continue
		var p: Vector2 = r.position + u.global_position * k
		var me: bool = u.is_player and u.is_local()
		c.draw_circle(p, 8 if me else 6, Color.WHITE if me else Color.BLACK)
		c.draw_circle(p, 6 if me else 5, TEAM_COLORS[mine])
	if por:
		var ok2 := r.has_point(tp_hover) and is_free(_tp_world(tp_hover))
		if tsu_a.x >= 0:   # the first portal, and a line to where the second one goes
			var pa: Vector2 = r.position + tsu_a * k
			if r.has_point(tp_hover):
				c.draw_dashed_line(pa, tp_hover, Color(0.5, 0.85, 1.0, 0.8), 2, 8)
			c.draw_circle(pa, 10, Color(0.15, 0.5, 1.0))
			c.draw_arc(pa, 12, 0, TAU, 20, Color(0.7, 0.95, 1.0), 3)
		if r.has_point(tp_hover):
			var pc := Color(0.5, 0.85, 1.0) if ok2 else Color(1, 0.3, 0.3)
			c.draw_arc(tp_hover, 12, 0, TAU, 20, pc, 3)
		return
	if tsu:
		if tsu_a.x >= 0:   # the wave's path: from the start, as far as it goes
			var a0: Vector2 = r.position + tsu_a * k
			var dir := (tp_hover - a0).normalized() if tp_hover.distance_to(a0) > 4 else Vector2.RIGHT
			var a1: Vector2 = a0 + dir * WAVE_LEN * k
			var side := dir.orthogonal() * WAVE_W / 2.0 * k
			c.draw_colored_polygon(PackedVector2Array([a0 - side, a1 - side, a1 + side, a0 + side]), Color(0.3, 0.7, 1.0, 0.35))
			c.draw_line(a0, a1, Color(0.5, 0.9, 1.0), 3)
			c.draw_colored_polygon(PackedVector2Array([a1 + dir * 14, a1 + side * 0.6, a1 - side * 0.6]), Color(0.5, 0.9, 1.0))
			c.draw_circle(a0, 7, Color(0.5, 0.9, 1.0))
		elif r.has_point(tp_hover):
			c.draw_arc(tp_hover, 14, 0, TAU, 24, tcol, 3)
		return
	if r.has_point(tp_hover):
		var ok := is_free(_tp_world(tp_hover))
		var col := Color(0.75, 0.45, 1.0) if ok else Color(1, 0.3, 0.3)
		c.draw_arc(tp_hover, 14, 0, TAU, 24, col, 3)
		c.draw_circle(tp_hover, 4, col)
		if not ok:
			c.draw_line(tp_hover + Vector2(-8, -8), tp_hover + Vector2(8, 8), col, 3)
			c.draw_line(tp_hover + Vector2(8, -8), tp_hover + Vector2(-8, 8), col, 3)


# X: Mia picks a teammate on a panel; that teammate answers Yes / No.
var recall_panel: PanelContainer = null
var recall_list := []          # unit indexes shown on the panel (keys 1..4)
var ask_panel: PanelContainer = null
var ask_from := -1             # Mia's unit index
var ask_t := 0.0


func recall_ui_open() -> bool:
	return (recall_panel != null and recall_panel.visible) or (ask_panel != null and ask_panel.visible) or (tp_map != null and tp_map.visible)


func _recall_key(key: int) -> bool:
	if ask_panel != null and ask_panel.visible:
		if key == KEY_Y:
			_answer_recall(true)
			return true
		if key == KEY_N or key == KEY_ESCAPE:
			_answer_recall(false)
			return true
	if recall_panel != null and recall_panel.visible:
		if key == KEY_ESCAPE or key == KEY_X:
			recall_panel.visible = false
			return true
		var i := key - KEY_1
		if i >= 0 and i < recall_list.size():
			_pick_recall(recall_list[i])
			return true
		return false
	if tp_map != null and tp_map.visible:
		if key == KEY_ESCAPE or key == KEY_X or (key == KEY_Q and tp_mode == "portal"):
			tp_map.visible = false
			return true
		return false
	if key == KEY_Q and not game_over:
		var mq = _local_unit()
		if mq and mq.alive and mq.ability == "void" and mq.mute_t <= 0 and not can_score(mq):
			if not _portals_of(units.find(mq))[0] == null:
				if together and not is_host:
					net_portal_close.rpc_id(1)
				else:
					nexus_close(units.find(mq))
			elif mq.skill2_cd > 0:
				show_msg("SPATIAL LINK ready in %ds" % ceili(mq.skill2_cd), 1.2)
			elif in_arena_pos(mq.global_position):
				show_msg("No portals in here", 1.2)
			else:
				_open_tp("portal")
			return true
	if key == KEY_X and not game_over:
		var me = _local_unit()
		if me and me.alive and me.ability == "ghost":
			if me.ult_kills < ULT_KILLS:
				show_msg("SHADOW STEP needs %d more kills" % (ULT_KILLS - me.ult_kills), 1.5)
			elif me.tp_t <= 0:
				_open_tp()
			return true
		if me and me.alive and me.ability == "water":
			if me.ult_kills < ULT_KILLS:
				show_msg("TSUNAMI needs %d more kills" % (ULT_KILLS - me.ult_kills), 1.5)
			else:
				_open_tp("tsunami")
			return true
		if me and me.alive and me.ability == "angel" and not swd:
			if me.mute_t > 0:
				show_msg("SKILLS MUTED", 1.2)
			elif me.ult_kills < ULT_KILLS:
				show_msg("DIVINE JUDGEMENT needs %d more kills" % (ULT_KILLS - me.ult_kills), 1.5)
			elif me.rise_t <= 0:
				_open_tp("judge")
			return true
		if me and me.alive and me.ability == "heal":
			if me.ult_kills < ULT_KILLS:
				show_msg("RECALL needs %d more kills" % (ULT_KILLS - me.ult_kills), 1.5)
			else:
				_open_recall(me)
			return true
	return false


func _box(title: String) -> Array:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.08, 0.07, 0.94)
	sb.border_color = Color(0.45, 1.0, 0.75)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(16)
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	v.add_child(_cell(title, Color(0.6, 1.0, 0.8), 22))
	var l := CanvasLayer.new()
	l.layer = 4
	add_child(l)
	l.add_child(pc)
	return [pc, v]


func _open_recall(me) -> void:
	if recall_panel != null:
		recall_panel.get_parent().queue_free()
	var bv := _box("RECALL: who comes back to you?")
	recall_panel = bv[0]
	var v: VBoxContainer = bv[1]
	recall_list.clear()
	for i in units.size():
		var u = units[i]
		if u != me and u.team == me.team and u.alive and not u.gone:
			recall_list.append(i)
			var b := Button.new()
			b.text = "%d   %s   (%s)" % [recall_list.size(), u.board_name, Abilities.LIST.get(Abilities.char_of(u.ability, u.board_name), {}).get("char", "")]
			b.add_theme_font_size_override("font_size", 20)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var idx := i
			b.pressed.connect(func(): _pick_recall(idx))
			v.add_child(b)
	if recall_list.is_empty():
		v.add_child(_cell("No teammate alive right now.", Color(1, 0.6, 0.6), 18))
	v.add_child(_cell("Click a name or press its number.   X / Esc: close", Color(0.75, 0.75, 0.8), 14))
	recall_panel.reset_size()
	recall_panel.position = (Vector2(COLS * TILE, ROWS * TILE) - recall_panel.size) / 2.0


func _pick_recall(target: int) -> void:
	if recall_panel:
		recall_panel.visible = false
	var me = _local_unit()
	if me == null:
		return
	show_msg("Asking %s to come back..." % units[target].board_name, 2.0)
	if together and not is_host:
		net_recall_pick.rpc_id(1, target)
	else:
		recall_request(units.find(me), target)


## Host: Mia (unit mi) wants to pull teammate ti back.
func recall_request(mi: int, ti: int) -> void:
	if mi < 0 or ti < 0 or mi >= units.size() or ti >= units.size():
		return
	var mia = units[mi]
	var t = units[ti]
	if not mia.alive or not t.alive or t.team != mia.team or mia.ult_kills < ULT_KILLS:
		return
	if not t.is_player:
		_do_recall(mia, t)   # bots always say yes
	elif t.is_local():
		_show_recall_ask(mi)
	else:
		net_recall_ask.rpc_id(t.peer_id, mi)


@rpc("any_peer", "reliable")
func net_recall_pick(ti: int) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			recall_request(i, ti)


@rpc("authority", "reliable")
func net_recall_ask(mi: int) -> void:
	_show_recall_ask(mi)


func _show_recall_ask(mi: int) -> void:
	if ask_panel != null:
		ask_panel.get_parent().queue_free()
	ask_from = mi
	ask_t = 8.0
	var bv := _box("%s wants to bring you back to her." % units[mi].board_name)
	ask_panel = bv[0]
	var v: VBoxContainer = bv[1]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	for yes in [true, false]:
		var b := Button.new()
		b.text = "YES  (Y)" if yes else "NO  (N)"
		b.custom_minimum_size = Vector2(150, 44)
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(func(): _answer_recall(yes))
		h.add_child(b)
	v.add_child(h)
	v.add_child(_cell("Teleport to her now?", Color(0.75, 0.75, 0.8), 14))
	ask_panel.reset_size()
	ask_panel.position = (Vector2(COLS * TILE, ROWS * TILE) - ask_panel.size) / 2.0 + Vector2(0, -120)


func _answer_recall(yes: bool) -> void:
	if ask_panel:
		ask_panel.visible = false
	var me = _local_unit()
	if me == null or ask_from < 0:
		return
	if together and not is_host:
		net_recall_answer.rpc_id(1, ask_from, yes)
	else:
		recall_answer(units.find(me), ask_from, yes)
	ask_from = -1


@rpc("any_peer", "reliable")
func net_recall_answer(mi: int, yes: bool) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			recall_answer(i, mi, yes)


## Host: teammate ti answered Mia (mi).
func recall_answer(ti: int, mi: int, yes: bool) -> void:
	if mi < 0 or mi >= units.size() or ti < 0 or ti >= units.size():
		return
	if yes:
		_do_recall(units[mi], units[ti])
	else:
		_tell(units[mi], "%s said NO" % units[ti].board_name)


func _do_recall(mia, t) -> void:
	if not mia.alive or not t.alive or mia.ult_kills < ULT_KILLS:
		return
	mia.ult_kills = 0
	var spot: Vector2 = mia.global_position
	for i in 12:
		var p: Vector2 = mia.global_position + Vector2.from_angle(i * TAU / 12) * 34
		if is_free(p):
			spot = p
			break
	t.global_position = spot
	t.knock = Vector2.ZERO
	t.velocity = Vector2.ZERO
	t.path = PackedVector2Array()
	_tell(mia, "%s is back with you!" % t.board_name)
	_tell(t, "%s brought you back!" % mia.board_name)


## Message for one player (on the host's screen or a friend's).
func _tell(u, text: String) -> void:
	if not u.is_player:
		return
	if u.is_local():
		show_msg(text, 2.5)
	elif together and is_host:
		net_msg.rpc_id(u.peer_id, text, 2.5)


func _update_recall_ui(delta: float) -> void:
	if ask_panel != null and ask_panel.visible:
		ask_t -= delta
		if ask_t <= 0:
			_answer_recall(false)
	var me = _local_unit()
	if recall_panel != null and recall_panel.visible and (me == null or not me.alive or game_over):
		recall_panel.visible = false


## The key help at the bottom, for the character you play.
func _update_help(ab: String) -> void:
	var my_ab: Dictionary = Abilities.LIST.get(ab, {})
	if swd:   # SWORDSMAN: no guns, no skills
		help_label.text = "WASD move   Click swing the sword   Space jump   Ctrl crouch   Shift run   Hold E take flag   Hold Q score   Tab board   Enter chat (Shift+Enter all)   Esc menu"
	elif plant and my_ab.get("keys", false):   # STORM FLAG
		help_label.text = "WASD move   Click shoot   Space jump   Ctrl crouch   Shift run   1/2/3 weapon   B buy   C hold flag   V drop flag / gun   Hold R plant / pull flag (R reload)   F %s   Q %s   X %s   Enter chat (Shift+Enter all)   Esc menu" % [my_ab.f_name.to_lower(), my_ab.q_name.to_lower(), my_ab.x_name.to_lower()]
	elif my_ab.get("keys", false):
		help_label.text = "WASD move   Click shoot   Space jump   Ctrl crouch   Shift run   1/2/3 weapon   R reload   Y inspect   Hold E flag   F %s   Q %s / score   X %s   Enter chat (Shift+Enter all)   Esc menu" % [my_ab.f_name.to_lower(), my_ab.q_name.to_lower(), my_ab.x_name.to_lower()]
	else:
		help_label.text = "WASD move   Click shoot   Space jump   Ctrl crouch   Shift run   1/2 gun   Hold E take flag   Hold Q score   F ability   Enter chat (Shift+Enter all)   Esc menu"
	if OS.has_feature("mobile") or Engine.get_meta("force_touch", false):
		help_label.text = "Left pad: move   Drag the gun: aim and shoot   Hold TAKE: take flag   Hold SCORE: score   Hold RUN: run   SKILL: ability"


# ---------- character pick (before the match) ----------
# One character per team, no copies: a character a teammate locked is locked for you.
# Single and the host run the timer and the bots; friends send their pick to the host.

func _start_picks() -> void:
	picking = true
	picks = []
	for u in units:
		picks.append(["", false])
		u.set_physics_process(false)
		u.set_process(false)
	var me = _local_unit()
	var i := units.find(me)
	var last: String = Abilities.my_ability()
	if i >= 0 and last in Abilities.owned():
		picks[i][0] = last   # start on the character you played last time
	for j in units.size():
		if not units[j].is_player:
			bot_pick_t[j] = randf_range(1.0, 3.0) if units[j].team == 0 else randf_range(2.0, 12.0)
	if oam:
		cap_phase = true
		cap_left = CAP_TIME
		pick_left = OAM_PICK_TIME
		captains = [-1, -1]
		cap_vote = []
		for j in units.size():
			cap_vote.append(-1)
			picks[j] = ["", false]
			if not units[j].is_player:
				bot_pick_t[j] = randf_range(1.0, 5.0)   # when this bot votes
	pick_screen = PickScreen.new()
	pick_screen.game = self
	add_child(pick_screen)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Is this character locked by someone else on unit i's team?
func _pick_taken(i: int, ch: String) -> bool:
	if oam:
		return false   # ONE AND MANY: the whole team plays the same Snatcher
	for j in units.size():
		if j != i and units[j].team == units[i].team and picks[j][1] and picks[j][0] == ch:
			return true
	return false


func _free_chars(i: int) -> Array:
	return _can_play(i).filter(func(c): return not _pick_taken(i, c))


## The Snatchers unit i may get when time runs out: bots any, you the ones you own,
## other players only the 5 free starters (this computer doesn't know what they bought).
func _can_play(i: int) -> Array:
	var u = units[i]
	if not u.is_player:
		return Abilities.ids()
	if u.is_local():
		return Abilities.owned()
	return Abilities.STARTERS.duplicate()


## You clicked a character (lock = false) or LOCK IN (lock = true).
func request_pick(ch: String, lock: bool) -> void:
	if not picking or not ch in Abilities.owned():   # only Snatchers you own
		return
	if together and not is_host:
		net_pick.rpc_id(1, ch, lock)
		var i := units.find(_local_unit())   # show it right away; the host has the last word
		if i >= 0 and not picks[i][1] and not lock and not _pick_taken(i, ch):
			picks[i][0] = ch
		return
	_apply_pick(units.find(_local_unit()), ch, lock)


func _apply_pick(i: int, ch: String, lock: bool) -> void:
	if oam:   # only the captain picks, for the whole team
		if cap_phase or i < 0 or i >= units.size() or i != captains[units[i].team] or picks[i][1] or not Abilities.LIST.has(ch):
			return
		_oam_set(units[i].team, ch, lock)
		pick_send_t = 0.0
		return
	if i < 0 or i >= picks.size() or picks[i][1] or not Abilities.LIST.has(ch) or _pick_taken(i, ch):
		return
	picks[i] = [ch, lock]
	pick_send_t = 0.0


@rpc("any_peer", "reliable")
func net_pick(ch: String, lock: bool) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for j in units.size():
		if units[j].peer_id == id:
			_apply_pick(j, ch, lock)


@rpc("authority", "reliable")
func net_picks(p: Array, left: float, end_t: float, cap := []) -> void:
	if cap.size() == 4:
		var me_i := units.find(_local_unit())
		var my_vote: int = cap_vote[me_i] if me_i >= 0 and me_i < cap_vote.size() else -1
		cap_phase = cap[0]
		cap_vote = cap[1]
		captains = cap[2]
		cap_left = cap[3]
		if cap_phase and me_i >= 0 and me_i < cap_vote.size() and cap_vote[me_i] == -1:
			cap_vote[me_i] = my_vote   # keep my click until the host hears it
	var i := units.find(_local_unit())
	var hover: String = picks[i][0] if i >= 0 and i < picks.size() else ""
	picks = p
	if i >= 0 and i < picks.size() and not picks[i][1] and picks[i][0] == "" and hover != "":
		picks[i][0] = hover   # keep what I clicked until the host hears it
	pick_left = left
	pick_end = end_t


@rpc("authority", "reliable", "call_local")
func net_pick_done(p: Array) -> void:
	_finish_picks(p)


func _pick_tick(delta: float) -> void:
	if together and not is_host:
		if cap_phase:
			cap_left -= delta
		else:
			pick_left -= delta
		return
	if oam:
		_oam_tick(delta)
		return
	pick_left -= delta
	pick_elapsed += delta
	# bots pick a character nobody on their team has locked
	for j in bot_pick_t.keys():
		if picks[j][1]:
			continue
		bot_pick_t[j] -= delta
		if not together and units[j].team == 0 and pick_left > 6.0:
			var me = _local_unit()   # your bots wait for you to lock first
			if me and not picks[units.find(me)][1]:
				continue
		if bot_pick_t[j] <= 0:
			var free := _free_chars(j)
			var hovered := []   # leave the characters players are looking at
			for k in units.size():
				if units[k].is_player and units[k].team == units[j].team and not picks[k][1]:
					hovered.append(picks[k][0])
			var nice := free.filter(func(c): return not c in hovered)
			var pool: Array = nice if not nice.is_empty() else free
			if not pool.is_empty():
				picks[j] = [pool.pick_random(), true]
	# time up: lock what you are on, or a random free one
	if pick_left <= 0:
		for j in units.size():
			if picks[j][1]:
				continue
			var ch: String = picks[j][0]
			if ch == "" or _pick_taken(j, ch):
				var free := _free_chars(j)
				ch = free.pick_random() if not free.is_empty() else Abilities.STARTERS.pick_random()
			picks[j] = [ch, true]
	var all_locked := picks.all(func(p): return p[1])
	if all_locked and pick_end < 0 and pick_elapsed > 2.0:
		pick_end = 1.5
	if together:
		pick_send_t -= delta
		if pick_send_t <= 0:
			pick_send_t = 0.2
			net_picks.rpc(picks, pick_left, pick_end)
	if pick_end >= 0:
		pick_end -= delta
		if pick_end <= 0:
			if together:
				net_pick_done.rpc(picks)
			else:
				_finish_picks(picks)


func _finish_picks(p: Array) -> void:
	if not picking:
		return
	picks = p
	for j in mini(units.size(), picks.size()):
		var u = units[j]
		var ch: String = picks[j][0] if Abilities.LIST.has(picks[j][0]) else "dash"
		u.ability = ch
		u.role = Abilities.role_of_char(ch)
		u.set_physics_process(true)
		u.set_process(true)
		if u.is_player and u.is_local():
			Abilities.equip(ch)   # remember it for next time
			_update_help(ch)
	picking = false
	if pick_screen:
		pick_screen.queue_free()
		pick_screen = null


# ---------------- DRAW VOTE ----------------
# At 10:00 with no winner, every player (and bot) votes DRAW or CONTINUE.
# 3 or more DRAW votes = the match ends as a draw. Otherwise 3 more minutes, then vote again.
const VOTE_TIME := 15.0
const DRAW_VOTES := 3
const EXTRA_TIME := 180.0
var vote_t := 0.0        # > 0 while the vote is open (synced to friends)
var vote_draw := 0
var vote_cont := 0
var vote_round := 0      # goes up each new vote, so friends can vote again
var votes := {}          # host: unit index -> true (draw) / false (continue)
var my_vote := 0         # this computer: 0 not voted, 1 DRAW, 2 CONTINUE


func _start_vote() -> void:
	vote_t = VOTE_TIME
	vote_round += 1
	votes = {}
	vote_draw = 0
	vote_cont = 0
	my_vote = 0
	for i in units.size():
		var u = units[i]
		if not u.is_player and not u.gone:   # bots vote by themselves
			votes[i] = randf() < 0.5
	_count_votes()
	show_msg("TIME UP!  Vote:  Y = DRAW   N = CONTINUE", 4.0)


func _count_votes() -> void:
	vote_draw = 0
	vote_cont = 0
	for k in votes:
		if votes[k]:
			vote_draw += 1
		else:
			vote_cont += 1


func _update_vote(delta: float) -> void:
	vote_t -= delta
	var voters := units.filter(func(u): return not u.gone).size()
	if vote_draw >= DRAW_VOTES and (vote_t <= 0 or vote_draw + vote_cont >= voters):
		vote_t = 0.0
		_end_match(-1)   # DRAW
	elif vote_t <= 0 or vote_draw + vote_cont >= voters:
		vote_t = 0.0
		match_time = EXTRA_TIME
		show_msg("Not enough DRAW votes (%d/%d): 3 more minutes!" % [vote_draw, DRAW_VOTES], 4.0)


## Y / N on this computer.
func _cast_vote(draw: bool) -> void:
	my_vote = 1 if draw else 2
	if is_host:
		var me = _local_unit()
		if me != null:
			_host_vote(units.find(me), draw)
	else:
		net_vote.rpc_id(1, draw)


@rpc("any_peer", "reliable")
func net_vote(draw: bool) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].is_player and units[i].peer_id == id:
			_host_vote(i, draw)
			return


func _host_vote(i: int, draw: bool) -> void:
	if vote_t <= 0 or i < 0 or votes.has(i):
		return
	votes[i] = draw
	_count_votes()


func _draw_vote_panel(cx: float) -> void:
	var f := ThemeDB.fallback_font
	var box := Rect2(cx - 210, 80, 420, 92)
	top_bar.draw_rect(box, Color(0.04, 0.05, 0.09, 0.9))
	top_bar.draw_rect(box, Color(1.0, 0.82, 0.3), false, 2.0)
	top_bar.draw_string(f, Vector2(box.position.x, 104), "TIME UP!  DRAW OR CONTINUE?   %ds" % ceili(vote_t), HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 18, Color(1.0, 0.85, 0.35))
	top_bar.draw_string(f, Vector2(box.position.x, 130), "DRAW  %d / %d          CONTINUE  %d" % [vote_draw, DRAW_VOTES, vote_cont], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 17, Color.WHITE)
	var hint := "Y = DRAW      N = CONTINUE"
	if my_vote == 1:
		hint = "You voted DRAW"
	elif my_vote == 2:
		hint = "You voted CONTINUE"
	top_bar.draw_string(f, Vector2(box.position.x, 158), hint, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 16, Color(0.7, 0.9, 1.0))


## SF after a match: Normal win 50 / draw 25 / loss 10, Ranked win 100 / draw 50 / loss 25.
func _give_sf(result: String) -> void:
	var table := {}
	if together and Engine.get_meta("ranked", false):
		table = {"win": 100, "draw": 50, "loss": 25}
	elif Engine.get_meta("normal", false):
		table = {"win": 50, "draw": 25, "loss": 10}
	if table.is_empty():
		return
	var sf: int = table[result]
	Abilities.add_coins(sf)
	var line := "+%d SF   (you have %d SF)" % [sf, Abilities.my_coins()]
	if rp_label.text == "":
		rp_label.text = line
		rp_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	else:
		rp_label.text += "\n" + line


# ---------------- ONE AND MANY: captain vote + team pick ----------------

func _oam_set(team: int, ch: String, lock: bool) -> void:
	for j in units.size():
		if units[j].team == team:
			picks[j] = [ch, lock]


## You clicked a teammate on the pick screen: vote them as captain (not yourself).
func request_cap_vote(target: int) -> void:
	var i := units.find(_local_unit())
	if together and not is_host:
		if cap_phase and i >= 0 and target != i and cap_vote[i] == -1:
			cap_vote[i] = target   # show it right away
		net_cap_vote.rpc_id(1, target)
		return
	_apply_cap_vote(i, target)


@rpc("any_peer", "reliable")
func net_cap_vote(target: int) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for j in units.size():
		if units[j].peer_id == id and units[j].is_player:
			_apply_cap_vote(j, target)


func _apply_cap_vote(i: int, target: int) -> void:
	if not cap_phase or i < 0 or i >= units.size() or target < 0 or target >= units.size():
		return
	if target == i or units[target].team != units[i].team or cap_vote[i] != -1:
		return
	cap_vote[i] = target
	pick_send_t = 0.0


## Votes counted: the most votes wins (a tie: one of them at random).
func _choose_captains() -> void:
	cap_phase = false
	for t in 2:
		var count := {}
		var team := []
		for j in units.size():
			if units[j].team == t:
				team.append(j)
				var v: int = cap_vote[j]
				if v >= 0:
					count[v] = count.get(v, 0) + 1
		if team.is_empty():
			continue
		var best := -1
		var best_n := 0
		var tied := []
		for j in team:
			var n: int = count.get(j, 0)
			if n > best_n:
				best_n = n
				tied = [j]
			elif n == best_n:
				tied.append(j)
		best = tied.pick_random()
		captains[t] = best
		if not units[best].is_player:
			bot_pick_t[best] = randf_range(2.0, 5.0)
		show_msg("%s team captain: %s" % [TEAM_NAMES[t], units[best].board_name], 3.0)
	pick_left = OAM_PICK_TIME
	pick_send_t = 0.0


func _oam_tick(delta: float) -> void:
	pick_elapsed += delta
	if cap_phase:
		cap_left -= delta
		for j in units.size():   # bots vote for a teammate (never themselves)
			if units[j].is_player or cap_vote[j] != -1:
				continue
			bot_pick_t[j] = bot_pick_t.get(j, 1.0) - delta
			if bot_pick_t[j] <= 0:
				var mates := []
				for k in units.size():
					if k != j and units[k].team == units[j].team:
						mates.append(k)
				if not mates.is_empty():
					cap_vote[j] = mates.pick_random()
		if cap_left <= 0 or not cap_vote.has(-1):
			_choose_captains()
	else:
		pick_left -= delta
		for t in 2:
			var c: int = captains[t]
			if c < 0 or picks[c][1]:
				continue
			if not units[c].is_player:   # a bot captain picks any Snatcher
				bot_pick_t[c] = bot_pick_t.get(c, 2.0) - delta
				if bot_pick_t[c] <= 0:
					_oam_set(t, Abilities.ids().pick_random(), true)
			if pick_left <= 0 and not picks[c][1]:   # time up: what the captain is on, or a random one
				var ch: String = picks[c][0]
				if not Abilities.LIST.has(ch):
					ch = _can_play(c).pick_random()
				_oam_set(t, ch, true)
		if picks.all(func(p): return p[1]) and pick_end < 0:
			pick_end = 1.5
	if together:
		pick_send_t -= delta
		if pick_send_t <= 0:
			pick_send_t = 0.2
			net_picks.rpc(picks, pick_left, pick_end, [cap_phase, cap_vote, captains, cap_left])
	if pick_end >= 0:
		pick_end -= delta
		if pick_end <= 0:
			if together:
				net_pick_done.rpc(picks)
			else:
				_finish_picks(picks)

# ---------- REEL: chains ----------
# F / Q throw a chain. If it hooks an enemy, press the key again (within 3 s):
# F dashes Reel to them, Q pulls them to Reel; both deal 25 damage.
# X: a binding chain: the enemy stays tethered and can't move or shoot for 4 s.
const CHAIN_SPEED := 1100.0
const CHAIN_RANGE := 560.0
const CHAIN_WAIT := 3.0
const CHAIN_DMG := 25
const CHAIN_MOVE := 1300.0
const BIND_TIME := 4.0
var chains := []        # host: {u, head, dir, left, kind, target, t, state}
var net_chains := []    # friends: [from, head, kind]


func reel_throw(u, kind: String) -> void:
	chains = chains.filter(func(c): return c.u != u or c.kind != kind)
	chains.append({"u": u, "head": u.global_position + u.aim_dir * 18.0, "dir": u.aim_dir, "left": CHAIN_RANGE,
			"kind": kind, "target": null, "t": 0.0, "state": "fly"})
	on_ability_used(u)


func _chain_of(u, kind: String):
	for c in chains:
		if c.u == u and c.kind == kind:
			return c
	return null


## A chain of this kind is out (flying or hooked).
func reel_busy(u, kind: String) -> bool:
	return _chain_of(u, kind) != null


func reel_hooked(u, kind: String) -> bool:
	var c = _chain_of(u, kind)
	return c != null and c.state == "hooked"


## F / Q pressed again: dash to the enemy, or pull them in.
func reel_second(u, kind: String) -> void:
	var c = _chain_of(u, kind)
	if c and c.state == "hooked":
		c.state = "move"
		c.t = 0.0


func _update_chains(delta: float) -> void:
	if together and not is_host:
		return
	for c in chains.duplicate():
		var u = c.u
		if not is_instance_valid(u) or not u.alive:
			chains.erase(c)
			continue
		c.t += delta
		var tg = c.target
		if c.state != "fly" and (tg == null or not is_instance_valid(tg) or not tg.alive):
			chains.erase(c)
			continue
		match c.state:
			"fly":
				var step: float = minf(CHAIN_SPEED * delta, c.left)
				var a: Vector2 = c.head
				var b: Vector2 = a + c.dir * step
				c.left -= step
				var hit = null
				for e in units:
					if e.team == u.team or not e.alive or e.gone or e.sub_t > 0 or e.ghost_t > 0:
						continue
					if Geometry2D.get_closest_point_to_segment(e.global_position, a, b).distance_to(e.global_position) < 24.0:
						hit = e
						break
				c.head = b
				if hit:
					if hit.shield_t > 0:
						chains.erase(c)
						continue
					c.target = hit
					c.t = 0.0
					if c.kind == "bind":
						c.state = "bound"
						hit.stun_t = maxf(hit.stun_t, BIND_TIME)
						hit.lock_t = maxf(hit.lock_t, BIND_TIME)
						if hit.carrying:
							_drop_flag_of(hit)
					else:
						c.state = "hooked"
				elif not is_free(b) or c.left <= 0.0:
					chains.erase(c)
			"hooked":
				c.head = tg.global_position
				if c.t > CHAIN_WAIT or u.global_position.distance_to(tg.global_position) > CHAIN_RANGE * 1.3:
					chains.erase(c)
			"bound":
				c.head = tg.global_position
				tg.stun_t = maxf(tg.stun_t, 0.05)
				if c.t >= BIND_TIME:
					chains.erase(c)
			"move":
				var mover = u if c.kind == "dash" else tg
				var goal: Vector2 = tg.global_position if c.kind == "dash" else u.global_position
				var to: Vector2 = goal - mover.global_position
				var done: bool = to.length() < 44.0 or c.t > 0.8
				if not done:
					var col = mover.move_and_collide(to.normalized() * minf(CHAIN_MOVE * delta, to.length() - 40.0))
					if col:
						done = true
				c.head = tg.global_position
				if done:
					tg.take_hit(CHAIN_DMG, u)
					add_blast(tg.global_position)
					chains.erase(c)


func _drop_flag_of(u) -> void:
	if u.carrying:
		var f = u.carrying
		u.carrying = null
		drop_flag(f, u.global_position)


## What everyone draws: [from, head, kind].
func chain_view() -> Array:
	var out := []
	for c in chains:
		if is_instance_valid(c.u):
			out.append([c.u.global_position, c.head, c.kind])
	return out


func chains_to_draw() -> Array:
	return net_chains if (together and not is_host) else chain_view()


func _draw_chains() -> void:
	for c in chains_to_draw():
		var col := Color(1.0, 0.85, 0.3) if c[2] == "bind" else Color(0.85, 0.85, 0.9)
		fx_layer.draw_line(c[0], c[1], Color(0.2, 0.2, 0.2), 4)
		fx_layer.draw_dashed_line(c[0], c[1], col, 3, 6)
		fx_layer.draw_circle(c[1], 5, Color(1.0, 0.6, 0.2))



# ---------- NEXUS: void shear, spatial link portals, rift prison ----------
const SHEAR_R := 130.0          # how far the knife slash reaches
const SHEAR_DMG := 40
const SHEAR_SWING := 0.3        # the swing; the 12 s cooldown starts after it
const PORTAL_R := 22.0          # step this close to a portal to go through
const PORTAL_TIME := 10.0       # how long the linked pair stays open
const RIFT_REACH := 600.0       # the rift takes the enemy in your crosshair, this far at most
const RIFT_Q_CUT := 0.4         # win the rift duel: Q cooldown cut by 40%
var portal_lock := {}           # unit index -> true until they step off the portal they came out of


## F: a slash in front of Nexus. Hurts enemies and breaks enemy traps it cuts.
func nexus_shear(u) -> void:
	if together and not is_host:
		return
	var p: Vector2 = u.global_position
	var fwd: Vector2 = u.aim_dir
	zones.append([p + fwd * 30.0, "shear", u.team, 0.3, 99.0, fwd.angle()])
	var space := get_world_2d().direct_space_state
	var in_cut := func(q: Vector2) -> bool:
		var to := q - p
		if to.length() > SHEAR_R or (to.length() > 30 and fwd.dot(to.normalized()) < 0.45):
			return false
		var ray := PhysicsRayQueryParameters2D.create(p, q, 2)
		return space.intersect_ray(ray).is_empty()
	for e in units:
		if e.team != u.team and e.alive and not e.gone and e.sub_t <= 0 and in_cut.call(e.global_position):
			e.take_hit(SHEAR_DMG, u)
			add_blast(e.global_position)
	for c in critters:   # wires, cameras, eyes, animals, clones...
		if c[2] != u.team and in_cut.call(c[0]):
			c[3] = 0
	for z in zones:      # roots, mushrooms, anchors, orbs...
		if z[2] != u.team and z[1] in ["roots", "shroom", "anchor", "orb", "tide"] and in_cut.call(z[0]):
			z[3] = 0.01
	on_ability_used(u)


const BH_R := 150.0     # enemy bullets this close bend into the black hole
const BH_EAT := 18.0    # ... and vanish here
const BH_TIME := 5.0


## F: a black hole ahead of Nexus for 5 s. Enemy bullets that fly near it are pulled in.
func nexus_black_hole(u) -> void:
	if together and not is_host:
		return
	zones.append([ahead_spot(u, 110.0), "blackhole", u.team, BH_TIME, 0.0, units.find(u)])
	on_ability_used(u)


## The centre of an enemy black hole near this spot, or INF if there is none.
func black_hole_near(p: Vector2, team: int) -> Vector2:
	for z in zones:
		if z[1] == "blackhole" and z[2] != team and p.distance_to(z[0]) < BH_R:
			return z[0]
	return Vector2.INF


## Nexus's portals: [first, second] zones (either can be null).
func _portals_of(i: int) -> Array:
	var out: Array = [null, null]
	for z in zones:
		if z[1] == "portal" and z[5] == i:
			out[z[6]] = z
	return out


## Q: Nexus picked 2 spots on the map; the linked portals open there.
func nexus_portals(i: int, a: Vector2, b: Vector2) -> void:
	if i < 0 or i >= units.size():
		return
	var u = units[i]
	if not u.alive or u.gone or u.ability != "void" or u.skill2_cd > 0 or _portals_of(i)[0] != null:
		return
	if not is_free(a) or not is_free(b) or in_arena_pos(a) or in_arena_pos(b) or a.distance_to(b) < PORTAL_R * 3:
		return
	zones.append([a, "portal", u.team, PORTAL_TIME, 0.0, i, 0])
	zones.append([b, "portal", u.team, PORTAL_TIME, 0.0, i, 1])
	on_ability_used(u)


## Q again while they are open: close them now (the cooldown starts).
func nexus_close(i: int) -> void:
	var pr := _portals_of(i)
	if pr[0] != null:
		_portal_closed(pr[0])


@rpc("any_peer", "reliable")
func net_portals(a: Vector2, b: Vector2) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			nexus_portals(i, a, b)


@rpc("any_peer", "reliable")
func net_portal_close() -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	for i in units.size():
		if units[i].peer_id == id:
			nexus_close(i)


## A portal closed or ran out: the other one goes too, and the 22 s cooldown starts.
func _portal_closed(z: Array) -> void:
	var i: int = z[5]
	for o in zones:
		if o[1] == "portal" and o[5] == i:
			o[3] = 0.0
	if i >= 0 and i < units.size():
		units[i].skill2_cd = Abilities.LIST["void"].cd2


## Host: teammates (players, not bots) who step on one portal come out of the other.
func _portal_walk() -> void:
	var pairs := {}
	for z in zones:
		if z[1] == "portal":
			if not pairs.has(z[5]):
				pairs[z[5]] = [null, null]
			pairs[z[5]][z[6]] = z
	for k in units.size():
		var u = units[k]
		if not u.alive or u.gone:
			portal_lock.erase(k)
			continue
		var near_any := false
		for i in pairs:
			var pr: Array = pairs[i]
			for s in 2:
				if pr[s] == null or u.global_position.distance_to(pr[s][0]) > PORTAL_R * 2:
					continue
				near_any = true
				var other = pr[1 - s]
				if other == null or u.team != pr[s][2] or not u.is_player or portal_lock.has(k):
					continue
				if u.global_position.distance_to(pr[s][0]) < PORTAL_R:
					u.global_position = other[0]
					u.velocity = Vector2.ZERO
					portal_lock[k] = true
					zones.append([pr[s][0], "shadow", u.team, 0.5, 99.0])
		if not near_any:
			portal_lock.erase(k)


func portal_label(u) -> String:
	var pr := _portals_of(units.find(u))
	if pr[0] != null:
		return "LINK %ds" % ceili(pr[0][3])
	return Abilities.LIST["void"].q_name


## X: the enemy in Nexus's crosshair (or the closest one near her) goes with her into a 1 vs 1 rift.
func nexus_rift(u) -> bool:
	if together and not is_host:
		return false
	if not arena.is_empty():
		return false
	var space := get_world_2d().direct_space_state
	var best = null
	var best_score := -1.0
	for e in units:
		if e.team == u.team or not e.alive or e.gone or e.sub_t > 0:
			continue
		var to: Vector2 = e.global_position - u.global_position
		if to.length() > RIFT_REACH:
			continue
		var dot: float = u.aim_dir.dot(to.normalized())
		if dot < 0.9 and to.length() > 200:
			continue
		var ray := PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)
		if not space.intersect_ray(ray).is_empty():
			continue
		var score := dot * 2.0 - to.length() / RIFT_REACH
		if score > best_score:
			best_score = score
			best = e
	if best == null:
		return false
	var me_i := units.find(u)
	var vi := units.find(best)
	arena = {"owner": me_i, "victims": [vi], "back": {me_i: u.global_position, vi: best.global_position}, "team": u.team, "flash": 99.0, "rift": true}
	for v in [u, best]:
		if v.carrying:
			drop_flag(v.carrying, v.global_position)
		v.velocity = Vector2.ZERO
		v.knock = Vector2.ZERO
		zones.append([v.global_position, "shadow", u.team, 0.8, 99.0])
	u.global_position = rift_center + Vector2(-6 * TILE, 0)
	best.global_position = rift_center + Vector2(6 * TILE, 0)
	on_ability_used(u)
	return true



# ---------- HEZA: corrosive trap, miasma vent, biohazard lockdown ----------
const MIASMA_R := 144.0         # 4.5 m
const MIASMA_TIME := 6.0
const MIASMA_DMG := 8           # per second
const MIASMA_SLOW := 0.75       # 25% slower
const ACID_TRIGGER := 34.0      # an enemy this close sets the trap off
const ACID_R := 80.0            # everyone this close to it gets Corroded
const CORRODE_TIME := 3.5
const BIO_TIME := 8.0
const BIO_R := 170.0            # base size, +25 px per bonus kill
const BIO_DMG := 10             # per second, +3 per bonus kill
const BIO_SLOW := 0.65


## F: a hidden acid trap just in front of her (2 at most; the oldest goes).
func heza_trap(u) -> void:
	if together and not is_host:
		return
	var i := units.find(u)
	var mine := zones.filter(func(z): return z[1] == "acid" and z[5] == i)
	if mine.size() >= 2:
		zones.erase(mine[0])
	zones.append([ahead_spot(u, 50.0), "acid", u.team, 99999.0, 0.0, i])
	on_ability_used(u)


## X: the toxic lockdown, bigger and stronger with every kill after the first 8.
func heza_bio(u) -> void:
	if together and not is_host:
		return
	var b: int = u.bio_bonus
	u.bio_bonus = 0
	zones.append([ahead_spot(u, 160.0), "biohazard", u.team, BIO_TIME, 0.0, units.find(u), BIO_R + 25.0 * b, BIO_DMG + 3 * b])
	on_ability_used(u)


## How much HEZA's gas slows someone here (1.0 = not at all).
func tox_slow(p: Vector2, team: int) -> float:
	var f := 1.0
	for z in zones:
		if z[2] == team:
			continue
		if z[1] == "miasma" and p.distance_to(z[0]) < MIASMA_R:
			f = minf(f, MIASMA_SLOW)
		elif z[1] == "ward" and p.distance_to(z[0]) < WARD_R:
			f = minf(f, WARD_SLOW)
		elif z[1] == "biohazard" and p.distance_to(z[0]) < z[6]:
			f = minf(f, BIO_SLOW)
	return f


## Host: what Heza's areas do.
func _heza_zone(z: Array) -> void:
	match z[1]:
		"miasma":
			if z[4] <= 0:
				z[4] = 1.0
				for e in _enemies_in(z[0], z[2], MIASMA_R):
					e.take_hit(MIASMA_DMG, _owner_of(z))
		"biohazard":
			if z[4] <= 0:
				z[4] = 1.0
				for e in _enemies_in(z[0], z[2], z[6]):
					e.take_hit(z[7], _owner_of(z))
		"acid":
			if not _enemies_in(z[0], z[2], ACID_TRIGGER).is_empty():
				for e in _enemies_in(z[0], z[2], ACID_R):
					e.corrode_t = CORRODE_TIME
					e.reveal_t = maxf(e.reveal_t, CORRODE_TIME)
				z[1] = "acidburst"
				z[3] = 0.6



# ---------- ASTRAT: mirage step (F), foxfire ping (Q), kitsune (X uses the wolf form code) ----------
const FOX_DECOY_LIFE := 8.0
const FOX_DECOY_HP := 40
const FOX_SPEED := 420.0        # px/s, the spirit flies through walls
const FOX_LIFE := 1.6           # about 670 px
const FOX_SCAN_R := 180.0
const FOX_MARK := 3.0           # marked (seen by her team) this long


## F: a glowing fox decoy where she was, facing back the way she came.
## [position, "foxdecoy", team, hp, owner index, tick, life, look angle, -1]
func astrat_decoy(u, dash: Vector2) -> void:
	if together and not is_host:
		return
	var i := units.find(u)
	critters = critters.filter(func(c): return not (c[1] == "foxdecoy" and c[4] == i))
	critters.append([u.global_position, "foxdecoy", u.team, FOX_DECOY_HP, i, 0.0, FOX_DECOY_LIFE, (-dash).angle(), -1])
	on_ability_used(u)


## Q: the fox spirit flame. [position, "foxfire", team, time left, tick, owner, direction, found someone]
func astrat_foxfire(u) -> void:
	if together and not is_host:
		return
	zones.append([u.global_position + u.aim_dir * 30.0, "foxfire", u.team, FOX_LIFE, 0.0, units.find(u), u.aim_dir, false])
	on_ability_used(u)


func _foxfire_tick(z: Array, delta: float) -> void:
	z[0] += z[6] * FOX_SPEED * delta
	for e in _enemies_in(z[0], z[2], FOX_SCAN_R):
		e.reveal_t = maxf(e.reveal_t, FOX_MARK)
		if not z[7]:
			z[7] = true
			add_ping(z[0], z[2])


## Everyone on this team: "the foxfire found an enemy" (works for friends online too).
var fox_alert_t := 0.0


func add_ping(p: Vector2, team: int) -> void:
	zones.append([p, "foxalert", team, 2.0, 99.0])



# ---------- ASTRAT kitsune: tail bind (F), nine-tails fire (Q), forest domain (X, X again = ally) ----------
const BIND_RANGE := 330.0
const BIND_DMG := 25
const BIND_STUN := 1.5
const NINE_R := 210.0
const NINE_DMG := 45
const NINE_MARK := 4.0
const FOREST_REACH := 280.0
const FOREST_TIME := 15.0


## F: spectral tails grab the enemy in front of the kitsune (closest to the crosshair).
func astrat_bind(u) -> void:
	if together and not is_host:
		return
	var best = null
	var bd := -1.0
	for e in _enemies_in(u.global_position, u.team, BIND_RANGE):
		var to: Vector2 = e.global_position - u.global_position
		var dot: float = to.normalized().dot(u.aim_dir)
		if dot > 0.7 and dot > bd and _can_see(u.global_position, e.global_position):
			bd = dot
			best = e
	var end: Vector2 = best.global_position if best else u.global_position + u.aim_dir * BIND_RANGE
	zones.append([u.global_position, "tailbind", u.team, 0.45, 99.0, units.find(u), end])
	if best:
		best.take_hit(BIND_DMG, u)
		best.stun_t = maxf(best.stun_t, BIND_STUN)
	on_ability_used(u)


## Q (after gathering): a wide fire blast around the kitsune that hurts and marks enemies.
func astrat_ninefire(u) -> void:
	if together and not is_host:
		return
	if not u.alive or u.wolf_t <= 0:
		return
	zones.append([u.global_position, "ninefire", u.team, 0.6, 99.0])
	for e in _enemies_in(u.global_position, u.team, NINE_R):
		e.take_hit(NINE_DMG, u)
		e.reveal_t = maxf(e.reveal_t, NINE_MARK)


## X: the kitsune takes every enemy near her into the Japanese forest (true if it worked).
func astrat_forest(u) -> bool:
	if together and not is_host:
		return false
	if not arena.is_empty():
		return false
	var near := _enemies_in(u.global_position, u.team, FOREST_REACH)
	if near.is_empty():
		return false
	var me_i := units.find(u)
	arena = {"owner": me_i, "victims": [], "back": {}, "team": u.team, "flash": 99.0, "forest": true, "time": FOREST_TIME, "ally": false}
	for v in [u] + near:
		var i := units.find(v)
		arena.back[i] = v.global_position
		if v.carrying:
			drop_flag(v.carrying, v.global_position)
		v.velocity = Vector2.ZERO
		v.knock = Vector2.ZERO
		if v != u:
			arena.victims.append(i)
	zones.append([u.global_position, "ninefire", u.team, 0.6, 99.0])
	u.global_position = forest_center + Vector2(-6 * TILE, 0)
	for k in near.size():
		near[k].global_position = forest_center + Vector2(6 * TILE, (k - (near.size() - 1) / 2.0) * 2.5 * TILE)
	on_ability_used(u)
	return true


## Can this kitsune press X again to bring a teammate into her forest?
func forest_ally_ready(u) -> bool:
	return not arena.is_empty() and arena.get("forest", false) and not arena.get("ally", true) and arena.owner < units.size() and units[arena.owner] == u


## X again: the closest teammate (not already inside) joins her in the forest.
func astrat_ally(u) -> void:
	if together and not is_host:
		return
	if not forest_ally_ready(u):
		return
	var best = null
	var bd := INF
	for t in units:
		if t == u or t.team != u.team or not t.alive or t.gone or in_arena_pos(t.global_position):
			continue
		var d: float = t.global_position.distance_to(arena.back[arena.owner])
		if d < bd:
			bd = d
			best = t
	arena.ally = true
	if best == null:
		return
	var i := units.find(best)
	arena.back[i] = best.global_position
	if best.carrying:
		drop_flag(best.carrying, best.global_position)
	best.velocity = Vector2.ZERO
	best.global_position = u.global_position + Vector2(0, 2 * TILE)
	if not _arena_free(best.global_position):
		best.global_position = forest_center + Vector2(-6 * TILE, 2 * TILE)
	zones.append([best.global_position, "ninefire", u.team, 0.4, 99.0])
	on_ability_used(u)


## Astrat's enemies inside her forest: thick mist and no mini-map.
func in_forest_lost(u) -> bool:
	return not arena.is_empty() and arena.get("forest", false) and u.team != arena.get("team", -1) and in_arena_pos(u.global_position) and arena_center_at(u.global_position) == forest_center


# ---------- SWORDSMAN: 8 teams of 2 ----------

func team_count() -> int:
	return SWD_TEAMS if swd else 2


## The 8 bases: the two normal ones (left and right), the 4 corners, the middle of the top and bottom.
func _swd_bases() -> void:
	var spots := [Vector2(0.06, 0.5), Vector2(0.94, 0.5), Vector2(0.08, 0.12), Vector2(0.92, 0.88),
			Vector2(0.92, 0.12), Vector2(0.08, 0.88), Vector2(0.5, 0.1), Vector2(0.5, 0.9)]
	var ref := Vector2i(int(base_pos[0].x / TILE), int(base_pos[0].y / TILE))
	for t in range(2, SWD_TEAMS):
		var want := Vector2i(int(spots[t].x * mcols), int(spots[t].y * mrows))
		base_pos[t] = _open_spot_near(want, ref)


## The free spot (3 x 3 tiles of floor) nearest to a tile, that you can walk to.
func _open_spot_near(want: Vector2i, ref: Vector2i) -> Vector2:
	for r in 20:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var c := want + Vector2i(dx, dy)
				if c.x < 2 or c.y < 2 or c.x > mcols - 3 or c.y > mrows - 3:
					continue
				var ok := true
				for oy in range(-1, 2):
					for ox in range(-1, 2):
						if grid[c.y + oy][c.x + ox] == "#":
							ok = false
				if ok and astar.get_id_path(ref, c).size() > 0:
					return Vector2((c.x + 0.5) * TILE, (c.y + 0.5) * TILE)
	return base_pos[0]


## Teams in the match (that have players), best score first.
func _team_order() -> Array:
	var list := []
	for t in team_count():
		if units.any(func(u): return u.team == t and not u.gone):
			list.append(t)
	list.sort_custom(func(a, b): return score[a] > score[b])
	return list


func _lead_team() -> int:
	if not swd:
		return 0 if score[0] >= score[1] else 1
	var order := _team_order()
	return order[0] if order.size() > 0 else 0


func _score_line() -> String:
	if not swd:
		return "BLUE  %d  -  %d  RED" % [score[0], score[1]]
	if game_over and winner >= 0:
		return "%s team wins the tournament!" % TEAM_NAMES[winner]
	var parts := []
	for t in _team_order():
		parts.append("%s %d" % [TEAM_NAMES[t], score[t]])
	return "   ".join(parts)


## SWORDSMAN top bar: the time in the middle, a box for each team (score + 2 players).
func _draw_swd_bar(cx: float, f: Font) -> void:
	var t := int(ceil(maxf(g_round_t, 0.0)))
	var box := Rect2(cx - 60, 2, 120, 50)
	top_bar.draw_rect(box, Color(0.04, 0.05, 0.09, 0.85))
	top_bar.draw_string(f, Vector2(box.position.x, 20), g_round_name(), HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 13, Color(1, 0.9, 0.4))
	top_bar.draw_string(f, Vector2(box.position.x, 40), "%d:%02d" % [t / 60, t % 60], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 20, Color.WHITE)
	top_bar.draw_string(f, Vector2(box.position.x, 51), "first to %d flags" % G_CAPS, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 10, Color(1, 1, 1, 0.6))
	var mine := _my_team()
	# my fight, under the bar: MY TEAM 1 - 0 THEIR TEAM (or OUT)
	var o: int = g_opp[mine] if mine < g_opp.size() else -1
	var line := ""
	var lc := Color.WHITE
	if g_out[mine]:
		line = "YOUR TEAM IS OUT - watching"
		lc = Color(1, 0.5, 0.5)
	elif o >= 0:
		line = "%s  %d  -  %d  %s" % [TEAM_NAMES[mine], score[mine], score[o], TEAM_NAMES[o]]
	elif not g_duels.is_empty():
		line = "You won this fight! Waiting for the next round..."
		lc = Color(0.6, 1, 0.6)
	if line != "":
		top_bar.draw_string_outline(f, Vector2(cx - 300, 76), line, HORIZONTAL_ALIGNMENT_CENTER, 600, 18, 4, Color.BLACK)
		top_bar.draw_string(f, Vector2(cx - 300, 76), line, HORIZONTAL_ALIGNMENT_CENTER, 600, 18, lc)
	for tm in SWD_TEAMS:
		var side := -1 if tm % 2 == 0 else 1
		var k := tm / 2
		var x: float = cx + side * (66 + k * 64) - (60 if side < 0 else 0)
		var r := Rect2(x, 2, 60, 50)
		var on: bool = units.any(func(u): return u.team == tm and not u.gone) and not g_out[tm]
		var c: Color = TEAM_COLORS[tm]
		top_bar.draw_rect(r, Color(0.04, 0.05, 0.09, 0.85 if on else 0.4))
		top_bar.draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), c if on else c.darkened(0.6))
		if tm == mine:
			top_bar.draw_rect(r, Color.WHITE, false, 2)
		if not on:
			top_bar.draw_string(f, Vector2(r.position.x, 34), "-", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, Color(1, 1, 1, 0.3))
			continue
		top_bar.draw_string(f, Vector2(r.position.x, 32), str(score[tm]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 24, c.lightened(0.3))
		var list := units.filter(func(u): return u.team == tm and not u.gone)
		for i in list.size():
			top_bar.draw_circle(Vector2(r.position.x + 22 + i * 16, 43), 5, c if list[i].alive else Color(0.3, 0.3, 0.3))


## SWORDSMAN bots: the flag to go steal (the closest one that is not carried).
func target_flag(u):
	var o: int = g_opp[u.team]
	if o >= 0 and flags[o].visible:
		return flags[o]
	return flags[u.team]


func _old_target_flag(u):
	var best = null
	var bd := INF
	for f in flags:
		if f.team == u.team or not f.visible or f.state == "carried":
			continue
		var d: float = u.global_position.distance_to(f.global_position)
		if d < bd:
			bd = d
			best = f
	if best == null:
		for f in flags:
			if f.team != u.team and f.visible:
				return f
		return flags[u.team]
	return best


# ---------- CABLE CAR ISLANDS (person's ask): two islands, the sea between, moving cable cars ----------
# Each line has one cabin going back and forth: it waits at a station, then crosses the sea.
# Everyone standing in the cabin when it leaves rides with it (and can still shoot).
# The time comes from match_time, so every computer sees the cabins in the same place.
const CAR_MAP := "Cable Car Islands"
const CAR_WAIT := 4.0
const CAR_TRAVEL := 10.0
const CAR_RADIUS := 42.0   # how close to the cabin's middle you must stand to get in
var car_riders := [[], []]   # per line: [unit, offset]
var car_moving := [false, false]


func cars_on() -> bool:
	return map_name == CAR_MAP


func car_rows() -> Array:
	return [9.0, mrows - 9.0]


## Where the cabin of a line is now, and whether it is moving.
func car_state(line: int) -> Array:
	var a := Vector2(23.0 * TILE, car_rows()[line] * TILE)
	var b := Vector2((mcols - 23.0) * TILE, a.y)
	var cycle := 2.0 * (CAR_WAIT + CAR_TRAVEL)
	var el := fposmod(MATCH_TIME - match_time + line * cycle / 2.0, cycle)
	if el < CAR_WAIT:
		return [a, false]
	el -= CAR_WAIT
	if el < CAR_TRAVEL:
		return [a.lerp(b, smoothstep(0.0, 1.0, el / CAR_TRAVEL)), true]
	el -= CAR_TRAVEL
	if el < CAR_WAIT:
		return [b, false]
	el -= CAR_WAIT
	return [b.lerp(a, smoothstep(0.0, 1.0, el / CAR_TRAVEL)), true]


func island_of(p: Vector2) -> int:
	return 0 if p.x < mcols * TILE / 2.0 else 1


## The cable car station on the same island, closest to p.
func nearest_dock(p: Vector2) -> Vector2:
	var x := 22.5 * TILE if island_of(p) == 0 else (mcols - 22.5) * TILE
	var best := Vector2.ZERO
	for r in car_rows():
		var d := Vector2(x, r * TILE)
		if best == Vector2.ZERO or p.distance_to(d) < p.distance_to(best):
			best = d
	return best


## Every frame (host / single): cabins that leave take everyone inside; cabins that arrive let them out.
func _update_cars() -> void:
	if not cars_on() or (together and not is_host):
		return
	for line in 2:
		var st := car_state(line)
		var pos: Vector2 = st[0]
		if st[1] and not car_moving[line]:   # leaving the station
			car_riders[line] = []
			for u in units:
				if u.alive and not u.gone and u.global_position.distance_to(pos) < CAR_RADIUS:
					var off: Vector2 = (u.global_position - pos).limit_length(22.0)
					car_riders[line].append([u, off])
					u.collision_mask = 0
		elif not st[1] and car_moving[line]:   # arrived
			for r in car_riders[line]:
				if is_instance_valid(r[0]):
					r[0].collision_mask = 6
					r[0].global_position = pos + r[1]
			car_riders[line] = []
		car_moving[line] = st[1]
		car_riders[line] = car_riders[line].filter(func(r): return is_instance_valid(r[0]) and r[0].alive)


## A rider's place in the cabin (null = not riding).
func ride_pos(u):
	if not cars_on():
		return null
	for line in 2:
		for r in car_riders[line]:
			if r[0] == u:
				return car_state(line)[0] + r[1]
	return null


# ---------- SWORDSMAN TOURNAMENT (person's ask: like a gauntlet) ----------
# A map of 3 x 3 rooms. Round 1: four 2 vs 2 fights in the corner rooms (each looks like a random map).
# The winners go to the 2 middle rooms (semifinals), then the final is in the center room.
# Each fight: steal the other team's flag, first to 2 wins. After 3 minutes: more flags, then more kills.
# The losing team is out (no respawn) and watches. No F / Q / X skills in this mode.
const G_MAP := "Gauntlet"
const G_RW := 26
const G_RH := 18
const G_CAPS := 2
const G_ROUND_TIME := 180.0
const G_THEMES := ["Japan Town", "Jungle", "Industrial Port", "Crystal Cave", "Roman Arena", "Village"]   # Lunar New Year removed (person)
var g_seed := 0
var g_themes := []        # theme of each room (index = cy * 3 + cx), "" = not used
var g_round := 0
var g_round_t := 0.0
var g_wait := 0.0
var g_out := [false, false, false, false, false, false, false, false]
var g_opp := [-1, -1, -1, -1, -1, -1, -1, -1]
var g_duels := []         # [team a, team b, room index, winner (-1 = still fighting)]
var g_kbase := [0, 0, 0, 0, 0, 0, 0, 0]


func g_room(i: int) -> Rect2i:
	var cx := i % 3
	var cy := i / 3
	return Rect2i(1 + cx * (G_RW + 1), 1 + cy * (G_RH + 1), G_RW, G_RH)


## The 9-room map. Corner rooms get a random theme, the middle rooms are Roman arenas.
func _gauntlet_rows(seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var w := 3 * (G_RW + 1) + 1
	var h := 3 * (G_RH + 1) + 1
	var cells := []
	for y in h:
		var row := []
		row.resize(w)
		row.fill("W")
		cells.append(row)
	var themes: Array = G_THEMES.duplicate()
	for i in themes.size():   # shuffle with the shared seed (same on every computer)
		var j := rng.randi_range(i, themes.size() - 1)
		var tmp = themes[i]
		themes[i] = themes[j]
		themes[j] = tmp
	g_themes = ["", "", "", "", "", "", "", "", ""]
	var corner := 0
	for i in 9:
		var r := g_room(i)
		if i == 3 or i == 5:   # left and right middle: gardens (not used)
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					cells[y][x] = "X"
			continue
		g_themes[i] = themes[corner] if i in [0, 2, 6, 8] else "Roman Arena"
		if i in [0, 2, 6, 8]:
			corner += 1
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				cells[y][x] = "."
		# cover: blocks placed on the left half and copied to the right half (fair for both teams)
		var tries := 0
		var placed := 0
		while placed < 6 and tries < 60:
			tries += 1
			var bw := rng.randi_range(1, 3)
			var bh := rng.randi_range(1, 3)
			var bx := rng.randi_range(5, G_RW / 2 - 1 - bw)
			var by := rng.randi_range(1, G_RH - 1 - bh)
			var ok := true
			for y in range(by - 1, by + bh + 1):
				for x in range(bx - 1, bx + bw + 1):
					if y < 0 or y >= G_RH or cells[r.position.y + y][r.position.x + x] != ".":
						ok = false
			if not ok:
				continue
			for y in range(by, by + bh):
				for x in range(bx, bx + bw):
					cells[r.position.y + y][r.position.x + x] = "O"
					cells[r.position.y + y][r.position.x + G_RW - 1 - x] = "O"
			placed += 1
	var out := []
	for row in cells:
		out.append("".join(row))
	return out


## The rooms of a round: 4 fights in the corners, 2 in the middle, 1 in the center.
func _g_rooms(n: int) -> Array:
	if n >= 3:
		return [0, 2, 6, 8]
	if n == 2:
		return [1, 7]
	return [4]


func _g_start_round() -> void:
	g_round += 1
	var teams := []
	for t in SWD_TEAMS:
		if not g_out[t] and units.any(func(u): return u.team == t and not u.gone):
			teams.append(t)
	var pairs := []
	for i in range(0, teams.size(), 2):
		pairs.append([teams[i], teams[i + 1] if i + 1 < teams.size() else -1])
	var rooms := _g_rooms(pairs.size())
	g_duels = []
	g_opp = [-1, -1, -1, -1, -1, -1, -1, -1]
	for f in flags:
		f.visible = false
	for i in pairs.size():
		var a: int = pairs[i][0]
		var b: int = pairs[i][1]
		var r := g_room(rooms[mini(i, rooms.size() - 1)])
		var mid := (r.position.y + G_RH / 2.0) * TILE
		base_pos[a] = Vector2((r.position.x + 2.5) * TILE, mid)
		if b >= 0:
			base_pos[b] = Vector2((r.end.x - 2.5) * TILE, mid)
			g_opp[a] = b
			g_opp[b] = a
		g_duels.append([a, b, rooms[mini(i, rooms.size() - 1)], a if b < 0 else -1])   # no opponent: wins at once
		for t in ([a] if b < 0 else [a, b]):
			score[t] = 0
			var f = flags[t]
			if f.carrier:
				f.carrier.carrying = null
			f.home = base_pos[t]
			_return_flag(f)
			f.visible = true
			g_kbase[t] = 0
			for u in units:
				if u.team == t:
					g_kbase[t] += u.kills
					u.carrying = null
					if u.alive:
						u.global_position = spawn_point(t)
						u.hp = u.max_hp()
						u.velocity = Vector2.ZERO
					else:
						u.respawn_t = minf(u.respawn_t, 1.0)
	g_round_t = G_ROUND_TIME
	var names := ["", "ROUND 1", "SEMIFINAL", "FINAL"]
	var label: String = "FINAL" if pairs.size() == 1 else ("SEMIFINAL" if pairs.size() == 2 else "ROUND 1")
	show_msg("%s! Steal the other team's flag: first to %d wins the fight." % [label, G_CAPS], 4.0)
	_update_score()


func g_round_name() -> String:
	var n := 0
	for d in g_duels:
		n += 1
	return "FINAL" if n == 1 else ("SEMIFINAL" if n == 2 else "ROUND 1")


func _g_update(delta: float) -> void:
	if game_over or g_duels.is_empty():
		return
	if g_wait > 0:
		g_wait -= delta
		if g_wait <= 0:
			var alive_teams := g_duels.map(func(d): return d[3])
			if alive_teams.size() <= 1:
				_end_match(alive_teams[0] if alive_teams.size() == 1 else -1)
			else:
				_g_start_round()
		return
	g_round_t = maxf(g_round_t - delta, 0.0)
	var all_done := true
	for d in g_duels:
		if d[3] != -1:
			continue
		var a: int = d[0]
		var b: int = d[1]
		var w := -1
		if score[a] >= G_CAPS:
			w = a
		elif score[b] >= G_CAPS:
			w = b
		elif g_round_t <= 0:
			var ka := _g_round_kills(a)
			var kb := _g_round_kills(b)
			if score[a] != score[b]:
				w = a if score[a] > score[b] else b
			elif ka != kb:
				w = a if ka > kb else b
			else:
				w = a if randf() < 0.5 else b
		if w == -1:
			all_done = false
			continue
		d[3] = w
		var l: int = b if w == a else a
		g_out[l] = true
		flags[l].visible = false
		for u in units:
			if u.team == l and u.alive:
				u._die(null)
		show_msg("%s team wins the fight! %s team is out." % [TEAM_NAMES[w], TEAM_NAMES[l]], 3.0)
	if all_done:
		g_wait = 4.0


func _g_round_kills(t: int) -> int:
	var k := 0
	for u in units:
		if u.team == t:
			k += u.kills
	return k - g_kbase[t]


func g_out_of(team: int) -> bool:
	return swd and g_out[team]



# ---------- THANATOS: tactical smoke, suppressive sweep (X = Death form, like Fenir's wolf) ----------
const SMOKE_R := 115.0
const SMOKE_TIME := 10.0
const SWEEP_RANGE := 330.0
const SWEEP_ANGLE := 0.36   # half the fan, in radians (about 20 degrees each side)
const SWEEP_DMG := 30
const SWEEP_TAG := 3.0


func in_smoke(p: Vector2) -> bool:
	for z in zones:
		if z[1] == "smoke" and p.distance_to(z[0]) < SMOKE_R:
			return true
	return false


## Does a smoke cloud sit between a and b?
func smoke_blocks(a: Vector2, b: Vector2) -> bool:
	for z in zones:
		if z[1] != "smoke":
			continue
		var c: Vector2 = Geometry2D.get_closest_point_to_segment(z[0], a, b)
		if c.distance_to(z[0]) < SMOKE_R * 0.9:
			return true
	return false


func thanatos_sweep(u) -> void:
	on_ability_used(u)
	if together and not is_host:
		return
	var space := get_world_2d().direct_space_state
	for k in 5:   # the burst you see: 5 quick lines in a tight fan
		var d: Vector2 = u.aim_dir.rotated(-SWEEP_ANGLE + k * SWEEP_ANGLE / 2.0)
		var end: Vector2 = u.global_position + d * SWEEP_RANGE
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(u.global_position, end, 2))
		if not hit.is_empty():
			end = hit.position
		add_tracer(u.global_position + d * 20.0, end, 0.85, 0.85)
	for e in units:
		if e.team == u.team or not e.alive or e.gone:
			continue
		var to: Vector2 = e.global_position - u.global_position
		if to.length() > SWEEP_RANGE or absf(u.aim_dir.angle_to(to)) > SWEEP_ANGLE + 0.08:
			continue
		if not space.intersect_ray(PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)).is_empty():
			continue   # behind a wall
		e.take_hit(SWEEP_DMG, u)
		e.reveal_t = maxf(e.reveal_t, SWEEP_TAG)
		e.slow_t = maxf(e.slow_t, 1.5)



## NEKHBET's Q (person's design): a cone of blinding sandstorm. Enemies in it: 25% slower,
## sand on their screen (bots can't see for a moment) and 35 damage over 3 s.
const SAND_RANGE := 320.0
const SAND_ANGLE := 0.6
func nekhbet_sand(u) -> void:
	on_ability_used(u)
	if together and not is_host:
		return
	add_zone("sandstorm", u.global_position + u.aim_dir * 200.0, u.team)
	var space := get_world_2d().direct_space_state
	for e in units:
		if e.team == u.team or not e.alive or e.gone:
			continue
		var to: Vector2 = e.global_position - u.global_position
		if to.length() > SAND_RANGE or absf(u.aim_dir.angle_to(to)) > SAND_ANGLE:
			continue
		if not space.intersect_ray(PhysicsRayQueryParameters2D.create(u.global_position, e.global_position, 2)).is_empty():
			continue   # behind a wall
		e.sand_t = Unit.SAND_TIME
		e.sand_tick = 0.6
		e.sand_from = u
		if not e.is_player:
			e.blind_t = maxf(e.blind_t, 1.5)


## THANATOS as Death: F charges forward with the scythe; the slash hits what it sweeps past.
const REAP_LEN := 170.0
const REAP_DMG := 30
## A kill as Death drops a soul orb that flies to him and heals him.
const SOUL_HEAL := 50
var souls := []   # [position, owner index, age]


func thanatos_reap(u) -> void:
	on_ability_used(u)
	if together and not is_host:
		return
	waves.append([u.global_position + u.aim_dir * 10.0, u.aim_dir, REAP_LEN, u.team, [], units.find(u), "reap"])


func thanatos_soul(k, p: Vector2) -> void:
	if together and not is_host:
		return
	souls.append([p, units.find(k), 0.0])


func _update_souls(delta: float) -> void:
	if together and not is_host:
		return
	for s in souls:
		s[2] += delta
		var o = units[s[1]] if s[1] >= 0 and s[1] < units.size() else null
		if o == null or not o.alive or o.wolf_t <= 0:
			s[2] = -99.0   # Death is gone: the soul fades
			continue
		if s[2] < 0.4:
			continue   # floats up first
		s[0] = s[0].move_toward(o.global_position, (500.0 + 900.0 * (s[2] - 0.4)) * delta)   # speeds up as it flies in
		if s[0].distance_to(o.global_position) < 24.0:
			o.hp = mini(o.max_hp(), o.hp + SOUL_HEAL)
			s[2] = -99.0
	souls = souls.filter(func(s): return s[2] >= 0.0)


# ---------- STORM FLAG: round mode. Buy time, one life, plant the flag on A / B (hold R),
# the flag rises for 60 s, then lightning strikes and an electric ring spreads 15 m.
# Defenders win by pulling it out (hold R for 10 s), by killing all attackers first, or when time runs out.
const SF_WIN := 13           # first team to 13 rounds (person, BUILD 155)
const SF_HALF := 12          # sides swap after round 12
const SF_BUY_TIME := 20.0
const SF_ROUND_TIME := 100.0
const SF_PLANT_TIME := 4.0
const SF_STORM_TIME := 60.0
const SF_PULL_TIME := 10.0
const SF_PULL_SAVE := 5.0    # pulled halfway: that part stays
const SF_RING_R := 15.0 * 32.0
const SF_RING_TIME := 2.0
const SF_END_TIME := 4.5
const SF_BARRIER := 150.0    # buy time: you can't leave this circle around your spawn
const SF_PULL_DIST := 45.0
const SF_START_CREDITS := 800
const SF_MAX_CREDITS := 9000
const SF_PRICES := {"spark": 0, "snub": 300, "flick": 500, "thunder": 800,
	"blitz": 1100, "boomer": 1100, "hornet": 1200, "razor": 1400, "crusher": 1700,
	"nova": 2400, "hawk": 2500, "standard": 2900, "rumble": 3000, "talon": 3100, "titan": 3300, "longshot": 4500}

var sf_phase := "buy"    # buy, live, planted, strike, end
var sf_t := 0.0
var sf_round := 0
var sf_atk := 0          # the team that attacks (plants) this round
var sf_state := "none"   # the storm flag: carried, dropped, planted
var sf_pos := Vector2.ZERO
var sf_carrier := -1
var sf_nopick := {}      # unit index -> seconds it can't pick the flag back up (it just threw it down)
var sf_ring := -1.0      # seconds since the lightning struck (-1 = not yet)
var sf_pull := 0.0       # how far the defenders pulled the flag out
var sf_site := 0         # the site the attacking bots go for
var sf_warned := false
var sf_home := [Vector2.ZERO, Vector2.ZERO]   # [left spawn, right spawn]
var sf_last_win := -1
var sf_want := ""        # me: the gun I clicked in the buy menu (sent to the host)
var sf_want_t := 0.0
var sf_ground := []      # guns lying on the ground: [pos, gun id]
var sf_reqs := []        # gun requests this buy time: [unit index, gun id, age]
var sf_act_n := 0        # me: counter for one-shot actions
var sf_seen_reqs := 0
var sf_panel: Control = null
var sf_btns := {}
var sf_title: Label
var sf_seen_phase := ""
var sf_thunder_t := 0.0
var sf_flash := 0.0      # white flash on the screen (lightning)
var sf_dark: ColorRect = null


## SUMMIT PEAK (person: "delete all, let create a new map"): when it goes out it becomes the ONLY map.
const SUMMIT_LIVE := true
const FORGE_LIVE := true   # MOLTEN FORGE: true when the person says "update"


static func live_maps() -> Array:
	return ["Summit Peak", "Molten Forge", "Neon Harbor", "Sky Temple", "Cyber Lab", "Autumn Shrine", "Red Canyon"]


static func plant_maps() -> Array:
	if SUMMIT_LIVE:
		return live_maps()
	var a: Array = ROUND_MAPS.keys()
	a.append("Sandstone Outpost")
	return a


func _sf_setup() -> void:
	sf_home = [base_pos[0], base_pos[1]]
	if together:
		sf_atk = 1   # person: in Together RED attacks and BLUE defends (they swap at half time)
	for f in flags:
		f.visible = false
	win_score = SF_WIN
	for u in units:
		u.sf_credits = SF_START_CREDITS
	sf_dark = ColorRect.new()   # the storm: the screen gets darker and blue in the last seconds
	sf_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	sf_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sf_dark.color = Color(0, 0, 0, 0)
	top_bar.get_parent().add_child(sf_dark)
	top_bar.get_parent().move_child(sf_dark, 0)
	if is_host or not together:
		_sf_start_round()


func _sf_alive(team: int) -> int:
	var n := 0
	for u in units:
		if u.team == team and (u.alive or u.reb_window > 0) and not u.gone:   # NEKHBET can still rise
			n += 1
	return n


func sf_carrier_unit():
	if sf_state == "carried" and sf_carrier >= 0 and sf_carrier < units.size():
		return units[sf_carrier]
	return null


func _sf_start_round() -> void:
	sf_round += 1
	if sf_round == SF_HALF + 1:   # half time: sides swap, money and guns start again
		sf_atk = 1 - sf_atk
		for u in units:
			u.sf_credits = SF_START_CREDITS
			u.sf_big = ""
			u.sf_small = "spark"
	base_pos[sf_atk] = sf_home[0]       # attackers always start on the left,
	base_pos[1 - sf_atk] = sf_home[1]   # defenders on the right (the sites are near them)
	for u in units:
		if u.gone:
			continue
		if not u.alive:
			u._respawn()
		u.global_position = spawn_point(u.team)
		u.hp = u.max_hp()
		u.velocity = Vector2.ZERO
		u.plant_t = 0.0
		u.carrying = null
		u.patrol = Vector2.ZERO
		u.ammo = {}
	sf_phase = "buy"
	sf_t = SF_BUY_TIME
	sf_ground.clear()
	sf_reqs.clear()
	sf_ring = -1.0
	sf_pull = 0.0
	sf_warned = false
	sf_site = randi() % 2
	var atk := units.filter(func(u): return u.team == sf_atk and u.alive and not u.gone)
	var humans := atk.filter(func(u): return u.is_player)
	var c = null
	if not atk.is_empty():
		c = (humans if not humans.is_empty() else atk).pick_random()
	sf_carrier = units.find(c) if c else -1
	sf_state = "carried" if c else "none"
	sf_pos = c.global_position if c else Vector2.ZERO
	match_time = sf_t
	_update_score()
	var txt := "ROUND %d" % sf_round
	if sf_round == SF_HALF + 1:
		txt = "HALF TIME: SIDES SWAP!\n" + txt
	show_msg("%s - BUY TIME: press B to buy guns.\n%s team attacks, %s team defends (defenders can already go to the sites)." % [txt, TEAM_NAMES[sf_atk], TEAM_NAMES[1 - sf_atk]], 4.0)


func _sf_end_round(w: int, why: String) -> void:
	if sf_phase == "end" or game_over:
		return
	sf_phase = "end"
	sf_t = SF_END_TIME
	score[w] += 1
	sf_last_win = w
	for u in units:
		u.plant_t = 0.0
		u.sf_credits = mini(u.sf_credits + (3000 if u.team == w else 1900), SF_MAX_CREDITS)
	_update_score()
	var side := "ATTACKERS" if w == sf_atk else "DEFENDERS"
	show_msg("%s WIN THE ROUND!  (%s team)\n%s" % [side, TEAM_NAMES[w], why], 4.0)


func _sf_on_death(u, killer) -> void:
	if killer and is_instance_valid(killer) and killer.team != u.team:
		killer.sf_credits = mini(killer.sf_credits + 200, SF_MAX_CREDITS)
	if u.sf_big != "":   # your big gun falls on the ground (anyone can pick it up with V)
		sf_ground.append([u.global_position, u.sf_big])
	elif u.sf_small != "" and u.sf_small != "spark":
		sf_ground.append([u.global_position, u.sf_small])
	u.sf_big = ""        # you lose your guns when you go down
	u.sf_small = "spark"
	u.plant_t = 0.0
	if sf_state == "carried" and sf_carrier == units.find(u):
		sf_state = "dropped"
		sf_carrier = -1
		sf_pos = u.global_position
		show_msg("The storm flag was dropped!", 2.0)


## Defenders may go up to the A and B sites, never further toward the attackers' side (person's rule).
const SF_DEF_PAST := 64.0   # how far past the sites' edge (px) defenders may step
func sf_defender_line() -> float:
	var d := 1 - sf_atk
	var side := signf(base_pos[d].x - base_pos[sf_atk].x)   # +1: defenders are on the right
	var x := site_pos(0).x
	for k in 2:
		x = minf(x, site_pos(k).x) if side > 0 else maxf(x, site_pos(k).x)
	return x - side * (SITE_R * TILE + SF_DEF_PAST)


func _sf_defender_wall() -> void:
	var d := 1 - sf_atk
	var side := signf(base_pos[d].x - base_pos[sf_atk].x)
	var lx := sf_defender_line()
	for u in units:
		if u.alive and not u.gone and u.team == d and (u.global_position.x - lx) * side < 0:
			u.global_position.x = lx
			u.hint = "Buy time: hold the sites, the barrier opens when the round starts"


## Host: one tick of the round.
func _sf_update(delta: float) -> void:
	sf_t = maxf(sf_t - delta, 0.0)
	match_time = sf_t
	for u in units:
		u.hint = ""
	# (BUILD 158, person: "remove the wall when game start": no defenders' wall during the round anymore)
	match sf_phase:
		"buy":
			for u in units:   # spawn barrier: only the attackers (person: defenders go to the 2 sites first to get ready)
				if u.alive and not u.gone and u.team == sf_atk:
					var off: Vector2 = u.global_position - base_pos[u.team]
					if off.length() > SF_BARRIER:
						u.global_position = base_pos[u.team] + off.normalized() * SF_BARRIER
			_sf_defender_wall()   # person: in buy time a blue barrier line in front of the sites holds the defenders
			_sf_buys()
			_sf_actions()
			_sf_flag_tick(delta)   # the flag can be thrown down and picked up during buy time too
			if sf_t <= 0:
				sf_phase = "live"
				sf_t = SF_ROUND_TIME
				show_msg("GO!  Attackers: plant the flag on A or B.  Defenders: stop them!", 2.5)
		"live":
			_sf_actions()
			_sf_flag_tick(delta)
			if sf_phase != "live":
				return
			if _sf_alive(sf_atk) == 0:
				_sf_end_round(1 - sf_atk, "All attackers are down.")
			elif _sf_alive(1 - sf_atk) == 0:
				_sf_end_round(sf_atk, "All defenders are down.")
			elif sf_t <= 0:
				_sf_end_round(1 - sf_atk, "Time is up: the flag was not planted.")
		"planted":
			_sf_actions()
			_sf_pull_tick(delta)
			if sf_phase != "planted":
				return
			if _sf_alive(1 - sf_atk) == 0:
				_sf_end_round(sf_atk, "All defenders are down.")
			elif sf_t <= 0:
				sf_phase = "strike"
				sf_ring = 0.0
				show_msg("LIGHTNING STRIKES!", 2.0)
			elif sf_t <= 10.0 and not sf_warned:
				sf_warned = true
				show_msg("10 SECONDS! The storm is coming!", 2.0)
		"strike":
			sf_ring += delta
			var r := SF_RING_R * clampf(sf_ring / SF_RING_TIME, 0.0, 1.0)
			for u in units:
				if u.alive and not u.gone and u.global_position.distance_to(sf_pos) <= r:   # the lightning kills EVERYONE in 15 m, attackers too (person's rule)
					u._die(null)
			if sf_ring >= SF_RING_TIME + 0.6:
				_sf_end_round(sf_atk, "The lightning claimed the site.")
		"end":
			if sf_t <= 0:
				if score[sf_last_win] >= SF_WIN:
					_end_match(sf_last_win)
				else:
					_sf_start_round()


func _sf_buys() -> void:
	for r in sf_reqs:
		r[2] += get_physics_process_delta_time()
	_sf_bot_gifts()
	for u in units:
		if not u.is_player or not u.alive or u.gone:
			continue
		var want: String = u._input_now().get("buy", "")
		if want == "" or not SF_PRICES.has(want) or want == u.sf_big or want == u.sf_small:
			continue
		var p: int = SF_PRICES[want]
		if u.sf_credits < p:
			continue
		u.sf_credits -= p
		if Guns.LIST[want].slot == "big":
			u.sf_big = want
		else:
			u.sf_small = want
		u.ammo.erase(want)


func _sf_flag_tick(delta: float) -> void:
	var c = sf_carrier_unit()
	if sf_state == "carried" and (c == null or not c.alive or c.gone):
		sf_state = "dropped"
		sf_carrier = -1
		c = null
	for k in sf_nopick.keys():
		sf_nopick[k] -= delta
		if sf_nopick[k] <= 0.0:
			sf_nopick.erase(k)
	if sf_state == "dropped":
		for u in units:
			if sf_nopick.has(units.find(u)):
				continue
			if u.team == sf_atk and u.alive and not u.gone and not u.reb_busy() and u.global_position.distance_to(sf_pos) < 30.0:
				sf_state = "carried"
				sf_carrier = units.find(u)
				c = u
				if u.is_player:
					show_msg("You have the storm flag!" if u.board_name == "You" else "%s has the storm flag!" % u.board_name, 2.0)
				break
	if sf_state != "carried" or c == null:
		return
	sf_pos = c.global_position
	var site := site_at(c.global_position)
	if site == -1:
		c.plant_t = 0.0
		if c.is_player:
			c.hint = "You have the storm flag: take it to site A or B  (C: hold it, then V: drop it for a teammate)"
		return
	if c.is_player:
		c.hint = "Hold R to plant the flag on site %s" % "AB"[site]
	if c.is_player and not c.reload_key_down():
		c.plant_t = 0.0
		return
	c.plant_t += delta
	if c.plant_t >= SF_PLANT_TIME:
		c.plant_t = 0.0
		sf_state = "planted"
		sf_pos = c.global_position
		sf_carrier = -1
		sf_phase = "planted"
		sf_t = SF_STORM_TIME
		sf_pull = 0.0
		c.sf_credits = mini(c.sf_credits + 300, SF_MAX_CREDITS)
		show_msg("THE STORM FLAG IS PLANTED ON %s!\nDefenders: hold R on it for 10 s to pull it out." % "AB"[site], 3.0)


func _sf_pull_tick(delta: float) -> void:
	var holder = null
	for u in units:
		if u.team == sf_atk or not u.alive or u.gone or u.global_position.distance_to(sf_pos) > SF_PULL_DIST:
			continue
		if u.is_player:
			u.hint = "Hold R to pull out the flag"
		if holder == null and (not u.is_player or u.reload_key_down()):
			holder = u
	for u in units:
		if u != holder:
			u.plant_t = 0.0
	if holder == null:
		sf_pull = SF_PULL_SAVE if sf_pull >= SF_PULL_SAVE else 0.0   # halfway stays
		return
	sf_pull += delta
	holder.plant_t = maxf(sf_pull, 0.01)
	if sf_pull >= SF_PULL_TIME:
		sf_state = "none"
		holder.plant_t = 0.0
		_sf_end_round(1 - sf_atk, "%s pulled out the flag!" % holder.board_name)


## R is used for the flag here (so it doesn't reload the gun).
func sf_r_spot(u) -> bool:
	if not plant:
		return false
	if sf_state == "carried" and sf_carrier == units.find(u) and site_at(u.global_position) != -1:
		return true
	return sf_state == "planted" and u.team != sf_atk and u.global_position.distance_to(sf_pos) <= SF_PULL_DIST


## 0..1: how strong the storm is (the last 10 s before the lightning).
func sf_storm() -> float:
	if not plant:
		return 0.0
	if sf_phase == "planted":
		return clampf((12.0 - sf_t) / 12.0, 0.0, 1.0)
	if sf_phase == "strike":
		return 1.0
	return 0.0


## 0..1: how high the flag has risen on its pole (planted).
func sf_rise() -> float:
	if sf_phase == "planted":
		return clampf(1.0 - sf_t / SF_STORM_TIME, 0.0, 1.0)
	return 1.0 if sf_phase == "strike" else 0.0


func sf_ring_radius() -> float:
	if sf_ring < 0:
		return -1.0
	return SF_RING_R * clampf(sf_ring / SF_RING_TIME, 0.0, 1.0)


## Bots: where to go in STORM FLAG.
func sf_bot_goal(u) -> Vector2:
	if sf_phase == "end" or (sf_phase == "buy" and u.team == sf_atk):
		return u.global_position
	var me := units.find(u)
	if u.team == sf_atk:
		if sf_state == "carried" and sf_carrier == me:
			return site_pos(sf_site)
		if sf_state == "dropped":
			return sf_pos
		var c = sf_carrier_unit()
		if c:
			return _sf_near(u, c.global_position, 90.0)
		if sf_phase == "strike" or (sf_state == "planted" and sf_t <= 12.0):   # get out before the lightning
			return u.global_position + (u.global_position - sf_pos).normalized() * 260.0
		if sf_state == "planted":
			return _sf_near(u, sf_pos, 170.0)
		return site_pos(sf_site)
	if sf_phase == "strike" or (sf_state == "planted" and sf_t <= 4.0):   # too late: run from the lightning
		return u.global_position + (u.global_position - sf_pos).normalized() * 260.0
	if sf_state == "planted":
		return sf_pos
	return _sf_near(u, site_pos(me % 2), 110.0)


func _sf_near(u, center: Vector2, r: float) -> Vector2:
	if u.patrol == Vector2.ZERO or u.patrol.distance_to(center) > r + 30.0 or u.global_position.distance_to(u.patrol) < 20.0:
		u.patrol = u._random_spot_near(center, r)
	return u.patrol


func _sf_net() -> Array:
	return [sf_phase, sf_t, sf_round, sf_atk, sf_state, sf_pos, sf_carrier, sf_ring, sf_pull, sf_ground, sf_reqs]


func _sf_from_net(a: Array) -> void:
	sf_phase = a[0]
	sf_t = a[1]
	sf_round = a[2]
	sf_atk = a[3]
	sf_state = a[4]
	sf_pos = a[5]
	sf_carrier = a[6]
	sf_ring = a[7]
	sf_pull = a[8]
	if a.size() > 10:
		sf_ground = a[9]
		sf_reqs = a[10]


## Every computer: sounds, the dark storm, the buy menu, my guns.
func _sf_process(delta: float) -> void:
	var me = _local_unit()
	if Unit.flag_hand and (me == null or not me.alive or not (sf_state == "carried" and sf_carrier == units.find(me))):
		Unit.flag_hand = false
	Unit.buy_want = sf_want
	_sf_req_tick()
	if me:
		Guns.round_big = me.sf_big
		Guns.round_small = me.sf_small
		if sf_want != "":
			sf_want_t -= delta
			if sf_want_t <= 0 or me.sf_big == sf_want or me.sf_small == sf_want:
				sf_want = ""
	if sf_phase != sf_seen_phase:
		if sf_phase == "planted":
			sfx.play("plant")
		elif sf_phase == "strike":
			sfx.play("zap")
			sf_flash = 1.0
		elif sf_phase == "end" and sf_seen_phase != "":
			sfx.play("score")
		sf_seen_phase = sf_phase
	var storm := sf_storm()
	if sf_phase == "planted" and sf_t <= 12.0:
		sf_thunder_t -= delta
		if sf_thunder_t <= 0:
			sf_thunder_t = randf_range(1.4, 2.6) * (0.5 + sf_t / 24.0)
			sfx.play("thunder")
			sf_flash = maxf(sf_flash, randf_range(0.25, 0.5))
	sf_flash = maxf(sf_flash - delta * 2.2, 0.0)
	if sf_dark:
		var dark := Color(0.02, 0.04, 0.16, storm * (0.3 if sf_phase == "strike" else 0.6))
		sf_dark.color = dark.lerp(Color(0.85, 0.92, 1.0, 0.9), clampf(sf_flash, 0.0, 1.0)) if sf_flash > 0.01 else dark
	if sf_panel and sf_panel.visible:
		if sf_phase != "buy" or me == null or not me.alive:
			sf_panel.visible = false
		else:
			_sf_panel_refresh(me)


func sf_buy_open() -> bool:
	return sf_panel != null and sf_panel.visible


func _sf_toggle_buy() -> void:
	var me = _local_unit()
	if sf_panel == null:
		_sf_build_panel()
	if sf_panel.visible:
		sf_panel.visible = false
		return
	if sf_phase != "buy" or me == null or not me.alive:
		show_msg("You can only buy during BUY TIME.", 1.5)
		return
	sf_panel.visible = true
	_sf_panel_refresh(me)
	_sf_reqs_refresh()


func _sf_build_panel() -> void:
	sf_panel = Control.new()
	sf_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	sf_panel.visible = false
	top_bar.get_parent().add_child(sf_panel)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.55)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	sf_panel.add_child(bg)
	var box := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.1, 0.95)
	sb.border_color = Color(1, 0.85, 0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(18)
	box.add_theme_stylebox_override("panel", sb)
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(-430, -340)
	box.custom_minimum_size = Vector2(860, 672)
	sf_panel.add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	box.add_child(col)
	sf_title = Label.new()
	sf_title.add_theme_font_size_override("font_size", 26)
	sf_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sf_title)
	var ids := SF_PRICES.keys()
	ids.sort_custom(func(a, b): return SF_PRICES[a] < SF_PRICES[b])
	for big in [false, true]:   # gun pictures in a grid (person's ask), cheapest first
		var h := Label.new()
		h.text = "BIG GUNS (key 1)" if big else "SMALL GUNS (key 2)"
		h.add_theme_font_size_override("font_size", 17)
		h.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		col.add_child(h)
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		col.add_child(grid)
		for id in ids:
			if (Guns.LIST[id].slot == "big") != big:
				continue
			grid.add_child(_sf_gun_card(id))
	var rh := Label.new()
	rh.text = "TEAM REQUESTS"
	rh.add_theme_font_size_override("font_size", 15)
	rh.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	col.add_child(rh)
	sf_req_box = HBoxContainer.new()
	sf_req_box.add_theme_constant_override("separation", 8)
	sf_req_box.custom_minimum_size = Vector2(0, 30)
	col.add_child(sf_req_box)
	var tip := Label.new()
	tip.text = "Click = buy.  Right click = ask a teammate to buy it.  V = drop / pick up a gun.  B = close.  Guns fall on the ground when you go down."
	tip.add_theme_font_size_override("font_size", 14)
	tip.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(tip)


## One buy card: the gun's 3D picture, its name and price (hover = its stats).
func _sf_gun_card(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(200, 92)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "%s: %s\nRight click: ask a teammate to buy it for you" % [Guns.LIST[id].name, Guns.LIST[id].get("info", "")]
	b.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			sf_send_act("req:" + id)
			sfx.play("take")
			show_msg("You asked your team for %s" % Guns.LIST[id].name, 1.5))
	b.pressed.connect(func():
		sf_want = id
		sf_want_t = 1.5
		sfx.play("take"))
	var pic := SubViewportContainer.new()
	pic.position = Vector2(14, 8)
	pic.size = Vector2(172, 60)
	pic.stretch = true
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	pic.add_child(vp)
	var g = preload("res://scripts/gun_model.gd").make(id, Guns.skin_of(id))
	vp.add_child(g)
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for m in g.get_children():
		if m is MeshInstance3D:
			var a: AABB = m.transform * m.mesh.get_aabb()
			lo = lo.min(a.position)
			hi = hi.max(a.end)
	var mid := (lo + hi) / 2.0
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = maxf((hi.z - lo.z) * 1.15, (hi.y - lo.y) * 1.2 * 172.0 / 60.0)
	vp.add_child(cam)
	cam.look_at_from_position(mid + Vector3(-1.0, 0.12, 0.0), mid, Vector3.UP)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -70, 0)
	sun.light_energy = 1.4
	vp.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.75, 0.85)
	env.environment.ambient_light_energy = 0.8
	vp.add_child(env)
	b.add_child(pic)
	var nm := Label.new()
	nm.text = Guns.LIST[id].name
	nm.position = Vector2(10, 66)
	nm.add_theme_font_size_override("font_size", 15)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nm)
	var pr := Label.new()
	pr.name = "Price"
	pr.position = Vector2(110, 66)
	pr.size = Vector2(82, 22)
	pr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pr.add_theme_font_size_override("font_size", 15)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(pr)
	sf_btns[id] = b
	return b


func _sf_panel_refresh(me) -> void:
	sf_title.text = "BUY  -  %d CREDITS   (%d s)" % [me.sf_credits, ceili(sf_t)]
	for id in sf_btns:
		var b: Button = sf_btns[id]
		var owned: bool = me.sf_big == id or me.sf_small == id
		var p: int = SF_PRICES[id]
		var pr: Label = b.get_node("Price")
		pr.text = "OWNED" if owned else ("FREE" if p == 0 else "%d" % p)
		pr.add_theme_color_override("font_color", Color(0.5, 1.0, 0.6) if owned else (Color(1, 0.85, 0.3) if me.sf_credits >= p else Color(1, 0.4, 0.35)))
		b.disabled = owned or me.sf_credits < p or sf_want != ""
		b.modulate = Color(1, 1, 1, 1.0 if owned or me.sf_credits >= p else 0.45)


## HUD: round, phase timer, players alive, the flag, credits and the plant / pull bar.
func _draw_sf_hud(cv: Control) -> void:
	var f := ThemeDB.fallback_font
	var vs := get_viewport().get_visible_rect().size
	var inv := cv.get_global_transform_with_canvas().affine_inverse()
	var meg = _local_unit()
	if meg and meg.alive:   # a gun at my feet: V picks it up
		var gi := sf_ground_near(meg.global_position)
		if gi >= 0:
			var gp: Vector2 = inv * Vector2(vs.x / 2, vs.y / 2 + 70)
			var gt := "V: pick up %s" % Guns.LIST[sf_ground[gi][1]].name
			cv.draw_string_outline(f, gp + Vector2(-200, 0), gt, HORIZONTAL_ALIGNMENT_CENTER, 400, 18, 4, Color.BLACK)
			cv.draw_string(f, gp + Vector2(-200, 0), gt, HORIZONTAL_ALIGNMENT_CENTER, 400, 18, Color(1, 0.9, 0.5))
	var me = _local_unit()
	var mine := _my_team()
	var top: Vector2 = inv * Vector2(vs.x / 2, 88)
	var side := "ATTACK" if mine == sf_atk else "DEFEND"
	var line := "ROUND %d   -   YOU %s" % [maxi(sf_round, 1), side]
	var col := Color(1, 0.55, 0.35) if mine == sf_atk else Color(0.45, 0.8, 1.0)
	cv.draw_string_outline(f, top + Vector2(-200, 0), line, HORIZONTAL_ALIGNMENT_CENTER, 400, 17, 4, Color.BLACK)
	cv.draw_string(f, top + Vector2(-200, 0), line, HORIZONTAL_ALIGNMENT_CENTER, 400, 17, col)
	var alive_txt := "%d  ALIVE  %d" % [_sf_alive(0), _sf_alive(1)]
	cv.draw_string_outline(f, top + Vector2(-200, 22), alive_txt, HORIZONTAL_ALIGNMENT_CENTER, 400, 15, 4, Color.BLACK)
	cv.draw_string(f, top + Vector2(-200, 22), alive_txt, HORIZONTAL_ALIGNMENT_CENTER, 400, 15, Color(1, 1, 1, 0.85))
	var big := ""
	var bc := Color.WHITE
	if sf_phase == "buy":
		big = "BUY TIME  %d   (B = buy)" % ceili(sf_t)
		bc = Color(1, 0.85, 0.3)
	elif sf_phase == "planted":
		big = "FLAG PLANTED  -  LIGHTNING IN %d" % ceili(sf_t)
		bc = Color(1, 0.3, 0.25) if sf_t <= 10.0 and int(sf_t * 4) % 2 == 0 else Color(0.6, 0.85, 1.0)
	elif sf_phase == "strike":
		big = "LIGHTNING!"
		bc = Color(0.8, 0.95, 1.0)
	if big != "":
		cv.draw_string_outline(f, top + Vector2(-300, 52), big, HORIZONTAL_ALIGNMENT_CENTER, 600, 24, 6, Color.BLACK)
		cv.draw_string(f, top + Vector2(-300, 52), big, HORIZONTAL_ALIGNMENT_CENTER, 600, 24, bc)
	if me == null:
		return
	# credits, bottom right
	var cr: Vector2 = inv * Vector2(vs.x - 250, vs.y - 196)
	var ct := "%d CREDITS" % me.sf_credits
	cv.draw_string_outline(f, cr, ct, HORIZONTAL_ALIGNMENT_RIGHT, 220, 20, 5, Color.BLACK)
	cv.draw_string(f, cr, ct, HORIZONTAL_ALIGNMENT_RIGHT, 220, 20, Color(0.55, 1.0, 0.6))
	if sf_state == "carried" and sf_carrier == units.find(me):
		var ft := "YOU HAVE THE STORM FLAG"
		cv.draw_string_outline(f, cr + Vector2(0, -28), ft, HORIZONTAL_ALIGNMENT_RIGHT, 220, 14, 4, Color.BLACK)
		cv.draw_string(f, cr + Vector2(0, -28), ft, HORIZONTAL_ALIGNMENT_RIGHT, 220, 14, Color(1, 0.85, 0.3))
	# the plant / pull bar in the middle
	if me.plant_t <= 0 or not me.alive:
		return
	var planting: bool = me.team == sf_atk
	var full := SF_PLANT_TIME if planting else SF_PULL_TIME
	var k := clampf(me.plant_t / full, 0.0, 1.0)
	var w := 380.0
	var pos: Vector2 = inv * Vector2(vs.x / 2 - w / 2, vs.y / 2 + 70)
	var bcol := Color(1.0, 0.8, 0.25) if planting else Color(0.45, 0.85, 1.0)
	var title := "PLANTING THE STORM FLAG" if planting else "PULLING OUT THE FLAG"
	cv.draw_string_outline(f, pos + Vector2(0, -10), title, HORIZONTAL_ALIGNMENT_CENTER, w, 20, 5, Color.BLACK)
	cv.draw_string(f, pos + Vector2(0, -10), title, HORIZONTAL_ALIGNMENT_CENTER, w, 20, bcol)
	cv.draw_rect(Rect2(pos, Vector2(w, 18)), Color(0, 0, 0, 0.7))
	cv.draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4) * k, 14)), bcol)
	if not planting:   # the halfway mark: what you pulled past it stays
		var hx: float = pos.x + w * SF_PULL_SAVE / SF_PULL_TIME
		cv.draw_line(Vector2(hx, pos.y - 3), Vector2(hx, pos.y + 21), Color.WHITE, 3)
	cv.draw_rect(Rect2(pos, Vector2(w, 18)), Color(1, 1, 1, 0.8), false, 2)
	var left := "%.1f s" % maxf(full - me.plant_t, 0.0)
	cv.draw_string_outline(f, pos + Vector2(0, 40), left, HORIZONTAL_ALIGNMENT_CENTER, w, 16, 4, Color.BLACK)
	cv.draw_string(f, pos + Vector2(0, 40), left, HORIZONTAL_ALIGNMENT_CENTER, w, 16, Color.WHITE)


func _draw_sf_minimap(k: float, mine: int) -> void:
	if false:   # defenders' line removed in BUILD 158
		var lx := sf_defender_line() * k
		minimap.draw_dashed_line(Vector2(lx, 0), Vector2(lx, mrows * TILE * k), Color(1, 0.4, 0.35, 0.8), 2.0, 5.0)
	if sf_state == "none":
		return
	if sf_state == "dropped" and mine != sf_atk:
		return
	var p: Vector2 = sf_pos * k
	var c := Color(1, 0.85, 0.3)
	if sf_state == "planted":
		c = Color(0.6, 0.9, 1.0) if int(Time.get_ticks_msec() / 250) % 2 == 0 else Color(1, 0.85, 0.3)
	elif sf_state == "carried" and mine != sf_atk:
		return
	minimap.draw_line(p, p + Vector2(0, -12), Color.BLACK, 3)
	minimap.draw_line(p, p + Vector2(0, -12), Color.WHITE, 1.5)
	minimap.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -12), p + Vector2(8, -9), p + Vector2(0, -6)]), c)
	if sf_ring >= 0:
		minimap.draw_arc(sf_pos * k, sf_ring_radius() * k, 0, TAU, 32, Color(0.6, 0.9, 1.0), 2.0)


# ---------------- CHAT (person's ask): P opens a box, Enter sends to EVERYONE in the match ----------------
const CHAT_KEEP := 8          # lines kept on screen
const CHAT_SHOW := 9.0        # seconds a line stays before it fades out
const CHAT_MAX := 100         # letters per message
var chat_log: VBoxContainer
var chat_edit: LineEdit
var chat_all := false           # this message goes to everyone (Shift + Enter), else only my team
var chat_lines := []          # [Label, age]


func _chat_build() -> void:
	var layer: Node = top_bar.get_parent()
	chat_log = VBoxContainer.new()
	chat_log.position = Vector2(16, 380)
	chat_log.size = Vector2(460, 200)
	chat_log.alignment = BoxContainer.ALIGNMENT_END
	chat_log.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chat_log.add_theme_constant_override("separation", 2)
	layer.add_child(chat_log)
	chat_edit = LineEdit.new()
	chat_edit.position = Vector2(16, 586)
	chat_edit.size = Vector2(460, 34)
	chat_edit.max_length = CHAT_MAX
	chat_edit.placeholder_text = "Say something to everyone...  (Enter = send, Esc = close)"
	chat_edit.add_theme_font_size_override("font_size", 16)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.7)
	sb.border_color = Color(1, 0.85, 0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(6)
	chat_edit.add_theme_stylebox_override("normal", sb)
	chat_edit.add_theme_stylebox_override("focus", sb)
	chat_edit.visible = false
	chat_edit.text_submitted.connect(_chat_send)
	chat_edit.gui_input.connect(func(e):
		if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
			_chat_close()
			chat_edit.accept_event())
	layer.add_child(chat_edit)


func _chat_open(to_all := false) -> void:
	if chat_edit == null:
		_chat_build()
	chat_all = to_all
	chat_edit.placeholder_text = ("[ALL] Say something to everyone..." if to_all else "[TEAM] Say something to your team...") + "  (Enter = send, Esc = close)"
	var sb: StyleBoxFlat = chat_edit.get_theme_stylebox("normal")
	sb.border_color = Color(1, 0.85, 0.3) if to_all else Color(0.45, 0.8, 1.0)
	Unit.chatting = true
	chat_edit.text = ""
	chat_edit.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	chat_edit.grab_focus()


func _chat_close() -> void:
	Unit.chatting = false
	if chat_edit:
		chat_edit.release_focus()
		chat_edit.visible = false


func _chat_send(text: String) -> void:
	text = text.strip_edges().left(CHAT_MAX)
	_chat_close()
	if text == "":
		return
	var me = _local_unit()
	var who: String = me.board_name if me else Engine.get_meta("account", "Player")
	var team: int = me.team if me else 0
	if together and multiplayer.has_multiplayer_peer():
		net_chat.rpc(who, team, text, chat_all)
	else:
		net_chat(who, team, text, chat_all)


@rpc("any_peer", "reliable", "call_local")
func net_chat(who: String, team: int, text: String, to_all := true) -> void:
	if not to_all and team != _my_team():
		return   # team chat: only that team sees it
	if chat_log == null:
		_chat_build()
	var l := RichTextLabel.new()
	l.bbcode_enabled = false
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(460, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("normal_font_size", 16)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	var mine: bool = team == _my_team()
	l.push_color(Color(0.8, 0.8, 0.8) if to_all else Color(0.45, 0.8, 1.0))
	l.add_text("[ALL] " if to_all else "[TEAM] ")
	l.pop()
	l.push_color(TEAM_COLORS[clampi(team, 0, TEAM_COLORS.size() - 1)] if not mine else Color(0.55, 0.85, 1.0))
	l.add_text(who.left(20) + ": ")
	l.pop()
	l.push_color(Color.WHITE)
	l.add_text(text.left(CHAT_MAX))
	l.pop()
	chat_log.add_child(l)
	chat_lines.append([l, 0.0])
	while chat_lines.size() > CHAT_KEEP:
		chat_lines.pop_front()[0].queue_free()
	sfx.play("take")


## Every frame: lines fade after a while (all show again while you type).
func _chat_tick(delta: float) -> void:
	if chat_log == null:
		return
	for c in chat_lines:
		c[1] += delta
		var a: float = 1.0 if Unit.chatting else clampf(CHAT_SHOW - c[1], 0.0, 1.0)
		c[0].modulate.a = a


# ---------------- STORM FLAG: drop / pick up guns (V) and gun requests (right click in the buy menu) ----------------
const SF_PICK_R := 56.0


## Me: send a one-shot action to the host.
func sf_send_act(cmd: String) -> void:
	sf_act_n += 1
	Unit.sf_act = "%d|%s" % [sf_act_n, cmd]


## Me: V = pick up the gun at my feet (swapping), or drop the gun in my hands.
## C: the flag carrier takes the flag in their hands (no shooting) or puts it back.
func sf_c_key() -> void:
	var me = _local_unit()
	if me == null or not me.alive:
		return
	if not (sf_state == "carried" and sf_carrier == units.find(me)):
		Unit.flag_hand = false
		return
	Unit.flag_hand = not Unit.flag_hand
	show_msg("Flag in your hands: V = drop it for a teammate, C = put it away" if Unit.flag_hand else "Flag put away", 2.0)


func sf_v_key() -> void:
	var me = _local_unit()
	if me == null or not me.alive or sf_phase == "end":
		return
	if sf_state == "carried" and sf_carrier == units.find(me) and Unit.flag_hand:   # person: C (flag in hands), then V drops it
		sf_send_act("flagdrop")
		Unit.flag_hand = false
	elif sf_ground_near(me.global_position) >= 0:
		sf_send_act("pick")
	elif Unit.gun_slot < 2:
		sf_send_act("drop:%d" % Unit.gun_slot)


func sf_ground_near(p: Vector2) -> int:
	var best := -1
	var bd := SF_PICK_R
	for i in sf_ground.size():
		var d: float = p.distance_to(sf_ground[i][0])
		if d < bd:
			bd = d
			best = i
	return best


## Host: run each player's new action once.
func _sf_actions() -> void:
	for u in units:
		if not u.is_player or u.gone:
			continue
		var act: String = u._input_now().get("act", "")
		if act == "" or act == str(u.get_meta("sf_act", "")):
			continue
		u.set_meta("sf_act", act)
		if not u.alive:
			continue
		var cmd: String = act.split("|", true, 1)[1] if "|" in act else act
		var parts := cmd.split(":")
		match parts[0]:
			"flagdrop":
				if sf_state == "carried" and sf_carrier == units.find(u):
					sf_state = "dropped"
					sf_carrier = -1
					u.plant_t = 0.0
					sf_pos = _free_near(u.global_position + u.aim_dir * 64.0)
					sf_nopick[units.find(u)] = 1.5
					net_sf_team_note.rpc(u.team, "%s threw the storm flag down: walk over it to pick it up" % u.board_name)
			"drop":
				var slot := int(parts[1]) if parts.size() > 1 else 0
				var g: String = u.sf_big if slot == 0 else u.sf_small
				if g == "":
					g = u.sf_small if slot == 0 else u.sf_big
					slot = 1 - slot
				if g == "":
					continue
				sf_ground.append([u.global_position + u.aim_dir * 26.0, g])
				if slot == 0:
					u.sf_big = ""
				else:
					u.sf_small = ""
			"pick":
				var i := sf_ground_near(u.global_position)
				if i < 0:
					continue
				var g: String = sf_ground[i][1]
				var big: bool = Guns.LIST[g].slot == "big"
				var old: String = u.sf_big if big else u.sf_small
				if old != "":
					sf_ground[i] = [sf_ground[i][0], old]   # swap: your old gun lies there now
				else:
					sf_ground.remove_at(i)
				if big:
					u.sf_big = g
				else:
					u.sf_small = g
				u.ammo.erase(g)
			"req":
				if sf_phase != "buy" or parts.size() < 2 or not SF_PRICES.has(parts[1]):
					continue
				var me_i := units.find(u)
				sf_reqs = sf_reqs.filter(func(r): return r[0] != me_i)
				sf_reqs.append([me_i, parts[1], 0.0])
			"gift":
				if parts.size() < 3:
					continue
				_sf_gift(u, int(parts[1]), parts[2])


## buyer pays for gun g and target gets it (a teammate's request).
func _sf_gift(buyer, ti: int, g: String) -> bool:
	if sf_phase != "buy" or ti < 0 or ti >= units.size() or not SF_PRICES.has(g):
		return false
	var t = units[ti]
	if t.team != buyer.team or not t.alive or t.sf_big == g or t.sf_small == g or buyer.sf_credits < SF_PRICES[g]:
		return false
	buyer.sf_credits -= SF_PRICES[g]
	if Guns.LIST[g].slot == "big":
		t.sf_big = g
	else:
		t.sf_small = g
	t.ammo.erase(g)
	sf_reqs = sf_reqs.filter(func(r): return r[0] != ti)
	var note := "%s bought %s for %s" % [buyer.board_name, Guns.LIST[g].name, t.board_name]
	if together and multiplayer.has_multiplayer_peer():
		net_sf_note.rpc(note)
	else:
		net_sf_note(note)
	return true


## Host: a bot teammate with enough credits answers a request after a moment.
func _sf_bot_gifts() -> void:
	for r in sf_reqs.duplicate():
		if r[2] < 1.5:
			continue
		var t = units[r[0]]
		for b in units:
			if not b.is_player and b.team == t.team and b.alive and not b.gone and b.sf_credits >= SF_PRICES[r[1]] + 400:
				if _sf_gift(b, r[0], r[1]):
					break


@rpc("authority", "reliable", "call_local")
func net_sf_note(text: String) -> void:
	show_msg(text, 2.5)


@rpc("authority", "reliable", "call_local")
func net_sf_team_note(team: int, text: String) -> void:
	if _my_team() == team:
		show_msg(text, 2.5)


## Every computer: tell my team about a new request; the hint for V.
func _sf_req_tick() -> void:
	var mine := _my_team()
	var n := 0
	for r in sf_reqs:
		if r[0] < units.size() and units[r[0]].team == mine:
			n += 1
	if n > sf_seen_reqs:
		var r: Array = sf_reqs[sf_reqs.size() - 1]
		var u = units[r[0]] if r[0] < units.size() else null
		if u and u.team == mine and u != _local_unit():
			show_msg("%s requests %s  (B: buy it for them)" % [u.board_name, Guns.LIST[r[1]].name], 2.5)
		if sf_panel and sf_panel.visible:
			_sf_reqs_refresh()
	elif n < sf_seen_reqs and sf_panel and sf_panel.visible:
		_sf_reqs_refresh()
	sf_seen_reqs = n


var sf_req_box: HBoxContainer


## The buy menu's TEAM REQUESTS row: one button per teammate's request.
func _sf_reqs_refresh() -> void:
	if sf_req_box == null:
		return
	for c in sf_req_box.get_children():
		c.queue_free()
	var me = _local_unit()
	if me == null:
		return
	var any := false
	for r in sf_reqs:
		var t = units[r[0]] if r[0] < units.size() else null
		if t == null or t.team != me.team:
			continue
		any = true
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 14)
		var g: String = r[1]
		if t == me:
			b.text = "You asked for %s" % Guns.LIST[g].name
			b.disabled = true
		else:
			b.text = "Buy %s for %s  (%d)" % [Guns.LIST[g].name, t.board_name, SF_PRICES[g]]
			b.disabled = me.sf_credits < SF_PRICES[g]
			var ti: int = r[0]
			b.pressed.connect(func():
				sf_send_act("gift:%d:%s" % [ti, g])
				sfx.play("take"))
		sf_req_box.add_child(b)
	if not any:
		var l := Label.new()
		l.text = "No requests.  Right click a gun to ask a teammate to buy it for you."
		l.add_theme_font_size_override("font_size", 13)
		l.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
		sf_req_box.add_child(l)
