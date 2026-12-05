@tool
extends Control
class_name Preloader


enum Preset {
	DEFAULT,
	GOOGLE,
	APPLE,
	MICROSOFT,
	CUSTOM
}


@export_group("Appearance")

@export var preset: Preset = Preset.DEFAULT:
	set(value):
		preset = value

		if is_node_ready():
			_apply_preset()
			



func _get_preset_colors() -> Array[Color]:
	match preset:
		Preset.DEFAULT:
			return [
				Color("4285F4")
			]

		Preset.GOOGLE:
			return [
				Color("4285F4"),
				Color("EA4335"),
				Color("FBBC05"),
				Color("34A853")
			]

		Preset.APPLE:
			return [
				Color("8E8E93")
			]

		Preset.MICROSOFT:
			return [
				Color("0078D4")
			]

		Preset.CUSTOM:
			return []

	return []


func _apply_preset() -> void:
	pass
	
@export_group("General")

@export var active: bool = true:
	set(value):
		active = value
		queue_redraw()

@export_range(0.01, 10.0, 0.01)
var animation_speed: float = 1.0:
	set(value):
		animation_speed = value

@export var editor_preview: bool = true:
	set(value):
		editor_preview = value
		queue_redraw()

var elapsed_time: float = 0.0

@export_range(0.1, 5.0, 0.1) var preloader_size: float = 1.0:
	set(value):
		preloader_size = maxf(value, 0.1)
		queue_redraw()

func _ready() -> void:
	set_process(true)
	queue_redraw()
	_apply_preset()


func _process(delta: float) -> void:
	# В редакторе можно отключить предпросмотр,
	# но в запущенной игре анимация продолжит работать.
	if Engine.is_editor_hint() and not editor_preview:
		return

	if not active:
		return

	elapsed_time += delta * animation_speed
	queue_redraw()


func restart() -> void:
	elapsed_time = 0.0
	queue_redraw()


func set_animation_active(value: bool) -> void:
	active = value

func begin_preloader_draw() -> void:
	var scale_value := Vector2.ONE * preloader_size
	var center := size * 0.5

	# Масштабируем относительно центра, а не левого верхнего угла.
	var offset := center * (Vector2.ONE - scale_value)

	draw_set_transform(
		offset,
		0.0,
		scale_value
	)
