## Боевое особое действие (атака через особое действие)
class_name AttackSpecialSkill
extends SpecialActionSkill

## Базовый урон
@export var base_damage: int = 25
@export var attack_multiplier: float = 1.2

func _init():
	super._init()
	skill_name = "Сильная атака"
	skill_description = "Мощная атака по врагу"

func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var target = targets[0]
	var damage = calculate_damage(caster)
	var is_crit = roll_crit(caster)
	
	if is_crit:
		damage = int(damage * caster.get_current_crit_damage())
	
	var actual_damage = target.take_damage(damage)
	
	# Накапливаем энергию
	caster.gain_ultimate_energy(15)
	
	return {
		"success": true,
		"type": "damage",
		"damage": actual_damage,
		"is_crit": is_crit,
		"target": target,
		"caster": caster
	}

func calculate_damage(caster: Character) -> int:
	return int(base_damage + (caster.get_current_attack_power() * attack_multiplier))

func roll_crit(caster: Character) -> bool:
	return randf() < caster.get_current_crit_chance()

func get_possible_targets(_caster: Character, all_enemies: Array[Character], _all_allies: Array[Character]) -> Array[Character]:
	return all_enemies.filter(func(enemy): return enemy.is_alive())
