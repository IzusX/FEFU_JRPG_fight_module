## Тестовый скрипт для проверки боевой системы
## Использует новую систему персонажей через CharacterDatabase
extends Node

var battle_manager: BattleManager

func _ready():
	# Ждём следующего кадра, чтобы убедиться, что все узлы загружены
	await get_tree().process_frame
	
	# Получаем BattleManager из инстанса BattleScene
	# BattleScene - это инстанс PackedScene, поэтому используем правильный путь
	var battle_scene = get_node_or_null("BattleScene")
	if not battle_scene:
		# Пробуем альтернативный путь
		battle_scene = get_node_or_null("../BattleScene")
	
	if battle_scene:
		battle_manager = battle_scene.get_node_or_null("BattleManager")
	
	if not battle_manager:
		push_error("BattleManager не найден! Проверьте структуру сцены.")
		print("Попытка найти BattleScene...")
		print("Доступные дочерние узлы: ", get_children())
		return
	
	# Проверяем, что CharacterDatabase и PartyManager загружены
	if not CharacterDatabase.instance:
		push_error("CharacterDatabase не найден! Убедитесь, что он добавлен в autoload.")
		return
	if not PartyManager.instance:
		push_error("PartyManager не найден! Убедитесь, что он добавлен в autoload.")
		return
	
	# Получаем команду игрока из PartyManager
	var player_party: Array[Character] = PartyManager.instance.get_current_party()
	
	# Если по какой-то причине команда пустая, пробуем создать базовых персонажей
	if player_party.is_empty():
		var fallback1 = CharacterDatabase.instance.create_playable_character_instance("fighter_01")
		var fallback2 = CharacterDatabase.instance.create_playable_character_instance("support_01")
		if fallback1: player_party.append(fallback1)
		if fallback2: player_party.append(fallback2)
	
	if player_party.is_empty():
		push_error("Не удалось получить команду игрока из PartyManager!")
		return
	
	# Создаём врагов через новую систему
	var enemy1 = CharacterDatabase.instance.create_enemy_mob_instance("mob_weak_01")
	var enemy2 = CharacterDatabase.instance.create_enemy_mob_instance("mob_medium_01")
	
	if not enemy1 or not enemy2:
		push_error("Не удалось создать врагов! Проверьте, что они есть в базе данных.")
		return
	
	# Добавляем персонажей как дочерние узлы, чтобы они не удалялись сборщиком мусора
	for p in player_party:
		add_child(p)
	add_child(enemy1)
	add_child(enemy2)
	
	# Запускаем бой
	battle_manager.start_battle(player_party, [enemy1, enemy2])
	
	# Подключаем сигналы для тестирования
	battle_manager.turn_started.connect(_on_turn_started)
	battle_manager.action_executed.connect(_on_action_executed)
	battle_manager.battle_ended.connect(_on_battle_ended)

## Старые методы создания персонажей удалены
## Теперь используется новая система через CharacterDatabase
## Персонажи создаются из данных в playable_characters.gd и enemy_mobs.gd

## Обработчик начала хода
func _on_turn_started(character: Character):
	print("\n>>> Ход: %s" % character.character_name)

## Обработчик выполненного действия
func _on_action_executed(_result: Dictionary):
	pass  # Уже обрабатывается в BattleManager

## Обработчик окончания боя
func _on_battle_ended(victory: bool):
	if victory:
		print("\n🎉 ПОБЕДА! Боевая система работает!")
	else:
		print("\n💀 Поражение... Но система работает!")
