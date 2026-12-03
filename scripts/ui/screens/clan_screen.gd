class_name ClanScreen
extends VBoxContainer
## Clan tab: clan header, chat / invite buttons, member rows.


func _init() -> void:
	add_theme_constant_override("separation", 12)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var clan: Dictionary = MenuData.get_data().get("clan", {})
	add_child(UiWidgets.title("کلن"))
	add_child(_header(clan))
	add_child(_buttons())
	for raw in clan.get("list", []):
		var item: Dictionary = raw
		add_child(UiWidgets.row(int(item.get("rank", 0)), str(item.get("name", "")), int(item.get("trophies", 0))))


func _header(clan: Dictionary) -> Control:
	var p := UiWidgets.panel(UiTheme.card())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	p.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UiWidgets.label(str(clan.get("name", "")), 22, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_RIGHT))
	v.add_child(UiWidgets.label(str(clan.get("members", "")), 14, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_RIGHT))
	v.add_child(UiWidgets.label("جام‌ها: " + UiTheme.fa(int(clan.get("trophies", 0))), 14, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_RIGHT))
	h.add_child(v)
	h.add_child(UiWidgets.icon("clan", 90))
	return p


func _buttons() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var chat := UiWidgets.button("چت", "green", "", 22)
	var invite := UiWidgets.button("دعوت", "gold", "", 22)
	for b in [chat, invite]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	return h
