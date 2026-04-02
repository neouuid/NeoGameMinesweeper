extends Control

enum Difficulty { EASY, MEDIUM, HARD, CUSTOM }

var current_difficulty: Difficulty = Difficulty.EASY
var custom_width: int = 10
var custom_height: int = 10
var custom_mines: int = 10

var timer: float = 0.0
var is_playing: bool = false

@onready var menu_screen: Control = $MenuScreen
@onready var game_screen: Control = $GameScreen
@onready var board: Board = $GameScreen/Board
@onready var mine_label: Label = $GameScreen/TopBar/MineLabel
@onready var timer_label: Label = $GameScreen/TopBar/TimerLabel
@onready var new_game_button: Button = $GameScreen/TopBar/NewGameButton
@onready var back_button: Button = $GameScreen/TopBar/BackButton
@onready var easy_button: Button = $MenuScreen/VBoxContainer/EasyButton
@onready var medium_button: Button = $MenuScreen/VBoxContainer/MediumButton
@onready var hard_button: Button = $MenuScreen/VBoxContainer/HardButton
@onready var width_spinbox: SpinBox = $MenuScreen/VBoxContainer/CustomSettings/WidthHBox/WidthSpinBox
@onready var height_spinbox: SpinBox = $MenuScreen/VBoxContainer/CustomSettings/HeightHBox/HeightSpinBox
@onready var mines_spinbox: SpinBox = $MenuScreen/VBoxContainer/CustomSettings/MinesHBox/MinesSpinBox
@onready var density_label: Label = $MenuScreen/VBoxContainer/CustomSettings/DensityLabel
@onready var start_custom_button: Button = $MenuScreen/VBoxContainer/StartCustomButton
@onready var game_over_dialog: AcceptDialog = $GameOverDialog
@onready var game_over_label: Label = $GameOverDialog/GameOverLabel

func _ready() -> void:
	_show_menu()
	_connect_signals()
	_update_density()

func _connect_signals() -> void:
	easy_button.pressed.connect(_on_easy_pressed)
	medium_button.pressed.connect(_on_medium_pressed)
	hard_button.pressed.connect(_on_hard_pressed)
	width_spinbox.value_changed.connect(_on_custom_value_changed)
	height_spinbox.value_changed.connect(_on_custom_value_changed)
	mines_spinbox.value_changed.connect(_on_custom_value_changed)
	start_custom_button.pressed.connect(_on_start_custom_pressed)
	new_game_button.pressed.connect(_on_new_game_pressed)
	back_button.pressed.connect(_on_back_pressed)
	board.game_won.connect(_on_game_won)
	board.game_lost.connect(_on_game_lost)

func _show_menu() -> void:
	menu_screen.visible = true
	game_screen.visible = false
	is_playing = false

func _start_game(width: int, height: int, mines: int) -> void:
	menu_screen.visible = false
	game_screen.visible = true
	timer = 0.0
	is_playing = true
	_update_timer_label()
	board.setup(width, height, mines)
	_update_mine_label()

func _on_easy_pressed() -> void:
	current_difficulty = Difficulty.EASY
	_start_game(9, 9, 10)

func _on_medium_pressed() -> void:
	current_difficulty = Difficulty.MEDIUM
	_start_game(16, 16, 40)

func _on_hard_pressed() -> void:
	current_difficulty = Difficulty.HARD
	_start_game(30, 16, 99)

func _on_custom_value_changed(_value: float) -> void:
	_update_max_mines()
	_update_density()

func _update_max_mines() -> void:
	var max_mines: int = int(width_spinbox.value * height_spinbox.value) - 9
	mines_spinbox.max_value = max_mines
	if mines_spinbox.value > max_mines:
		mines_spinbox.value = max_mines

func _update_density() -> void:
	var total: int = int(width_spinbox.value * height_spinbox.value)
	var mines: int = int(mines_spinbox.value)
	var density: float = float(mines) / float(total) * 100.0
	density_label.text = "地雷密度：%.1f%%" % density

func _on_start_custom_pressed() -> void:
	custom_width = int(width_spinbox.value)
	custom_height = int(height_spinbox.value)
	custom_mines = int(mines_spinbox.value)
	current_difficulty = Difficulty.CUSTOM
	_start_game(custom_width, custom_height, custom_mines)

func _on_new_game_pressed() -> void:
	match current_difficulty:
		Difficulty.EASY:
			_start_game(9, 9, 10)
		Difficulty.MEDIUM:
			_start_game(16, 16, 40)
		Difficulty.HARD:
			_start_game(30, 16, 99)
		Difficulty.CUSTOM:
			_start_game(custom_width, custom_height, custom_mines)

func _on_back_pressed() -> void:
	_show_menu()

func _on_game_won() -> void:
	is_playing = false
	game_over_label.text = "恭喜你赢了！\n用时：" + str(int(timer)) + " 秒"
	game_over_dialog.popup_centered()

func _on_game_lost() -> void:
	is_playing = false
	game_over_label.text = "游戏结束！\n你踩到地雷了。"
	game_over_dialog.popup_centered()

func _update_mine_label() -> void:
	mine_label.text = "💣 " + str(board.get_remaining_mines())

func _update_timer_label() -> void:
	timer_label.text = "⏱ " + str(int(timer))

func _process(delta: float) -> void:
	if is_playing:
		timer += delta
		_update_timer_label()
		_update_mine_label()
