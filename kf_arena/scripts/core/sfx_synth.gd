class_name SfxSynth
extends Node

## Lightweight procedural AudioStreamWAV synthesizer (safe no-op in headless mode).

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _is_headless: bool = false

func _ready() -> void:
	_is_headless = (DisplayServer.get_name() == "headless")
	if _is_headless:
		return
	for _i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_pool.append(p)
	_build_streams()

func _build_streams() -> void:
	_streams["pistol"] = _make_tone(0.09, 260.0, 90.0, 0.55, 0.28)
	_streams["handcannon"] = _make_tone(0.18, 175.0, 52.0, 0.65, 0.42)
	_streams["smg"] = _make_tone(0.06, 360.0, 140.0, 0.42, 0.22)
	_streams["shotgun"] = _make_tone(0.22, 130.0, 42.0, 0.85, 0.44)
	_streams["sniper"] = _make_tone(0.24, 520.0, 68.0, 0.55, 0.40)
	_streams["flame"] = _make_tone(0.12, 190.0, 110.0, 0.90, 0.16)
	_streams["launcher"] = _make_tone(0.26, 150.0, 45.0, 0.72, 0.36)
	_streams["explosion"] = _make_tone(0.45, 95.0, 28.0, 0.92, 0.48)
	_streams["hit"] = _make_tone(0.045, 820.0, 520.0, 0.10, 0.16)
	_streams["headshot"] = _make_tone(0.11, 1680.0, 1240.0, 0.05, 0.26)
	_streams["heal"] = _make_tone(0.22, 520.0, 940.0, 0.04, 0.20)
	_streams["cash"] = _make_tone(0.13, 1320.0, 1760.0, 0.04, 0.18)
	_streams["wave"] = _make_tone(0.55, 220.0, 330.0, 0.08, 0.25)
	_streams["overclock"] = _make_tone(0.42, 240.0, 56.0, 0.12, 0.34)
	_streams["dodge"] = _make_tone(0.12, 740.0, 1480.0, 0.08, 0.18)
	_streams["chopper"] = _make_tone(0.28, 110.0, 92.0, 0.72, 0.30)
	_streams["jet"] = _make_tone(0.65, 540.0, 130.0, 0.86, 0.42)
	_streams["ion"] = _make_tone(0.55, 180.0, 960.0, 0.25, 0.40)
	_streams["emp"] = _make_tone(0.48, 880.0, 65.0, 0.35, 0.42)
	_streams["nuke"] = _make_tone(0.90, 75.0, 22.0, 0.94, 0.52)
	_streams["build"] = _make_tone(0.16, 420.0, 840.0, 0.08, 0.22)
	_streams["upgrade"] = _make_tone(0.24, 520.0, 1280.0, 0.06, 0.24)
	_streams["core_hit"] = _make_tone(0.36, 190.0, 82.0, 0.40, 0.38)

func _make_tone(dur: float, f_start: float, f_end: float, noise_mix: float, amp: float) -> AudioStreamWAV:
	var rate: int = 11025
	var count: int = maxi(1, int(dur * rate))
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f_start * 13.0 + dur * 1000.0)
	for i in range(count):
		var t: float = float(i) / float(count)
		var env: float = pow(1.0 - t, 1.8)
		var freq: float = lerpf(f_start, f_end, t)
		phase += TAU * freq / float(rate)
		var tone: float = sin(phase)
		var noise: float = rng.randf_range(-1.0, 1.0)
		var s: float = clampf(lerpf(tone, noise, noise_mix) * env * amp, -1.0, 1.0)
		var v: int = int(s * 32767.0)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

func play(sfx_name: String, vol_db: float = -4.0, pitch: float = 1.0) -> void:
	if _is_headless or not _streams.has(sfx_name):
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[sfx_name]
			p.volume_db = vol_db
			p.pitch_scale = pitch
			p.play()
			return
