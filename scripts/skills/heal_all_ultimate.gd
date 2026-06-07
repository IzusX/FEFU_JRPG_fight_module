## Ульта: хил всей команды
class_name HealAllUltimate
extends UltimateSkill

## Сила лечения
@export var heal_amount: int = 50

func _init():
	super._init()
	skill_name = "Массовое исцеление"
	skill_description = "Восстанавливает большое количество HP всем союзникам"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if not can_use(caster):
		return {"success": false, "message": "Ульта не готова"}
	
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
	
	caster.use_ultimate()
	
	return {
		"success": true,
		"type": "heal_all_ultimate",
		"results": results,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	return all_allies.filter(func(ally): return ally.is_alive())
