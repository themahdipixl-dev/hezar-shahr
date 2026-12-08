class_name HomeScreen
extends VBoxContainer
## Home tab: the city diorama in the middle (`HomeDiorama`, city from `season.city` in `data/menu_demo.json`), lifted up by `LIFT`.
## The `play_pressed` signal is kept because MainMenu connects to it; nothing emits it until a Play button is added again.
## LIFT is tuned together with MainMenu.PLAY_LIFT: raising the Play button by d shrinks this screen by d, which moves the
## centred diorama up by d/2, so LIFT is lowered by d/2 to keep the diorama where it was.

@warning_ignore("unused_signal")
signal play_pressed

const DEFAULT_CITY := "tehran"
const LIFT := 24.0    ## how far the diorama sits above the exact middle (design units); bigger = higher


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var season: Dictionary = MenuData.get_data().get("season", {})
	add_child(HomeDiorama.new(str(season.get("city", DEFAULT_CITY))))
	add_child(_make_lift_spacer())


## Empty space under the diorama; centring the pair moves the diorama up by half of it.
func _make_lift_spacer() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, LIFT * 2.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
