@tool
@icon("res://addons/gd_preloaders/icons/arc.png")
extends Preloader
class_name ArcRing

@export_group("Ring")

@export_range(8.0, 200.0, 1.0)
var ring_radius: float = 42.0:
	set(value):
		ring_radius = value
		queue_redraw()

@export_range(1.0, 30.0, 0.5)
var ring_width: float = 6.0:
	set(value):
		ring_width = value
		queue_redraw()


# Начальный угол вращения.
@export_range(0.0, 360.0, 1.0)
var start_degreese: float = 0.0:
	set(value):
		start_degreese = value
		rot_deg = fposmod(value, 360.0)
		queue_redraw()


# Текущий угол вращения.
var rot_deg: float = 0.0


# Скорость вращения в градусах за секунду.
@export_range(1.0, 720.0, 1.0)
var rotation_speed: float = 360.0


@export_range(0.01, 1.0, 0.01)
var min_sweep: float = 0.015:
	set(value):
		min_sweep = value
		queue_redraw()


@export_range(0.05, 1.0, 0.01)
var expand_ratio: float = 0.48:
	set(value):
		expand_ratio = value
		queue_redraw()


@export_range(1, 8, 1)
var color_count: int = 4:
	set(value):
		color_count = clampi(value, 1, 8)
		queue_redraw()


# Цвет подложки кольца.
# Alpha = 0 делает подложку полностью прозрачной.
@export var background_color: Color = Color(1.0, 1.0, 1.0, 0.15):
	set(value):
		background_color = value
		queue_redraw()


# Цвета сегментов кольца.
@export var ring_colors: Array[Color] = [
	Color("4285F4"),
	Color("EA4335"),
	Color("FBBC05"),
	Color("34A853")
]:
	set(value):
		ring_colors = value
		queue_redraw()


func _ready() -> void:
	rot_deg = fposmod(start_degreese, 360.0)
	super._ready()


func _process(delta: float) -> void:
	super._process(delta)

	if not active:
		return

	if Engine.is_editor_hint() and not editor_preview:
		return

	# Постоянное вращение от 0 до 360 градусов.
	rot_deg = fposmod(
		rot_deg + delta * animation_speed * rotation_speed,
		360.0
	)

	queue_redraw()


func _draw() -> void:
	if not active:
		return

	if Engine.is_editor_hint() and not editor_preview:
		return
	
	begin_preloader_draw()
	var center := size * 0.5
	
	# 1. Рисуем подложку целого кольца.
	if background_color.a > 0.0:
		draw_arc(
			center,
			ring_radius,
			0.0,
			TAU,
			96,
			background_color,
			ring_width,
			true
		)

	# Если цветов нет, оставляем только подложку.
	if ring_colors.is_empty():
		return

	# 2. Вычисляем раскрытие цветной дуги.
	var cycle := 2.0
	var phase := fposmod(elapsed_time, cycle) / cycle

	var expansion := sin(phase * TAU)
	var normalized := (expansion + 1.0) * 0.5

	var sweep := lerpf(
		min_sweep,
		1.0,
		pow(normalized, 1.5)
	)

	var start_angle := deg_to_rad(rot_deg)
	var end_angle := start_angle + TAU * sweep

	var segments := maxi(8, int(64.0 * sweep))

	# 3. Рисуем цветные сегменты поверх подложки.
	for i in range(color_count):
		var color_index := i % ring_colors.size()
		var color := ring_colors[color_index]

		var segment_start := lerpf(
			start_angle,
			end_angle,
			float(i) / float(color_count)
		)

		var segment_end := lerpf(
			start_angle,
			end_angle,
			float(i + 1) / float(color_count)
		)

		draw_arc(
			center,
			ring_radius,
			segment_start,
			segment_end,
			maxi(2, int(float(segments) / float(color_count))),
			color,
			ring_width,
			true
		)
		

func _apply_preset() -> void:
	var colors := _get_preset_colors()

	match preset:
		Preset.DEFAULT:
			ring_colors = colors
			color_count = 1
			background_color = Color(1.0, 1.0, 1.0, 0.15)

		Preset.GOOGLE:
			ring_colors = colors
			color_count = 4
			background_color = Color(1.0, 1.0, 1.0, 0.0)

		Preset.APPLE:
			ring_colors = colors
			color_count = 1
			background_color = Color(0.56, 0.56, 0.58, 0.12)

		Preset.MICROSOFT:
			ring_colors = colors
			color_count = 1
			background_color = Color(0.0, 0.47, 0.83, 0.12)

		Preset.CUSTOM:
			pass

	queue_redraw()
