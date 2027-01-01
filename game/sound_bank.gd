extends RefCounted
# Original synthesized placeholder SFX, not recorded or production audio.
const RATE := 22050
const VOICES := 8
const CUES := {
	"step_floor": [95.0,0.065,0.22,0.55],
	"step_platform": [220.0,0.085,0.20,0.40],
	"jump": [350.0,0.12,0.18,0.15],
	"land": [65.0,0.14,0.28,0.40],
	"dash": [440.0,0.17,0.18,0.55],
	"windup": [280.0,0.09,0.12,0.10],
	"swing": [510.0,0.11,0.16,0.65],
	"impact": [125.0,0.13,0.28,0.60],
	"hurt": [78.0,0.16,0.25,0.25],
	"checkpoint": [660.0,0.24,0.18,0.0],
	"complete": [880.0,0.40,0.18,0.0],
	"respawn": [330.0,0.25,0.16,0.1]
}
var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var cursor := 0
var muted := false
var volume := 100
func set_preferences(level: int, mute: bool) -> void:
	volume = clampi(level,0,100)
	muted = mute
	var gain := -80.0 if volume == 0 else -8.0 + linear_to_db(float(volume)/100.0)
	for voice in players:
		voice.volume_db = gain
		if muted or volume == 0:
			voice.stop()
func setup(owner: Node) -> void:
	if not players.is_empty():
		return
	for cue in CUES:
		streams[cue] = make_stream(cue)
	for i in range(VOICES):
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -8.0
		owner.add_child(voice)
		players.append(voice)
	set_preferences(volume,muted)
func play(cue: String) -> void:
	if muted or volume == 0 or players.is_empty() or not streams.has(cue):
		return
	var voice := players[cursor]
	cursor = (cursor+1)%players.size()
	voice.stop()
	voice.stream = streams[cue]
	voice.play()
static func make_stream(cue: String) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	if not CUES.has(cue):
		return stream
	var spec: Array = CUES[cue]
	var count := int(float(spec[1])*RATE)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 721
	for i in range(count):
		var t := float(i)/RATE
		var progress := float(i)/maxf(1.0,count-1)
		var envelope := minf(1.0,t/0.005)*pow(1.0-progress,2.0)
		var tone := sin(TAU*float(spec[0])*t*(1.0-0.25*progress))
		var sample := lerpf(tone,rng.randf_range(-1.0,1.0),float(spec[3]))*envelope*float(spec[2])
		bytes.encode_s16(i*2,int(clampf(sample,-1.0,1.0)*32767.0))
	stream.data = bytes
	return stream
