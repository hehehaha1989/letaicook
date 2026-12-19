class_name SettingsModal
extends CenterContainer

## Reusable FPS Settings Overlay (Lobby Top Bar & In-Game Pause Menu):
## Mouse Sensitivity, Camera FOV, Master Volume, Floating Damage Numbers, Fullscreen toggle.

signal closed

var _sens_slider: HSlider = null
var _sens_val: Label = null
var _fov_slider: HSlider = null
var _fov_val: Label = null
var _vol_slider: HSlider = null
var _vol_val: Label = null
var _dmg_chk: CheckButton = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(480, 360)
	pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CYAN, Color(0.055, 0.08, 0.13, 0.98), 5, 22, 18))
	add_child(pc)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	pc.add_child(vb)

	var title := Label.new()
	title.text = "SETTINGS // 操作与画面设置"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	vb.add_child(title)

	# Sensitivity
	var s1 := _make_slider_row("鼠标灵敏度", 0.3, 2.5, 0.05)
	_sens_slider = s1["slider"]
	_sens_val = s1["val"]
	_sens_slider.value_changed.connect(func(_v): _save_from_ui())
	vb.add_child(s1["row"])

	# FOV
	var s2 := _make_slider_row("第一人称视野 FOV", 70.0, 105.0, 1.0)
	_fov_slider = s2["slider"]
	_fov_val = s2["val"]
	_fov_slider.value_changed.connect(func(_v): _save_from_ui())
	vb.add_child(s2["row"])

	# Volume
	var s3 := _make_slider_row("主音量", 0.0, 1.0, 0.05)
	_vol_slider = s3["slider"]
	_vol_val = s3["val"]
	_vol_slider.value_changed.connect(func(_v): _save_from_ui())
	vb.add_child(s3["row"])

	_dmg_chk = CheckButton.new()
	_dmg_chk.text = "显示 3D 命中伤害数字"
	_dmg_chk.add_theme_font_size_override("font_size", 14)
	_dmg_chk.toggled.connect(func(_b): _save_from_ui())
	vb.add_child(_dmg_chk)

	var fs_btn := Button.new()
	fs_btn.text = "切换全屏 / 窗口模式 [F11]"
	UIStyle.style_button(fs_btn, UIStyle.ACCENT_AMBER, 14)
	fs_btn.pressed.connect(func():
		var c := get_node_or_null("/root/AssetCache")
		if c != null and c.has_method("toggle_fullscreen"):
			c.toggle_fullscreen()
	)
	vb.add_child(fs_btn)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sp)

	var close_btn := Button.new()
	close_btn.text = "保存并返回"
	close_btn.custom_minimum_size = Vector2(0, 42)
	UIStyle.style_cta_button(close_btn, UIStyle.ACCENT_CYAN, 15)
	close_btn.pressed.connect(func(): visible = false; closed.emit())
	vb.add_child(close_btn)

	sync_from_save()

func _make_slider_row(label_text: String, min_v: float, max_v: float, step_v: float) -> Dictionary:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size = Vector2(150, 0)
	l.add_theme_font_size_override("font_size", 14)
	hb.add_child(l)
	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(sl)
	var vl := Label.new()
	vl.custom_minimum_size = Vector2(64, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vl.add_theme_font_size_override("font_size", 14)
	vl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	hb.add_child(vl)
	return {"row": hb, "slider": sl, "val": vl}

func sync_from_save() -> void:
	var sm := get_node_or_null("/root/SaveManager")
	var sens: float = float(sm.mouse_sensitivity) if sm != null else 1.0
	var fov: float = float(sm.camera_fov) if sm != null else 80.0
	var vol: float = float(sm.master_volume) if sm != null else 0.85
	var dmg: bool = bool(sm.show_damage_numbers) if sm != null else true
	_sens_slider.set_value_no_signal(sens)
	_fov_slider.set_value_no_signal(fov)
	_vol_slider.set_value_no_signal(vol)
	_dmg_chk.set_pressed_no_signal(dmg)
	_update_labels()

func _update_labels() -> void:
	_sens_val.text = "%.2f×" % _sens_slider.value
	_fov_val.text = "%d°" % int(round(_fov_slider.value))
	_vol_val.text = "%d%%" % int(round(_vol_slider.value * 100.0))

func _save_from_ui() -> void:
	_update_labels()
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("update_settings"):
		sm.update_settings(_sens_slider.value, _fov_slider.value, _vol_slider.value, _dmg_chk.button_pressed)
