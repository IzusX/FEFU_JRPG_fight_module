## Базовый класс для всех навыков
## Расширяемый класс, от которого наследуются все типы навыков
class_name BaseSkill
extends Resource

## Название навыка
@export var skill_name: String = ""

## Описание навыка
@export var skill_description: String = ""

## Иконка навыка (можно добавить позже)
# @export var skill_icon: Texture2D

## Тип навыка (для удобства)
enum SkillType {
	BASIC_ATTACK,
	SPECIAL_ACTION,
	ULTIMATE
}

@export var skill_type: SkillType = SkillType.BASIC_ATTACK

## Выполняет действие навыка
## Возвращает результат действия (урон, хил, эффекты и т.д.)
func execute(_caster: Character, _targets: Array[Character]) -> Dictionary:
	push_error("BaseSkill.execute() должен быть переопределён в дочерних классах!")
	return {}

## Проверяет, может ли навык быть использован
func can_use(_caster: Character) -> bool:
	return true

## Получает список возможных целей для навыка
func get_possible_targets(_caster: Character, _all_enemies: Array[Character], _all_allies: Array[Character]) -> Array[Character]:
	return []
