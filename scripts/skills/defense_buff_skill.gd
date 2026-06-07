## Бафф защиты одной цели (особое действие)
class_name DefenseBuffSkill
extends BuffSkill

@export var defense_bonus: int = 15
@export var duration_turns_override: int = 3

func _init():
	super._init()
	stat_name = "defense"
	buff_value = defense_bonus
	duration_turns = duration_turns_override
	skill_name = "Бафф защиты"
	skill_description = "Увеличивает защиту союзника"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			target.add_stat_modifier("defense", defense_bonus, duration_turns_override, skill_name)
			results.append({
				"target": target,
				"stat": "defense",
				"value": defense_bonus,
				"duration": duration_turns_override
			})
	
	# Накапливаем энергию за использование особого действия
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "defense_buff",
		"results": results,
		"caster": caster
	}

