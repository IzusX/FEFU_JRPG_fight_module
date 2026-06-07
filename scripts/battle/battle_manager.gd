## Менеджер боевой системы
## Управляет ходом боя, очередностью действий, выбором навыков
class_name BattleManager
extends Node

signal battle_started
signal battle_ended(victory: bool)
signal turn_started(character: Character)
signal action_executed(result: Dictionary)

## Команда игрока
var player_party: Array[Character] = []

## Команда врагов
var enemy_party: Array[Character] = []

## Все персонажи в бою (для определения порядка ходов)
var all_characters: Array[Character] = []

## Персонажи, которые уже сходили в текущем раунде
var characters_acted_this_round: Array[Character] = []

## Текущий ход
var current_turn: int = 0

## Индекс текущего действующего персонажа
var current_character_index: int = 0

## Состояние боя
enum BattleState {
	IDLE,
	SELECTING_ACTION,
	EXECUTING_ACTION,
	ENEMY_TURN,
	VICTORY,
	DEFEAT
}

var battle_state: BattleState = BattleState.IDLE

## Текущий персонаж, который должен действовать
var current_acting_character: Character = null

func _ready():
	pass

## Начинает бой
func start_battle(player_party_members: Array[Character], enemy_party_members: Array[Character]):
	player_party = player_party_members.duplicate()
	enemy_party = enemy_party_members.duplicate()
	
	all_characters = []
	all_characters.append_array(player_party)
	all_characters.append_array(enemy_party)
	
	# Сортируем по скорости (от большего к меньшему)
	recalculate_turn_order()
	
	current_turn = 1
	current_character_index = 0
	characters_acted_this_round.clear()
	battle_state = BattleState.SELECTING_ACTION
	
	battle_started.emit()
	process_next_turn()

## Пересчитывает порядок ходов на основе текущей скорости персонажей
## При одинаковой скорости - случайный порядок между равными
func recalculate_turn_order():
	# Сортируем по текущей скорости (с учётом баффов)
	# При одинаковой скорости сохраняем относительный порядок, но перемешиваем равных
	var speed_groups: Dictionary = {}  # speed -> [characters]
	
	# Группируем персонажей по скорости
	for character in all_characters:
		if not character.is_alive():
			continue
		var current_speed = character.get_current_speed()
		if not speed_groups.has(current_speed):
			speed_groups[current_speed] = []
		speed_groups[current_speed].append(character)
	
	# Перемешиваем персонажей с одинаковой скоростью
	for speed in speed_groups.keys():
		speed_groups[speed].shuffle()
	
	# Сортируем группы по скорости (от большего к меньшему)
	var sorted_speeds = speed_groups.keys()
	sorted_speeds.sort()
	sorted_speeds.reverse()
	
	# Собираем финальный порядок
	var new_order: Array[Character] = []
	for speed in sorted_speeds:
		new_order.append_array(speed_groups[speed])
	
	# Обновляем порядок, сохраняя позиции тех, кто уже сходил в этом раунде
	# (вариант A: не меняем порядок для уже сходивших)
	var acted_in_new_order: Array[Character] = []
	var not_acted_in_new_order: Array[Character] = []
	
	for ch in new_order:
		if ch in characters_acted_this_round:
			acted_in_new_order.append(ch)
		else:
			not_acted_in_new_order.append(ch)
	
	# Сначала те, кто уже сходил (в их старом порядке), потом остальные (в новом порядке)
	all_characters = acted_in_new_order + not_acted_in_new_order
	
	# Обновляем индекс: он должен указывать на первого персонажа, который ещё не сходил
	# Если все сходили, индекс будет указывать на начало нового раунда
	if not_acted_in_new_order.is_empty():
		# Все сходили - индекс на начало следующего раунда
		current_character_index = all_characters.size()
	else:
		# Индекс на первого, кто ещё не сходил
		current_character_index = acted_in_new_order.size()

