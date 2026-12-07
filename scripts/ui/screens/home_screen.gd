class_name HomeScreen
extends VBoxContainer
## Home tab: empty for now (the season card with the Play button, the level path and the chest slots were removed).
## The `play_pressed` signal is kept because MainMenu connects to it; nothing emits it until a Play button is added again.

signal play_pressed


func _init() -> void:
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
