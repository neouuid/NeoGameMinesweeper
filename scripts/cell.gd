class_name Cell
extends Button

signal flagged(is_flagged: bool)
signal revealed(cell: Cell)

enum CellState { HIDDEN, REVEALED, FLAGGED }

@export var grid_x: int = 0
@export var grid_y: int = 0
@export var is_mine: bool = false
@export var adjacent_mines: int = 0

var state: CellState = CellState.HIDDEN

var _normal_color: Color = Color(0.7, 0.7, 0.7)
var _revealed_color: Color = Color(0.9, 0.9, 0.9)
var _mine_color: Color = Color(1, 0.3, 0.3)

var cell_size: float = 32.0

func _ready() -> void:
	pressed.connect(_on_pressed)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	gui_input.connect(_on_gui_input)
	_update_appearance()

func set_cell_size(size: float) -> void:
	cell_size = size
	custom_minimum_size = Vector2(cell_size, cell_size)

func _on_pressed() -> void:
	if state == CellState.HIDDEN:
		reveal()

func _on_button_down() -> void:
	pass

func _on_button_up() -> void:
	pass

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_RIGHT and mouse_event.pressed:
			_toggle_flag()

func _toggle_flag() -> void:
	if state == CellState.HIDDEN:
		state = CellState.FLAGGED
		flagged.emit(true)
	elif state == CellState.FLAGGED:
		state = CellState.HIDDEN
		flagged.emit(false)
	_update_appearance()

func reveal() -> void:
	if state != CellState.HIDDEN:
		return
	state = CellState.REVEALED
	revealed.emit(self)
	_update_appearance()

func set_mine(value: bool) -> void:
	is_mine = value
	if is_inside_tree():
		_update_appearance()

func set_adjacent_mines(count: int) -> void:
	adjacent_mines = count
	if is_inside_tree():
		_update_appearance()

func show_mine() -> void:
	if is_mine:
		text = "💣"
		modulate = _mine_color

func _update_appearance() -> void:
	match state:
		CellState.HIDDEN:
			text = ""
			modulate = _normal_color
			disabled = false
		CellState.REVEALED:
			disabled = true
			modulate = _revealed_color
			if is_mine:
				text = "💣"
				modulate = _mine_color
			elif adjacent_mines > 0:
				text = str(adjacent_mines)
				_set_number_color(adjacent_mines)
			else:
				text = ""
		CellState.FLAGGED:
			text = "🚩"
			modulate = _normal_color
			disabled = false

func _set_number_color(count: int) -> void:
	var colors: Array[Color] = [
		Color(0, 0, 1),
		Color(0, 0.5, 0),
		Color(1, 0, 0),
		Color(0, 0, 0.5),
		Color(0.5, 0, 0),
		Color(0, 0.5, 0.5),
		Color(0, 0, 0),
		Color(0.5, 0.5, 0.5)
	]
	if count >= 1 and count <= 8:
		add_theme_color_override("font_color", colors[count - 1])
