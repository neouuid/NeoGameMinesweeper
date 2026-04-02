class_name Board
extends Control

signal game_won()
signal game_lost()

var cell_scene: PackedScene = preload("res://scenes/cell.tscn")

var grid_width: int = 10
var grid_height: int = 10
var mine_count: int = 10

var cells: Array[Cell] = []
var mines_placed: bool = false
var game_over: bool = false
var revealed_count: int = 0
var flagged_count: int = 0

var max_cell_size: float = 120.0
var min_cell_size: float = 20.0

func _ready() -> void:
	resized.connect(_on_resized)

func _on_resized() -> void:
	if cells.size() > 0:
		_update_layout()

func setup(width: int, height: int, mines: int) -> void:
	grid_width = width
	grid_height = height
	mine_count = mines
	_clear_board()
	_create_cells()
	mines_placed = false
	game_over = false
	revealed_count = 0
	flagged_count = 0
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_update_layout()

func _clear_board() -> void:
	for cell: Cell in cells:
		cell.queue_free()
	cells.clear()

func _create_cells() -> void:
	for y: int in range(grid_height):
		for x: int in range(grid_width):
			var cell: Cell = cell_scene.instantiate() as Cell
			cell.grid_x = x
			cell.grid_y = y
			cell.revealed.connect(_on_cell_revealed)
			cell.flagged.connect(_on_cell_flagged)
			add_child(cell)
			cells.append(cell)

func _calculate_cell_size() -> float:
	var available_width: float = size.x - 40.0
	var available_height: float = size.y - 40.0

	var cell_size_by_width: float = available_width / float(grid_width)
	var cell_size_by_height: float = available_height / float(grid_height)

	var cell_size: float = min(cell_size_by_width, cell_size_by_height)
	# Removed clamp to ensure it always fits perfectly
	# cell_size = clamp(cell_size, min_cell_size, max_cell_size)

	return cell_size

func _update_layout() -> void:
	var cell_size: float = _calculate_cell_size()
	var total_width: float = cell_size * float(grid_width)
	var total_height: float = cell_size * float(grid_height)
	var offset_x: float = (size.x - total_width) / 2.0
	var offset_y: float = (size.y - total_height) / 2.0

	for cell: Cell in cells:
		cell.custom_minimum_size = Vector2(cell_size, cell_size)
		cell.set_anchors_and_offsets_preset(0)
		cell.size = Vector2(cell_size, cell_size)
		cell.position = Vector2(
			offset_x + float(cell.grid_x) * cell_size,
			offset_y + float(cell.grid_y) * cell_size
		)

func _place_mines(first_click_x: int, first_click_y: int) -> void:
	var available_cells: Array[Cell] = []
	for cell: Cell in cells:
		if abs(cell.grid_x - first_click_x) > 1 or abs(cell.grid_y - first_click_y) > 1:
			available_cells.append(cell)

	available_cells.shuffle()
	for i: int in range(min(mine_count, available_cells.size())):
		available_cells[i].set_mine(true)

	_calculate_adjacent_mines()
	mines_placed = true

func _calculate_adjacent_mines() -> void:
	for cell: Cell in cells:
		if cell.is_mine:
			continue
		var count: int = 0
		for neighbor: Cell in _get_neighbors(cell):
			if neighbor.is_mine:
				count += 1
		cell.set_adjacent_mines(count)

func _get_neighbors(cell: Cell) -> Array[Cell]:
	var neighbors: Array[Cell] = []
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var nx: int = cell.grid_x + dx
			var ny: int = cell.grid_y + dy
			if nx >= 0 and nx < grid_width and ny >= 0 and ny < grid_height:
				neighbors.append(_get_cell(nx, ny))
	return neighbors

func _get_cell(x: int, y: int) -> Cell:
	return cells[y * grid_width + x]

func _on_cell_revealed(cell: Cell) -> void:
	if game_over:
		return

	if not mines_placed:
		_place_mines(cell.grid_x, cell.grid_y)

	if cell.is_mine:
		_game_over_lost()
		return

	revealed_count += 1

	if cell.adjacent_mines == 0:
		_reveal_neighbors(cell)

	_check_win()

func _reveal_neighbors(cell: Cell) -> void:
	for neighbor: Cell in _get_neighbors(cell):
		if neighbor.state == Cell.CellState.HIDDEN:
			neighbor.reveal()

func _on_cell_flagged(is_flagged: bool) -> void:
	if is_flagged:
		flagged_count += 1
	else:
		flagged_count -= 1

func _check_win() -> void:
	var total_cells: int = grid_width * grid_height
	if revealed_count == total_cells - mine_count:
		_game_over_won()

func _game_over_lost() -> void:
	game_over = true
	_show_all_mines()
	game_lost.emit()

func _game_over_won() -> void:
	game_over = true
	game_won.emit()

func _show_all_mines() -> void:
	for cell: Cell in cells:
		if cell.is_mine:
			cell.show_mine()

func get_remaining_mines() -> int:
	return mine_count - flagged_count
