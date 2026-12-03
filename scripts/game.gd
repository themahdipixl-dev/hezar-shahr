extends Node2D
## Hezar Shahr - game orchestration (Zuma-style marble shooter).
## Owns the state machine (menu/play/win/lose), input and level flow, and wires
## the other scripts together:
##   Board (rules/state), Track (path), BoardRenderer (drawing),
##   FieldBackground (background image), Hud (UI controls),
##   MainMenu (full-screen menu with tabs, see scripts/ui/README.md).
## The play area is a fixed 720x1280 "safe zone" centered on screen; the field
## image is drawn "cover" style behind it (see field_background.gd).

const VIEW := FieldBackground.VIEW

enum State { MENU, PLAY, WIN, LOSE }

var state: State = State.MENU
var levels: Array = []
var level_idx := 0
var level: Dictionary = {}

var track := Track.new()
var hud := Hud.new()
var menu := MainMenu.new()
var board: Board
var renderer: BoardRenderer
var field: FieldBackground


func _ready() -> void:
	randomize()
	# Camera keeps the 720x1280 play area centered; extra screen space shows scenery.
	var cam := Camera2D.new()
	cam.position = VIEW * 0.5
	add_child(cam)
	field = FieldBackground.new()
	add_child(field)

	levels = LevelData.tehran()
	var cards := Cards.list()
	level = levels[0]
	board = Board.new(track, cards)
	renderer = BoardRenderer.new(board, track)
	field.set_field(level.get("field", FieldBackground.DEFAULT_PATH))
	track.build(LevelData.path_for(level), level.sub)
	hud.build(self, cards, _activate_ability, _select_card, _on_overlay_button, _open_menu)
	_select_card(0)
	get_viewport().size_changed.connect(_on_resize)
	_on_resize()
	menu.build(self)
	menu.play_pressed.connect(_on_menu_play)
	_open_menu()


# ---------------------------------------------------------------- screen

func _visible_rect() -> Rect2:
	var vp := get_viewport_rect().size
	return Rect2(VIEW * 0.5 - vp * 0.5, vp)


func _to_world(p: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * p


func _on_resize() -> void:
	hud.layer.offset = (get_viewport_rect().size - VIEW) * 0.5
	field.queue_redraw()


# ---------------------------------------------------------------- level flow

## Also the "menu" button of the win/lose overlay.
func _open_menu() -> void:
	state = State.MENU
	menu.open("home")


func _on_menu_play() -> void:
	menu.close()
	board.score = 0
	start_level(0)


func start_level(i: int) -> void:
	level_idx = i
	level = levels[i]
	field.set_field(level.get("field", FieldBackground.DEFAULT_PATH))
	track.build(LevelData.path_for(level), level.sub)
	board.start(level)
	state = State.PLAY
	hud.hide_overlay()


func _check_end() -> void:
	if board.reached_hole():
		state = State.LOSE
		hud.show_overlay("باختی!", "زنجیر به مرکز رسید", "دوباره")
	elif board.is_cleared():
		state = State.WIN
		if level_idx + 1 < levels.size():
			hud.show_overlay("آفرین!", "امتیاز: %d" % board.score, "مرحله‌ی بعد")
		else:
			hud.show_overlay("فصل تهران تمام شد!", "امتیاز: %d" % board.score, "از اول")


# ---------------------------------------------------------------- loop

func _process(dt: float) -> void:
	if state == State.PLAY:
		board.update_chain(dt)
		board.update_shot(dt, _visible_rect().grow(60.0))
		_check_end()
	board.animate(dt)
	queue_redraw()
	_refresh_ui()


func _unhandled_input(event: InputEvent) -> void:
	if state != State.PLAY:
		return
	if event is InputEventMouseMotion:
		board.aim_target = _to_world(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var wp := _to_world(event.position)
		board.aim_target = wp
		if wp.distance_to(Board.SHOOTER_POS) < 50.0:
			board.swap_balls()
		else:
			board.shoot(wp)


func _draw() -> void:
	renderer.draw(self, level, state == State.PLAY, field.has_image())


# ---------------------------------------------------------------- UI glue

func _activate_ability() -> void:
	if state == State.PLAY:
		board.activate_ability()


func _select_card(i: int) -> void:
	board.select_card(i)
	hud.mark_selected(board.cards, i)


func _refresh_ui() -> void:
	var card: Dictionary = board.cards[board.card_idx]
	var ch: float = board.charges[board.card_idx]
	var is_ready := ch >= Board.CHARGE_NEEDED and state == State.PLAY
	hud.refresh(
		"%s — مرحله %d/%d" % [level.name, level_idx + 1, levels.size()],
		board.score, board.balls_left(), card, ch, board.armed != "", is_ready)


func _on_overlay_button() -> void:
	match state:
		State.MENU:
			board.score = 0
			start_level(0)
		State.LOSE:
			start_level(level_idx)
		State.WIN:
			if level_idx + 1 < levels.size():
				start_level(level_idx + 1)
			else:
				board.score = 0
				start_level(0)
