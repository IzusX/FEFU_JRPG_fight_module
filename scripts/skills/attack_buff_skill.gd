## Бафф атаки одной цели (особое действие)
class_name AttackBuffSkill
extends BuffSkill

@export var attack_bonus: int = 20
@export var duration_turns_override: int = 3

func _init():
	super._init()
	stat_name = "attack_power"
	buff_value = attack_bonus
	duration_turns = duration_turns_override
	skill_name = "Бафф атаки"
	skill_description = "Увеличивает силу атаки союзника"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			target.add_stat_modifier("attack_power", attack_bonus, duration_turns_override, skill_name)
			results.append({
				"target": target,
				"stat": "attack_power",
				"value": attack_bonus,
				"duration": duration_turns_override
			})
	
	# Накапливаем энергию за использование особого действия
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "attack_buff",
		"results": results,
		"caster": caster
	}

