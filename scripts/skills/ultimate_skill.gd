## Базовый класс для ультимативных способностей
class_name UltimateSkill
extends BaseSkill

func _init():
	skill_type = SkillType.ULTIMATE
	skill_name = "Ультимативная способность"
	skill_description = "Мощная способность, требующая накопления энергии"

## Проверяет, может ли ульта быть использована
func can_use(caster: Character) -> bool:
	return caster.is_ultimate_ready()

## Выполняет ульту (переопределяется в дочерних классах)
func execute(_caster: Character, _targets: Array[Character]) -> Dictionary:
	push_error("UltimateSkill.execute() должен быть переопределён в дочерних классах!")
	return {}
