# Реестр ассетов и лицензий (Commercial Hygiene)

Цель файла: гарантировать юридическую чистоту перед коммерческим релизом (Steam / itch.io / mobile).  
Любой файл из `assets/placeholder/` с флагом `replace_before_release: YES` должен быть заменён оригинальным артом (или проверенной коммерческой лицензией) до публикации платной версии.

| Путь | Описание | Автор / Источник | Лицензия | Коммерческое использование | `replace_before_release` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `assets/original/sprites/popushok_base_32x32.png` | Модульный 32×32 базовый спрайтшит попушка (семантические ключ-цвета) | Собственная разработка (`tools/build_sprites.py`) | Project Proprietary (All Rights Reserved) | Да | NO |
| `assets/original/sprites/accessories/*.png` | Оверлеи аксессуаров (`snowflake`, `crown_gold`, `crown_grey`, `trepuh_burrs`, `none`) | Собственная разработка (`tools/build_sprites.py`) | Project Proprietary (All Rights Reserved) | Да | NO |
| `assets/original/buildings/*.png` | Многоэтажные плетёные гнёзда-домики (`nest_tower_3story.png`, `nest_frost_2story.png`) | Собственная разработка (`tools/build_nests.py`) | Project Proprietary (All Rights Reserved) | Да | NO |
| `assets/original/icons/*.png` | 16×16 иконки ягод/гороха и 32×32 ванночка | Собственная разработка (`tools/build_sprites.py`) | Project Proprietary (All Rights Reserved) | Да | NO |
| `assets/original/fonts/Nunito.ttf`, `ui_font.tres` | Округлый читаемый кириллический шрифт UI и диалогов | Google Fonts (`Nunito` SemiBold) | SIL Open Font License 1.1 (OFL) | Да | NO |
| `assets/placeholder/glade_nest/` | Прототип полянки: 2-этажное плетёное гнёздышко (`nest_royal_snezhik.png`), гигантское дерево (`giant_tree.png`), тайлы лужайки, камни и папоротник | AI-ассистированный концепт + обработка (`tools/pixelize_asset.py`) | Prototype Placeholder | **Нет (перерисовать вручную в Aseprite до коммерческого релиза)** | **YES** |
| `assets/placeholder/ninja_adventure/` | 16×16 тайлы природы/домиков/интерьеров, деревянный UI, 6 треков `.ogg`, звуки меню/воды | pixel-boy & AAA ([Ninja Adventure](https://pixel-boy.itch.io/ninja-adventure-asset-pack)) | **CC0 1.0 Universal (Public Domain)** | **Да (можно оставлять в релизе)** | NO *(по желанию заменить стилем игры)* |
| `assets/placeholder/serene_village/` | 16×16 богатый деревенский тайлсет (`Serene_Village_16x16.png`) + костёр/дверь/волны | LimeZu ([Serene Village revamped](https://limezu.itch.io/serene-village-revamped)) | Бесплатный сэмплер LimeZu *(уточнить платную лицензию перед коммерческим релизом)* | Временно (проверить/купить или заменить) | YES |
| `assets/placeholder/mana_seed/` | 16×16 сезонные тайлсеты (весна/лето/осень/зима), вода, водопады, интерьеры | Seliel the Shaper ([Mana Seed](https://seliel-the-shaper.itch.io/)) | Mana Seed Demo/User License (No AI) | Временно (демо; для коммерции нужна покупка/замена) | YES |
| `assets/placeholder/sprout_lands/` | 16×16 базовый тайлсет, мебель, гнёзда и инструменты | Cup Nooble ([Sprout Lands Basic](https://cupnooble.itch.io/sprout-lands-asset-pack)) | **Non-Commercial Free** (только некоммерческое) | **Нет** (для коммерции запрещено) | **YES** |
| `assets/placeholder/mystic_woods/` | 16×16 лесные тайлы, кувшинки, камни в воде | Game Endeavor ([Mystic Woods Free](https://gameendeavor.itch.io/mystic-woods)) | **Non-Commercial Free** (только некоммерческое) | **Нет** (для коммерции запрещено) | **YES** |
| `assets/placeholder/pixel_food/` | 102 иконки еды 16×16 (пироги, миски, ягоды, выпечка) | Ghostpixxells (`Ghostpixxells_pixelfood.zip`) | Бесплатный пак *(без файла лицензии в архиве — проверить перед релизом)* | Временно | YES |
| `assets/placeholder/tiles/meadow_16x16.png` | Вспомогательный процедурный тайлсет | Временный процедурный стартер (`tools/build_sprites.py`) | Placeholder | Временно | YES |
| `docs/references/snezhik_concept.png` | ИИ-концепт 16-bit стиля (`docs/.gdignore`) | Внутренний референс стиля | **НЕ ВКЛЮЧАТЬ В БИЛД** (Steam AI hygiene) | Нет | N/A |

## Архивы, НЕ распакованные в `assets/` (`archive_assets/`, под `.gdignore`)

Эти 6 архивов не подходят к нашей 16×16 top-down камере, поэтому оставлены только в `archive_assets/`:
* `Mossy Assets.zip`, `Plant Animations.zip`, `BlueWizard Animations.zip`, `Slimes.zip` — высокодетальные рисованные спрайты/фоны для 2D-платформера сбоку.
* `Pixel Art Platformer - Village Props v2.3.2.zip` — боковой платформер (`32×32`).
* `Pixel Art Top Down - Basic v1.2.3.zip` — `32×32` тёмные каменные руины и кладбище (другая сетка пикселей и мрачный тон).
