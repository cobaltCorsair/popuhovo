# Попухово (Puff Pixel) — Godot 4 Project

Уютный 2D pixel-art life-sim и приключение по вселенной Попухандии.  
Вертикальный срез **v0.1**: дворик на улице Хозяйской (Малыш-протагонист, Снежинка, Королевский попух, Дикий трепух, кусты ягод и горячая ванночка).

## Запуск проекта

1. Откройте **Godot 4** (`/Applications/Godot.app`).
2. Нажмите **Import** → выберите [project.godot](project.godot).
3. Нажмите **F5** (Play) для запуска `scenes/Main.tscn`.

Или из терминала:
```bash
godot --path .
```

## Управление (v0.1)

| Клавиша | Действие |
| :--- | :--- |
| `W A S D` / Стрелки | Перемещение (8 направлений) |
| `Space` | **Попушиться! / Пискнуть!** (соседи пищат в ответ) |
| `E` / `Enter` | Взаимодействие (поговорить, собрать ягоду, помыться / помыть трепуха) |
| `1` | Съесть собранную ягоду (проверка правила «3 фрукта подряд») |
| `N` | Переключить **День ↔ Ночь** (для быстрого теста светлячков и свечения) |
| `F5` / `F9` | Быстрое сохранение / загрузка (`user://popuhovo_save.json`) |

## Структура проекта

```text
puff_pixel/
├── assets/
│   ├── original/          # Чистые авторские/процедурные ассеты (готовы к релизу)
│   └── placeholder/       # Временные стартовые тайлсеты (заменяются до релиза)
├── data/                  # Data-driven конфиги (персонажи, предметы, диалоги, карты)
├── localization/          # Таблица переводов strings.csv (ru / en)
├── shaders/               # GLSL-шейдеры (palette_swap, wind_sway)
├── src/
│   ├── autoload/          # EventBus, DataRegistry, TimeSystem, FluffSystem, SaveSystem
│   ├── entities/          # PlayerPopushok, NpcPopushok, BerryBush, WashTub, PopushokVisual
│   ├── world/             # HozyaiskayaYard (генерация TileMapLayer + окружение)
│   └── ui/                # Hud, DialogueBox
├── scenes/                # Main.tscn
├── docs/                  # Документация, решения канона, референсы (.gdignore)
└── tools/                 # Python-генератор спрайтов и веб-превью (.gdignore)
```

## Как подменить стартовый тайлсет на Sprout Lands / Serene Village / свой арт

1. Положите новый PNG-тайлсет (`16×16` сетка) в `assets/placeholder/tiles/` (или в `assets/original/tiles/` для финальной графики).
2. Сохраните порядок тайлов из [assets/placeholder/tiles/README.md](assets/placeholder/tiles/README.md) (или обновите координаты атласа в `src/world/HozyaiskayaYard.gd`).
3. Ни карты, ни логика игры не требуют переписывания.
