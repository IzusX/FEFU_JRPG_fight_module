## Навык баффа скорости
## Может быть как особым действием, так и ультой
class_name SpeedBuffSkill
extends BuffSkill

func _init():
	super._init()
	stat_name = "speed"
	skill_name = "Ускорение"
	skill_description = "Увеличивает скорость персонажа"

## Выполняет бафф скорости
func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			apply_buff(target)
			results.append({
				"target": target,
				"stat": "speed",
				"value": buff_value,
				"duration": duration_turns
			})
	
	# Накапливаем энергию за использование особого действия
	if skill_type == SkillType.SPECIAL_ACTION:
		caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "speed_buff",
		"results": results,
		"caster": caster
	}

