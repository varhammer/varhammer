# Varhammer — Portable Common Lisp Environment (v1.2.2 "Midnight")

![GitHub repo size](https://img.shields.io/github/repo-size/varhammer/varhammer?style=flat)
![License](https://img.shields.io/github/license/varhammer/varhammer?style=flat)
![Release](https://img.shields.io/github/v/release/varhammer/varhammer?style=flat)

> **Emacs 30.2 + SBCL 2.6.0 + SLIME 2.32 + Quicklisp**  
> Fully offline, USB-ready, no installation required.  
> Works even without internet (e.g., in regions with
> limited connectivity).

![Portable](https://img.shields.io/badge/Portable-Yes-green?logo=windows)
![Offline](https://img.shields.io/badge/Offline-Ready-blue)
![License](https://img.shields.io/badge/License-GPLv3+-red)

---

## ✨ Features

- ✅ **No admin rights needed**
- ✅ **No installation** — just extract and run
- ✅ **No command window** — clean GUI via `run-emacs.exe`
- ✅ **Drive-letter agnostic**: works from any USB drive
  (`D:`, `E:`, `F:`) or laptop folder; paths are resolved
  dynamically at load time (`vh-root`)
- ✅ **Self-contained `.emacs.d`**: backups, auto-saves,
  history and recency files stay inside the build
- ✅ **Adaptive window**: automatically sized one step
  below screen resolution (4K → QHD → FHD → 720p) and
  centered; custom frame title `Varhammer — file [mode]`
- ✅ **Three built-in themes**: `varhammer`, `spolsky`,
  and `batppuccin-mocha`, cycled with `C-c t`
- ✅ **Clean UI**: toolbar disabled; unified green accent
  for prompts, links, buffer names and file sizes
- ✅ **Smart minibuffer**: 10-line vertical file list with
  permissions, size and date; recency-based sorting;
  artifact filtering
- ✅ **Portable persistence**: `savehist`, `.file-recency`
  and `.last-dir` survive USB drive-letter changes
- ✅ **Dired**: full file manager inside Emacs — directories
  first, hidden details, trash-aware deletion, wdired,
  omit mode and `dired-x` extras
- ✅ **Preinstalled libraries**:
  `cl-ppcre`, `bordeaux-threads`, `local-time`
- ✅ **Fully offline after initial setup**

---

## 🧠 Smart Minibuffer (1.2.2)

`C-x C-f` opens a vertical, information-rich file
navigator in the bottom minibuffer instead of the plain
Emacs prompt:

- **10-line vertical window** (scrollable,
  auto-resizing, capped at 11 lines with the prompt)
- **File attributes** next to each candidate:
  permissions, human-readable size, modification date
- **Dynamic directory detection**: properties and sorting
  update correctly when you navigate into another folder
  (e.g. `c:/ltst/` → `c:/test/`)
- **Recency sorting**: recently worked-on files appear
  first, then alphabetical (case-insensitive)
- **Artifact filtering**: `.fasl`, `.lisp~`, `~`, `.elc`,
  `.o`, `.exe`, `.dll` are hidden from completion;
  directories are always kept
- **Backspace fixed**: `DEL` deletes characters normally
  instead of trying to jump up a directory
- **Portable history & last directory**: minibuffer
  history, `.file-recency` and `.last-dir` are stored
  inside `.emacs.d` using `REL:` paths where possible, so
  they survive drive-letter changes

---

## 🚀 Quick Start

1. Extract `varhammer-portable.zip` to a clean folder
   (e.g. `D:\varhammer\`).
   - ⚠️ **Avoid spaces and parentheses** in the path
     (e.g. `varhammer-portable (11)`): they can break
     external process spawning on Windows.
2. Double-click **`run-emacs.exe`**
3. In Emacs, press `M-x slime` to start the REPL
4. Use Common Lisp with full library support —
   **no internet required!**

> 💡 Prefer CLI? Run `run-emacs.bat` (shows console window).

### ⌨️ Essential Key Bindings

| Shortcut    | Action                                      |
|-------------|---------------------------------------------|
| `C-c s`     | Quick launch SLIME REPL                     |
| `C-c t`     | Cycle themes: varhammer → spolsky → mocha   |
| `M-x slime` | Standard SLIME launch                       |
| `C-x C-f`   | Smart file navigator (vertical, with attrs) |
| `C-x d`     | Open a directory in Dired                   |
| `C-x C-j`   | Open the current file's directory in Dired  |

---

## 📁 Dired (file manager)

Dired turns a directory into an editable buffer — the same keys
that move through text move through files, and single letters
copy, rename, delete or run shell commands on marked files.

Highlights of the built-in setup:

- **Directories first** (`ls-lisp-dirs-first t`) — works on
  Windows without an external `ls.exe`.
- **Details hidden** by default (`dired-hide-details-mode`);
  toggle with `(`.
- **Omit mode** (`dired-omit-mode`) enabled on start; hides
  `.lisp~` and standard backup/compile artifacts.
- **Safe deletion** (`delete-by-moving-to-trash t`) — `D` and
  `x` send files to the Windows Recycle Bin, not permanently.
- **`dired-x` extras** — `* .` (mark by extension),
  `* /` (mark directories), `C-x M-o` (omit mode),
  `w` / `0 w` (copy name / full path), `M-s f C-s`
  (isearch on file names).
- **wdired** (`C-x C-q`) — rename many files by editing text;
  permissions are editable too
  (`wdired-allow-to-change-permissions t`).
- **Two-panel copying** (`dired-dwim-target t`) — prompts
  suggest the directory of the other Dired window.
- **Single Dired buffer**
  (`dired-kill-when-opening-new-dired-buffer t`).
- **Auto-refresh** (`dired-auto-revert-buffer t`).
- **Missing destination directories**
  (`dired-create-destination-dirs 'ask`).

Full key reference: see `CHANGELOG.md` (1.2.1) and the
Dired manual bundled with Emacs (`C-h i d m dired`).

---

## 💾 Portable Storage Layout

Everything Varhammer writes stays inside the build:

- `.emacs.d/backups/` — versioned backups (1 kept, created
  automatically)
- `.emacs.d/saves/` — auto-save files
- `.emacs.d/history` — `savehist` minibuffer/file history
- `.emacs.d/.file-recency` — last 200 worked-on files
  (`REL:`/`ABS:` portable format)
- `.emacs.d/.last-dir` — last working directory
  (`REL:`/`ABS:` portable format)

On first launch with no saved state, Emacs safely falls back
to the Varhammer root folder.

---

## 🛠️ Build from source

If you want to customize or rebuild Varhammer:

1. Place your builds in `emacs-source/`, `sbcl-source/`,
   `themes-source/`, etc.
2. Run `build-varhammer.ps1` (or `varhammer-build.bat`)
3. Get your own `varhammer-portable.zip`

---

## 📦 Included Components

| Component            | Version | License       | Official Project |
|----------------------|---------|---------------|------------------|
| **GNU Emacs**        | 30.2    | GPLv3+        | [GNU][1]         |
| **SBCL**             | 2.6.0   | Public Domain | [SBCL][2]        |
| **SLIME**            | 2.32    | GPLv2+        | [GitHub][3]      |
| **Quicklisp**        | latest  | MIT           | [Quicklisp][4]   |
| **cl-ppcre**         | —       | BSD 2-Clause  | [GitHub][5]      |
| **Bordeaux-Threads** | —       | MIT           | [GitHub][6]      |
| **Local-Time**       | —       | BSD 3-Clause  | [GitHub][7]      |
| **Spolsky Theme**    | —       | GPLv3+        | [GitHub][8]      |
| **Batppuccin**       | —       | GPLv3+        | [GitHub][9]      |

> 🔍 Full license details: [`THIRD-PARTY-LICENSES.txt`](THIRD-PARTY-LICENSES.txt)  
> 📜 Version history: [`CHANGELOG.md`](CHANGELOG.md)

---

## ⚖️ Licensing

**Varhammer** is free software: you can redistribute it
and/or modify it under the terms of the
**GNU General Public License v3.0 or later**.

This program comes with ABSOLUTELY NO WARRANTY.  
See the GNU General Public License for more details.

- Full license: [`LICENSE`](LICENSE)
- Third-party licenses: [`THIRD-PARTY-LICENSES.txt`](THIRD-PARTY-LICENSES.txt)

---

## 📬 Contact

- **Author**: [@varhammer](https://github.com/varhammer)
- **Email**: upfire@gmail.com

> ℹ️ This project is not affiliated with GNU, SBCL,
> Quicklisp, or CL-PPCRE teams.

<!-- Reference Links for Table -->
[1]: https://www.gnu.org/software/emacs/
[2]: https://sbcl.org/
[3]: https://github.com/slime/slime
[4]: https://www.quicklisp.org/beta/
[5]: https://edicl.github.io/cl-ppcre/
[6]: https://github.com/sionescu/bordeaux-threads
[7]: https://github.com/dlowe-net/local-time
[8]: https://github.com/owainlewis/emacs-color-themes
[9]: https://github.com/bbatsov/batppuccin-emacs