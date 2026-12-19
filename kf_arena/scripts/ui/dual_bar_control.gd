class_name DualBarControl
extends Control

## Single-row Dual-Color Overlaid Stat Bar!
## Visually fuses Base/Off-Perk & Active-Perk/Modded values onto ONE horizontal bar:
## - Protruding bright GOLD/MINT segment = Class / Gunsmith Bonus!
## - Translucent CRIMSON notch = Off-Perk Penalty!
## Supports inverted metrics (e.g. reload time where lower = faster/better).

var base_val: float = 0.0
var eff_val: float = 0.0
var max_val: float = 100.0
var higher_is_better: bool = true

var base_color: Color = Color(0.36, 0.54, 0.72)
var bonus_color: Color = UIStyle.ACCENT_GOLD
var penalty_color: Color = UIStyle.ACCENT_CRIMSON
var bg_color: Color = Color(0.035, 0.052, 0.082, 0.95)
var border_color: Color = Color(0.20, 0.27, 0.38, 0.75)

func _ready() -> void:
	custom_minimum_size = Vector2(120, 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_values(p_base: float, p_eff: float, p_max: float, p_higher_is_better: bool = true) -> void:
	base_val = p_base
	eff_val = p_eff
	max_val = maxf(0.001, p_max)
	higher_is_better = p_higher_is_better
	queue_redraw()

func _to_ratio(v: float) -> float:
	if higher_is_better:
		return clampf(v / max_val, 0.0, 1.0)
	# For inverted stats (e.g., reload time): faster (lower seconds) -> longer fill bar!
	return clampf(1.0 - (v / max_val), 0.06, 1.0)

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, bg_color, true)
	draw_rect(r, border_color, false, 1.0)

	var inner_x := 2.0
	var inner_y := 2.0
	var inner_w := maxf(2.0, size.x - 4.0)
	var inner_h := maxf(2.0, size.y - 4.0)

	var b_ratio := _to_ratio(base_val)
	var e_ratio := _to_ratio(eff_val)
	var diff := e_ratio - b_ratio

	if diff > 0.006:
		# Base segment + PROTRUDING BONUS segment in bright bonus_color!
		var bw := inner_w * b_ratio
		var ew := inner_w * e_ratio
		draw_rect(Rect2(inner_x, inner_y, bw, inner_h), base_color, true)
		draw_rect(Rect2(inner_x + bw, inner_y, ew - bw, inner_h), bonus_color, true)
		# Crisp highlight divider at base boundary
		draw_line(
			Vector2(inner_x + bw, inner_y - 1.0),
			Vector2(inner_x + bw, inner_y + inner_h + 1.0),
			Color(1.0, 1.0, 1.0, 0.90),
			1.5
		)
	elif diff < -0.006:
		# Reduced active value + CRIMSON lost-potential notch!
		var ew := inner_w * e_ratio
		var bw := inner_w * b_ratio
		draw_rect(Rect2(inner_x, inner_y, ew, inner_h), base_color, true)
		draw_rect(Rect2(inner_x + ew, inner_y, bw - ew, inner_h), penalty_color * Color(1.0, 1.0, 1.0, 0.48), true)
		draw_rect(Rect2(inner_x + ew, inner_y, bw - ew, inner_h), penalty_color, false, 1.2)
		draw_line(
			Vector2(inner_x + ew, inner_y - 1.0),
			Vector2(inner_x + ew, inner_y + inner_h + 1.0),
			penalty_color.lightened(0.25),
			1.5
		)
	else:
		# Equal (neutral)
		draw_rect(Rect2(inner_x, inner_y, inner_w * e_ratio, inner_h), base_color, true)
