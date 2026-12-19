extends Window

# UI Node references
@onready var soundwave_color: ColorPickerButton = \
		$ScrollContainer/VBoxContainer/soundwaveColor
@onready var syncpoint_start_color: ColorPickerButton = \
		$ScrollContainer/VBoxContainer/syncpointStartColor
@onready var syncpoint_end_color: ColorPickerButton = \
		$ScrollContainer/VBoxContainer/syncpointEndColor
@onready var syncpoint_near: SpinBox = $ScrollContainer/VBoxContainer/syncpointNear
@onready var command_override: CheckButton = \
		$ScrollContainer/VBoxContainer/commandoverride
@onready var ffmpeg_command: TextEdit = \
		$ScrollContainer/VBoxContainer/ffmpeg_command
@onready var save_button: Button = $Button

# Settings file path - save in CSP data folder
func _get_settings_file() -> String:
	var app_data = get_node("/root/AppData")
	if app_data and app_data.has_method("getToolDir"):
		return app_data.getToolDir() + "/music_editor_settings.cfg"
	return "user://music_editor_settings.cfg"

# Default settings
var settings: Dictionary = {
	"soundwave_color": Color(0.8611158, 0.48500007, 0, 1),
	"syncpoint_start_color": Color(1, 0.5843138, 0, 1),
	"syncpoint_end_color": Color(0.4, 0, 1, 1),
	"syncpoint_near": 12.0,
	"command_override": false,
	"ffmpeg_command": ""
}

func _ready() -> void:
	# Connect save button
	save_button.pressed.connect(_on_save_pressed)
	
	# Connect command override toggle
	command_override.toggled.connect(_on_command_override_toggled)
	
	# Load settings from disk
	_load_settings()
	# Apply settings to UI
	_apply_settings_to_ui()

func _on_save_pressed() -> void:
	print("[MusicEditorSettings] Saving settings")
	# Save settings to disk
	_save_settings()
	# Apply settings to audio editor
	_apply_settings_to_audio_editor()
	# Close window
	hide()

func _on_command_override_toggled(pressed: bool) -> void:
	ffmpeg_command.editable = pressed

func _load_settings() -> void:
	var config = ConfigFile.new()
	var error = config.load(_get_settings_file())
	
	if error != OK:
		print("[MusicEditorSettings] No settings file found, using defaults")
		return
	
	# Load color settings
	if config.has_section_key("Colors", "soundwave_color"):
		settings["soundwave_color"] = config.get_value("Colors", "soundwave_color")
	if config.has_section_key("Colors", "syncpoint_start_color"):
		settings["syncpoint_start_color"] = config.get_value("Colors", "syncpoint_start_color")
	if config.has_section_key("Colors", "syncpoint_end_color"):
		settings["syncpoint_end_color"] = config.get_value("Colors", "syncpoint_end_color")
	
	# Load sync point settings
	if config.has_section_key("SyncPoint", "near"):
		settings["syncpoint_near"] = config.get_value("SyncPoint", "near")
	
	# Load FFmpeg settings
	if config.has_section_key("FFmpeg", "command_override"):
		settings["command_override"] = config.get_value("FFmpeg", "command_override")
	if config.has_section_key("FFmpeg", "ffmpeg_command"):
		settings["ffmpeg_command"] = config.get_value("FFmpeg", "ffmpeg_command")
	
	print("[MusicEditorSettings] Settings loaded")

func _save_settings() -> void:
	var config = ConfigFile.new()
	
	# Save color settings
	config.set_value("Colors", "soundwave_color", soundwave_color.color)
	config.set_value("Colors", "syncpoint_start_color", syncpoint_start_color.color)
	config.set_value("Colors", "syncpoint_end_color", syncpoint_end_color.color)
	
	# Save sync point settings
	config.set_value("SyncPoint", "near", syncpoint_near.value)
	
	# Save FFmpeg settings
	config.set_value("FFmpeg", "command_override", command_override.button_pressed)
	config.set_value("FFmpeg", "ffmpeg_command", ffmpeg_command.text)
	
	var error = config.save(_get_settings_file())
	if error == OK:
		print("[MusicEditorSettings] Settings saved to: ", _get_settings_file())
	else:
		print("[MusicEditorSettings] Error saving settings: ", error)

func _apply_settings_to_ui() -> void:
	soundwave_color.color = settings["soundwave_color"]
	syncpoint_start_color.color = settings["syncpoint_start_color"]
	syncpoint_end_color.color = settings["syncpoint_end_color"]
	syncpoint_near.value = settings["syncpoint_near"]
	command_override.button_pressed = settings["command_override"]
	ffmpeg_command.text = settings["ffmpeg_command"]
	ffmpeg_command.editable = settings["command_override"]

func _apply_settings_to_audio_editor() -> void:
	# Find the audio editor in the scene tree
	var audio_editor = get_tree().get_first_node_in_group("audio_editor")
	if not audio_editor:
		print("[MusicEditorSettings] Could not find audio editor")
		return
	
	# Apply waveform color
	if audio_editor.has_method("set_waveform_color"):
		audio_editor.set_waveform_color(soundwave_color.color)
	
	# Apply sync point colors
	if audio_editor.has_method("set_sync_point_colors"):
		audio_editor.set_sync_point_colors(syncpoint_start_color.color, syncpoint_end_color.color)
	
	# Apply sync point near distance
	if audio_editor.has_method("set_sync_point_near_distance"):
		audio_editor.set_sync_point_near_distance(syncpoint_near.value)
	
	# Apply FFmpeg settings
	var app_data = get_node("/root/AppData")
	if app_data and app_data.has_method("set_ffmpeg_override"):
		app_data.set_ffmpeg_override(command_override.button_pressed, ffmpeg_command.text)
	
	print("[MusicEditorSettings] Settings applied to audio editor")


func _on_close_requested() -> void:
	hide()