## Обрабатывает следующий ход
func process_next_turn():
	# Проверяем условия победы/поражения
	if check_battle_end():
		return
	
	# Убираем мёртвых персонажей из очереди
	all_characters = all_characters.filter(func(character): return character.is_alive())
	
	if all_characters.is_empty():
		return
	
	# Проверяем, что индекс не выходит за границы (может произойти после фильтрации мёртвых)
	# Если индекс выходит за границы, начинаем новый раунд
	if current_character_index >= all_characters.size():
		current_character_index = 0
		current_turn += 1
		characters_acted_this_round.clear()
		
		# Пересчитываем порядок ходов в начале нового раунда
		recalculate_turn_order()
		
		# Накапливаем энергию ульты за ход (если персонаж не действовал)
		for character in all_characters:
			if character.is_alive():
				character.gain_ultimate_energy(character.ultimate_energy_per_turn)
	
	# Берём следующего персонажа
	current_acting_character = all_characters[current_character_index]
	
	# Дополнительная проверка на случай, если персонаж умер между проверками
	if not current_acting_character.is_alive():
		current_character_index += 1
		process_next_turn()
		return
	
	turn_started.emit(current_acting_character)
	
	# Если это враг, выполняем AI действие
	if current_acting_character.is_enemy:
		battle_state = BattleState.ENEMY_TURN
		execute_enemy_action()
	else:
		# Если это игрок, ждём выбора действия
		battle_state = BattleState.SELECTING_ACTION

## Выполняет действие врага (простой AI)
func execute_enemy_action():
	if not current_acting_character:
		return
	
	# Простой AI: если ульта готова - используем её, иначе обычная атака
	var skill_to_use: BaseSkill = null
	var targets: Array[Character] = []
	
	if current_acting_character.is_ultimate_ready() and current_acting_character.ultimate:
		skill_to_use = current_acting_character.ultimate
		targets = skill_to_use.get_possible_targets(current_acting_character, player_party, enemy_party)
		if not targets.is_empty():
			targets = [targets[0]]  # Берём первую цель
	else:
		skill_to_use = current_acting_character.basic_attack
		targets = skill_to_use.get_possible_targets(current_acting_character, player_party, enemy_party)
		if not targets.is_empty():
			targets = [targets[randi() % targets.size()]]  # Случайная цель
	
	if skill_to_use and not targets.is_empty():
		execute_action(current_acting_character, skill_to_use, targets)
	else:
		# Если нечего делать, пропускаем ход
		current_character_index += 1
		process_next_turn()

## Выполняет действие персонажа
func execute_action(character: Character, skill: BaseSkill, targets: Array[Character]):
	if not skill.can_use(character):
		print("Навык не может быть использован!")
		return
	
	battle_state = BattleState.EXECUTING_ACTION
	
	var result = skill.execute(character, targets)
	action_executed.emit(result)
	
	# Обрабатываем конец хода персонажа (уменьшаем длительность баффов)
	character.process_turn_end()
	
	# Добавляем персонажа в список сходивших в этом раунде
	if character not in characters_acted_this_round:
		characters_acted_this_round.append(character)
	
	# Проверяем, был ли применён бафф скорости (или другой стат)
	# Если да, пересчитываем порядок ходов (это обновит индекс автоматически)
	var order_was_recalculated = false
	if result.has("type") and ("buff" in result.type or result.type == "speed_buff" or result.type == "speed_buff_ultimate"):
		recalculate_turn_order()
		order_was_recalculated = true
	
	# Выводим результат в консоль (временно, для отладки)
	print_action_result(result)
	
	# Переходим к следующему персонажу
	# Если порядок был пересчитан, индекс уже обновлён в recalculate_turn_order()
	if not order_was_recalculated:
		current_character_index += 1
	
	# Небольшая задержка перед следующим ходом (можно убрать или настроить)
	await get_tree().create_timer(0.5).timeout
	
	process_next_turn()

## Выбирает действие для текущего персонажа игрока (вызывается из UI)
func select_action_for_current_character(skill: BaseSkill, targets: Array[Character]):
	if battle_state != BattleState.SELECTING_ACTION:
		print("Не время выбирать действие!")
		return
	
	if current_acting_character == null or current_acting_character.is_enemy:
		print("Неверный персонаж для выбора действия!")
		return
	
	execute_action(current_acting_character, skill, targets)

