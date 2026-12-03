class_name ShopScreen
extends VBoxContainer
## Shop tab: item tiles (price buttons) and the daily special offer.


func _init() -> void:
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var d := MenuData.get_data()
	add_child(UiWidgets.title("فروشگاه"))
	add_child(_items(d.get("shop", [])))
	add_child(_offer(d.get("offer", {})))


func _items(list: Array) -> Control:
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	for raw in list:
		var item: Dictionary = raw
		var gem := str(item.get("currency", "gem")) == "gem"
		var b := UiWidgets.button(UiWidgets.price_text(item), "gold", "gem" if gem else "", 14)
		g.add_child(UiWidgets.tile(str(item.get("icon", "")), str(item.get("title", "")), b))
	return g


func _offer(item: Dictionary) -> Control:
	var p := UiWidgets.panel(UiTheme.card())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UiWidgets.label(str(item.get("title", "")), 18))
	v.add_child(UiWidgets.icon(str(item.get("icon", "chest")), 100))
	var b := UiWidgets.button("بخر: " + UiWidgets.price_text(item), "green", "", 20)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	return p
