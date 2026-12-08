class_name HomeScreen
extends VBoxContainer
## Home tab: the city diorama in the middle (`HomeDiorama`, city from `season.city` in `data/menu_demo.json`).
## The `play_pressed` signal is kept because MainMenu connects to it; nothing emits it until a Play button is added again.

@warning_ignore("unused_signal")
signal play_pressed

const DEFAULT_CITY := "tehran"


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var season: Dictionary = MenuData.get_data().get("season", {})
	add_child(HomeDiorama.new(str(season.get("city", DEFAULT_CITY))))
