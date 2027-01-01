extends Node
## Game sounds, made by code (no sound files needed).
## play("shoot"), play("hit"), play("take"), play("score"), play("potion"),
## play("victory"), play("defeat").

const RATE := 22050
var sounds := {}
var players: Array[AudioStreamPlayer] = []
var next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		players.append(p)
	sounds = {
		"shoot": _make(_shoot(), -10.0),
		"reap": _make(_reap(), -11.0),   # DEATH skins: a dark whoosh + low boom
		"pyramid": _make(_pyramid(), -11.0),   # HYDROX skins: a shot echoing in a stone pyramid hall
		"reload": _make(_notes([330, 520], 0.05, "square"), -14.0),   # magazine click
		"hit": _make(_hit(), -8.0),
		"take": _make(_notes([660, 990], 0.09, "square"), -12.0),
		"score": _make(_notes([523, 659, 784, 1047], 0.1, "square"), -10.0),
		"potion": _make(_notes([880, 1175, 1568], 0.07, "sine"), -8.0),
		"victory": _make(_notes([523, 659, 784, 1047, 784, 1047], 0.16, "square", 0.5), -8.0),
		"defeat": _make(_notes([392, 349, 311, 262], 0.22, "square", 0.6), -8.0),
		"plant": _make(_plant(), -7.0),      # STORM FLAG: the pole goes into the ground
		"zap": _make(_zap(), -5.0),          # the lightning strike
		"thunder": _make(_thunder(), -9.0),  # far thunder in the last seconds
	}


func play(kind: String) -> void:
	if not sounds.has(kind):
		return
	var p := players[next]
	next = (next + 1) % players.size()
	p.stream = sounds[kind][0]
	p.volume_db = sounds[kind][1]
	p.play()


func _make(samples: PackedFloat32Array, vol: float) -> Array:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return [w, vol]


## A real-sounding gunshot (person: the old one sounded like a toy): a sharp crack, a punchy
## low thump, a short noisy body and a dark echo tail. No square waves.
func _shoot() -> PackedFloat32Array:
	var n := int(RATE * 0.42)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	var lp1 := 0.0
	var lp2 := 0.0
	var lp3 := 0.0
	for i in n:
		var tt := float(i) / RATE
		var nz := randf_range(-1, 1)
		lp1 = lerpf(lp1, nz, 0.45)   # body noise, a bit darker
		lp2 = lerpf(lp2, nz, 0.08)   # deep rumble
		lp3 = lerpf(lp3, lp2, 0.3)
		var crack := nz * exp(-tt / 0.004) * 1.0
		ph += (62.0 + 90.0 * exp(-tt / 0.03)) / RATE
		var thump := sin(ph * TAU) * exp(-tt / 0.07) * 0.9
		var body := lp1 * exp(-tt / 0.03) * 0.9
		var tail := lp3 * exp(-tt / 0.16) * 2.2
		s[i] = tanh((crack + thump + body + tail) * 1.6) * 0.9
	return s


## DEATH skin shot: a sharp crack, a deep falling boom and a ghostly whisper tail.
func _reap() -> PackedFloat32Array:
	var n := int(RATE * 0.32)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	var ph2 := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / n
		ph += (140.0 - 90.0 * t) / RATE
		ph2 += (620.0 + 180.0 * sin(t * 18.0)) / RATE
		lp = lerpf(lp, randf_range(-1, 1), 0.25)
		var crack := randf_range(-1, 1) * maxf(0.0, 1.0 - t * 12.0)
		var boom := sin(ph * TAU) * (1.0 - t) * 0.9
		var whisper := (sin(ph2 * TAU) * 0.25 + lp * 0.6) * minf(1.0, t * 6.0) * (1.0 - t) * 0.5
		s[i] = clampf(crack * 0.7 + boom + whisper, -1.0, 1.0) * 0.8
	return s


