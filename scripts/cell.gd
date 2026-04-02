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

var _normal_color: Color = Color(0.85, 0.88, 0.92) # 浅灰蓝色（未翻开）
var _revealed_color: Color = Color(0.98, 0.99, 1.0) # 极浅的蓝白色（已翻开）
var _mine_color: Color = Color(0.95, 0.5, 0.5) # 柔和的浅红色（地雷）

func _ready() -> void:
	set_anchors_and_offsets_preset(0)
	size_flags_horizontal = 0
	size_flags_vertical = 0
	pressed.connect(_on_pressed)
	gui_input.connect(_on_gui_input)
	_update_appearance()

func _on_pressed() -> void:
	if state == CellState.HIDDEN:
		reveal()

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
		Color(0.1, 0.3, 0.8), # 1: 深蓝色 (Deep Blue)
		Color(0.1, 0.5, 0.2), # 2: 深绿色 (Deep Green)
		Color(0.8, 0.2, 0.2), # 3: 鲜红色 (Vivid Red)
		Color(0.4, 0.1, 0.6), # 4: 深紫色 (Deep Purple)
		Color(0.8, 0.3, 0.0), # 5: 深橙色 (Deep Orange)
		Color(0.0, 0.5, 0.5), # 6: 深青色 (Deep Cyan)
		Color(0.1, 0.1, 0.1), # 7: 近黑色 (Near Black)
		Color(0.3, 0.3, 0.3)  # 8: 深灰色 (Dark Gray)
	]
	if count >= 1 and count <= 8:
		add_theme_color_override("font_disabled_color", colors[count - 1])
