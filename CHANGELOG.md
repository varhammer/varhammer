# Changelog

All notable changes to varhammer will be documented in this
file. varhammer is a portable, offline-ready Common Lisp
development environment for Windows.

The format is based on
[Keep a Changelog](https://keepachangelog.com/).
Project licensed under GPLv3+.

## [1.3.1] — 2027-01-01 — "Midnight"

### Added

- Bundled portable **MinGit (Git for Windows) 2.56.1**
  (`ucrt64` build) in `<vh-root>/git/`: `ucrt64/bin/git.exe`
  provides a self-contained Git executable so Magit works
  without a system Git installation. Local Git operations
  (`commit`, `branch`, `diff`, `log`, `merge`, `stash`,
  `rebase`) work fully offline; only `push`/`pull`/`fetch`
  require a remote repository.
- New build source folder `git-source/` in
  `varhammer-build/` (ignored by `.gitignore`).
- `markdown-mode 2.8` preinstalled in `elpa/` for `.md`
  files (replaces `fundamental-mode` on open)
- Offline archive entry in `local-elpa/` so
  `M-x package-reinstall markdown-mode` works without
  internet

### Changed

- Version bumped from 1.3.0 to 1.3.1.
- `build-varhammer.ps1`: new step `[4/14]` copies
  `git-source/` → `varhammer/git/` (validates
  `ucrt64/bin/git.exe`); subsequent steps shifted by +1,
  total numbering is now `[1/14]` … `[14/14]`:
  `elpa-source/` → `[6/14]`, `local-elpa-source/` → `[7/14]`.
- `run-emacs.bat`: `PATH` now prepends
  `%ROOT%\git\ucrt64\bin` before `%ROOT%\sbcl\bin`.
- `init.el`: on Windows sets `magit-git-executable` to
  `<vh-root>/git/ucrt64/bin/git.exe` and adds it to
  `exec-path` / `PATH` when present.
- `THIRD-PARTY-LICENSES.txt`: added MinGit 2.56.1
  (GNU GPL v2, compatible with GPLv3+).
- `README.md`: removed system Git prerequisite; documented
  bundled Git, offline-first Magit and 14-step build.
- `varhammer-portable.zip` size increased to ~230–240 MB
  with bundled MinGit.

### Verified

- `magit-git-executable` and `(executable-find "git")`
  resolve to `<vh-root>/git/ucrt64/bin/git.exe`;
  `(magit-git-version)` returns `2.56.1.windows.2`.
- Magit local operations (`commit`, `branch`, `diff`,
  `log`, `merge`, `stash`, `rebase`) work with network
  disabled and no system Git in `PATH`.

## [1.3.0] — 2027-01-01 — "Midnight"

### Added

- Git integration: Magit 4.7.2 preinstalled with all
  dependencies (`magit-section 4.7.2`, `transient 0.13.9`,
  `with-editor 3.7.0`, `compat 31.1.0.0`, `cond-let 1.1.5`,
  `llama 1.0.6`) unpacked into `<vh-root>/elpa/`.
- Offline ELPA archive `<vh-root>/local-elpa/`:
  `archive-contents` plus 8 tar files (`magit-4.7.2.tar`,
  `magit-section-4.7.2.tar`, `transient-0.13.9.tar`,
  `with-editor-3.7.0.tar`, `compat-31.1.0.0.tar`,
  `cond-let-1.1.5.tar`, `llama-1.0.6.tar`, `seq-2.24.tar`)
  built from GNU/NonGNU ELPA. `seq` stays archive-only
  because it is built into Emacs 30.2.
- Network detection: `vh-online-p` opens a TCP connection
  to `elpa.gnu.org:443` with a 2 s timeout; result is
  stored in `vh-online` at startup.
- Dynamic package setup: `vh-setup-package-system`
  - Online: `gnu` (10), `nongnu` (9), `melpa` (5),
    `local-elpa` (1); `package-pinned-packages` is `nil`.
  - Offline: only `local-elpa` (10); `magit` is pinned to
    `local-elpa`.
- `package-user-dir` points to `<vh-root>/elpa/`, so
  installed packages stay inside the portable build.
- Build steps `[5/13]` and `[6/13]` in
  `build-varhammer.ps1` copy `elpa-source/` →
  `varhammer/elpa/` and `local-elpa-source/` →
  `varhammer/local-elpa/`. Step numbering rebalanced to
  `[1/13]` … `[13/13]`.
- New source folders in `varhammer-build/`:
  `elpa-source/` and `local-elpa-source/`.

### Changed

- Version bumped from 1.2.2 to 1.3.0.
- `init.el` explicitly initializes `package.el` right
  after `user-emacs-directory` override;
  `package-enable-at-startup nil` is kept later in the
  file and does not undo manual initialization.
- `varhammer-portable.zip` now bundles Magit and the
  offline archive (~181 MB).
- `.gitignore` in `varhammer-build/` updated to ignore
  generated `varhammer/`, `tmp_download/` and
  `varhammer-portable.zip` (source folders
  `elpa-source/` and `local-elpa-source/` stay tracked).
- `build-varhammer.ps1` step labels synchronized to
  `[1/13]`–`[13/13]` in both comments and `Write-Host`
  output; final success message mentions Magit.
- `sbcl-config/.sbclrc` resolves bundled libraries from
  `quicklisp/local-projects/` (assembled layout) instead
  of `local-projects-source/`, and uses `equalp` for
  pathname deduplication in `asdf:*central-registry*`.

### Verified

- Online mode: `vh-online` = `t`; `package-archives`
  includes `gnu`, `nongnu`, `melpa`, `local-elpa`;
  `package-refresh-contents` reaches all three hosts;
  Magit loads from `<vh-root>/elpa/magit-4.7.2/` and
  `magit-status` opens the `varhammer-build` repository.
- Offline mode (network disabled, VPN off):
  `vh-online` = `nil`; `package-archives` contains only
  `local-elpa`; `package-refresh-contents` completes
  without `Contacting host`; `package-reinstall magit`
  recompiles 46 files from the local tar.
- Online rollback: setting
  `package-pinned-packages '((magit . "local-elpa"))`,
  calling `package-read-all-archive-contents` and
  `package-reinstall 'magit` reinstalls from
  `local-elpa` without any network access.
- Portable relocation: `varhammer-portable.zip`
  extracted to `D:\vh-usb-test\varhammer`; `vh-root`,
  `package-user-dir`, `locate-library "magit"` and
  `local-elpa` all resolve inside the new root; SLIME,
  themes and `run-emacs.exe` work unchanged.
- Clean first run on extracted archive: `archive-contents`
  found (`t`), 8 tar files present in `local-elpa`.

## [1.2.2] — 2026-12-30 — "Midnight"

### Added

- Portable root detection via `vh-root`: dynamically
  determines the Varhammer root folder at load time using
  `load-file-name` from `run-emacs.bat`, with fallback to
  `$HOME` and `default-directory`. Sets `default-directory`
  globally (`setq` + `setq-default`) for new buffers.
- Full `.emacs.d` containment: `user-emacs-directory`
  overridden to `<vh-root>/.emacs.d/`. Versioned backups
  (`backups/`) and auto-saves (`saves/`) stay inside the
  build and are created automatically on first run
  (`version-control 'never`, 1 new / 0 old kept).
- Adaptive frame sizing: `vh-size-frame-one-step-down`
  resizes and centers the window one step below the
  current screen resolution (`vh-resolution-steps`: 4K →
  QHD → FHD → HD+ → HD → 720p), with 120×40 fallback in
  `default-frame-alist`.
- Custom frame title (`frame-title-format`):
  `Varhammer — filename [mode]` for file buffers.
- Minibuffer history persistence via `savehist-mode`:
  60-second autosave interval, history stored portably in
  `.emacs.d/history`.
- Fido-vertical completion for `C-x C-f`: vertical file
  and folder list in the bottom minibuffer, 10 prospects
  (`icomplete-vertical-prospects-height 10`), scroll,
  auto-resize, and `max-mini-window-height 11`.
- Portable path helpers `vh-encode-path` /
  `vh-decode-path` (`REL:` inside `vh-root`, `ABS:`
  fallback), enabling drive-letter-agnostic persistence.
- Portable file recency tracking: `.file-recency` stores
  up to 200 recently worked-on files (`find-file-hook`,
  `after-save-hook`, saved on `kill-emacs-hook`) in
  `REL:`/`ABS:` form; stale entries are pruned on load via
  `seq-filter` + `file-exists-p`.
- File attributes in completion list: permissions,
  human-readable size (`file-size-human-readable`) and
  modification date (`%b %d %H:%M`, C locale) rendered via
  `affixation-function` and cached in `vh-file-attr-cache`.
- Dynamic completion directory resolution
  (`vh-completion-directory`): derives the target folder
  from `minibuffer-contents`, so properties and sorting
  update when navigating into other directories.
- Artifact filtering in completion
  (`vh-filter-ignored-files`): hides `.fasl`, `.lisp~`,
  `~`, `.elc`, `.o`, `.exe`, `.dll` (case-insensitive);
  directories are always kept.
- Smart candidate sorting (`vh-sort-file-candidates`):
  recent files first (`.file-recency` + `file-name-history`
  fallback), then case-insensitive alphabetical; installed
  via `icomplete-minibuffer-setup-hook`.
- Last working directory persistence: `.last-dir` stores
  the last directory in `REL:`/`ABS:` form and restores it
  silently on `emacs-startup-hook` if it still exists.
- Custom application icon `varhammer.ico` in
  `root-metadata/`: letter V on deep blue background
  (#1B2845), full 16–256 multi-size ICO set replacing the
  default AutoHotkey icon in `run-emacs.exe`.

### Changed

- Version bumped from 1.2.1 to 1.2.2.
- Explicitly required `cl-lib` and `seq` for `cl-find-if`,
  `cl-loop`, `seq-remove`, `seq-find`.
- Root directory detection moved from inline `let*` to
  top-level `defvar vh-root`.
- SLIME and themes paths resolved relative to `vh-root`.
- Theme loading deferred to `emacs-startup-hook` to avoid
  visual artifacts.
- `varhammer` theme: `green` (`#9CEC5B`) unified for
  function names, prompts, file sizes, `*Process List*`
  buffer names and links; `link-visited` uses muted blue
  (`#335C81`) with underline.
- `vh-install-file-completion-overrides` registered only
  via `icomplete-minibuffer-setup-hook` (redundant direct
  call removed).
- `vh-restore-last-dir` no longer emits a message, keeping
  startup hints (`Start Lisp: ...`, `Font: ...`) intact.
- Dired: added `dired-omit-mode` on `dired-mode-hook` and
  `.lisp~` to `dired-omit-extensions`.
- Strict ≤69 characters per line enforced across
  `init.el` and `varhammer-theme.el`.

### Fixed

- Backspace in fido/icomplete minibuffer now deletes
  characters (`DEL` rebound to `backward-delete-char`);
  `normal-erase-is-backspace-mode` enabled on GUI frames.
- Aligned file-property columns in fido-vertical:
  removed duplicate manual padding (completion UI already
  pads candidates to max width).
- Missing properties when navigating to another directory
  in `C-x C-f` (fixed by `vh-completion-directory` using
  `minibuffer-contents` instead of stale
  `default-directory`).
- Candidate order no longer sorted by filename length:
  recency + alphabetical sorting applied reliably in
  minibuffer sessions.
- Case-insensitive suffix matching for ignored
  extensions on Windows.
- Startup safety on clean install: missing
  `.emacs.d/backups/` and `.emacs.d/saves/` directories
  are created automatically; absent `.last-dir` /
  `.file-recency` files are handled gracefully.

### Verified

- Clean first run without `.last-dir`, `.file-recency`,
  `history` or backup/save folders.
- Portable root detection on USB drives with varying
  letters (D:, E:, F:) and paths containing spaces.
- Relative (`REL:`) restoration of last directory and
  recency list across drive-letter changes.
- Frame centering and step-down sizing on 4K/QHD/FHD/HD+
  resolutions.
- File attributes and recency sorting in fido-vertical
  when switching between `c:/ltst/`, `c:/test/` and other
  folders; ignored artifacts hidden.
- Last working directory restored after restart without
  clobbering startup messages.
- File attributes displayed correctly for local paths;
  size and prompt colors unified in green.
- Balanced parentheses and clean UTF-8 syntax verified
  via `check-parens` and full startup after edits.

### Theme additions (varhammer-theme.el)

- `minibuffer-prompt`: prompts in the minibuffer
  (`Find file:`, `M-x`, `1/153` counter, etc.) rendered
  in green (`#9CEC5B`).
- `process-menu-buffer`: buffer names in `*Process List*`
  rendered in green.
- `link`: clickable links are green with underline.
- `link-visited`: visited links are muted blue
  (`#335C81`) with underline.
- `font-lock-constant-face`: file sizes shown in
  fido-vertical and Dired are green.
- `completions-annotations`, `completions-common-part`,
  `completions-first-difference`: readable completion
  metadata (cyan) and match highlighting (magenta).
- `icomplete-selected-match`: highlighted active
  candidate in vertical completion.
- `shadow`: muted `blue-alt` for secondary text.
- Improved contrast for `isearch`, `lazy-highlight`,
  `show-paren-match` and `show-paren-mismatch` using dark
  theme background instead of white.

## [1.2.1] — 2026-12-28 — "Midnight"

### Added

- New `dired` section in `init.el` (absent in 1.2.0),
  implemented via `use-package dired` with `:ensure nil`:
  - `dired-hide-details-mode` enabled on `dired-mode-hook`
    — permissions, owner, size and date columns are hidden
    by default; toggle with `(`.
  - `(require 'dired-x)` — enables `* .` (mark by
    extension), `* /` (mark directories), `C-x M-o`
    (omit mode), `w` / `0 w` (copy name / full path),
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

- New theme: `batppuccin-mocha` (a soothing pastel dark
  theme).
- Cyclic theme switching: `C-c t` now cycles through
  `varhammer` → `spolsky` → `batppuccin-mocha` →
  `varhammer`.
- Batppuccin infrastructure (`batppuccin.el`) loaded
  softly to prevent startup errors if missing.

### Changed

- Disabled the graphical toolbar (`tool-bar-mode`) for a
  cleaner, distraction-free user interface.
- Updated `init.el` to strictly maintain the ≤69
  characters per line limit.

## [1.1.8] — 2026-09-24 — "Midnight"

### Added

- Live theme toggle: instantly switch between `varhammer`
  and `spolsky` (Sublime Text 2-style) themes.

### Changed

- Simplified theme toggle keybinding from `C-c t v` to
  `C-c t` for faster workflow.
- Localized all `init.el` comments and docstrings to
  American English for better international compatibility.

### Fixed

- Eliminated `Invalid read syntax` startup errors caused
  by encoding issues (removed emojis from `message`
  calls).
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
- Font fallback chain for portability: Cascadia Code →
  Noto Mono → Courier New (all 14pt). Regular weight
  prioritized for long-session comfort.
- REPL welcome message showing environment details on
  connect.
- Keybindings for workflow acceleration:
  - `C-c s` — launch SLIME REPL instantly
  - `C-c t v` — toggle varhammer theme (deprecated in
    1.1.8)
- Startup UX improvements:
  - Clean echo area messages without buffer artifacts
  - Friendly first-start reminder for new users

### Changed

- Enforce strict 69-character line limit across all
  configuration files.
- Theme loading moved to `emacs-startup-hook` for
  smoother visual initialization.
- Font selection now happens after frame creation (avoids
  fallback to Courier New on slow machines).

### Fixed

- Eliminated "Beginning of buffer" artifacts during
  startup.
- Corrected indentation in multi-line face definitions.
- Resolved font-family detection edge cases on clean
  Windows installs.

## [1.0.0] — 2025-12-15 — "Genesis"

### Added

- Portable Common Lisp environment for Windows:
  - GNU Emacs 30.2 (GUI launcher without console window)
  - SBCL 2.6.0 (fully self-contained binary)
  - SLIME 2.32 (local build, internet-independent)
- Quicklisp with preinstalled libraries:
  - `cl-ppcre` (regex)
  - `bordeaux-threads` (concurrency)
  - `local-time` (date/time)
- Dual launchers:
  - `run-emacs.exe` — silent GUI mode
  - `run-emacs.bat` — CLI mode with console
- Automatic build system (`build-varhammer.ps1`).
- Full license compliance (GPLv3+ project + third-party
  attributions).
- USB-portable design (works from any drive letter, no
  registry writes).

## Known Limitations (all versions)

- Windows-only (NTFS file system required).
- Offline operation requires preinstalled libraries and
  bundled MinGit for Git operations; `push`/`pull`/`fetch`
  still require a remote repository and network access.
- Not tested on Windows versions older than 10.
- Paths containing spaces or parentheses (e.g.
  `varhammer-portable (11)`) can break external process
  spawning (`start-process` / `cmdproxy.exe`); unpack into
  a clean path such as `E:\varhammer\`.
- `ABS:` recency/last-dir entries outside the portable
  build depend on the host machine's local paths and are
  skipped automatically if missing.
- Active VPN/proxy tunnels may keep `elpa.gnu.org:443`
  reachable even when the physical connection is off;
  Varhammer then treats the system as online. Disconnect
  VPN/proxy before offline testing.

## ℹ️ Project Evolution

- "Genesis" (1.0.0) established the portable foundation.
- "Midnight" (1.1.x) refined visuals, fixed startup bugs,
  and added basic theme toggling for focused Lisp
  development.
- Version 1.2.0 expanded "Midnight" with the Batppuccin
  Mocha theme, 3-way cycling, and a distraction-free UI.
- Version 1.2.1 adds a full Dired file manager setup
  (built-in `dired` + `dired-x`): hidden details,
  directories first, trash-aware deletion, wdired.
- Version 1.2.2 transforms the minibuffer into a smart
  file navigator (fido-vertical completion with file
  attributes, dynamic directory resolution, recency-based
  sorting, artifact filtering, portable `.file-recency`
  and `.last-dir`, portable `.emacs.d` for backups, saves
  and history), adds adaptive frame sizing and custom
  frame titles, and unifies the green accent across
  prompts, buffer names, links and file sizes while
  visited links fade into muted blue.
- Version 1.3.0 integrates Magit 4.7.2 and an offline
  `local-elpa` archive, adds automatic online/offline
  package switching (`vh-online-p`,
  `vh-setup-package-system`), and extends the build with
  `elpa-source/`, `local-elpa-source/` and steps
  `[5/13]`–`[6/13]` in `build-varhammer.ps1`.
- Version 1.3.1 bundles portable MinGit (Git for Windows)
  via `git-source/` → `git/` (build step `[4/14]`),
  rebalances step numbering to `[1/14]`–`[14/14]`
  (shifting `elpa-source/` and `local-elpa-source/` to
  `[6/14]` and `[7/14]`), and makes Magit fully
  autonomous on USB builds without system Git.