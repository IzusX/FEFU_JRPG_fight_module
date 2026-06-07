## Ульта: Бафф защиты союзников
class_name DefenseBuffUltimate
extends UltimateSkill

@export var defense_bonus: int = 20
@export var duration_turns: int = 4
@export var buffs_all_allies: bool = true

func _init():
	super._init()
	skill_name = "Массовый бафф защиты"
	skill_description = "Увеличивает защиту союзников"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if not can_use(caster):
		return {"success": false, "message": "Ульта не готова"}
	
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			target.add_stat_modifier("defense", defense_bonus, duration_turns, skill_name)
			results.append({
				"target": target,
				"stat": "defense",
				"value": defense_bonus,
				"duration": duration_turns
			})
	
	caster.use_ultimate()
	
	return {
		"success": true,
		"type": "defense_buff_ultimate",
		"results": results,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	if buffs_all_allies:
		return all_allies.filter(func(ally): return ally.is_alive())
	else:
		return all_allies.filter(func(ally): return ally.is_alive())

