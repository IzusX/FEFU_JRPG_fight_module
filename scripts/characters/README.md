# Система персонажей и команды

## Обзор

Система разделена на несколько компонентов:

1. **CharacterData** - Resource класс для хранения данных персонажа
2. **PlayableCharacters** - Список всех играбельных персонажей
3. **EnemyMobs** - Список всех враждебных мобов
4. **CharacterDatabase** - Singleton для доступа к данным персонажей
5. **PartyManager** - Singleton для управления командой и доступными персонажами

## Структура файлов

```
scripts/characters/
├── character.gd              # Базовый класс персонажа (уже существовал)
├── character_data.gd         # Resource для хранения данных персонажа
├── playable_characters.gd    # Список играбельных персонажей
├── enemy_mobs.gd             # Список враждебных мобов
├── character_database.gd     # Singleton: доступ к данным
└── party_manager.gd          # Singleton: управление командой
```

## Использование

### Добавление нового персонажа

1. Откройте `playable_characters.gd`
2. В методе `_init()` создайте новый `CharacterData`:

```gdscript
var new_character = CharacterData.new()
new_character.character_id = "unique_id"
new_character.character_name = "Имя персонажа"
# ... установите все статы и навыки
playable_characters.add_character(new_character)
```

### Добавление нового моба

Аналогично, но в `enemy_mobs.gd`:

```gdscript
var new_mob = CharacterData.new()
new_mob.character_id = "mob_unique_id"
# ... установите все статы и навыки
enemy_mobs.add_mob(new_mob)
```

### Получение персонажа для боя

```gdscript
# Получить экземпляр играбельного персонажа
var character = CharacterDatabase.instance.create_playable_character_instance("fighter_01")

# Получить экземпляр моба
var enemy = CharacterDatabase.instance.create_enemy_mob_instance("mob_weak_01")
```

### Управление командой

```gdscript
# Получить текущую команду
var party = PartyManager.instance.get_current_party()

# Разблокировать персонажа
PartyManager.instance.unlock_character("fighter_01")

# Добавить в команду
PartyManager.instance.add_to_party("fighter_01")

# Удалить из команды
PartyManager.instance.remove_from_party("fighter_01")

# Заменить персонажа
PartyManager.instance.replace_in_party("old_id", "new_id")
```

### Случайные встречи с играбельными персонажами

Играбельные персонажи могут появляться как враги, если у них установлено:
- `can_appear_as_enemy = true`
- `random_encounter_chance > 0.0` (шанс появления в случайном бою)
- `recruitment_chance > 0.0` (шанс присоединения после победы)

```gdscript
# Получить случайного играбельного персонажа для встречи
var enemy_char_data = CharacterDatabase.instance.get_random_playable_character_for_encounter()
if enemy_char_data:
	var enemy = enemy_char_data.create_enemy_instance()
	# Использовать в бою...
	
	# После победы проверить рекрутинг
	PartyManager.instance.handle_battle_victory(enemy_char_data.character_id)
```

## Автоматическое обновление

При добавлении новых персонажей в `playable_characters.gd` или `enemy_mobs.gd`:
- Они автоматически доступны через `CharacterDatabase`
- НО они НЕ автоматически разблокируются для игрока
- Разблокировка происходит через `PartyManager.unlock_character()` или автоматически после победы

## Добавление новых навыков

**Важно:** При добавлении нового типа навыка нужно зарегистрировать его в `SkillFactory`!

**Что нужно сделать:**
1. Создайте новый класс навыка, наследующийся от `BaseSkill` (или его подклассов)
2. Убедитесь, что класс имеет `class_name` (например, `class_name MyNewSkill`)
3. Зарегистрируйте класс в `SkillFactory.skill_classes` (файл `scripts/skills/skill_factory.gd`):
   ```gdscript
   static var skill_classes: Dictionary = {
	   # ... существующие навыки ...
	   "MyNewSkill": MyNewSkill,  # Добавьте эту строку
   }
   ```
4. Добавьте навык в данные персонажа, указав `"type": "MyNewSkill"` в словаре данных

**Пример:**
```gdscript
# В skill_factory.gd - добавить в словарь skill_classes
"MyNewSkill": MyNewSkill,

# В playable_characters.gd
fighter.special_action_data = {
	"type": "MyNewSkill",
	"custom_property": 100,
	"skill_name": "Новый навык",
	"skill_description": "Описание"
}
```

Все свойства из словаря автоматически применятся к навыку!

## Стартовая команда

Стартовая команда настраивается в `PartyManager.initialize_starting_party()`. По умолчанию добавляются:
- `fighter_01` (Герой-Боец)
- `support_01` (Поддержка)

## Сигналы

`PartyManager` эмитит сигналы:
- `party_changed` - когда команда изменяется
- `character_unlocked` - когда персонаж разблокирован

Подпишитесь на них для обновления UI:

```gdscript
PartyManager.instance.party_changed.connect(_on_party_changed)
PartyManager.instance.character_unlocked.connect(_on_character_unlocked)
```
