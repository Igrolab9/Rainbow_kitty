class_name Cat_Inventory
extends RefCounted

signal butterflies_count_changed(new_count: int)
signal coin_count_changed(new_count: int)

var _butterflies_quantity: int = 0
var _coin_quantity: int = 0

# Путь к файлу сохранения в пользовательской директории
const SAVE_PATH: String = "user://save_data.json"

func _init() -> void:
	load_data()

func add_butterflies() -> void:
	_butterflies_quantity += 1
	butterflies_count_changed.emit(_butterflies_quantity)
	save_data()

func _add_coin() -> void:
	_coin_quantity += 1
	coin_count_changed.emit(_coin_quantity)
	save_data()

func get_quantity() -> int:
	return _butterflies_quantity

func get_coin_quantity() -> int:
	return _coin_quantity

func save_data() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data = {
			"butterflies": _butterflies_quantity,
			"coins": _coin_quantity
		}
		file.store_string(JSON.stringify(data))
		file.close()

func load_data() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var json = JSON.parse_string(json_text)
			if json is Dictionary:
				_butterflies_quantity = json.get("butterflies", 0)
				_coin_quantity = json.get("coins", 0)
			file.close()
