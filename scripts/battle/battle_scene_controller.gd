## Контроллер визуальной сцены боя
## Связывает BattleManager с визуальными элементами на сцене
class_name BattleSceneController
extends Node

## Ссылки на визуальные представления персонажей
var character_visuals: Dictionary = {}  # Character -> Node3D

## Ссылки на UI элементы
@onready var battle_manager: BattleManager = $"../BattleManager"
@onready var turn_label: Label = $"../UI/BattleInfo/TurnLabel"
@onready var action_label: Label = $"../UI/BattleInfo/ActionLabel"
@onready var turn_order_label: Label = null  # Будет создан динамически
@onready var player_status_container: VBoxContainer = $"../UI/PlayerStatus"
@onready var enemy_status_container: VBoxContainer = $"../UI/EnemyStatus"
@onready var battle_ui_controller: Node = $"../UI/BattleUIController"

## Контейнеры для персонажей на сцене
@onready var player_party_container: Node3D = $"../PlayerParty"
@onready var enemy_party_container: Node3D = $"../EnemyParty"

## Словарь для хранения UI элементов статусов персонажей
var character_ui_elements: Dictionary = {}  # Character -> {hp_bar, ult_bar, label}

func _ready():
	# Подключаем сигналы BattleManager
	if battle_manager:
		battle_manager.battle_started.connect(_on_battle_started)
		battle_manager.turn_started.connect(_on_turn_started)
		battle_manager.action_executed.connect(_on_action_executed)
		battle_manager.battle_ended.connect(_on_battle_ended)
	
	# Подключаем UI контроллер к BattleManager
	if battle_ui_controller and battle_ui_controller is BattleUIController and battle_manager:
		(battle_ui_controller as BattleUIController).battle_manager = battle_manager
	
	# Создаём Label для очереди ходов
	create_turn_order_label()

## Обработчик начала боя - создаём визуальные представления персонажей
func _on_battle_started():
	# Обновляем очередь ходов
	update_turn_order_display()
	
	# Очищаем старые визуальные элементы
	clear_visuals()
	
	# Создаём визуальные представления для команды игрока
	for i in range(battle_manager.player_party.size()):
		var character = battle_manager.player_party[i]
		create_character_visual(character, player_party_container, i, false)
		create_character_ui(character, player_status_container, i)
	
	# Создаём визуальные представления для врагов
	for i in range(battle_manager.enemy_party.size()):
		var character = battle_manager.enemy_party[i]
		create_character_visual(character, enemy_party_container, i, true)
		create_character_ui(character, enemy_status_container, i)
	
	turn_label.text = "Бой начался!"

## Создаёт визуальное представление персонажа (простой куб/цилиндр)
func create_character_visual(character: Character, parent: Node3D, index: int, is_enemy: bool):
	var visual = MeshInstance3D.new()
	visual.name = character.character_name
	
	# Создаём простой куб для персонажа
	var mesh = BoxMesh.new()
	mesh.size = Vector3(0.8, 1.5, 0.8)
	visual.mesh = mesh
	
	# Создаём материал с цветом
	var material = StandardMaterial3D.new()
	if is_enemy:
		material.albedo_color = Color.RED
	else:
		material.albedo_color = Color.BLUE
	visual.material_override = material
	
	# Позиционируем персонажей в ряд
	var spacing = 1.5
	var offset = (index - (parent.get_child_count()) / 2.0) * spacing
	visual.position = Vector3(offset, 0.75, 0)
	
	parent.add_child(visual)
	character_visuals[character] = visual
	
	# Добавляем Label3D с именем над персонажем (если доступен в Godot 4.5)
	# Имена также отображаются в UI, так что это опционально
	if ClassDB.class_exists("Label3D"):
		var name_label = Label3D.new()
		name_label.text = character.character_name
		name_label.billboard = 1
		name_label.position = Vector3(0, 1.0, 0)
		name_label.font_size = 16
		visual.add_child(name_label)

