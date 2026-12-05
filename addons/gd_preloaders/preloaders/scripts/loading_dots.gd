@tool
@icon("res://addons/gd_preloaders/icons/dots.png")
extends Preloader
class_name LoadingDots


@export_group("Dots")

@export_range(1, 24, 1)
var dot_count: int = 4:
	set(value):
		dot_count = clampi(value, 1, 24)
		queue_redraw()

@export_range(1.0, 80.0, 0.5)
var dot_radius: float = 9.0:
	set(value):
		dot_radius = value
		queue_redraw()

@export_range(0.0, 100.0, 0.5)
var dot_spacing: float = 28.0:
	set(value):
		dot_spacing = value
		queue_redraw()

@export_range(0.0, 1.0, 0.01)
var base_alpha: float = 0.18:
	set(value):
		base_alpha = value
		queue_redraw()

@export_range(0.0, 1.0, 0.01)
var peak_alpha: float = 1.0:
	set(value):
		peak_alpha = value
		queue_redraw()

@export_range(0.0, 80.0, 0.5)
var dot_lift: float = 16.0:
	set(value):
		dot_lift = value
		queue_redraw()

@export_range(0.05, 3.0, 0.01)
var dot_duration: float = 0.42:
	set(value):
		dot_duration = value
		queue_redraw()

# Пауза после завершения анимации точки перед её следующим циклом.
@export_range(0.0, 2.0, 0.01)
var dot_gap: float = 0.12:
	set(value):
		dot_gap = value
		queue_redraw()

# Задержка между стартом соседних точек.
# Первая точка всегда начинает без задержки.
@export_range(0.0, 2.0, 0.01)
var dot_start_delay: float = 0.15:
	set(value):
		dot_start_delay = value
		queue_redraw()


@export_group("Colors")

# Одиночный цвет для совместимости и ручной настройки.
@export var dot_color: Color = Color.WHITE:
	set(value):
		dot_color = value
		queue_redraw()

# Несколько цветов для цветных пресетов.
@export var dot_colors: Array[Color] = [
	Color("4285F4")
]:
	set(value):
		dot_colors = value
		queue_redraw()


func _draw() -> void:
	if not active:
		return

	if Engine.is_editor_hint() and not editor_preview:
		return
		
	begin_preloader_draw()

	var total_width := float(dot_count - 1) * dot_spacing
	var start_x := (size.x - total_width) * 0.5
	var center_y := size.y * 0.5

	var dot_cycle := dot_duration + dot_gap

	for i in range(dot_count):
		# Для первой точки задержка равна нулю.
		var individual_time := (
			elapsed_time - float(i) * dot_start_delay
		)

		var phase := fposmod(individual_time, dot_cycle)

		var progress := clampf(
			phase / dot_duration,
			0.0,
			1.0
		)

		var eased := sin(progress * PI)

		var y_offset := -dot_lift * eased
		var alpha := lerpf(base_alpha, peak_alpha, eased)

		var position := Vector2(
			start_x + float(i) * dot_spacing,
			center_y + y_offset
		)

		# Выбираем цвет точки из палитры.
		var color := dot_color

		if not dot_colors.is_empty():
			var color_index := i % dot_colors.size()
			color = dot_colors[color_index]

		# Прозрачность анимации применяется отдельно
		# и не изменяет исходный цвет в массиве.
		color.a *= alpha

		draw_circle(position, dot_radius, color)


func _apply_preset() -> void:
	match preset:
		Preset.DEFAULT:
			dot_colors = _get_preset_colors()

		Preset.GOOGLE:
			dot_colors = _get_preset_colors()

		Preset.APPLE:
			dot_colors = _get_preset_colors()

		Preset.MICROSOFT:
			dot_colors = _get_preset_colors()

		Preset.CUSTOM:
			pass

	queue_redraw()
