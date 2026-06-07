## Хил всех союзников
class_name HealAllSkill
extends SpecialActionSkill

## Сила лечения
@export var heal_amount: int = 20

func _init():
	super._init()
	skill_name = "Массовое лечение"
	skill_description = "Восстанавливает HP всех союзников"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			var healed = target.heal(heal_amount)
			results.append({
				"target": target,
				"healed": healed
			})
	
	# Накапливаем энергию за использование особого действия
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "heal_all",
		"results": results,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	return all_allies.filter(func(ally): return ally.is_alive())
