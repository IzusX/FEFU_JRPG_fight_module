## Бафф крита одной цели (особое действие)
class_name CritBuffSkill
extends SpecialActionSkill

@export var crit_chance_bonus: float = 0.05  # +5%
@export var crit_damage_bonus: float = 0.2   # +20%
@export var duration_turns: int = 3

func _init():
	super._init()
	skill_name = "Бафф крита"
	skill_description = "Повышает шанс и урон крита союзника"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			target.add_stat_modifier("crit_chance", crit_chance_bonus, duration_turns, skill_name)
			target.add_stat_modifier("crit_damage", crit_damage_bonus, duration_turns, skill_name)
			results.append({
				"target": target,
				"stat": "crit",
				"crit_chance": crit_chance_bonus,
				"crit_damage": crit_damage_bonus,
				"duration": duration_turns
			})
	
	# Накапливаем энергию за использование особого действия
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "crit_buff",
		"results": results,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	return all_allies.filter(func(ally): return ally.is_alive())

