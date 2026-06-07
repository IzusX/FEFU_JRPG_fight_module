## Список всех враждебных мобов
## Централизованное хранилище данных всех мобов-врагов
class_name EnemyMobs
extends Resource

## Словарь всех мобов
## Ключ: mob_id (String), Значение: CharacterData
@export var mobs: Dictionary = {}

## Инициализирует список мобов с примерами
func _init():
	# Пример: Слабый враг
	var weak_enemy = CharacterData.new()
	weak_enemy.character_id = "mob_weak_01"
	weak_enemy.character_name = "Слабый враг"
	weak_enemy.max_hp = 60
	weak_enemy.defense = 4
	weak_enemy.attack_power = 15
	weak_enemy.crit_chance = 0.05
	weak_enemy.crit_damage = 1.5
	weak_enemy.speed = 90
	weak_enemy.ultimate_energy_max = 100
	weak_enemy.ultimate_energy_per_turn = 15
	
	# Навыки слабого врага
	weak_enemy.basic_attack_data = {
		"type": "BasicAttackSkill",
		"base_damage": 10,
		"attack_multiplier": 1.0,
		"skill_name": "Атака",
		"skill_description": "Базовая атака"
	}
	weak_enemy.ultimate_data = {
		"type": "AoEAttackUltimate",
		"base_damage": 35,
		"attack_multiplier": 1.2,
		"skill_name": "Массовая атака",
		"skill_description": "Атакует всех врагов"
	}
	
	# Мобы не могут быть рекрутированы (это не игровые персонажи)
	weak_enemy.can_appear_as_enemy = true
	weak_enemy.random_encounter_chance = 0.0
	weak_enemy.recruitment_chance = 0.0
	
	mobs[weak_enemy.character_id] = weak_enemy
	
	# Пример: Средний враг
	var medium_enemy = CharacterData.new()
	medium_enemy.character_id = "mob_medium_01"
	medium_enemy.character_name = "Средний враг"
	medium_enemy.max_hp = 80
	medium_enemy.defense = 5
	medium_enemy.attack_power = 18
	medium_enemy.crit_chance = 0.05
	medium_enemy.crit_damage = 1.5
	medium_enemy.speed = 100
	medium_enemy.ultimate_energy_max = 100
	medium_enemy.ultimate_energy_per_turn = 15
	
	# Навыки среднего врага
	medium_enemy.basic_attack_data = {
		"type": "BasicAttackSkill",
		"base_damage": 12,
		"attack_multiplier": 1.0,
		"skill_name": "Атака",
		"skill_description": "Базовая атака"
	}
	medium_enemy.ultimate_data = {
		"type": "AoEAttackUltimate",
		"base_damage": 40,
		"attack_multiplier": 1.3,
		"skill_name": "Массовая атака",
		"skill_description": "Атакует всех врагов"
	}
	
	medium_enemy.can_appear_as_enemy = true
	medium_enemy.random_encounter_chance = 0.0
	medium_enemy.recruitment_chance = 0.0
	
	mobs[medium_enemy.character_id] = medium_enemy

## Получает данные моба по ID
func get_mob_data(mob_id: String) -> CharacterData:
	return mobs.get(mob_id, null)

## Получает все ID мобов
func get_all_mob_ids() -> Array:
	return mobs.keys()

## Получает все данные мобов
func get_all_mobs() -> Array[CharacterData]:
	var result: Array[CharacterData] = []
	for mob_id in mobs.keys():
		result.append(mobs[mob_id])
	return result

## Добавляет нового моба
func add_mob(mob_data: CharacterData):
	if mob_data.character_id.is_empty():
		push_error("CharacterData должен иметь непустой character_id!")
		return
	mobs[mob_data.character_id] = mob_data

