## Фабрика навыков
## Создаёт экземпляры навыков из данных
## Расширяемая система - новые навыки регистрируются в словаре skill_classes
class_name SkillFactory
extends RefCounted

## Словарь маппинга имени класса на класс для создания навыков
## При добавлении нового навыка нужно добавить его сюда
static var skill_classes: Dictionary = {
	"BasicAttackSkill": BasicAttackSkill,
	"AttackSpecialSkill": AttackSpecialSkill,
	"HealSingleSkill": HealSingleSkill,
	"HealAllSkill": HealAllSkill,
	"ShieldSkill": ShieldSkill,
	"AoEAttackUltimate": AoEAttackUltimate,
	"HealAllUltimate": HealAllUltimate,
	"SpeedBuffSkill": SpeedBuffSkill,
	"SpeedBuffUltimate": SpeedBuffUltimate,
	"AttackBuffSkill": AttackBuffSkill,
	"DefenseBuffSkill": DefenseBuffSkill,
	"CritBuffSkill": CritBuffSkill,
	"AttackBuffUltimate": AttackBuffUltimate,
	"DefenseBuffUltimate": DefenseBuffUltimate,
}

## Регистрирует новый тип навыка в фабрике
## Вызывайте этот метод при добавлении нового навыка
## skill_class должен быть классом (например, BasicAttackSkill), а не экземпляром
static func register_skill_class(class_name_str: String, skill_class):
	skill_classes[class_name_str] = skill_class

## Создаёт навык из словаря данных
static func create_skill_from_data(skill_data: Dictionary) -> BaseSkill:
	if skill_data.is_empty():
		return null
	
	var skill_type_name = skill_data.get("type", "")
	if skill_type_name.is_empty():
		push_error("SkillFactory: тип навыка не указан в данных!")
		return null
	
	# Получаем класс из словаря
	if not skill_classes.has(skill_type_name):
		push_error("SkillFactory: неизвестный тип навыка '%s'. Зарегистрируйте его через register_skill_class()." % skill_type_name)
		return null
	
	var skill_class = skill_classes[skill_type_name]
	
	# Создаём экземпляр навыка
	var skill = skill_class.new()
	
	if not skill is BaseSkill:
		push_error("SkillFactory: класс '%s' не является наследником BaseSkill!" % skill_type_name)
		return null
	
	# Применяем свойства из данных к навыку
	apply_skill_properties(skill, skill_data)
	
	return skill

## Применяет свойства из словаря данных к навыку
## Автоматически устанавливает все свойства, которые есть в данных
static func apply_skill_properties(skill: BaseSkill, skill_data: Dictionary):
	# Устанавливаем все свойства из данных
	for key in skill_data.keys():
		# Пропускаем служебное поле "type"
		if key == "type":
			continue
		
		# Устанавливаем свойство (set() безопасен - не выбросит ошибку, если свойства нет)
		skill.set(key, skill_data[key])