## Выводит результат действия в консоль (временная функция для отладки)
func print_action_result(result: Dictionary):
	if not result.has("success") or not result.success:
		print("Действие не удалось: ", result.get("message", "Неизвестная ошибка"))
		return
	
	var caster_name = result.get("caster", null)
	if caster_name:
		caster_name = caster_name.character_name
	
	match result.get("type", ""):
		"damage":
			var target_name = result.get("target", null)
			if target_name:
				target_name = target_name.character_name
			var crit_text = " (КРИТ!)" if result.get("is_crit", false) else ""
			print("%s нанёс %d урона %s%s" % [caster_name, result.get("damage", 0), target_name, crit_text])
		
		"heal":
			var target_name = result.get("target", null)
			if target_name:
				target_name = target_name.character_name
			print("%s вылечил %s на %d HP" % [caster_name, target_name, result.get("healed", 0)])
		
		"heal_all", "heal_all_ultimate":
			print("%s вылечил всю команду" % caster_name)
			for res in result.get("results", []):
				var target_name = res.get("target", null)
				if target_name:
					target_name = target_name.character_name
				print("  - %s восстановил %d HP" % [target_name, res.get("healed", 0)])
		
		"shield":
			var target_name = result.get("target", null)
			if target_name:
				target_name = target_name.character_name
			print("%s наложил щит на %s (%d защиты)" % [caster_name, target_name, result.get("shield_amount", 0)])
		
		"aoe_attack_ultimate":
			print("%s использовал массовую атаку!" % caster_name)
			for res in result.get("results", []):
				var target_name = res.get("target", null)
				if target_name:
					target_name = target_name.character_name
				var crit_text = " (КРИТ!)" if res.get("is_crit", false) else ""
				print("  - %s получил %d урона%s" % [target_name, res.get("damage", 0), crit_text])
		
		"speed_buff", "speed_buff_ultimate", "attack_buff", "defense_buff", "crit_buff", "attack_buff_ultimate", "defense_buff_ultimate":
			print("%s применил бафф!" % caster_name)
			for res in result.get("results", []):
				var target_name = res.get("target", null)
				if target_name:
					target_name = target_name.character_name
				if res.get("stat", "") == "crit":
					print("  - %s: +%d%% крита, +%d%% крит урона на %d ходов" % [
						target_name,
						int(res.get("crit_chance", 0.0) * 100),
						int(res.get("crit_damage", 0.0) * 100),
						res.get("duration", 0)
					])
				else:
					print("  - %s: +%d к %s на %d ходов" % [
						target_name,
						res.get("value", 0),
						res.get("stat", ""),
						res.get("duration", 0)
					])
	
	# Выводим состояние HP всех персонажей
	print_battle_status()

## Выводит текущее состояние боя
func print_battle_status():
	print("\n=== Состояние боя ===")
	print("Команда игрока:")
	for character in player_party:
		if character.is_alive():
			var ult_status = " [УЛЬТА ГОТОВА!]" if character.is_ultimate_ready() else " [Ульта: %d%%]" % int(character.get_ultimate_percentage() * 100)
			print("  %s: HP %d/%d%s" % [character.character_name, character.current_hp, character.max_hp, ult_status])
		else:
			print("  %s: МЁРТВ" % character.character_name)
	
	print("Враги:")
	for character in enemy_party:
		if character.is_alive():
			print("  %s: HP %d/%d" % [character.character_name, character.current_hp, character.max_hp])
		else:
			print("  %s: МЁРТВ" % character.character_name)
	print("==================\n")

## Получает очередь следующих ходов (для визуализации)
## Возвращает массив имён персонажей в порядке ходов
func get_turn_order_preview(count: int = 6) -> Array[String]:
	var preview: Array[String] = []
	var start_index = current_character_index
	
	for i in range(count):
		var index = (start_index + i) % all_characters.size()
		if index < all_characters.size():
			var character = all_characters[index]
			if character.is_alive():
				var display_name = character.character_name
				# Добавляем индикатор баффа скорости
				if character.has_speed_buff():
					display_name += " ↑"
				preview.append(display_name)
	
	return preview

## Проверяет условия окончания боя
func check_battle_end() -> bool:
	var all_enemies_dead = enemy_party.all(func(enemy): return not enemy.is_alive())
	var all_players_dead = player_party.all(func(player_character): return not player_character.is_alive())
	
	if all_enemies_dead:
		battle_state = BattleState.VICTORY
		battle_ended.emit(true)
		print("ПОБЕДА!")
		return true
	
	if all_players_dead:
		battle_state = BattleState.DEFEAT
		battle_ended.emit(false)
		print("ПОРАЖЕНИЕ!")
		return true
	
	return false
