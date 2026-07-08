extends Node2D

const WORLD_SCENE := "res://scenes/World.tscn"
#const BGM := preload("res://assets/audio/bgm_gameplay.ogg")
const SPLASH_SFX := preload("res://assets/audio/splash.wav")
const SWIM_FRAMES := [
	preload("res://assets/sprites/player/flying_fish/swim_0.png"),
	preload("res://assets/sprites/player/flying_fish/swim_1.png"),
	preload("res://assets/sprites/player/flying_fish/swim_2.png"),
	preload("res://assets/sprites/player/flying_fish/swim_3.png"),
	preload("res://assets/sprites/player/flying_fish/swim_4.png"),
	preload("res://assets/sprites/player/flying_fish/swim_5.png"),
]

@export var cutscene_duration := 6.2

var _fish: AnimatedSprite2D
var _fade: ColorRect
var _caption: Label
var _bgm: AudioStreamPlayer
var _splash: AudioStreamPlayer
var _time := 0.0
var _can_skip := false
var _ending := false

func _ready() -> void:
	Engine.time_scale = 1.0
	_setup_audio()
	_setup_fish()
	_setup_ui()
	_play_cutscene()

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if _can_skip and not _ending and (event.is_action_pressed("ui_accept") or event.is_action_pressed("flap")):
		_finish()

func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.07, 0.08), true)
	draw_rect(Rect2(0.0, 0.0, size.x, size.y * 0.48), Color(0.07, 0.08, 0.08), true)
	draw_rect(Rect2(0.0, size.y * 0.48, size.x, size.y * 0.52), Color(0.02, 0.25, 0.38), true)
	draw_rect(Rect2(0.0, size.y * 0.62, size.x, size.y * 0.38), Color(0.0, 0.12, 0.2, 0.72), true)

	var pipe_y := size.y * 0.34
	draw_rect(Rect2(-24.0, pipe_y - 52.0, size.x * 0.52, 104.0), Color(0.16, 0.17, 0.16), true)
	draw_rect(Rect2(-24.0, pipe_y - 38.0, size.x * 0.52, 76.0), Color(0.08, 0.1, 0.09), true)
	draw_rect(Rect2(size.x * 0.46, pipe_y - 64.0, 42.0, 128.0), Color(0.24, 0.25, 0.23), true)

	var channel_y := size.y * 0.54
	var flow_color := Color(0.3, 0.74, 0.9, 0.4)
	for index in range(9):
		var x := fposmod(_time * 140.0 + float(index) * 150.0, size.x + 180.0) - 120.0
		var y := channel_y + sin(_time * 3.0 + float(index)) * 14.0
		draw_line(Vector2(x, y), Vector2(x + 92.0, y + 4.0), flow_color, 3.0)

	for index in range(12):
		var x := fposmod(_time * 95.0 + float(index) * 92.0, size.x + 64.0) - 32.0
		var y := size.y * 0.62 + sin(_time * 2.4 + float(index) * 1.8) * 28.0
		draw_circle(Vector2(x, y), 3.0 + float(index % 3), Color(0.82, 0.96, 1.0, 0.42))

	_draw_wave_line(size.y * 0.48, Color(0.6, 0.92, 1.0, 0.8), 3.0)
	_draw_wave_line(size.y * 0.64, Color(0.74, 1.0, 0.95, 0.35), 2.0)

func _draw_wave_line(y: float, color: Color, width: float) -> void:
	var size := get_viewport_rect().size
	var points := PackedVector2Array()
	for x in range(-24, int(size.x) + 48, 24):
		points.append(Vector2(float(x), y + sin(float(x) * 0.03 + _time * 3.0) * 5.0))
	draw_polyline(points, color, width, false)

func _setup_audio() -> void:
	_bgm = AudioStreamPlayer.new()
	#_bgm.stream = BGM
	_bgm.volume_db = -14.0
	add_child(_bgm)
	_bgm.play()

	_splash = AudioStreamPlayer.new()
	_splash.stream = SPLASH_SFX
	_splash.volume_db = -4.0
	add_child(_splash)

func _setup_fish() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation(&"swim")
	frames.set_animation_loop(&"swim", true)
	frames.set_animation_speed(&"swim", 8.0)
	for texture in SWIM_FRAMES:
		frames.add_frame(&"swim", texture)

	_fish = AnimatedSprite2D.new()
	_fish.sprite_frames = frames
	_fish.animation = &"swim"
	_fish.scale = Vector2(3.0, 3.0)
	_fish.play()
	add_child(_fish)

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_caption = Label.new()
	_caption.text = "Terseret arus pembuangan..."
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_size_override("font_size", 28)
	_caption.modulate = Color(0.86, 0.98, 1.0, 0.0)
	_caption.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_caption.offset_left = 48.0
	_caption.offset_right = -48.0
	_caption.offset_top = -96.0
	_caption.offset_bottom = -42.0
	layer.add_child(_caption)

	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)

func _play_cutscene() -> void:
	var size := get_viewport_rect().size
	_fish.position = Vector2(-90.0, size.y * 0.34)
	_fish.rotation_degrees = 9.0
	_can_skip = true

	var tween := create_tween().set_parallel()
	tween.tween_property(_fade, "modulate:a", 0.0, 0.65)
	tween.tween_property(_caption, "modulate:a", 1.0, 0.8).set_delay(0.35)
	tween.tween_property(_fish, "position", Vector2(size.x * 0.48, size.y * 0.4), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fish, "rotation_degrees", -16.0, 1.2).set_delay(1.0)
	tween.tween_property(_fish, "position", Vector2(size.x * 0.73, size.y * 0.7), 1.55).set_delay(2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(Callable(_splash, "play")).set_delay(3.55)
	tween.tween_property(_fish, "rotation_degrees", 0.0, 0.5).set_delay(3.6)
	tween.tween_property(_fish, "position", Vector2(size.x + 120.0, size.y * 0.55), 2.0).set_delay(3.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_caption, "modulate:a", 0.0, 0.6).set_delay(4.6)
	tween.tween_property(_fade, "modulate:a", 1.0, 0.55).set_delay(cutscene_duration - 0.7)
	tween.tween_callback(Callable(self, "_finish")).set_delay(cutscene_duration)

func _finish() -> void:
	if _ending:
		return
	_ending = true
	get_tree().change_scene_to_file(WORLD_SCENE)
