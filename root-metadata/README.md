# Varhammer — Portable Common Lisp Environment (v1.3.1 "Midnight")

![GitHub repo size](https://img.shields.io/github/repo-size/varhammer/varhammer?style=flat)
![License](https://img.shields.io/github/license/varhammer/varhammer?style=flat)
![Release](https://img.shields.io/github/v/release/varhammer/varhammer?style=flat)

> **Emacs 30.2 + SBCL 2.6.0 + SLIME 2.32 + Quicklisp + Magit 4.7.2 + MinGit 2.56.1**  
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
  (`D:`, `E:`, `F:`) or laptop folder; paths resolve
  dynamically at load time via `vh-root`
- ✅ **Git integration**: Magit 4.7.2 preinstalled with all
  dependencies in `<vh-root>/elpa/`; open with `C-x g`.
  **Bundled portable MinGit** (`<vh-root>/git/ucrt64/bin/`)
  provides `git.exe` — no system Git installation required.
  All local operations (commit, branch, diff, log, merge,
  stash, rebase) work fully offline; only
  `push`/`pull`/`fetch` need a remote repository.
- ✅ **Offline package archive**: `<vh-root>/local-elpa/`
  ships `archive-contents` and 9 tar files, so
  `M-x package-refresh-contents` and
  `M-x package-reinstall magit` work with no internet
- ✅ **Markdown editing**: `markdown-mode 2.8`
  preinstalled in `<vh-root>/elpa/`; `.md` files open
  with syntax highlighting, no internet required
- ✅ **Automatic online/offline switch**: `vh-online-p`
  probes `elpa.gnu.org:443` at startup; online mode uses
  GNU/NonGNU/MELPA with `local-elpa` as a low-priority
  fallback, offline mode uses `local-elpa` only and pins
  Magit to it
- ✅ **Self-contained `.emacs.d`**: backups, auto-saves,
  history, recency and last-directory files stay inside
  the build
- ✅ **Adaptive window**: automatically resized one step
  below screen resolution (4K → QHD → FHD → HD+ → HD →
  720p) and centered; custom title
  `Varhammer — file [mode]`
- ✅ **Three built-in themes**: `varhammer`, `spolsky`,
  and `batppuccin-mocha`, cycled with `C-c t`
- ✅ **Clean UI**: toolbar disabled; unified green accent
  for prompts, links, buffer names and file sizes
- ✅ **Smart minibuffer**: 10-line vertical file list with
  permissions, size and date; dynamic directory detection;
  recency-based sorting; artifact filtering
- ✅ **Portable persistence**: `savehist`, `.file-recency`
  and `.last-dir` survive USB drive-letter changes
- ✅ **Dired**: full file manager inside Emacs — directories
  first, hidden details, omit mode, trash-aware deletion,
  wdired, and `dired-x` extras
- ✅ **Preinstalled CL libraries**: `alexandria 1.4`, `str 0.22`,
  `split-sequence 2.0.1`, `cl-fad 0.7.6`, `cl-ppcre 2.1.2`,
  `bordeaux-threads 0.9.4`, `local-time 1.0.6` —
  auto-registered via portable `vh-root`-relative
  paths in `.sbclrc`
- ✅ **Fully offline out of the box** — Emacs, SBCL, SLIME,
  Quicklisp libraries, Magit, bundled MinGit and the local
  ELPA archive are all present in the extracted build

---

## 🔀 Magit & Package Management (since 1.3.0)

Varhammer adds Git integration, a bundled Git executable and
a dual-source package system that works both connected and
disconnected.

- **Magit 4.7.2 preinstalled** in `<vh-root>/elpa/` together
  with `magit-section 4.7.2`, `transient 0.13.9`,
  `with-editor 3.7.0`, `compat 31.1.0.0`,
  `cond-let 1.1.5`, `llama 1.0.6`. Open it with `C-x g`
  (`M-x magit-status`). `markdown-mode 2.8` lives in the
  same `elpa/` for `.md` files.
- **Bundled MinGit 2.56.1** (`ucrt64` build) in
  `<vh-root>/git/`: `git.exe` is configured via
  `magit-git-executable` and prepended to `PATH` in
  `run-emacs.bat`, so Magit never depends on a system-wide
  Git installation.
- **Offline archive** `<vh-root>/local-elpa/` contains
  `archive-contents` plus 8 tar files (Magit and its
  dependencies, and `seq-2.24.tar`; `seq` is built into
  Emacs 30.2 and therefore not unpacked into `elpa/`).
- **Network detection**: `vh-online-p` opens a TCP connection
  to `elpa.gnu.org:443` with a 2 s timeout at startup and
  stores the result in `vh-online`.

| Mode    | `package-archives`                     | Priorities¹    | `magit` pinned to |
|---------|----------------------------------------|----------------|-------------------|
| Online  | `gnu`, `nongnu`, `melpa`, `local-elpa` | 10 / 9 / 5 / 1 | —                 |
| Offline | `local-elpa` only                      | — / — / — / 10 | `local-elpa`      |

> ¹ `package-archive-priorities` weights (higher = preferred)
> for `gnu` / `nongnu` / `melpa` / `local-elpa`, in this order.

- **Online**: `M-x package-refresh-contents` and
  `M-x package-upgrade` fetch fresh releases from
  GNU/NonGNU ELPA (stable) and MELPA (rolling);
  `local-elpa` remains as a low-priority verified fallback.
- **Offline**: only `local-elpa` is enabled;
  `M-x package-refresh-contents` completes without any
  `Contacting host...` messages and
  `M-x package-reinstall magit` recompiles Magit from the
  local tar files.
- **Rollback to `local-elpa` while online**: pin Magit to
  the local archive, reload the archive cache and reinstall —
  no network is touched:

```elisp
(progn
  (setq package-pinned-packages '((magit . "local-elpa")))
  (package-read-all-archive-contents)
  (package-reinstall 'magit)
  (setq package-pinned-packages nil)
  (package-read-all-archive-contents))
```

> 💡 **Offline-first**: Magit is fully functional without
> internet for all local Git operations. Network is only
> needed for remote synchronization (`push`/`pull`/`fetch`).

> ⚠️ VPN or proxy tunnels can keep `elpa.gnu.org:443` reachable
> even when the physical connection is off; Varhammer will then
> detect online mode. Disconnect VPN/proxy before testing offline
> behaviour.

---

## 🧠 Smart Minibuffer (since 1.2.2)

`C-x C-f` opens a vertical, information-rich file
navigator in the bottom minibuffer instead of the plain
Emacs prompt:

- **10-line vertical window** (scrollable, auto-resizing,
  capped at 11 lines including the prompt)
- **File attributes** next to each candidate:
  permissions, human-readable size, modification date
- **Dynamic directory detection**: properties and sorting
  recalculate correctly when navigating into another
  folder (e.g. `c:/ltst/` → `c:/test/`)
- **Recency sorting**: recently worked-on files appear
  first, then alphabetical (case-insensitive on Windows)
- **Artifact filtering**: `.fasl`, `.lisp~`, `~`, `.elc`,
  `.o`, `.exe`, `.dll` are hidden from completion;
  directories are always kept
- **Backspace fixed**: `DEL` deletes characters normally
  instead of trying to jump up a directory
- **Portable history & last directory**: minibuffer
  history, `.file-recency` and `.last-dir` live inside
  `.emacs.d` using `REL:` paths where possible, so they
  survive drive-letter changes

---

## 🎨 Theme & UI (since 1.2.2)

- **Midnight palette**: deep blue background (`#1B2845`)
  with magenta keywords (`#D72483`), green accents
  (`#9CEC5B`), cyan strings (`#94C9FF`) and muted blue
  comments (`#335C81`).
- **Unified green accent**: used for function names,
  minibuffer prompts (`Find file:`, `M-x`, counters),
  file sizes, `*Process List*` buffer names and links.
- **Visited links** fade to muted blue (`#335C81`) with
  underline, keeping focus on active items.
- **Completion metadata & matching**: annotations in cyan,
  common part in foreground, first difference highlighted
  in bold magenta; active vertical completion candidate
  highlighted with `highlight` + green.
- **High-contrast search & parens**: `isearch`,
  `lazy-highlight`, `show-paren-match` and
  `show-paren-mismatch` use the dark background (`#1B2845`)
  instead of white for readable selection.
- **Adaptive frame**: `vh-size-frame-one-step-down`
  centers and sizes the window below current screen
  resolution, leaving room for taskbar/widgets.
- **Frame title**: `Varhammer — filename [mode]` for file
  buffers.

---

## 🚀 Quick Start

1. Extract `varhammer-portable.zip` to a clean folder
   (e.g. `D:\varhammer\`).
   - ⚠️ **Avoid spaces and parentheses** in the path
     (e.g. `varhammer-portable (11)`): they can break
     external process spawning on Windows.
2. Double-click **`run-emacs.exe`**
3. In Emacs, press `M-x slime` to start the REPL
4. Press `C-x g` to open Magit on any Git repository
   (bundled Git works offline)
5. Use Common Lisp with full library support —
   **no internet required!**

> 💡 Prefer CLI? Run `run-emacs.bat` (shows console window).
> 💡 If you edited `init.el` and see the plain `*GNU Emacs*`
> screen, check `C-h e` (`*Messages*`) or start with
> `run-emacs.bat --debug-init` to spot syntax/encoding errors.

### ⌨️ Essential Key Bindings

| Shortcut    | Action                                      |
|-------------|---------------------------------------------|
| `C-c s`     | Quick launch SLIME REPL                     |
| `C-c t`     | Cycle themes: varhammer → spolsky → mocha   |
| `M-x slime` | Standard SLIME launch                       |
| `C-x g`     | Open Magit status (Git integration)         |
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

Everything Varhammer writes stays inside the build
(`<vh-root>/`), so the USB drive can move between
computers with different drive letters:

- `elpa/` — installed Emacs packages (`magit-4.7.2`,
  `magit-section-4.7.2`, `transient-0.13.9`,
  `with-editor-3.7.0`, `compat-31.1.0.0`,
  `cond-let-1.1.5`, `llama-1.0.6`,
  `markdown-mode-2.8`, plus `archives/` cache)
- `local-elpa/` — offline ELPA archive: `archive-contents`
  and 8 tar files (`magit`, `magit-section`, `transient`,
  `with-editor`, `compat`, `cond-let`, `llama`, `seq`)
- `git/` — bundled portable **MinGit 2.56.1** (`ucrt64`
  build; `git/ucrt64/bin/git.exe` is used by Magit)
- `quicklisp/` — Quicklisp distribution with bundled CL
  libraries under `quicklisp/local-projects/`
  (`alexandria-1.4`, `bordeaux-threads-0.9.4`,
  `cl-fad-0.7.6`, `cl-ppcre-2.1.2`, `local-time-1.0.6`,
  `split-sequence-2.0.1`, `str-0.22`)
- `.sbclrc` — portable SBCL init: registers
  `quicklisp/local-projects/` in `asdf:*central-registry*`
  and loads `quicklisp/setup.lisp`
- `.emacs.d/themes/` — bundled themes (`varhammer`,
  `spolsky`, `batppuccin`, `batppuccin-mocha`)
- `.emacs.d/backups/` — versioned backups (1 kept, created
  automatically on first run)
- `.emacs.d/saves/` — auto-save files
- `.emacs.d/history` — `savehist` minibuffer/file history
- `.emacs.d/.file-recency` — last 200 worked-on files
  (`REL:`/`ABS:` portable format, stale entries pruned)
- `.emacs.d/.last-dir` — last working directory
  (`REL:`/`ABS:` portable format)

On first launch with no saved state, Emacs safely falls back
to the Varhammer root folder (`vh-root`).

---

## 🛠️ Build from source

If you want to customize or rebuild Varhammer:

1. Place your builds in `emacs-source/`, `sbcl-source/`,
   `slime-source/`, `git-source/`, `themes-source/`,
   `quicklisp-source/`, `local-projects-source/`,
   `sbcl-config/`, `root-metadata/`, and — for packages —
   `elpa-source/` and `local-elpa-source/`.
2. Run `build-varhammer.ps1` (or `varhammer-build.bat`).
   Steps `[1/14]`–`[14/14]` copy Emacs, SBCL, SLIME, MinGit,
   Emacs config, `.sbclrc`, themes, launchers, Quicklisp,
   metadata, and specifically:
   - `[4/14]` `git-source/` → `varhammer/git/`
   - `[6/14]` `elpa-source/` → `varhammer/elpa/`
   - `[7/14]` `local-elpa-source/` → `varhammer/local-elpa/`
3. Get your own `varhammer-portable.zip` (~230–240 MB with
   Magit, bundled MinGit and the offline archive included).

---

## 📦 Included Components

| Component                    | Version   | License       | Official Project  |
|------------------------------|-----------|---------------|-------------------|
| **GNU Emacs**                | 30.2      | GPLv3+        | [GNU][1]          |
| **SBCL**                     | 2.6.0     | Public Domain | [SBCL][2]         |
| **SLIME**                    | 2.32      | GPLv2+        | [GitHub][3]       |
| **Quicklisp**                | latest    | MIT           | [Quicklisp][4]    |
| **cl-ppcre**                 | 2.1.2     | BSD 2-Clause  | [GitHub][5]       |
| **Bordeaux-Threads**         | 0.9.4     | MIT           | [GitHub][6]       |
| **Local-Time**               | 1.0.6     | BSD 3-Clause  | [GitHub][7]       |
| **Spolsky Theme**            | —         | GPLv3+        | [GitHub][8]       |
| **Batppuccin**               | —         | GPLv3+        | [GitHub][9]       |
| **Magit**                    | 4.7.2     | GPLv3+        | [GitHub][10]      |
| **magit-section**            | 4.7.2     | GPLv3+        | [GitHub][10]      |
| **transient**                | 0.13.9    | GPLv3+        | [GitHub][16]      |
| **with-editor**              | 3.7.0     | GPLv3+        | [GitHub][17]      |
| **compat**                   | 31.1.0.0  | GPLv3+        | [GitHub][18]      |
| **cond-let**                 | 1.1.5     | GPLv3+        | [GitHub][19]      |
| **llama**                    | 1.0.6     | GPLv3+        | [GitHub][20]      |
| **seq**                      | 2.24      | GPLv3+        | [GNU ELPA][11]    |
| **MinGit (Git for Windows)** | 2.56.1    | GPLv2+        | [GitHub][21]      |
| **Alexandria**               | 1.4       | Public Domain | [GitHub][12]      |
| **str**                      | 0.22      | MIT           | [GitHub][13]      |
| **split-sequence**           | 2.0.1     | MIT           | [GitHub][14]      |
| **cl-fad**                   | 0.7.6     | BSD 2-Clause  | [GitHub][15]      |
| **markdown-mode**            | 2.8       | GPLv3+        | [NonGNU ELPA][22] |

> ℹ️ `seq` 2.24 ships in `local-elpa/` only: Emacs 30.2 already
> bundles `seq`, so it is not unpacked into `elpa/`.

> 🔍 Full license details: [`THIRD-PARTY-LICENSES.txt`](THIRD-PARTY-LICENSES.txt)  
> 📜 Version history: [`CHANGELOG.md`](CHANGELOG.md)

---

## ⚖️ Licensing

**Varhammer** is free software: you can redistribute it
and/or modify it under the terms of the
**GNU General Public License v3.0 or later**.

Magit and its dependencies are distributed under the same
**GPLv3+** terms, and bundled MinGit is distributed under
**GPLv2+**, both compatible with Varhammer's license, so
bundling them in the portable build and in `local-elpa/` is
permitted.

This program comes with ABSOLUTELY NO WARRANTY.  
See the GNU General Public License for more details.

- Full license: [`LICENSE`](LICENSE)
- Third-party licenses: [`THIRD-PARTY-LICENSES.txt`](THIRD-PARTY-LICENSES.txt)

---

## 📬 Contact

- **Author**: [@varhammer](https://github.com/varhammer)
- **Email**: upfire@gmail.com

> ℹ️ This project is not affiliated with GNU, SBCL,
> Quicklisp, CL-PPCRE, Magit, or Git for Windows teams.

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
[10]: https://github.com/magit/magit
[11]: https://elpa.gnu.org/packages/seq.html
[12]: https://gitlab.common-lisp.net/alexandria/alexandria
[13]: https://github.com/vindarel/cl-str
[14]: https://github.com/sharplispers/split-sequence
[15]: https://github.com/edicl/cl-fad
[16]: https://github.com/magit/transient
[17]: https://github.com/magit/with-editor
[18]: https://github.com/emacs-compat/compat
[19]: https://github.com/akater/cond-let
[20]: https://github.com/tarsius/llama
[21]: https://github.com/git-for-windows/git
[22]: https://elpa.nongnu.org/nongnu/markdown-mode.html