## Хил одного союзника
class_name HealSingleSkill
extends SpecialActionSkill

## Сила лечения
@export var heal_amount: int = 30

func _init():
	super._init()
	skill_name = "Лечение"
	skill_description = "Восстанавливает HP одного союзника"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var target = targets[0]
	if not target.is_alive():
		return {"success": false, "message": "Цель мертва"}
	
	var healed = target.heal(heal_amount)
	
	# Накапливаем энергию за использование особого действия
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "heal",
		"healed": healed,
		"target": target,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	return all_allies.filter(func(ally): return ally.is_alive())
