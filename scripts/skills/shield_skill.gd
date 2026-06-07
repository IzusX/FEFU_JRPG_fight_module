## Наложение щита на союзника
class_name ShieldSkill
extends SpecialActionSkill

## Сила щита (дополнительные HP)
@export var shield_amount: int = 25

func _init():
	super._init()
	skill_name = "Щит"
	skill_description = "Накладывает защитный щит на союзника"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var target = targets[0]
	if not target.is_alive():
		return {"success": false, "message": "Цель мертва"}
	
	# Добавляем щит в статусные эффекты
	if not target.status_effects.has("shield"):
		target.status_effects["shield"] = 0
	target.status_effects["shield"] += shield_amount
	
	# Накапливаем энергию
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "shield",
		"shield_amount": shield_amount,
		"target": target,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	return all_allies.filter(func(ally): return ally.is_alive())