## A sharp shot with a low stone "thump", then echoes bouncing off stone walls (delays that fade
## and get darker), and a faint hollow hum like a big closed room.
func _pyramid() -> PackedFloat32Array:
	var n := int(RATE * 0.9)
	var dry := PackedFloat32Array()
	dry.resize(n)
	var ph := 0.0
	for i in int(RATE * 0.12):
		var t := float(i) / (RATE * 0.12)
		ph += (170.0 - 110.0 * t) / RATE
		dry[i] = (randf_range(-1, 1) * maxf(0.0, 1.0 - t * 5.0) * 0.8 + sin(ph * TAU) * (1.0 - t)) * 0.8
	var s := dry.duplicate()
	for e in [[0.09, 0.5], [0.17, 0.36], [0.26, 0.26], [0.37, 0.18], [0.5, 0.12], [0.64, 0.08]]:
		var d := int(RATE * e[0])
		var lp := 0.0
		for i in n - d:
			lp = lerpf(lp, dry[i], 0.18)   # each bounce loses its high sound
			s[i + d] += lp * e[1]
	var hp := 0.0
	for i in n:
		var t := float(i) / n
		hp += 95.0 / RATE
		s[i] = clampf(s[i] + sin(hp * TAU) * 0.08 * (1.0 - t) * minf(1.0, t * 8.0), -1.0, 1.0) * 0.85
	return s


func _hit() -> PackedFloat32Array:
	var n := int(RATE * 0.12)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		phase += (180.0 - 100.0 * t) / RATE
		s[i] = (sin(phase * TAU) * 0.8 + randf_range(-1, 1) * 0.3 * (1.0 - t)) * (1.0 - t)
	return s


func _notes(freqs: Array, each: float, wave: String, last_hold := 0.0) -> PackedFloat32Array:
	var s := PackedFloat32Array()
	for k in freqs.size():
		var len := each + (last_hold if k == freqs.size() - 1 else 0.0)
		var n := int(RATE * len)
		var phase := 0.0
		for i in n:
			var t := float(i) / n
			phase += float(freqs[k]) / RATE
			var v := sin(phase * TAU)
			if wave == "square":
				v = 0.6 if fmod(phase, 1.0) < 0.5 else -0.6
			var env := minf(1.0, t * 20.0) * (1.0 - t * 0.7)
			s.append(v * env * 0.7)
	return s


## A heavy thud with a metal ring (the flag pole hits the ground).
func _plant() -> PackedFloat32Array:
	var n := int(RATE * 0.45)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	var ph2 := 0.0
	for i in n:
		var t := float(i) / n
		ph += (95.0 - 50.0 * t) / RATE
		ph2 += 1240.0 / RATE
		var thud := sin(ph * TAU) * maxf(0.0, 1.0 - t * 3.0)
		var ring := sin(ph2 * TAU) * 0.25 * (1.0 - t)
		var dirt := randf_range(-1, 1) * maxf(0.0, 0.4 - t * 2.0)
		s[i] = clampf(thud + ring + dirt, -1.0, 1.0) * 0.9
	return s


## Lightning: a loud crack, a sizzle and a long rumble.
func _zap() -> PackedFloat32Array:
	var n := int(RATE * 1.6)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var ph := 0.0
	for i in n:
		var t := float(i) / n
		lp = lerpf(lp, randf_range(-1, 1), 0.05)
		ph += (60.0 + 20.0 * sin(t * 9.0)) / RATE
		var crack := randf_range(-1, 1) * maxf(0.0, 1.0 - t * 14.0)
		var sizzle := (randf_range(-1, 1) * 0.35) * maxf(0.0, 1.0 - t * 2.5) * (0.6 + 0.4 * sin(t * 300.0))
		var rumble := (lp * 3.0 + sin(ph * TAU) * 0.4) * minf(1.0, t * 8.0) * (1.0 - t)
		s[i] = clampf(crack + sizzle + rumble, -1.0, 1.0) * 0.95
	return s


## Far thunder: a low, rolling rumble.
func _thunder() -> PackedFloat32Array:
	var n := int(RATE * 1.3)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / n
		lp = lerpf(lp, randf_range(-1, 1), 0.03)
		var roll := 0.6 + 0.4 * sin(t * 17.0) * sin(t * 5.0)
		s[i] = clampf(lp * 4.0 * roll * minf(1.0, t * 5.0) * (1.0 - t), -1.0, 1.0) * 0.9
	return s
