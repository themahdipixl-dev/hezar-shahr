class_name CardProfilePages
extends RefCounted
## The three pages inside the card popup (CardProfile): ability, story, stats.
## Builders only: no popup logic, no rules. Texts come from the card (data/menu_demo.json) and its
## profile (data/card_profiles.json through CardProfiles). A missing key just leaves that part out.
## Also owns the shared right-aligned text label (`text_label`) and the muted colour the popup reuses.
## The boxes (facts, story chapters) run edge to edge in the page (the page box has no side padding);
## text and bars get TEXT_INSET on both sides through `_inset`.

## Page ids (CardProfile.TABS uses the same words).
const ABILITY := "ability"
const STORY := "story"
const STATS := "stats"
const GAP := 10
const FACT_GAP := 8
const FACT_COLUMNS := 2
const ABILITY_ICON_PX := 54.0
const LOCK_ICON_PX := 28.0
const HEAD_SIZE := 23
const TITLE_SIZE := 18
const BODY_SIZE := 14
const SMALL_SIZE := 13
const FACT_SIZE := 16
const NOTE_SIZE := 11
## Side margin of text, icons and bars that are not inside a box.
const TEXT_INSET := 12
const MUTED := Color("aab4e0")
const LOCKED_ALPHA := 0.6
const UNLOCK_EPS := 0.001
const PROGRESS_LABEL := "پیشرفت کارت: %s٪"
const LOCKED_HINT := "با رسیدن پیشرفت کارت به %s٪ باز می‌شود"


## One page as a column. `card` = entry of `cards` in data/menu_demo.json, `profile` = CardProfiles.get_profile(card id).
static func build(page_id: String, card: Dictionary, profile: Dictionary) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", GAP)
	match page_id:
		STORY:
			_fill_story(col, card, profile)
		STATS:
			_fill_stats(col, card, profile)
		_:
			_fill_ability(col, profile)
	return col


## Right-aligned wrapping label (Persian text).
static func text_label(content: String, size: int, color := UiTheme.CREAM, outlined := false) -> Label:
	var l := UiWidgets.label(content, size, color, HORIZONTAL_ALIGNMENT_RIGHT, outlined)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func _fill_ability(col: VBoxContainer, profile: Dictionary) -> void:
	var a: Dictionary = profile.get("ability", {})
	if a.is_empty():
		return
	col.add_child(_inset(_ability_head(a)))
	var facts: Array = a.get("facts", [])
	if not facts.is_empty():
		col.add_child(_facts_grid(facts))
	_add_note(col, profile)


static func _fill_story(col: VBoxContainer, card: Dictionary, profile: Dictionary) -> void:
	var progress := float(card.get("progress", 0.0))
	var chapters: Array = profile.get("chapters", [])
	for raw in chapters:
		col.add_child(_chapter(raw, progress))


static func _fill_stats(col: VBoxContainer, card: Dictionary, profile: Dictionary) -> void:
	var frac := float(card.get("progress", 0.0))
	col.add_child(_inset(text_label(PROGRESS_LABEL % UiTheme.fa(roundi(frac * 100.0)), SMALL_SIZE, MUTED)))
	col.add_child(_inset(UiWidgets.progress(frac)))
	var stats: Array = profile.get("stats", [])
	if not stats.is_empty():
		col.add_child(_facts_grid(stats))
	_add_note(col, profile)


## Wraps something that is not a box (text, icon row, bar) so it keeps TEXT_INSET on both sides.
static func _inset(c: Control) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", TEXT_INSET)
	m.add_theme_constant_override("margin_right", TEXT_INSET)
	m.add_child(c)
	return m


## Ability name and description on the left, its icon on the right.
static func _ability_head(a: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 2)
	v.add_child(text_label(str(a.get("name", "")), HEAD_SIZE, UiTheme.GOLD, true))
	v.add_child(text_label(str(a.get("desc", "")), BODY_SIZE))
	row.add_child(v)
	row.add_child(UiWidgets.icon(str(a.get("icon", "")), ABILITY_ICON_PX))
	return row


## Small label/value boxes, FACT_COLUMNS per row. Persian reads right to left: the first fact of a row sits on the right.
static func _facts_grid(facts: Array) -> Control:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", FACT_GAP)
	var i := 0
	while i < facts.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", FACT_GAP)
		for j in range(FACT_COLUMNS - 1, -1, -1):
			if i + j < facts.size():
				row.add_child(_fact(facts[i + j]))
			else:
				row.add_child(_spacer())
		rows.add_child(row)
		i += FACT_COLUMNS
	return rows


static func _fact(f: Dictionary) -> Control:
	var box := UiWidgets.panel(UiTheme.slot())
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(text_label(str(f.get("label", "")), SMALL_SIZE, MUTED))
	v.add_child(text_label(str(f.get("value", "")), FACT_SIZE, UiTheme.CREAM, true))
	box.add_child(v)
	return box


static func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


## One story chapter: its text if the card's progress reached `at`, else a dimmed box with a lock and the percent needed.
static func _chapter(ch: Dictionary, progress: float) -> Control:
	var box := UiWidgets.panel(UiTheme.slot())
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	var need := float(ch.get("at", 0.0))
	if progress + UNLOCK_EPS >= need:
		v.add_child(text_label(str(ch.get("title", "")), TITLE_SIZE, UiTheme.GOLD, true))
		v.add_child(text_label(str(ch.get("text", "")), BODY_SIZE))
		box.add_child(v)
		return box
	v.add_child(text_label(str(ch.get("title", "")), TITLE_SIZE, MUTED))
	v.add_child(text_label(LOCKED_HINT % UiTheme.fa(roundi(need * 100.0)), SMALL_SIZE, MUTED))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.add_child(v)
	row.add_child(UiWidgets.icon("lock", LOCK_ICON_PX))
	box.add_child(row)
	box.modulate = Color(1, 1, 1, LOCKED_ALPHA)
	return box


## The profile's `note` (e.g. "مقادیر نمونه") under a page, if it has one.
static func _add_note(col: VBoxContainer, profile: Dictionary) -> void:
	var note := str(profile.get("note", ""))
	if note != "":
		col.add_child(_inset(text_label(note, NOTE_SIZE, MUTED)))
