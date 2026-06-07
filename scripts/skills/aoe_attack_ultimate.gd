## Ульта: AoE атака по нескольким врагам
class_name AoEAttackUltimate
extends UltimateSkill

## Базовый урон
@export var base_damage: int = 40
@export var attack_multiplier: float = 1.5

func _init():
	super._init()
	skill_name = "Массовая атака"
	skill_description = "Атакует всех врагов одновременно"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if not can_use(caster):
		return {"success": false, "message": "Ульта не готова"}
	
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var results = []
	for target in targets:
		if target.is_alive():
			var damage = calculate_damage(caster)
			var is_crit = roll_crit(caster)
			
			if is_crit:
				damage = int(damage * caster.get_current_crit_damage())
			
			var actual_damage = target.take_damage(damage)
			results.append({
				"target": target,
				"damage": actual_damage,
				"is_crit": is_crit
			})
	
	caster.use_ultimate()
	
	return {
		"success": true,
		"type": "aoe_attack_ultimate",
		"results": results,
		"caster": caster
	}

func calculate_damage(caster: Character) -> int:
	return int(base_damage + (caster.get_current_attack_power() * attack_multiplier))

func roll_crit(caster: Character) -> bool:
	return randf() < caster.get_current_crit_chance()

func get_possible_targets(_caster: Character, all_enemies: Array[Character], _all_allies: Array[Character]) -> Array[Character]:
	return all_enemies.filter(func(enemy): return enemy.is_alive())
