extends CanvasLayer
class_name MainMenu

const LEVEL_01_PATH: String = "res://Scenes/level_01.tscn"
const AUTHORS_PATH: String = "res://Scenes/authors_scene.tscn"
const SAVE_PATH: String = "user://save_data.json"

@onready var start_game_button: Button = $Start_button
@onready var authors_button: Button = $Authors_button

# Раскомментируйте эти строки, когда добавите Label в сцену (см. Шаг 3)
@onready var butterflies_label: Label = $ButterfliesLabel
@onready var coins_label: Label = $CoinsLabel

func _ready() -> void:
	start_game_button.pressed.connect(_on_start_game_pressed)
	authors_button.pressed.connect(_on_authors_pressed)
	
	# Загружаем и отображаем статистику при открытии меню
	_update_menu_stats()

func _update_menu_stats() -> void:
	var butterflies: int = 0
	var coins: int = 0
	
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var json = JSON.parse_string(json_text)
			if json is Dictionary:
				butterflies = json.get("butterflies", 0)
				coins = json.get("coins", 0)
			file.close()
			
	# Вывод в консоль для проверки (работает сразу)
	print("Главное меню: 🦋 Бабочек: ", butterflies, " | 🪙 Монет: ", coins)
	
	# Если вы добавили Label в сцену, раскомментируйте строки ниже для отображения на экране:
	if butterflies_label:
		butterflies_label.text = "🦋 Бабочки: %d" % butterflies
	if coins_label:
		coins_label.text = "🪙 Монеты: %d" % coins

func _on_start_game_pressed() -> void:
	_change_scene(LEVEL_01_PATH)
	
func _on_authors_pressed() -> void:
	_change_scene(AUTHORS_PATH)

func _change_scene(scene_path: String) -> void:
	# Проверяем сцену через ResourceLoader.
	# Это корректно работает и в редакторе, и в экспортированной игре.
	if not ResourceLoader.exists(scene_path):
		push_error("MainMenu: ресурс сцены не найден — %s" % scene_path)
		return
	
	# Безопасная отложенная смена сцены
	get_tree().call_deferred("change_scene_to_file", scene_path)
