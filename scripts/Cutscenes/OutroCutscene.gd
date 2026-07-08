extends Node2D

const MAIN_MENU_SCENE := "res://scenes/UI/MainMenu.tscn"
#const BGM := preload("res://assets/audio/bgm_mainmenu.ogg")
#const FLY_FRAMES := [
	#preload("res://assets/sprites/player/flying_fish/fly_0.png"),
	#preload("res://assets/sprites/player/flying_fish/fly_1.png"),
	#preload("res://assets/sprites/player/flying_fish/fly_2.png"),
	#preload("res://assets/sprites/player/flying_fish/fly_3.png"),
#]

const SWIM_FRAMES := [
	preload("res://assets/sprites/player/flying_fish/swim_0.png"),
	preload("res://assets/sprites/player/flying_fish/swim_1.png"),
	preload("res://assets/sprites/player/flying_fish/swim_2.png"),
	preload("res://assets/sprites/player/flying_fish/swim_3.png"),
	preload("res://assets/sprites/player/flying_fish/swim_4.png"),
	preload("res://assets/sprites/player/flying_fish/swim_5.png"),
]

@export var cutscene_duration := 7.5

var _fish: AnimatedSprite2D
var _fade: ColorRect
var _title: Label
var _subtitle: Label
var _bgm: AudioStreamPlayer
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
	if _fish and not _ending:
		_fish.position.y += sin(_time * 2.2) * 0.18
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if _can_skip and not _ending and (event.is_action_pressed("ui_accept") or event.is_action_pressed("flap")):
		_finish()

func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.35, 0.78, 0.95), true)
	draw_rect(Rect2(0.0, size.y * 0.38, size.x, size.y * 0.62), Color(0.0, 0.42, 0.72), true)
	draw_rect(Rect2(0.0, size.y * 0.62, size.x, size.y * 0.38), Color(0.0, 0.22, 0.48, 0.75), true)

	var sun_position := Vector2(size.x * 0.78, size.y * 0.18)
	draw_circle(sun_position, 42.0, Color(1.0, 0.9, 0.48, 0.95))
	draw_circle(sun_position, 76.0, Color(1.0, 0.86, 0.34, 0.16))

	for index in range(8):
		var x := fposmod(_time * 34.0 + float(index) * 210.0, size.x + 220.0) - 120.0
		var y := size.y * 0.43 + sin(_time * 1.4 + float(index)) * 7.0
		draw_line(Vector2(x, y), Vector2(x + 120.0, y + 3.0), Color(0.86, 1.0, 1.0, 0.55), 3.0)

	var wave_points := PackedVector2Array()
	for x in range(-24, int(size.x) + 48, 24):
		wave_points.append(Vector2(float(x), size.y * 0.38 + sin(float(x) * 0.025 + _time * 2.0) * 6.0))
	draw_polyline(wave_points, Color(0.92, 1.0, 1.0, 0.86), 3.0, false)

	for index in range(18):
		var x := fposmod(_time * (18.0 + float(index % 4) * 4.0) + float(index) * 93.0, size.x + 80.0) - 40.0
		var y := size.y * 0.55 + sin(_time * 1.1 + float(index)) * 85.0
		draw_circle(Vector2(x, y), 2.0 + float(index % 3), Color(0.85, 1.0, 0.95, 0.32))

func _setup_audio() -> void:
	_bgm = AudioStreamPlayer.new()
	#_bgm.stream = BGM
	_bgm.volume_db = -11.0
	add_child(_bgm)
	_bgm.play()

func _setup_fish() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation(&"fish")
	frames.set_animation_loop(&"fish", true)
	frames.set_animation_speed(&"fish", 7.5)
	for texture in SWIM_FRAMES:
		frames.add_frame(&"fish", texture)

	_fish = AnimatedSprite2D.new()
	_fish.sprite_frames = frames
	_fish.animation = &"fish"
	_fish.scale = Vector2(3.4, 3.4)
	_fish.play()
	add_child(_fish)

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_title = Label.new()
	_title.text = "AIR BEBAS"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 42)
	_title.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_title.offset_left = 48.0
	_title.offset_right = -48.0
	_title.offset_top = 54.0
	_title.offset_bottom = 112.0
	layer.add_child(_title)

	_subtitle = Label.new()
	_subtitle.text = "Ikan kecil itu akhirnya berenang di laut lepas."
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_size_override("font_size", 24)
	_subtitle.modulate = Color(0.9, 1.0, 1.0, 0.0)
	_subtitle.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_subtitle.offset_left = 48.0
	_subtitle.offset_right = -48.0
	_subtitle.offset_top = -112.0
	_subtitle.offset_bottom = -54.0
	layer.add_child(_subtitle)

	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)

func _play_cutscene() -> void:
	var size := get_viewport_rect().size
	_fish.position = Vector2(-120.0, size.y * 0.55)
	_can_skip = true

	var tween := create_tween().set_parallel()
	tween.tween_property(_fade, "modulate:a", 0.0, 0.9)
	tween.tween_property(_fish, "position", Vector2(size.x * 0.42, size.y * 0.45), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_fish, "scale", Vector2(3.9, 3.9), 3.0)
	tween.tween_property(_title, "modulate:a", 1.0, 1.0).set_delay(1.0)
	tween.tween_property(_subtitle, "modulate:a", 1.0, 1.0).set_delay(2.0)
	tween.tween_property(_fish, "position", Vector2(size.x + 160.0, size.y * 0.32), 2.6).set_delay(4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(_title, "modulate:a", 0.0, 0.8).set_delay(5.8)
	tween.tween_property(_subtitle, "modulate:a", 0.0, 0.8).set_delay(5.8)
	tween.tween_property(_fade, "modulate:a", 1.0, 0.8).set_delay(cutscene_duration - 1.0)
	tween.tween_callback(Callable(self, "_finish")).set_delay(cutscene_duration)

func _finish() -> void:
	if _ending:
		return
	_ending = true
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
