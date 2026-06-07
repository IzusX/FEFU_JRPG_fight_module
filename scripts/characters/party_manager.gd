## Менеджер команды игрока
## Управляет доступными персонажами и текущей командой
extends Node

## Единственный экземпляр менеджера команды (Singleton)
static var instance: PartyManager

## Список ID персонажей, доступных игроку (открытые персонажи)
## Автоматически обновляется при добавлении новых персонажей в базу данных
var available_character_ids: Array[String] = []

## Текущая команда (массив Character ID)
## Максимум 4 персонажа в команде
var current_party_ids: Array[String] = []

## Максимальный размер команды
const MAX_PARTY_SIZE: int = 4

## Минимальный размер команды
const MIN_PARTY_SIZE: int = 3

signal party_changed
signal character_unlocked(character_id: String)

func _init():
	# Устанавливаем singleton (для autoload это не обязательно, но оставляем для безопасности)
	if instance == null:
		instance = self

func _ready():
	# Откладываем инициализацию на следующий кадр, чтобы убедиться, что все autoload загружены
	call_deferred("initialize_starting_party")

## Инициализирует стартовую команду
## Добавляет базовых персонажей в доступные и в команду
func initialize_starting_party():
	# Получаем базу данных персонажей
	var db = CharacterDatabase.instance
	if not db:
		push_error("CharacterDatabase не найден! Убедитесь, что он добавлен в автозагрузку.")
		return
	
	# Добавляем стартовых персонажей (примеры)
	var starting_characters = ["fighter_01", "support_01"]
	
	for char_id in starting_characters:
		# Проверяем, существует ли персонаж в базе
		var char_data = db.get_playable_character(char_id)
		if char_data:
			unlock_character(char_id)
			# Добавляем в команду, если есть место
			if current_party_ids.size() < MAX_PARTY_SIZE:
				current_party_ids.append(char_id)
	
	party_changed.emit()

## Разблокирует персонажа (делает его доступным для команды)
func unlock_character(character_id: String):
	if character_id in available_character_ids:
		return  # Уже разблокирован
	
	# Проверяем, существует ли персонаж в базе
	var db = CharacterDatabase.instance
	if not db:
		push_error("CharacterDatabase не найден!")
		return
	
	var char_data = db.get_playable_character(character_id)
	if not char_data:
		push_error("Персонаж с ID '%s' не найден в базе данных!" % character_id)
		return
	
	available_character_ids.append(character_id)
	character_unlocked.emit(character_id)

## Проверяет, разблокирован ли персонаж
func is_character_unlocked(character_id: String) -> bool:
	return character_id in available_character_ids

## Добавляет персонажа в команду
## Возвращает true, если успешно добавлен
func add_to_party(character_id: String) -> bool:
	if not is_character_unlocked(character_id):
		push_error("Персонаж '%s' не разблокирован!" % character_id)
		return false
	
	if character_id in current_party_ids:
		return false  # Уже в команде
	
	if current_party_ids.size() >= MAX_PARTY_SIZE:
		push_error("Команда уже полная! Максимум %d персонажей." % MAX_PARTY_SIZE)
		return false
	
	current_party_ids.append(character_id)
	party_changed.emit()
	return true

## Удаляет персонажа из команды
## Возвращает true, если успешно удалён
func remove_from_party(character_id: String) -> bool:
	if not character_id in current_party_ids:
		return false
	
	# Проверяем минимальный размер команды
	if current_party_ids.size() <= MIN_PARTY_SIZE:
		push_error("Нельзя удалить персонажа! Минимум %d персонажей в команде." % MIN_PARTY_SIZE)
		return false
	
	current_party_ids.erase(character_id)
	party_changed.emit()
	return true

## Заменяет персонажа в команде
## Возвращает true, если успешно заменён
func replace_in_party(old_character_id: String, new_character_id: String) -> bool:
	if not is_character_unlocked(new_character_id):
		push_error("Персонаж '%s' не разблокирован!" % new_character_id)
		return false
	
	if not old_character_id in current_party_ids:
		push_error("Персонаж '%s' не в команде!" % old_character_id)
		return false
	
	var index = current_party_ids.find(old_character_id)
	current_party_ids[index] = new_character_id
	party_changed.emit()
	return true

## Получает текущую команду как массив Character экземпляров
func get_current_party() -> Array[Character]:
	var db = CharacterDatabase.instance
	if not db:
		push_error("CharacterDatabase не найден!")
		return []
	
	var party: Array[Character] = []
	for char_id in current_party_ids:
		var character = db.create_playable_character_instance(char_id)
		if character:
			party.append(character)
	
	return party

## Получает список доступных персонажей как массив CharacterData
func get_available_characters_data() -> Array[CharacterData]:
	var db = CharacterDatabase.instance
	if not db:
		push_error("CharacterDatabase не найден!")
		return []
	
	var result: Array[CharacterData] = []
	for char_id in available_character_ids:
		var char_data = db.get_playable_character(char_id)
		if char_data:
			result.append(char_data)
	
	return result

## Обрабатывает победу в бою
## Проверяет, может ли побеждённый персонаж присоединиться к команде
func handle_battle_victory(defeated_character_id: String):
	var db = CharacterDatabase.instance
	if not db:
		return
	
	# Проверяем, является ли это играбельным персонажем
	var char_data = db.get_playable_character(defeated_character_id)
	if not char_data:
		return  # Это не играбельный персонаж
	
	# Проверяем шанс рекрутинга
	if randf() < char_data.recruitment_chance:
		unlock_character(defeated_character_id)
		print("Персонаж '%s' присоединился к команде!" % char_data.character_name)

## Обновляет список доступных персонажей
## Автоматически добавляет новых персонажей из базы данных
## (можно вызывать при загрузке сохранения или при добавлении новых персонажей)
func refresh_available_characters():
	var db = CharacterDatabase.instance
	if not db:
		return
	
	# Получаем всех персонажей из базы
	var _all_char_ids = db.get_all_playable_character_ids()
	
	# Добавляем новых персонажей (но не разблокируем их автоматически)
	# Это нужно для того, чтобы система знала о всех существующих персонажах
	# Разблокировка происходит через unlock_character()
	# TODO: Реализовать автоматическое обновление списка доступных персонажей при необходимости
	pass
