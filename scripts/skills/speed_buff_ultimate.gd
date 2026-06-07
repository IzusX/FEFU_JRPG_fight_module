## Ульта: бафф скорости
## Может баффать одного или всех союзников
class_name SpeedBuffUltimate
extends UltimateSkill

## Значение баффа скорости (flat)
@export var buff_value: int = 20

## Длительность баффа в ходах персонажа
@export var duration_turns: int = 3

## Баффает всех союзников или только выбранного?
@export var buffs_all_allies: bool = false

func _init():
	super._init()
	skill_name = "Массовое ускорение"
	skill_description = "Увеличивает скорость союзников"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if not can_use(caster):
		return {"success": false, "message": "Ульта не готова"}
	
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			target.add_stat_modifier("speed", buff_value, duration_turns, skill_name)
			results.append({
				"target": target,
				"stat": "speed",
				"value": buff_value,
				"duration": duration_turns
			})
	
	caster.use_ultimate()
	
	return {
		"success": true,
		"type": "speed_buff_ultimate",
		"results": results,
		"caster": caster
	}

func get_possible_targets(_caster: Character, _all_enemies: Array[Character], all_allies: Array[Character]) -> Array[Character]:
	if buffs_all_allies:
		return all_allies.filter(func(ally): return ally.is_alive())
	else:
		return all_allies.filter(func(ally): return ally.is_alive())

