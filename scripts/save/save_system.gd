## Система сохранений
## Предусмотрена в архитектуре для будущей реализации
## Использует JSON для сохранения данных игры
class_name SaveSystem
extends Node

const SAVE_FILE_PATH = "user://save_game.dat"

## Сохраняет игру
func save_game(data: Dictionary) -> bool:
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Не удалось открыть файл для сохранения!")
		return false
	
	var json_string = JSON.stringify(data)
	file.store_string(json_string)
	file.close()
	
	print("Игра сохранена!")
	return true

## Загружает игру
func load_game() -> Dictionary:
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if file == null:
		print("Файл сохранения не найден!")
		return {}
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		push_error("Ошибка парсинга JSON сохранения!")
		return {}
	
	return json.data

## Проверяет, существует ли сохранение
func save_exists() -> bool:
	return FileAccess.file_exists(SAVE_FILE_PATH)

## Удаляет сохранение
func delete_save() -> bool:
	if not save_exists():
		return false
	
	var dir = DirAccess.open("user://")
	if dir == null:
		return false
	
	return dir.remove(SAVE_FILE_PATH) == OK

## Структура данных для сохранения (пример)
## Можно расширять по мере добавления новых систем
static func create_save_data(
	player_party: Array[Character],
	current_location: String = "",
	story_progress: int = 0
) -> Dictionary:
	var party_data = []
	for character in player_party:
		party_data.append({
			"name": character.character_name,
			"current_hp": character.current_hp,
			"max_hp": character.max_hp,
			"level": 1,  # Можно добавить позже
			# Можно добавить больше данных о персонаже
		})
	
	return {
		"version": "1.0",
		"party": party_data,
		"location": current_location,
		"story_progress": story_progress,
		"timestamp": Time.get_unix_time_from_system()
	}
