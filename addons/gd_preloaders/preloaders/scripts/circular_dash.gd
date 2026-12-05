@tool
@icon("res://addons/gd_preloaders/icons/circular.png")
extends Preloader
class_name CircularDash


# ============================================================
# DASHES
# ============================================================

@export_group("Dashes")

@export_range(3, 48, 1)
var dash_count: int = 12:
	set(value):
		dash_count = clampi(value, 3, 48)
		queue_redraw()


@export_range(10.0, 200.0, 1.0)
var ring_radius: float = 42.0:
	set(value):
		ring_radius = value
		queue_redraw()


@export_range(1.0, 40.0, 0.5)
var dash_length: float = 12.0:
	set(value):
		dash_length = value
		queue_redraw()


@export_range(1.0, 20.0, 0.5)
var dash_width: float = 5.0:
	set(value):
		dash_width = value
		queue_redraw()


# ============================================================
# ANIMATION
# ============================================================

@export_group("Animation")

@export_range(1.0, 720.0, 1.0)
var rotation_speed: float = 240.0


@export_range(0.0, 360.0, 1.0)
var start_angle: float = 0.0:
	set(value):
		start_angle = value
		rotation_angle = fposmod(value, 360.0)
		queue_redraw()


var rotation_angle: float = 0.0


@export var fade_enabled: bool = false:
	set(value):
		fade_enabled = value
		queue_redraw()


@export_range(0.0, 1.0, 0.01)
var fade_strength: float = 0.8:
	set(value):
		fade_strength = value
		queue_redraw()


# ============================================================
# COLORS
# ============================================================

@export_group("Colors")

@export var dash_colors: Array[Color] = [
	Color("4285F4")
]:
	set(value):
		dash_colors = value
		queue_redraw()


@export var background_color: Color = Color(1.0, 1.0, 1.0, 0.0):
	set(value):
		background_color = value
		queue_redraw()


@export_range(0.5, 20.0, 0.5)
var background_width: float = 3.0:
	set(value):
		background_width = value
		queue_redraw()


# ============================================================
# LIFECYCLE
# ============================================================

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


# ============================================================
# DRAW
# ============================================================

func _draw() -> void:
	if not active:
		return

	if Engine.is_editor_hint() and not editor_preview:
		return

	if dash_colors.is_empty():
		return
	
	begin_preloader_draw()
	var center := size * 0.5

	# --------------------------------------------------------
	# Background ring
	# --------------------------------------------------------

	if background_color.a > 0.0:
		draw_arc(
			center,
			ring_radius,
			0.0,
			TAU,
			128,
			background_color,
			background_width,
			true
		)

	# --------------------------------------------------------
	# Dashes
	# --------------------------------------------------------

	var base_angle := deg_to_rad(rotation_angle)

	for i in range(dash_count):
		var angle := (
			base_angle
			+ TAU * float(i) / float(dash_count)
		)

		var direction := Vector2(
			cos(angle),
			sin(angle)
		)

		var inner_point := center + direction * (
			ring_radius - dash_length * 0.5
		)

		var outer_point := center + direction * (
			ring_radius + dash_length * 0.5
		)

		# Select dash color.
		var color_index := i % dash_colors.size()
		var dash_color := dash_colors[color_index]

		# Apply fade to the entire dash.
		if fade_enabled:
			var fade_position := float(i) / float(
				maxi(dash_count - 1, 1)
			)

			var fade_alpha := lerpf(
				1.0,
				0.0,
				fade_position
			)

			dash_color.a *= lerpf(
				1.0,
				fade_alpha,
				fade_strength
			)

		_draw_dash(
			inner_point,
			outer_point,
			direction,
			dash_width * 0.5,
			dash_color
		)


# ============================================================
# DASH GEOMETRY
# ============================================================

func _draw_dash(
	start: Vector2,
	finish: Vector2,
	direction: Vector2,
	half_width: float,
	color: Color
) -> void:

	var perpendicular := Vector2(
		-direction.y,
		direction.x
	)

	var capsule := PackedVector2Array()

	# Number of points used to approximate each rounded end.
	const ARC_SEGMENTS := 16

	# --------------------------------------------------------
	# Outer rounded end
	# --------------------------------------------------------

	for i in range(ARC_SEGMENTS + 1):
		var angle := lerpf(
			-PI * 0.5,
			PI * 0.5,
			float(i) / float(ARC_SEGMENTS)
		)

		var offset := (
			direction * cos(angle)
			+ perpendicular * sin(angle)
		)

		capsule.append(
			finish + offset * half_width
		)

	# --------------------------------------------------------
	# Inner rounded end
	# --------------------------------------------------------

	for i in range(ARC_SEGMENTS + 1):
		var angle := lerpf(
			PI * 0.5,
			PI * 1.5,
			float(i) / float(ARC_SEGMENTS)
		)

		var offset := (
			direction * cos(angle)
			+ perpendicular * sin(angle)
		)

		capsule.append(
			start + offset * half_width
		)

	# One polygon = one alpha blend.
	draw_colored_polygon(
		capsule,
		color
	)


# ============================================================
# PRESETS
# ============================================================

func _apply_preset() -> void:
	match preset:

		Preset.DEFAULT:
			dash_colors = _get_preset_colors()

			background_color = Color(
				1.0, 1.0, 1.0, 0.0
			)

		Preset.GOOGLE:
			dash_colors = _get_preset_colors()

			background_color = Color(
				1.0, 1.0, 1.0, 0.0
			)

		Preset.APPLE:
			dash_colors = _get_preset_colors()

			background_color = Color(
				0.56, 0.56, 0.58, 0.0
			)

		Preset.MICROSOFT:
			dash_colors = _get_preset_colors()

			background_color = Color(
				0.0, 0.47, 0.83, 0.0
			)

		Preset.CUSTOM:
			pass

	queue_redraw()
