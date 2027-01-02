# Архив неиспользуемых ассетов и исходников «Попухово»

Дата переноса: `2027-01-02`
Внешнее хранилище: `/Volumes/Диск D/Попухово_архив_ассетов/`
Всего освобождено на основном диске: **605.52 МБ** (при полной побайтовой проверке копий перед удалением).

> **Важно:** ни один из перенесённых файлов не используется игрой. Все **167/167** рабочих MP3-файлов игры в `assets/original/audio/`, все спрайты `assets/placeholder/glade_nest/` и 6 файлов плейсхолдеров для `src/world/HozyaiskayaYard.gd` остались в проекте нетронутыми.

## Что перенесено

| Подпапка на `Диск D` | Исходный путь | Файлов | Размер | Описание |
|---|---|---:|---:|---|
| `puff_pixel_archive_assets/` | `puff_pixel/archive_assets/` | 13 | 173.73 МБ | 12 сырых `.zip`-архивов ассет-паков (`Ninja Adventure`, `Plant Animations`, `Mossy Assets`, `Mana Seed`, `Slimes`, `BlueWizard`, `Serene Village`, `Sprout Lands`, `mystic_woods`, `pixelfood` и др.) |
| `puff_pixel_unused_assets/` | `puff_pixel/assets/` | 319 (+310 `.import` удалено) | 14.27 МБ | Неиспользуемые плейсхолдеры (`ninja_adventure/`, `mana_seed/`, `tiles/`, неиспользуемые части `pixel_food/`, `mystic_woods/`, `sprout_lands/`, `serene_village/`), 35 выведенных `assets/original/puhflix/anim_*.png` и 7 неиспользуемых PNG (`mw12_fair_awning.png`, `mw8_wigwam_hut.png`, `museum_center_runner.png`, `museum_stanchion_pair.png`, `otsi_crowned_48x64.png`, `wash_tub_32x32.png`, `ui_medallion_frame.png`) |
| `popugotchi_suno_audio/` | `popugotchi/assets/audio/` | 282 | 417.52 МБ | Архив исходных скачанных Suno-треков (v1/v2) + копия `AUDIO_CATALOG.md`. В `popugotchi/assets/audio/` оставлены `AUDIO_CATALOG.md` и файл-указатель `MOVED_TO_DISK_D.txt`. |

## Что оставлено в `assets/placeholder/` (используется игрой)
- `assets/placeholder/glade_nest/**` — деревья, домики, кусты и локации долины
- `assets/placeholder/serene_village/Serene_Village_16x16.png`
- `assets/placeholder/serene_village/Animated stuff/campfire_16x16.png`
- `assets/placeholder/serene_village/Animated stuff/water_waves_16x16.png`
- `assets/placeholder/sprout_lands/Characters/Egg_And_Nest.png`
- `assets/placeholder/mystic_woods/sprites/tilesets/water_lillies.png`
- `assets/placeholder/pixel_food/06_apple_pie_dish.png`

## Как вернуть любой файл обратно
Скопируйте нужный файл из `/Volumes/Диск D/Попухово_архив_ассетов/puff_pixel_unused_assets/<относительный_путь>` обратно в `puff_pixel/<относительный_путь>` (структура папок сохранена 1-в-1) и выполните:
```bash
godot --headless --path /Users/anakizilova/Downloads/Development/puff_pixel --import --quit
```
