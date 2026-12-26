extends Node2D
class_name CoinSpawner

# --- НАСТРОЙКИ (МОЖНО МЕНЯТЬ В ИНСПЕКТОРЕ) ---
@export var coin_scene: PackedScene
@export var cat_player: CharacterBody2D

# Сколько бабочек нужно собрать для награды (по задумке 20)
@export var BUTTERFLIES_THRESHOLD: int = 20 

# Сколько монеток падает за один раз (по задумке 5)
@export var coin_count_per_spawn: int = 5 

# --- ВНУТРЕННИЕ ПЕРЕМЕННЫЕ ---
var _last_spawned_at: int = 0 # Счетчик, на каком количестве бабочек мы последний раз выдавали награду

func _ready() -> void:
	# Проверка на ошибки назначения в редакторе
	if coin_scene == null:
		push_error("CoinSpawner: не назначена сцена монетки (coin_scene)")
		return
	
	if cat_player == null:
		push_error("CoinSpawner: не назначен игрок (cat_player)")
		return
	
	# Защита от дурака: если в инспекторе стоит 0 или меньше, ставим дефолтные значения
	if BUTTERFLIES_THRESHOLD <= 0:
		BUTTERFLIES_THRESHOLD = 20
	if coin_count_per_spawn <= 0:
		coin_count_per_spawn = 5

	# Подключаемся к сигналу инвентаря
	var inventory: Cat_Inventory = cat_player.get_inventory()
	if inventory:
		inventory.butterflies_count_changed.connect(_on_butterflies_count_changed)
	else:
		push_error("CoinSpawner: у игрока нет инвентаря!")

func _on_butterflies_count_changed(new_count: int) -> void:
	# Логика: если текущее количество бабочек достигло следующего порога
	# Например: было 0, порог 20. new_count=20. 20 >= 0 + 20 -> True.
	# Следующий раз: было 20, порог 20. new_count=40. 40 >= 20 + 20 -> True.
	
	if new_count >= _last_spawned_at + BUTTERFLIES_THRESHOLD:
		# Обновляем порог для следующей награды
		_last_spawned_at += BUTTERFLIES_THRESHOLD
		
		# Вызываем спавн монет (через call_deferred для безопасности физики)
		call_deferred("_spawn_coins")

func _spawn_coins() -> void:
	# Цикл создает столько монет, сколько указано в coin_count_per_spawn
	for i in coin_count_per_spawn:
		var coin: Node2D = coin_scene.instantiate()
		
		# Немного разбрасываем монетки, чтобы они не падали в одну точку
		# random_offset — случайное число от -20 до 20 пикселей
		var random_offset = Vector2(randf_range(-20, 20), randf_range(-20, 20))
		
		coin.global_position = global_position + random_offset
		get_parent().add_child(coin)
