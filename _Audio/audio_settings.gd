class_name AudioSettings
## Saved bus volumes, linear 0–1, keyed by bus name.

const SECTION := "audio"
const BUSES: Array[String] = ["Master", "music", "sfx"]
const DEFAULT_VOLUME := 0.5


static func volume(bus: String) -> float:
	return float(SettingsFile.read(SECTION, bus, DEFAULT_VOLUME))


static func apply(bus: String, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	if index < 0:
		push_error("AudioSettings: no audio bus named %s" % bus)
		return
	AudioServer.set_bus_volume_linear(index, linear)
	AudioServer.set_bus_mute(index, linear <= 0.0)


static func save(bus: String, linear: float) -> void:
	SettingsFile.write(SECTION, bus, linear)


static func apply_saved() -> void:
	for bus: String in BUSES:
		apply(bus, volume(bus))
