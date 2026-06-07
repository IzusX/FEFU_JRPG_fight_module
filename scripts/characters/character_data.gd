## Resource класс для хранения данных персонажа
## Содержит все статы, навыки и метаданные персонажа
class_name CharacterData
extends Resource

## Уникальный ID персонажа (используется для идентификации)
@export var character_id: String = ""

## Имя персонажа
@export var character_name: String = "Unknown"

## Статы персонажа
@export var max_hp: int = 100
@export var defense: int = 10
@export var attack_power: int = 20
@export var crit_chance: float = 0.05  # 5%
@export var crit_damage: float = 1.5   # 150% урона
@export var speed: int = 10

## Система ульты
@export var ultimate_energy_max: int = 100
@export var ultimate_energy_per_turn: int = 20

## Данные навыков (хранятся как словари для сериализации)
## Формат: {"type": "BasicAttackSkill", "base_damage": 10, "attack_multiplier": 1.0, ...}
@export var basic_attack_data: Dictionary = {}
@export var special_action_data: Dictionary = {}
@export var ultimate_data: Dictionary = {}

## Метаданные для игровых персонажей
## Может ли этот персонаж появиться как враг в случайном бою
@export var can_appear_as_enemy: bool = false
## Шанс появления в случайном бою (0.0 - 1.0)
@export var random_encounter_chance: float = 0.0
## Шанс присоединения к команде после победы (0.0 - 1.0)
@export var recruitment_chance: float = 0.0

## Создаёт экземпляр Character из этих данных
func create_character_instance() -> Character:
	var character = Character.new()
	
	# Устанавливаем базовые статы
	character.character_name = character_name
	character.max_hp = max_hp
	character.current_hp = max_hp
	character.defense = defense
	character.attack_power = attack_power
	character.crit_chance = crit_chance
	character.crit_damage = crit_damage
	character.speed = speed
	character.ultimate_energy_max = ultimate_energy_max
	character.ultimate_energy_per_turn = ultimate_energy_per_turn
	character.is_enemy = false  # По умолчанию не враг
	
	# Создаём навыки из данных
	character.basic_attack = create_skill_from_data(basic_attack_data)
	character.special_action = create_skill_from_data(special_action_data)
	character.ultimate = create_skill_from_data(ultimate_data)
	
	return character

## Создаёт экземпляр врага из этих данных
func create_enemy_instance() -> Character:
	var character = create_character_instance()
	character.is_enemy = true
	return character

## Создаёт навык из словаря данных
## Использует SkillFactory для автоматического создания любого типа навыка
func create_skill_from_data(skill_data: Dictionary) -> BaseSkill:
	return SkillFactory.create_skill_from_data(skill_data)
