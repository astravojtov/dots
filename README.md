# dots

Персональные конфиги для:
- `wezterm` (терминал)
- `vim` (редактор: Go/C/C++/Rust/JS/TS/Vue)
- `bash` (`fzf`-функция для быстрого открытия файлов в vim)

## Установка

```bash
cd ~/Desktop/dots
./install.sh
```

Что делает `install.sh`:
- копирует `wezterm/wezterm.lua` → `~/.config/wezterm/wezterm.lua`
- копирует `vim/.vimrc` → `~/.vimrc`
- добавляет `fv()` из `bash/fzf.bash` в `~/.bashrc` (если ещё не добавлено)

После установки:
- перезапустить `wezterm` (или перезагрузить конфиг), чтобы применился `wezterm.lua`
- выполнить `source ~/.bashrc` или открыть новый shell (для `fv`)
- перезапустить `vim` (для `.vimrc`)

---

## WezTerm (`wezterm/wezterm.lua`)

### Основное
- Шрифт: `monospace`, размер `14`
- Отступы: `6x6`
- Скроллбек: `10000` строк
- Курсор: block, без мигания

### Тема
- Фон/текст перенесены из дефолтной темы foot: `#242424` / `#ffffff` (тёмно-серый фон, не чисто чёрный)
- Цвета таббара перенесены из старой tmux-статусной строки:
  - фон/неактивные вкладки: `#303030` / `#bcbcbc`
  - активная вкладка: `#0087af` / `#ffffff` (bold)

### Вкладки
Используются нативные вкладки WezTerm со стандартными биндами (отдельная настройка клавиш в конфиге не задана).

---

## Vim (`vim/.vimrc`)

Конфиг рассчитан на разработку Go / C / C++ / Rust / JS / TS / Vue (основной фокус — Go).

### Установленные/используемые инструменты
- `vim-go` (Go команды, форматирование, gd/doc через vim-go)
- `vim-lsp` (LSP: диагностика, навигация, rename, code actions)
- `asyncomplete.vim` + `asyncomplete-lsp.vim` (автодополнение)
- `fzf` (поиск файлов внутри vim)
- LSP-серверы: `gopls` (Go), `clangd` (C/C++), `rust-analyzer` (Rust), `typescript-language-server` (JS/TS), `vue-language-server` (Vue)

> Плагины vim лежат в `~/.vim/pack/plugins/start/...` (vim packages, без менеджера плагинов).

### Базовые настройки
| Настройка | Что делает |
|---|---|
| `set number` | Номера строк |
| `set signcolumn=number` | Знаки диагностики показываются в колонке номеров (без серой полосы слева) |
| `set virtualedit=onemore` | В normal mode курсор может стоять на 1 символ после конца строки |
| `set ruler` + `laststatus=2` + `statusline` | Показывает позицию в файле (строка/колонка/процент, тип файла и т.д.) |
| `set completeopt=menuone,noinsert` | Меню автодополнения без автоматической вставки первого варианта |
| `set encoding=utf-8` | UTF-8 |

### Автосохранение/восстановление сессии
- Если `vim` запущен **без аргументов** (без файла/папки), автоматически восстанавливается последняя сессия из `~/.vim/last_session.vim`.
- При выходе из такого `vim` сессия автоматически сохраняется.
- Если vim открыт с конкретным файлом/папкой или читает stdin — автосессия не трогается.

---

## fzf в bash (`bash/fzf.bash`)

Функция `fv()` ищет файлы через `fzf`, показывает preview (через `bat`, fallback на `sed`) и открывает выбранный файл в `vim`.

### Установка зависимостей

Arch:
```bash
sudo pacman -S --needed fzf bat fd ripgrep
```

Debian/Ubuntu:
```bash
sudo apt install fzf bat ripgrep fd-find
```

> На Debian/Ubuntu `bat` может называться `batcat`, а `fd` — `fdfind`.
> Если команды называются иначе, можно сделать алиасы:

```bash
mkdir -p ~/.local/bin
ln -s "$(command -v batcat)" ~/.local/bin/bat 2>/dev/null || true
ln -s "$(command -v fdfind)" ~/.local/bin/fd 2>/dev/null || true
```

### Использование

| Действие | Команда / клавиша |
|---|---|
| Открыть поиск файлов и затем файл в vim | `fv` |
| То же самое из bash по горячей клавише | `Ctrl + f` |
| Поиск только по `*.go` | `fv '*.go'` |
| Старт поиска из другой директории | `fv '' ~/projects/myapp` |

### Поведение
- Если установлен `fd` — используется он (учитывает `.gitignore`), иначе fallback на `find`
- Скрытые файлы/папки тоже участвуют в поиске (кроме `.git` и `node_modules`)
- Preview справа: первые ~200 строк файла с подсветкой (если есть `bat`)

### Важно
- Функция добавляется в `~/.bashrc` (не в `~/.profile`), чтобы `Ctrl+f` работал в интерактивном bash
- После установки открой новый терминал или выполни:

```bash
source ~/.bashrc
```

### Проверка, что всё подключилось

```bash
type fv
bind -X | grep -F 'C-f'
```
