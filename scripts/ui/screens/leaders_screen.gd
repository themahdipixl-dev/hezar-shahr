class_name LeadersScreen
extends VBoxContainer
## Leaderboard tab: ranked rows, your own row in gold.


func _init() -> void:
	add_theme_constant_override("separation", 10)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(UiWidgets.title("رتبه‌بندی"))
	for raw in MenuData.get_data().get("leaders", []):
		var item: Dictionary = raw
		add_child(UiWidgets.row(int(item.get("rank", 0)), str(item.get("name", "")), int(item.get("trophies", 0)), bool(item.get("me", false))))
