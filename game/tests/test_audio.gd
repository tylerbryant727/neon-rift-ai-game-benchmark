extends SceneTree
const Events = preload("res://audio_events.gd")
const Bank = preload("res://sound_bank.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var e = Events.new()
	check(e.motion(1,"idle","idle",0,true,"floor").is_empty(),"idle silent")
	check(e.motion(0.1,"run","run",120,true,"floor").is_empty(),"no premature footstep")
	check(e.motion(0.1,"run","run",120,true,"floor")==["step_floor"],"distance triggers floor footstep")
	check(e.motion(0.2,"run","run",120,true,"platform")==["step_platform"],"platform cue differs")
	check(e.motion(1,"rise","fall",230,false,"floor").is_empty(),"airborne movement silent")
	check(e.motion(0.01,"idle","rise",0,false,"floor")==["jump"],"jump transition cue")
	check(e.motion(0.01,"fall","land",0,true,"floor")==["land"],"landing transition cue")
	check(e.motion(0.01,"land","land",0,true,"floor").is_empty(),"landing cue not repeated")
	check(e.motion(0.01,"run","dash",620,true,"floor")==["dash"],"dash transition cue")
	e.motion(0.1,"run","run",120,true,"floor")
	e.reset()
	check(e.distance==0,"respawn clears step distance")
	var s := Bank.make_stream("step_floor")
	check(s.data.size()>0 and s.mix_rate==Bank.RATE and not s.stereo,"valid PCM stream")
	check(s.data==Bank.make_stream("step_floor").data,"deterministic synthesis")
	check(s.data!=Bank.make_stream("step_platform").data,"distinct surface waveforms")
	check(Bank.make_stream("unknown").data.is_empty(),"unknown cue silent")
	print("AUDIO_SUITE_COMPLETE")
	quit(1 if failures else 0)
