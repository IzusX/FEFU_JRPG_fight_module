## Контроллер UI для выбора действий в бою
## Управляет кнопками и обработкой клавиатуры
class_name BattleUIController
extends Control

## Ссылки на кнопки
@onready var basic_attack_button: Button = $ActionPanel/VBoxContainer/BasicAttackButton
@onready var special_action_button: Button = $ActionPanel/VBoxContainer/SpecialActionButton
@onready var ultimate_button: Button = $ActionPanel/VBoxContainer/UltimateButton
@onready var cancel_button: Button = $ActionPanel/VBoxContainer/CancelButton

## Панель выбора действий
@onready var action_panel: Panel = $ActionPanel

## Панель выбора целей
@onready var target_selection_panel: Panel = $TargetSelectionPanel
@onready var target_info_label: Label = $TargetSelectionPanel/TargetInfoLabel

## Ссылка на BattleManager
var battle_manager: BattleManager

## Текущий выбранный навык
var selected_skill: BaseSkill = null

## Доступные цели для текущего навыка
var available_targets: Array[Character] = []
var current_target_index: int = 0

## Текущий действующий персонаж
var current_character: Character = null

## Состояние UI
enum UIState {
	HIDDEN,
	SELECTING_ACTION,
	SELECTING_TARGET
}

var ui_state: UIState = UIState.HIDDEN

func _ready():
	# Скрываем панели по умолчанию
	action_panel.visible = false
	target_selection_panel.visible = false
	
	# Подключаем кнопки
	if basic_attack_button:
		basic_attack_button.pressed.connect(_on_basic_attack_pressed)
	if special_action_button:
		special_action_button.pressed.connect(_on_special_action_pressed)
	if ultimate_button:
		ultimate_button.pressed.connect(_on_ultimate_pressed)
	if cancel_button:
		cancel_button.pressed.connect(_on_cancel_pressed)

func _input(event):
	if ui_state == UIState.HIDDEN:
		return
	
	# Обработка клавиатуры для выбора действий
	if ui_state == UIState.SELECTING_ACTION:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("attack_1"):
			_on_basic_attack_pressed()
		elif event.is_action_pressed("special_2"):
			_on_special_action_pressed()
		elif event.is_action_pressed("ultimate_3"):
			_on_ultimate_pressed()
		elif event.is_action_pressed("ui_cancel"):
			_on_cancel_pressed()
	
	# Обработка выбора целей (A/D)
	elif ui_state == UIState.SELECTING_TARGET:
		if event.is_action_pressed("select_target_left"):
			select_previous_target()
		elif event.is_action_pressed("select_target_right"):
			select_next_target()
		elif event.is_action_pressed("ui_accept"):
			confirm_target_selection()
		elif event.is_action_pressed("ui_cancel"):
			cancel_target_selection()

## Показывает панель выбора действий
func show_action_selection(character: Character):
	if not battle_manager:
		return
	
	current_character = character
	ui_state = UIState.SELECTING_ACTION
	
	# Обновляем кнопки в зависимости от доступности навыков
	update_action_buttons()
	
	action_panel.visible = true
	target_selection_panel.visible = false

## Скрывает панель выбора действий
func hide_action_selection():
	ui_state = UIState.HIDDEN
	action_panel.visible = false
	target_selection_panel.visible = false
	selected_skill = null
	current_character = null

## Обновляет состояние кнопок действий
func update_action_buttons():
	if not current_character:
		return
	
	# Обычная атака всегда доступна
	if basic_attack_button:
		basic_attack_button.disabled = false
		basic_attack_button.text = "1. " + (current_character.basic_attack.skill_name if current_character.basic_attack else "Атака")
	
	# Особое действие
	if special_action_button:
		special_action_button.disabled = false
		special_action_button.text = "2. " + (current_character.special_action.skill_name if current_character.special_action else "Особое")
	
	# Ульта
	if ultimate_button:
		var is_ready = current_character.is_ultimate_ready()
		ultimate_button.disabled = not is_ready
		if is_ready and current_character.ultimate:
			ultimate_button.text = "3. " + current_character.ultimate.skill_name + " [ГОТОВА!]"
		else:
			var ult_percent = int(current_character.get_ultimate_percentage() * 100)
			ultimate_button.text = "3. Ульта [%d%%]" % ult_percent

