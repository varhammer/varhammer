# Changelog

All notable changes to **varhammer** will be documented in this
file. varhammer is a portable, offline-ready Common Lisp
development environment for Windows.

The format is based on
[Keep a Changelog](https://keepachangelog.com/).
Project licensed under **GPLv3+**.

## [1.2.1] — 2026-12-28 — "Midnight"

### Added
- New `dired` section in `init.el` (absent in 1.2.0),
  implemented via `use-package dired` with `:ensure nil`:
  - `dired-hide-details-mode` enabled on `dired-mode-hook`
    — permissions, owner, size and date columns are hidden
    by default; toggle with `(`.
  - `(require 'dired-x)` — enables `* .` (mark by
    extension), `* /` (mark directories), `C-x M-o` (omit
    mode), `w` / `0 w` (copy name / full path),
    `M-s f C-s` (isearch on file names only),
    `W` / `E` (open in browser / default application).
  - `dired-listing-switches` =
    `"-alh --group-directories-first"` — human-readable
    sizes, hidden files shown. The GNU flag is ignored by
    `ls-lisp` on Windows but is kept for compatibility if
    GNU `ls` is ever used.
  - `dired-dwim-target t` — copy and rename prompts
    suggest the directory of the other Dired window.
  - `dired-recursive-copies 'always` — recursive copies
    without per-directory confirmation.
  - `dired-recursive-deletes 'top` — one confirmation per
    top-level directory.
  - `dired-kill-when-opening-new-dired-buffer t` — a
    single Dired buffer instead of one per visited
    directory.
  - `dired-auto-revert-buffer t` — refresh the listing
    when revisiting the buffer.
  - `dired-create-destination-dirs 'ask` — offer to
    create missing destination directories.
  - `delete-by-moving-to-trash t` — `D` and `x` send
    files to the system Recycle Bin instead of deleting
    them permanently.
  - `wdired-allow-to-change-permissions t` — permissions
    are editable in wdired (`C-x C-q`).
  - `ls-lisp-dirs-first t` — directories are listed above
    files via the built-in `ls-lisp`; no external `ls.exe`
    is required on Windows.

### Verified
- Dired listing, hidden details, marks, file operations,
  wdired and dired-x on the Windows portable build.
- `D` / `x` deletion goes to the Windows Recycle Bin
  through `system-move-file-to-trash`; the Emacs fallback
  trash directory `~/.emacs.d/trash` is not created.
- Directories are sorted above files on Windows via
  `ls-lisp-dirs-first`.

## [1.2.0] — 2026-11-29 — "Midnight"

### Added
- New theme: `batppuccin-mocha` (a soothing pastel dark theme).
- Cyclic theme switching: `C-c t` now cycles through
  `varhammer` → `spolsky` → `batppuccin-mocha` → `varhammer`.
- Batppuccin infrastructure (`batppuccin.el`) loaded softly to
  prevent startup errors if missing.

### Changed
- Disabled the graphical toolbar (`tool-bar-mode`) for a
  cleaner, distraction-free user interface.
- Updated `init.el` to strictly maintain the ≤69 characters
  per line limit, adhering to Emacs Lisp style guides.

## [1.1.8] — 2026-09-24 — "Midnight"

### Added
- Live theme toggle: instantly switch between
  `varhammer` and `spolsky` (Sublime Text 2-style) themes.

### Changed
- Simplified theme toggle keybinding from `C-c t v`
  to `C-c t` for faster workflow.
- Localized all `init.el` comments and docstrings to
  American English for better international compatibility.

### Fixed
- Eliminated `Invalid read syntax` startup errors
  caused by encoding issues (removed emojis from
  `message` calls).
- Corrected parenthesis balancing in `init.el` to
  guarantee safe and reliable configuration loading.
- Ensured stable theme loading via `emacs-startup-hook`
  without buffer artifacts.

## [1.1.0] — 2026-02-02 — "Midnight"

### Added
- Custom `varhammer` theme ("Midnight"):
  - Deep blue background (#1B2845) for reduced eye strain
  - Vibrant syntax accents: magenta (keywords), green
    (functions), cyan (strings)
  - Optimized for bracket-heavy Lisp development
- Font fallback chain for portability:
  - Cascadia Code → Noto Mono → Courier New (all 14pt)
  - Regular weight prioritized for long-session comfort
- REPL welcome message showing environment details on connect
- Keybindings for workflow acceleration:
  - `C-c s` — launch SLIME REPL instantly
  - `C-c t v` — toggle varhammer theme *(deprecated in 1.1.8)*
- Startup UX improvements:
  - Clean echo area messages without buffer artifacts
  - Friendly first-start reminder for new users

### Changed
- All configuration lines strictly ≤69 characters (Emacs
  Lisp style guide compliance)
- Theme loading moved to `emacs-startup-hook` for smoother
  visual initialization
- Font selection now happens after frame creation (avoids
  fallback to Courier New on slow machines)

### Fixed
- Eliminated "Beginning of buffer" artifacts during startup
- Corrected indentation in multi-line face definitions
- Resolved font-family detection edge cases on clean Windows
  installs

## [1.0.0] — 2025-12-15 — "Genesis"

### Added
- Portable Common Lisp environment for Windows:
  - GNU Emacs 30.2 (GUI launcher without console window)
  - SBCL 2.6.0 (fully self-contained binary)
  - SLIME 2.32 (local build, internet-independent)
  - Quicklisp with preinstalled libraries:
    * cl-ppcre (regex)
    * bordeaux-threads (concurrency)
    * local-time (date/time)
- Dual launchers:
  - `run-emacs.exe` — silent GUI mode
  - `run-emacs.bat` — CLI mode with console
- Automatic build system (`build-varhammer.ps1`)
- Full license compliance (GPLv3+ project + third-party
  attributions)
- USB-portable design (works from any drive letter,
  no registry writes)

### Known Limitations (all versions)
- Windows-only (NTFS file system required)
- Offline operation requires preinstalled libraries
- Not tested on Windows versions older than 10

---

> ℹ️ **Project Evolution:**
> "Genesis" (1.0.0) established the portable foundation.  
> "Midnight" (1.1.x) refined visuals, fixed startup bugs,
> and added basic theme toggling for focused Lisp development.
> Version 1.2.0 expanded "Midnight" with the Batppuccin Mocha
> theme, 3-way cycling, and a distraction-free UI.
> Version 1.2.1 adds a full Dired file manager setup
> (built-in `dired` + `dired-x`): hidden details,
> directories first, trash-aware deletion, wdired.