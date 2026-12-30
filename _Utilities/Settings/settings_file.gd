class_name SettingsFile
## Device settings shared by every save slot. Each module owns its own section.

const PATH := "user://settings.cfg"


static func read(section: String, key: String, default_value: Variant) -> Variant:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return default_value
	return cfg.get_value(section, key, default_value)


static func write(section: String, key: String, value: Variant) -> void:
	var cfg := ConfigFile.new()
	# A missing file is expected on first launch; save() creates it.
	cfg.load(PATH)
	cfg.set_value(section, key, value)
	cfg.save(PATH)
