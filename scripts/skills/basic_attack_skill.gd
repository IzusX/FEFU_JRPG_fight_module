## Обычная атака - базовый навык для всех персонажей
class_name BasicAttackSkill
extends BaseSkill

## Базовый урон атаки
@export var base_damage: int = 10

## Множитель урона от силы атаки персонажа
@export var attack_multiplier: float = 1.0

func _init():
	skill_type = SkillType.BASIC_ATTACK
	skill_name = "Атака"
	skill_description = "Базовая атака"

## Выполняет обычную атаку
func execute(caster: Character, targets: Array[Character]) -> Dictionary:
	if targets.is_empty():
		return {"success": false, "message": "Нет целей"}
	
	var target = targets[0]  # Обычная атака бьёт одного врага
	var damage = calculate_damage(caster)
	var is_crit = roll_crit(caster)
	
	if is_crit:
		damage = int(damage * caster.get_current_crit_damage())
	
	var actual_damage = target.take_damage(damage)
	
	# Накапливаем энергию ульты за использование обычной атаки
	caster.gain_ultimate_energy(10)
	
	return {
		"success": true,
		"type": "damage",
		"damage": actual_damage,
		"is_crit": is_crit,
		"target": target,
		"caster": caster
	}

## Вычисляет урон атаки
func calculate_damage(caster: Character) -> int:
	return int(base_damage + (caster.get_current_attack_power() * attack_multiplier))

## Проверяет крит
func roll_crit(caster: Character) -> bool:
	return randf() < caster.get_current_crit_chance()

## Получает возможные цели (враги)
func get_possible_targets(_caster: Character, all_enemies: Array[Character], _all_allies: Array[Character]) -> Array[Character]:
	return all_enemies.filter(func(enemy): return enemy.is_alive())