## Обработчик нажатия на обычную атаку
func _on_basic_attack_pressed():
	if not current_character or not current_character.basic_attack:
		return
	
	selected_skill = current_character.basic_attack
	show_target_selection()

## Обработчик нажатия на особое действие
func _on_special_action_pressed():
	if not current_character or not current_character.special_action:
		return
	
	selected_skill = current_character.special_action
	show_target_selection()

## Обработчик нажатия на ульту
func _on_ultimate_pressed():
	if not current_character or not current_character.ultimate:
		return
	
	if not current_character.is_ultimate_ready():
		return
	
	selected_skill = current_character.ultimate
	show_target_selection()

## Обработчик отмены
func _on_cancel_pressed():
	if ui_state == UIState.SELECTING_TARGET:
		cancel_target_selection()
	else:
		hide_action_selection()

## Показывает панель выбора целей
func show_target_selection():
	if not selected_skill or not current_character or not battle_manager:
		return
	
	ui_state = UIState.SELECTING_TARGET
	
	# Получаем возможные цели
	available_targets = selected_skill.get_possible_targets(
		current_character,
		battle_manager.enemy_party,
		battle_manager.player_party
	)
	
	if available_targets.is_empty():
		# Если нет целей, используем навык без выбора цели
		execute_action_with_targets([])
		return
	
	# Выбираем первую цель по умолчанию
	current_target_index = 0
	update_target_display()
	
	action_panel.visible = false
	target_selection_panel.visible = true

## Обновляет отображение выбранной цели
func update_target_display():
	if available_targets.is_empty():
		return
	
	var target = available_targets[current_target_index]
	if target_info_label:
		target_info_label.text = "Цель: %s (HP: %d/%d)\n[A/D - выбор, Enter - подтвердить, Esc - отмена]" % [
			target.character_name,
			target.current_hp,
			target.max_hp
		]
	
	# Подсвечиваем выбранную цель (можно добавить визуальную подсветку позже)
	highlight_target(target)

## Подсвечивает выбранную цель
func highlight_target(_target: Character):
	# Здесь можно добавить визуальную подсветку цели
	# Пока просто обновляем текст
	pass

## Выбирает следующую цель
func select_next_target():
	if available_targets.is_empty():
		return
	
	current_target_index = (current_target_index + 1) % available_targets.size()
	update_target_display()

## Выбирает предыдущую цель
func select_previous_target():
	if available_targets.is_empty():
		return
	
	current_target_index = (current_target_index - 1 + available_targets.size()) % available_targets.size()
	update_target_display()

## Подтверждает выбор цели
func confirm_target_selection():
	if available_targets.is_empty():
		execute_action_with_targets([])
		return
	
	var selected_targets: Array[Character] = []
	
	# Определяем, сколько целей нужно (один или все)
	if selected_skill.skill_type == BaseSkill.SkillType.BASIC_ATTACK:
		# Обычная атака - одна цель
		selected_targets = [available_targets[current_target_index]]
	elif selected_skill.skill_type == BaseSkill.SkillType.ULTIMATE:
		# Ульты могут быть на одного или всех
		# Проверяем тип ульты
		if selected_skill is AoEAttackUltimate:
			# AoE - все враги
			selected_targets = available_targets.duplicate()
		elif selected_skill is HealAllUltimate:
			# Массовый хил - все союзники
			selected_targets = available_targets.duplicate()
		else:
			# Одна цель
			selected_targets = [available_targets[current_target_index]]
	else:
		# Особые действия
		if selected_skill is HealAllSkill:
			# Массовый хил - все союзники
			selected_targets = available_targets.duplicate()
		else:
			# Одна цель
			selected_targets = [available_targets[current_target_index]]
	
	execute_action_with_targets(selected_targets)

## Отменяет выбор цели
func cancel_target_selection():
	ui_state = UIState.SELECTING_ACTION
	target_selection_panel.visible = false
	action_panel.visible = true
	selected_skill = null

## Выполняет действие с выбранными целями
func execute_action_with_targets(targets: Array[Character]):
	if not battle_manager or not current_character or not selected_skill:
		return
	
	battle_manager.select_action_for_current_character(selected_skill, targets)
	hide_action_selection()
