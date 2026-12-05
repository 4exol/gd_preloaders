@tool
@icon("res://addons/gd_preloaders/icons/orbit.png")
extends Preloader
class_name OrbitDash


@export_group("Orbit")

@export_range(1, 6, 1)
var orbit_count: int = 2:
	set(value):
		orbit_count = clampi(value, 1, 6)
		queue_redraw()

@export_range(1, 24, 1)
var dots_per_orbit: int = 4:
	set(value):
		dots_per_orbit = clampi(value, 1, 24)
		queue_redraw()

@export_range(10.0, 150.0, 1.0)
var orbit_radius: float = 28.0:
	set(value):
		orbit_radius = value
		queue_redraw()

@export_range(0.0, 60.0, 1.0)
var orbit_spacing: float = 18.0:
	set(value):
		orbit_spacing = value
		queue_redraw()

@export_range(0.1, 1.0, 0.01)
var orbit_flatten: float = 0.65:
	set(value):
		orbit_flatten = value
		queue_redraw()

@export_range(-180.0, 180.0, 1.0)
var orbit_tilt: float = 0.0:
	set(value):
		orbit_tilt = value
		queue_redraw()


@export_group("Dots")

@export_range(1.0, 30.0, 0.5)
var dot_radius: float = 5.0:
	set(value):
		dot_radius = value
		queue_redraw()

@export var dot_colors: Array[Color] = [
	Color("4285F4")
]:
	set(value):
		dot_colors = value
		queue_redraw()


@export_group("Animation")

@export_range(1.0, 720.0, 1.0)
var rotation_speed: float = 180.0

@export_range(0.0, 360.0, 1.0)
var start_angle: float = 0.0:
	set(value):
		start_angle = value
		rotation_angle = fposmod(value, 360.0)
		queue_redraw()

var rotation_angle: float = 0.0

@export var alternate_direction: bool = true:
	set(value):
		alternate_direction = value
		queue_redraw()

@export_range(0.0, 360.0, 1.0)
var orbit_phase_offset: float = 90.0:
	set(value):
		orbit_phase_offset = value
		queue_redraw()


@export_group("Depth Effect")

@export var depth_effect: bool = true:
	set(value):
		depth_effect = value
		queue_redraw()

@export_range(0.1, 1.0, 0.01)
var min_dot_scale: float = 0.45:
	set(value):
		min_dot_scale = value
		queue_redraw()

@export_range(0.0, 1.0, 0.01)
var min_dot_alpha: float = 0.35:
	set(value):
		min_dot_alpha = value
		queue_redraw()


@export_group("Orbit Appearance")

@export var show_orbit_lines: bool = false:
	set(value):
		show_orbit_lines = value
		queue_redraw()

@export var orbit_line_color: Color = Color(1.0, 1.0, 1.0, 0.15):
	set(value):
		orbit_line_color = value
		queue_redraw()

@export_range(0.5, 5.0, 0.5)
var orbit_line_width: float = 1.0:
	set(value):
		orbit_line_width = value
		queue_redraw()


func _ready() -> void:
	rotation_angle = fposmod(start_angle, 360.0)
	super._ready()


func _process(delta: float) -> void:
	super._process(delta)

	if not active:
		return

	if Engine.is_editor_hint() and not editor_preview:
		return

	rotation_angle = fposmod(
		rotation_angle + delta * animation_speed * rotation_speed,
		360.0
	)

	queue_redraw()


func _draw() -> void:
	if not active:
		return

	if Engine.is_editor_hint() and not editor_preview:
		return

	if dot_colors.is_empty():
		return
		
	begin_preloader_draw()

	var center := size * 0.5
	var base_angle := deg_to_rad(rotation_angle)
	var tilt_angle := deg_to_rad(orbit_tilt)

	# Рисуем орбиты под точками.
	if show_orbit_lines:
		for orbit_index in range(orbit_count):
			var radius := orbit_radius + float(orbit_index) * orbit_spacing

			draw_arc(
				center,
				radius,
				0.0,
				TAU,
				96,
				orbit_line_color,
				orbit_line_width,
				true
			)

	# Рисуем точки на каждой орбите.
	for orbit_index in range(orbit_count):
		var radius := orbit_radius + float(orbit_index) * orbit_spacing

		var direction := 1.0

		if alternate_direction and orbit_index % 2 == 1:
			direction = -1.0

		var orbit_offset := deg_to_rad(
			orbit_phase_offset * float(orbit_index)
		)

		for dot_index in range(dots_per_orbit):
			var dot_phase := (
				base_angle * direction
				+ TAU * float(dot_index) / float(dots_per_orbit)
				+ orbit_offset
			)

			# Эллиптическая орбита.
			var local_position := Vector2(
				cos(dot_phase) * radius,
				sin(dot_phase) * radius * orbit_flatten
			)

			# Поворот всей орбитальной системы.
			local_position = local_position.rotated(tilt_angle)

			var dot_position := center + local_position

			var dot_color := dot_colors[
				(orbit_index + dot_index) % dot_colors.size()
			]

			var current_radius := dot_radius

			# Перспектива: ближние точки крупнее и ярче.
			if depth_effect:
				var depth := (sin(dot_phase) + 1.0) * 0.5

				var scale := lerpf(
					min_dot_scale,
					1.0,
					depth
				)

				var alpha := lerpf(
					min_dot_alpha,
					1.0,
					depth
				)

				current_radius *= scale
				dot_color.a *= alpha

			draw_circle(
				dot_position,
				current_radius,
				dot_color
			)
			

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
