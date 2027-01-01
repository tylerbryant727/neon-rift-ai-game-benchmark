extends RefCounted
# Local player preferences only; no game progression or account data.
const DEFAULT_PATH := "user://neon_rift_settings.cfg"
const VERSION := 1
var volume := 100
var muted := false
func set_volume(value: int) -> void:
	volume = clampi(value,0,100)
func load_from(path: String) -> Error:
	volume = 100
	muted = false
	var config := ConfigFile.new()
	var result := config.load(path)
	if result == ERR_FILE_NOT_FOUND:
		return OK
	if result != OK:
		return result
	if config.get_value("meta","version",0) != VERSION:
		return ERR_INVALID_DATA
	var level: Variant = config.get_value("audio","volume",100)
	if level is int:
		set_volume(level)
	var mute: Variant = config.get_value("audio","muted",false)
	if mute is bool:
		muted = mute
	return OK
func save_to(path: String) -> Error:
	var config := ConfigFile.new()
	config.set_value("meta","version",VERSION)
	config.set_value("audio","volume",volume)
	config.set_value("audio","muted",muted)
	return config.save(path)