## Создаёт UI элементы для отображения статуса персонажа
func create_character_ui(character: Character, container: VBoxContainer, index: int):
	# Используем существующие элементы или создаём новые
	var status_container: HBoxContainer
	var hp_bar: ProgressBar
	var ult_bar: ProgressBar
	var name_label: Label
	
	# Проверяем, есть ли уже готовый контейнер в сцене
	if index < container.get_child_count():
		var existing_container = container.get_child(index)
		if existing_container is HBoxContainer:
			status_container = existing_container as HBoxContainer
			
			# Получаем существующие элементы (могут быть не все)
			if status_container.get_child_count() > 0:
				name_label = status_container.get_child(0) as Label
			if status_container.get_child_count() > 1:
				hp_bar = status_container.get_child(1) as ProgressBar
			if status_container.get_child_count() > 2:
				ult_bar = status_container.get_child(2) as ProgressBar
			
			# Создаём недостающие элементы
			if not name_label:
				name_label = Label.new()
				name_label.custom_minimum_size = Vector2(100, 0)
				status_container.add_child(name_label)
			if not hp_bar:
				hp_bar = ProgressBar.new()
				hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				status_container.add_child(hp_bar)
			if not ult_bar:
				ult_bar = ProgressBar.new()
				ult_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				status_container.add_child(ult_bar)
	
	# Если контейнер не найден, создаём новый
	if not status_container:
		status_container = HBoxContainer.new()
		name_label = Label.new()
		hp_bar = ProgressBar.new()
		ult_bar = ProgressBar.new()
		
		name_label.custom_minimum_size = Vector2(100, 0)
		hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ult_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		status_container.add_child(name_label)
		status_container.add_child(hp_bar)
		status_container.add_child(ult_bar)
		
		# Добавляем в контейнер, если его там ещё нет
		if status_container.get_parent() != container:
			container.add_child(status_container)
	
	# Убеждаемся, что все элементы не null перед использованием
	if not name_label or not hp_bar or not ult_bar:
		push_error("Не удалось создать UI элементы для персонажа: %s" % character.character_name)
		return
	
	name_label.text = character.character_name + ":"
	hp_bar.max_value = float(character.max_hp)
	hp_bar.value = float(character.current_hp)
	hp_bar.show_percentage = false
	
	ult_bar.max_value = 100.0
	ult_bar.value = 0.0
	ult_bar.show_percentage = false
	
	# Настраиваем цвета
	hp_bar.modulate = Color.GREEN
	ult_bar.modulate = Color.YELLOW
	
	character_ui_elements[character] = {
		"hp_bar": hp_bar,
		"ult_bar": ult_bar,
		"label": name_label
	}

## Обработчик начала хода
func _on_turn_started(character: Character):
	turn_label.text = "Ход: %s" % character.character_name
	
	# Обновляем очередь ходов
	update_turn_order_display()
	
	# Подсвечиваем текущего персонажа
	update_character_highlight(character)
	
	# Если это персонаж игрока, показываем UI выбора действий
	if not character.is_enemy and battle_ui_controller and battle_ui_controller is BattleUIController:
		(battle_ui_controller as BattleUIController).show_action_selection(character)

## Обновляет подсветку текущего персонажа
func update_character_highlight(current_character: Character):
	for character in character_visuals.keys():
		var visual = character_visuals[character]
		if visual:
			var material = visual.material_override as StandardMaterial3D
			if material:
				if character == current_character:
					# Подсвечиваем текущего персонажа
					material.emission_enabled = true
					material.emission = Color.WHITE * 0.5
				else:
					material.emission_enabled = false

