## Централизованная база данных персонажей
## Singleton для доступа к данным всех персонажей и мобов
extends Node

## Единственный экземпляр базы данных (Singleton)
static var instance: CharacterDatabase

## Данные играбельных персонажей
var playable_characters: PlayableCharacters

## Данные мобов
var enemy_mobs: EnemyMobs

func _init():
	# Устанавливаем singleton (для autoload это не обязательно, но оставляем для безопасности)
	if instance == null:
		instance = self

func _ready():
	# Инициализируем данные
	playable_characters = PlayableCharacters.new()
	enemy_mobs = EnemyMobs.new()

## Получает данные играбельного персонажа по ID
func get_playable_character(character_id: String) -> CharacterData:
	return playable_characters.get_character_data(character_id)

## Получает данные моба по ID
func get_enemy_mob(mob_id: String) -> CharacterData:
	return enemy_mobs.get_mob_data(mob_id)

## Создаёт экземпляр играбельного персонажа по ID
func create_playable_character_instance(character_id: String) -> Character:
	var data = get_playable_character(character_id)
	if data == null:
		push_error("Персонаж с ID '%s' не найден!" % character_id)
		return null
	return data.create_character_instance()

## Создаёт экземпляр моба по ID
func create_enemy_mob_instance(mob_id: String) -> Character:
	var data = get_enemy_mob(mob_id)
	if data == null:
		push_error("Моб с ID '%s' не найден!" % mob_id)
		return null
	return data.create_enemy_instance()

## Получает всех играбельных персонажей, которые могут появиться как враги
func get_playable_characters_as_enemies() -> Array[CharacterData]:
	return playable_characters.get_characters_that_can_be_enemies()

## Получает случайного играбельного персонажа для случайной встречи
## Возвращает CharacterData или null, если никто не подходит
func get_random_playable_character_for_encounter() -> CharacterData:
	var candidates = get_playable_characters_as_enemies()
	if candidates.is_empty():
		return null
	
	# Фильтруем по шансу появления
	var valid_candidates: Array[CharacterData] = []
	for char_data in candidates:
		if randf() < char_data.random_encounter_chance:
			valid_candidates.append(char_data)
	
	if valid_candidates.is_empty():
		return null
	
	# Возвращаем случайного из подходящих
	return valid_candidates[randi() % valid_candidates.size()]

## Получает все ID играбельных персонажей
func get_all_playable_character_ids() -> Array:
	return playable_characters.get_all_character_ids()

## Получает все ID мобов
func get_all_enemy_mob_ids() -> Array:
	return enemy_mobs.get_all_mob_ids()

