## Базовый класс персонажа (игрока и врага)
## Содержит все основные характеристики и методы для боя
class_name Character
extends Node

## Статы персонажа
@export var max_hp: int = 100
var current_hp: int = 100

@export var defense: int = 10
@export var attack_power: int = 20
@export var crit_chance: float = 0.05  # 5%
@export var crit_damage: float = 1.5   # 150% урона

## Скорость (для определения порядка ходов, среднее значение 100)
@export var speed: int = 100

## Навыки персонажа
@export var basic_attack: BaseSkill
@export var special_action: BaseSkill
@export var ultimate: BaseSkill

## Система ульты
var ultimate_energy: int = 0
var ultimate_energy_max: int = 100
var ultimate_energy_per_turn: int = 20  # Можно изменить на урон и т.д.

## Статусные эффекты (расширяемая система)
var status_effects: Dictionary = {}

## Модификаторы статов (баффы/дебаффы)
## Формат: {"stat_name": [{"value": +10, "turns_remaining": 2, "source": "skill_name"}, ...]}
## Стакаются, можно добавлять несколько модификаторов одного типа
var stat_modifiers: Dictionary = {
	"speed": [],
	"attack_power": [],
	"defense": [],
	"crit_chance": [],
	"crit_damage": []
}

## Имя персонажа
@export var character_name: String = "Unknown"

## Является ли персонаж врагом
var is_enemy: bool = false

func _ready():
	current_hp = max_hp
	ultimate_energy = 0

## Применяет урон к персонажу
func take_damage(damage: int) -> int:
	var actual_damage = max(1, damage - get_current_defense())
	current_hp = max(0, current_hp - actual_damage)
	return actual_damage

## Восстанавливает HP
func heal(amount: int) -> int:
	var healed = min(amount, max_hp - current_hp)
	current_hp += healed
	return healed

## Проверяет, жив ли персонаж
func is_alive() -> bool:
	return current_hp > 0

## Накапливает энергию ульты
func gain_ultimate_energy(amount: int):
	ultimate_energy = min(ultimate_energy + amount, ultimate_energy_max)

## Проверяет, готова ли ульта
func is_ultimate_ready() -> bool:
	return ultimate_energy >= ultimate_energy_max

## Использует ульту (сбрасывает энергию)
func use_ultimate():
	if is_ultimate_ready():
		ultimate_energy = 0

## Получает процент HP
func get_hp_percentage() -> float:
	return float(current_hp) / float(max_hp)

## Получает процент энергии ульты
func get_ultimate_percentage() -> float:
	return float(ultimate_energy) / float(ultimate_energy_max)

## Получает текущую скорость с учётом модификаторов
func get_current_speed() -> int:
	var total_modifier: float = 0.0
	if stat_modifiers.has("speed"):
		for mod in stat_modifiers["speed"]:
			total_modifier += mod.value
	return max(0, int(speed + total_modifier))

## Получает текущую силу атаки с учётом модификаторов
func get_current_attack_power() -> int:
	var total_modifier: float = 0.0
	if stat_modifiers.has("attack_power"):
		for mod in stat_modifiers["attack_power"]:
			total_modifier += mod.value
	return max(0, int(attack_power + total_modifier))

## Получает текущую защиту с учётом модификаторов
func get_current_defense() -> int:
	var total_modifier: float = 0.0
	if stat_modifiers.has("defense"):
		for mod in stat_modifiers["defense"]:
			total_modifier += mod.value
	return max(0, int(defense + total_modifier))

## Получает текущий шанс крита с учётом модификаторов
func get_current_crit_chance() -> float:
	var total_modifier: float = 0.0
	if stat_modifiers.has("crit_chance"):
		for mod in stat_modifiers["crit_chance"]:
			total_modifier += mod.value
	return max(0.0, crit_chance + total_modifier)

## Получает текущий крит урон с учётом модификаторов
func get_current_crit_damage() -> float:
	var total_modifier: float = 0.0
	if stat_modifiers.has("crit_damage"):
		for mod in stat_modifiers["crit_damage"]:
			total_modifier += mod.value
	return max(0.0, crit_damage + total_modifier)

## Добавляет модификатор стата
## stat_name: "speed", "attack_power", "defense", "crit_chance", "crit_damage"
## value: значение модификатора (может быть отрицательным для дебаффов)
## duration_turns: количество ходов персонажа, на которое действует бафф
## source: источник баффа (имя навыка, для отладки)
func add_stat_modifier(stat_name: String, value: float, duration_turns: int, source: String = ""):
	if not stat_modifiers.has(stat_name):
		push_error("Неизвестный стат: %s" % stat_name)
		return
	
	stat_modifiers[stat_name].append({
		"value": value,
		"turns_remaining": duration_turns,
		"source": source
	})

## Проверяет, есть ли активные баффы скорости
func has_speed_buff() -> bool:
	if not stat_modifiers.has("speed"):
		return false
	for mod in stat_modifiers["speed"]:
		if mod.value > 0 and mod.turns_remaining > 0:
			return true
	return false

## Обрабатывает конец хода персонажа
## Уменьшает длительность всех модификаторов на 1 ход
func process_turn_end():
	for stat_name in stat_modifiers.keys():
		for i in range(stat_modifiers[stat_name].size() - 1, -1, -1):
			stat_modifiers[stat_name][i].turns_remaining -= 1
			if stat_modifiers[stat_name][i].turns_remaining <= 0:
				stat_modifiers[stat_name].remove_at(i)