## Обработчик выполненного действия
func _on_action_executed(result: Dictionary):
	if not result.has("success") or not result.success:
		return
	
	var caster = result.get("caster", null)
	if not caster:
		return
	
	# Скрываем UI выбора действий после выполнения
	if battle_ui_controller and battle_ui_controller is BattleUIController and not caster.is_enemy:
		(battle_ui_controller as BattleUIController).hide_action_selection()
	
	# Обновляем UI всех затронутых персонажей
	update_character_ui(caster)
	
	match result.get("type", ""):
		"damage":
			var target = result.get("target", null)
			if target:
				update_character_ui(target)
				# Простая анимация получения урона
				animate_damage(target)
			action_label.text = "%s нанёс %d урона" % [caster.character_name, result.get("damage", 0)]
		
		"heal":
			var target = result.get("target", null)
			if target:
				update_character_ui(target)
			action_label.text = "%s вылечил %d HP" % [caster.character_name, result.get("healed", 0)]
		
		"heal_all", "heal_all_ultimate":
			for res in result.get("results", []):
				var target = res.get("target", null)
				if target:
					update_character_ui(target)
			action_label.text = "%s использовал массовое исцеление!" % caster.character_name
		
		"shield":
			var target = result.get("target", null)
			if target:
				update_character_ui(target)
			action_label.text = "%s наложил щит!" % caster.character_name
		
		"aoe_attack_ultimate":
			for res in result.get("results", []):
				var target = res.get("target", null)
				if target:
					update_character_ui(target)
					animate_damage(target)
			action_label.text = "%s использовал массовую атаку!" % caster.character_name
		
		"speed_buff", "speed_buff_ultimate":
			for res in result.get("results", []):
				var target = res.get("target", null)
				if target:
					update_character_ui(target)
			action_label.text = "%s применил бафф скорости!" % caster.character_name
			# Обновляем очередь ходов после применения баффа
			update_turn_order_display()

## Обновляет UI персонажа (HP и ульту)
func update_character_ui(character: Character):
	if not character_ui_elements.has(character):
		return
	
	var ui = character_ui_elements[character]
	ui.hp_bar.value = character.current_hp
	ui.ult_bar.value = character.get_ultimate_percentage() * 100
	
	# Обновляем цвет HP бара в зависимости от процента HP
	var hp_percent = character.get_hp_percentage()
	if hp_percent > 0.6:
		ui.hp_bar.modulate = Color.GREEN
	elif hp_percent > 0.3:
		ui.hp_bar.modulate = Color.YELLOW
	else:
		ui.hp_bar.modulate = Color.RED

## Простая анимация получения урона (покачивание)
func animate_damage(character: Character):
	if not character_visuals.has(character):
		return
	
	var visual = character_visuals[character]
	if not visual:
		return
	
	# Простая твин-анимация покачивания
	var tween = create_tween()
	var original_pos = visual.position
	tween.tween_property(visual, "position", original_pos + Vector3(0.2, 0, 0), 0.1)
	tween.tween_property(visual, "position", original_pos - Vector3(0.2, 0, 0), 0.1)
	tween.tween_property(visual, "position", original_pos, 0.1)

## Обработчик окончания боя
func _on_battle_ended(victory: bool):
	if victory:
		turn_label.text = "ПОБЕДА!"
		action_label.text = "Все враги побеждены!"
	else:
		turn_label.text = "ПОРАЖЕНИЕ"
		action_label.text = "Команда повержена..."

## Создаёт Label для отображения очереди ходов
func create_turn_order_label():
	if not battle_manager:
		return
	
	# Пытаемся найти BattleInfo контейнер
	var battle_info = get_node_or_null("../UI/BattleInfo")
	if not battle_info:
		return
	
	# Создаём Label для очереди ходов
	turn_order_label = Label.new()
	turn_order_label.name = "TurnOrderLabel"
	turn_order_label.text = "Очередь: Загрузка..."
	turn_order_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	# Добавляем после ActionLabel
	var action_label_node = battle_info.get_node_or_null("ActionLabel")
	if action_label_node:
		battle_info.add_child(turn_order_label)
		battle_info.move_child(turn_order_label, action_label_node.get_index() + 1)
	else:
		battle_info.add_child(turn_order_label)

## Обновляет отображение очереди ходов
func update_turn_order_display():
	if not turn_order_label or not battle_manager:
		return
	
	var order = battle_manager.get_turn_order_preview(6)
	if order.is_empty():
		turn_order_label.text = "Очередь: Нет персонажей"
		return
	
	var order_text = "Очередь: " + ", ".join(order)
	turn_order_label.text = order_text

## Очищает визуальные элементы
func clear_visuals():
	for visual in character_visuals.values():
		if visual:
			visual.queue_free()
	character_visuals.clear()
	character_ui_elements.clear()
