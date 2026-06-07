## Список всех играбельных персонажей
## Централизованное хранилище данных всех персонажей, доступных игроку
class_name PlayableCharacters
extends Resource

## Словарь всех играбельных персонажей
## Ключ: character_id (String), Значение: CharacterData
@export var characters: Dictionary = {}

## Инициализирует список персонажей с примерами
func _init():
	# Пример: Боец
	var fighter = CharacterData.new()
	fighter.character_id = "fighter_01"
	fighter.character_name = "Герой-Боец"
	fighter.max_hp = 100
	fighter.defense = 10
	fighter.attack_power = 20
	fighter.crit_chance = 0.1
	fighter.crit_damage = 1.5
	fighter.speed = 100
	fighter.ultimate_energy_max = 100
	fighter.ultimate_energy_per_turn = 20
	
	# Навыки бойца
	fighter.basic_attack_data = {
		"type": "BasicAttackSkill",
		"base_damage": 15,
		"attack_multiplier": 1.0,
		"skill_name": "Атака",
		"skill_description": "Базовая атака"
	}
	fighter.special_action_data = {
		"type": "AttackSpecialSkill",
		"base_damage": 30,
		"attack_multiplier": 1.2,
		"skill_name": "Сильная атака",
		"skill_description": "Мощная атака по врагу"
	}
	fighter.ultimate_data = {
		"type": "AoEAttackUltimate",
		"base_damage": 50,
		"attack_multiplier": 1.5,
		"skill_name": "Массовая атака",
		"skill_description": "Атакует всех врагов одновременно"
	}
	
	# Метаданные для случайных встреч
	fighter.can_appear_as_enemy = true
	fighter.random_encounter_chance = 0.15  # 15% шанс появления в случайном бою
	fighter.recruitment_chance = 0.3  # 30% шанс присоединения после победы
	
	characters[fighter.character_id] = fighter
	
	# Пример: Саппорт
	var support = CharacterData.new()
	support.character_id = "support_01"
	support.character_name = "Поддержка"
	support.max_hp = 80
	support.defense = 8
	support.attack_power = 15
	support.crit_chance = 0.05
	support.crit_damage = 1.3
	support.speed = 95
	support.ultimate_energy_max = 100
	support.ultimate_energy_per_turn = 20
	
	# Навыки саппорта
	support.basic_attack_data = {
		"type": "BasicAttackSkill",
		"base_damage": 8,
		"attack_multiplier": 0.8,
		"skill_name": "Атака",
		"skill_description": "Слабая базовая атака"
	}
	support.special_action_data = {
		"type": "AttackBuffSkill",
		"attack_bonus": 20,
		"duration_turns_override": 3,
		"skill_name": "Боевой бафф",
		"skill_description": "Увеличивает атаку союзника на несколько ходов"
	}
	support.ultimate_data = {
		"type": "DefenseBuffUltimate",
		"defense_bonus": 20,
		"duration_turns": 4,
		"buffs_all_allies": true,
		"skill_name": "Командная защита",
		"skill_description": "Увеличивает защиту всей команды на несколько ходов"
	}
	
	# Метаданные
	support.can_appear_as_enemy = false  # Саппорт не появляется как враг
	support.random_encounter_chance = 0.0
	support.recruitment_chance = 0.0
	
	characters[support.character_id] = support

## Получает данные персонажа по ID
func get_character_data(character_id: String) -> CharacterData:
	return characters.get(character_id, null)

## Получает все ID персонажей
func get_all_character_ids() -> Array:
	return characters.keys()

## Получает все данные персонажей
func get_all_characters() -> Array[CharacterData]:
	var result: Array[CharacterData] = []
	for character_id in characters.keys():
		result.append(characters[character_id])
	return result

## Получает персонажей, которые могут появиться как враги
func get_characters_that_can_be_enemies() -> Array[CharacterData]:
	var result: Array[CharacterData] = []
	for character_id in characters.keys():
		var char_data = characters[character_id]
		if char_data.can_appear_as_enemy:
			result.append(char_data)
	return result

## Добавляет нового персонажа
func add_character(character_data: CharacterData):
	if character_data.character_id.is_empty():
		push_error("CharacterData должен иметь непустой character_id!")
		return
	characters[character_data.character_id] = character_data

