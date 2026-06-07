## Базовый класс для навыков, дающих баффы статов
## Наследуйтесь от него для создания конкретных баффов
class_name BuffSkill
extends SpecialActionSkill

## Название стата, который баффается
## "speed", "attack_power", "defense", "crit_chance", "crit_damage"
@export var stat_name: String = "speed"

## Значение баффа (flat, плюсуется к базовому стату)
@export var buff_value: int = 10

## Длительность баффа в ходах персонажа
@export var duration_turns: int = 2

## Применяет бафф к цели
func apply_buff(target: Character):
	target.add_stat_modifier(stat_name, buff_value, duration_turns, skill_name)

## Получает возможные цели (союзники)
func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	return all_allies.filter(func(ally): return ally.is_alive())

