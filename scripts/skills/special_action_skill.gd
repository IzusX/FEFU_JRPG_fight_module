## Базовый класс для особых действий
## От него наследуются конкретные типы особых действий (хил, щит, баф, атака)
class_name SpecialActionSkill
extends BaseSkill

func _init():
	skill_type = SkillType.SPECIAL_ACTION

## Выполняет особое действие (переопределяется в дочерних классах)
func execute(_caster: Character, _targets: Array[Character]) -> Dictionary:
	push_error("SpecialActionSkill.execute() должен быть переопределён!")
	return {}

## Получает возможные цели (зависит от типа действия)
func get_possible_targets(_caster: Character, _all_enemies: Array[Character], _all_allies: Array[Character]) -> Array[Character]:
	return []
