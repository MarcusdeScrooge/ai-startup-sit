# Комнаты с посчитанным светом (R86)

Зал или витрина собирается скриптом, свет считается заранее (лампы, полосы, отражённый свет) и ложится в текстуру. В игре такая комната освещена одним ровным светом (`Skies.lua`, `roomLook`), поэтому выглядит как посчитано и почти ничего не стоит телефону.

- `pt.c` (внутри `rt.c`): счёт света. `gcc -O3 -march=native -ffast-math -shared -fPIC -o libpt.so pt.c -lm -lpthread`
- `room.py`: класс `Room`: поверхности (`flat, block, lathe, tube, letters, mesh, thing`), лампы (`panel, spot, globe`), стекло (`pane`), твёрдые ящики (`solid`), места (`mark`), живые лампы (`bulb`). `bake` считает, `out` пишет GLB и JSON, `view` рисует картинку прямо из готовых страниц: смотреть перед загрузкой.
- `props.py`: мебель, оружие на стене, вещи на вешалках, арки. `Skin` берёт готовую модель с её картинкой, упрощает и переносит цвет.
- `liberty.py`, `front_arms.py`: LIBERTY ARMS. `--quick` = быстрый просмотр (25 с), без ключа = готовое (5 минут).
- Материалы: ambientCG (CC0), скачиваются через ветку `nyd/assets`: `assets/textures.json` → `fetch-textures.yml` → ветка `nyd/tex`, класть в `/home/claude/rooms/tex`.
- После загрузки: номер в `assets/manifest.json`, имя файла в `versions.json`, затем `data.py` пишет `src_r55/RoomsData.lua`. Модуль `Rooms.lua` ставит комнату: `Rooms.raise(имя, CFrame)`, `Rooms.mark(имя, CFrame, место)`.
- Проверка в движке: `rooms86`.
- R99: `shore.py` (три квартиры LUNA SHORE), `isle.py` (дом на острове SOLITUDE, внутри и снаружи), `board.py` (BOARDWALK HOUSE). Полный счёт одной комнаты 2–3 минуты.
