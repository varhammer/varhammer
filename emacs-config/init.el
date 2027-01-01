;; init.el — Varhammer 1.3.1 "Midnight" portable dev env:
;; Emacs 30.2 + SBCL 2.6.0 + SLIME 2.32

(require 'cl-lib)
(require 'seq)

;; --- Varhammer root / C-x C-f / fido-vertical ---
;; Determine the Varhammer root (USB drive folder) at load time.
;; load-file-name is set because run-emacs.bat runs:
;;   emacs -q --load "%ROOT%\.emacs.d\init.el"
(defvar vh-root
  (file-name-as-directory
   (expand-file-name
    (or (and load-file-name
             (file-name-directory
              (directory-file-name
               (file-name-directory load-file-name))))
        (getenv "HOME")
        default-directory)))
  "Varhammer root folder.")

(setq default-directory vh-root)
(setq-default default-directory vh-root)

;; --- Portable user-emacs-directory ---
;; Override default ~/.emacs.d to stay inside the build.
(setq user-emacs-directory
      (expand-file-name ".emacs.d/" vh-root))

;; --- Package system: dynamic online/offline setup ---
;; Online  : gnu, nongnu, melpa have higher priority; local-elpa is
;;           kept as a low-priority verified fallback (for rollback).
;; Offline : only local-elpa is enabled, so package.el never touches
;;           the network and uses the verified local archive.
(require 'package)

(defun vh-online-p ()
  "Return non-nil if an ELPA host is reachable."
  (condition-case nil
      (let ((proc (open-network-stream "vh-net-check" nil
                                       "elpa.gnu.org" 443 :timeout 2)))
        (when proc (delete-process proc))
        t)
    (error nil)))

(defvar vh-online (vh-online-p)
  "Non-nil if Varhammer detected internet access at startup.")

(defun vh-setup-package-system ()
  "Configure package.el depending on `vh-online'."
  (setq package-user-dir (expand-file-name "elpa/" vh-root))
  (if vh-online
      (progn
        (setq package-archives
              `(("gnu"        . "https://elpa.gnu.org/packages/")
                ("nongnu"     . "https://elpa.nongnu.org/nongnu/")
                ("melpa"      . "https://melpa.org/packages/")
                ("local-elpa" . ,(expand-file-name "local-elpa/" vh-root))))
        ;; Stable GNU/NonGNU releases outrank MELPA; local-elpa is fallback.
        ;; To always take latest rolling MELPA builds, raise "melpa" priority
        ;; above "gnu"/"nongnu" or pin magit to "melpa".
        (setq package-archive-priorities
              '(("gnu" . 10)
                ("nongnu" . 9)
                ("melpa" . 5)
                ("local-elpa" . 1)))
        (setq package-pinned-packages nil))
    ;; Offline: local-elpa only
    (setq package-archives
          `(("local-elpa" . ,(expand-file-name "local-elpa/" vh-root))))
    (setq package-archive-priorities
          '(("local-elpa" . 10)))
    (setq package-pinned-packages
          '((magit . "local-elpa"))))
  (package-initialize))

(vh-setup-package-system)

;; --- Markdown mode (portable, no autoloads required) ---
(let ((md-dir (expand-file-name "markdown-mode-2.8" package-user-dir)))
  (when (file-directory-p md-dir)
    (add-to-list 'load-path md-dir)
    (when (require 'markdown-mode nil t)
      (add-to-list 'auto-mode-alist '("\\.md\\'"       . markdown-mode))
      (add-to-list 'auto-mode-alist '("\\.markdown\\'" . markdown-mode)))))

;; --- Emoji font support (Windows only) ---
(when (eq system-type 'windows-nt)
  (set-fontset-font t 'emoji
    (font-spec :family "Segoe UI Emoji" :size 14)
    nil 'prepend))

;; --- Bundled portable Git for Magit (Windows) ---
(when (eq system-type 'windows-nt)
  (let* ((git-bin (expand-file-name "git/ucrt64/bin/" vh-root))
         (git-exe (expand-file-name "git.exe" git-bin)))
    (when (file-executable-p git-exe)
      (setq magit-git-executable git-exe)
      (add-to-list 'exec-path git-bin)
      (setenv "PATH" (concat git-bin ";" (getenv "PATH"))))))

;; --- Backups and auto-saves: keep inside the build ---
(setq backup-directory-alist
      `(("." . ,(expand-file-name
                 ".emacs.d/backups/" vh-root))))
(setq version-control 'never
      delete-old-versions t
      kept-new-versions 1
      kept-old-versions 0)
(setq auto-save-list-file-prefix
      (expand-file-name
       ".emacs.d/saves/auto-save-" vh-root))
(setq auto-save-file-name-transforms
      `((".*"
         ,(expand-file-name
           ".emacs.d/saves/" vh-root) t)))

;; Ensure backup/save directories exist on first run.
(dolist (d '(".emacs.d/backups/" ".emacs.d/saves/"))
  (make-directory (expand-file-name d vh-root) t))

;; --- Frame size: one step below screen resolution ---
;; Steps: 4K -> QHD -> FHD -> HD+ -> HD -> 720p.
;; Window is centered, leaves room for taskbar/widgets.
(defvar vh-resolution-steps
  '((3840 . 2160) (2560 . 1440) (1920 . 1080)
    (1600 .  900) (1366 .  768) (1280 .  720))
  "Screen resolution steps, descending.")

(defun vh-size-frame-one-step-down ()
  "Resize frame to one step below current screen resolution.
Center the frame on screen.  Falls back to 120x40 chars
if the display size cannot be determined."
  (let* ((sw (x-display-pixel-width))
         (sh (x-display-pixel-height))
         (target
          (cl-find-if
           (lambda (s)
             (or (< (car s) sw) (< (cdr s) sh)))
           vh-resolution-steps))
         (tw (or (car  target) 1920))
         (th (or (cdr  target) 1080))
         (cols (if (fboundp 'x-pixel-width-to-chars)
                   (x-pixel-width-to-chars tw)
                 (/ tw 9)))
         (rows (if (fboundp 'x-pixel-height-to-lines)
                   (x-pixel-height-to-lines th)
                 (/ th 20)))
         (left (/ (- sw tw) 2))
         (top  (/ (- sh th) 2)))
    (set-frame-size   (selected-frame) cols rows)
    (set-frame-position (selected-frame) left top)))

;; Default size for new frames (C-x 5 2) — sane fallback.
(setq default-frame-alist
      (append '((width . 120) (height . 40))
              default-frame-alist))

;; --- Save minibuffer/file history portably ---
(require 'savehist)
(setq savehist-file
      (expand-file-name "history" user-emacs-directory))
(setq savehist-autosave-interval 60)
(savehist-mode 1)

;; Show a list of files/folders in the bottom minibuffer
;; on C-x C-f.
(require 'icomplete)
(setq icomplete-show-matches-on-no-input t)
(setq icomplete-scroll t)
(setq icomplete-vertical-prospects-height 10)
(setq resize-mini-windows t)
(setq max-mini-window-height 11)
(fido-vertical-mode 1)

;; Make Backspace delete characters normally in
;; fido/icomplete minibuffer.
(with-eval-after-load 'icomplete
  (when (boundp 'icomplete-fido-mode-map)
    (define-key icomplete-fido-mode-map
      (kbd "DEL") #'backward-delete-char))
  (when (boundp 'icomplete-vertical-mode-map)
    (define-key icomplete-vertical-mode-map
      (kbd "DEL") #'backward-delete-char)))

;; Ensure Backspace erases (and Delete deletes) on GUI
;; frames as well.
(when (fboundp 'normal-erase-is-backspace-mode)
  (normal-erase-is-backspace-mode 1))

;; --- Portable path helpers (REL:/ABS:) ---
(defun vh-encode-path (path)
  "Encode PATH relative to `vh-root' as REL: or ABS:."
  (let* ((abs (expand-file-name path))
         (rel (file-relative-name abs vh-root)))
    (if (file-name-absolute-p rel)
        (concat "ABS:" abs)
      (concat "REL:" rel))))

(defun vh-decode-path (s)
  "Decode portable path string S to an absolute path."
  (cond
   ((string-prefix-p "REL:" s)
    (expand-file-name (substring s 4) vh-root))
   ((string-prefix-p "ABS:" s)
    (substring s 4))
   (t (expand-file-name s))))

;; --- File recency tracking (most recent first) ---
(defvar vh-file-recency-file
  (expand-file-name ".file-recency" user-emacs-directory)
  "File storing recently worked-on files, most recent first.")

(defvar vh-file-recency nil
  "Recently worked-on absolute file paths, most recent first.")

(defun vh-load-file-recency ()
  "Load recency list from `vh-file-recency-file'.
Drop entries that no longer exist on disk."
  (when (file-exists-p vh-file-recency-file)
    (condition-case nil
        (with-temp-buffer
          (insert-file-contents vh-file-recency-file)
          (setq vh-file-recency
                (seq-filter
                 #'file-exists-p
                 (mapcar #'vh-decode-path
                         (split-string
                          (buffer-string) "\n" t)))))
      (error nil))))

(defun vh-remember-file-recency ()
  "Put current file at the front of `vh-file-recency'."
  (when (and buffer-file-name
             (file-regular-p buffer-file-name))
    (let ((f (expand-file-name buffer-file-name)))
      (setq vh-file-recency
            (cons f (delete f vh-file-recency)))
      (when (> (length vh-file-recency) 200)
        (setcdr (nthcdr 199 vh-file-recency) nil)))))

(defun vh-save-file-recency ()
  "Save `vh-file-recency' to disk in portable form."
  (condition-case nil
      (with-temp-file vh-file-recency-file
        (insert (mapconcat #'vh-encode-path
                           vh-file-recency "\n")
                "\n"))
    (error nil)))

(vh-load-file-recency)
(add-hook 'find-file-hook #'vh-remember-file-recency)
(add-hook 'after-save-hook #'vh-remember-file-recency)
(add-hook 'kill-emacs-hook #'vh-save-file-recency)

;; --- File properties in fido/icomplete completion ---
(defvar vh-file-attr-cache (make-hash-table :test #'equal)
  "Cache for file attributes in minibuffer completion.")

(defun vh-clear-file-attr-cache ()
  "Clear file attribute cache for a new minibuffer session."
  (setq vh-file-attr-cache (make-hash-table :test #'equal)))

(add-hook 'minibuffer-setup-hook #'vh-clear-file-attr-cache)

(defun vh-completion-directory ()
  "Return the directory currently being completed."
  (let* ((input (if (minibufferp)
                    (minibuffer-contents)
                  ""))
         (dir (and (minibufferp)
                   (not (string-empty-p input))
                   (or (file-name-directory input)
                       (and (file-directory-p
                             (expand-file-name input))
                            input)))))
    (file-name-as-directory
     (expand-file-name
      (if (and dir
               (file-directory-p
                (expand-file-name dir)))
          dir
        (or default-directory
            vh-root))))))

(defun vh-file-attrs-string (cand)
  "Return formatted properties string for candidate CAND."
  (let* ((name (substring-no-properties cand))
         (dir (vh-completion-directory))
         (full (expand-file-name name dir))
         (cached (gethash full vh-file-attr-cache 'none)))
    (if (not (eq cached 'none))
        cached
      (let* ((attrs (ignore-errors (file-attributes full)))
             (res
              (if (not attrs)
                  (propertize "          "
                              'face 'completions-annotations)
                (let* ((modes (or (nth 8 attrs) "----------"))
                       (size  (or (nth 7 attrs) 0))
                       (mtime (nth 5 attrs))
                       (size-str
                        (file-size-human-readable size))
                       (date-str
                        (if mtime
                            (let ((system-time-locale "C"))
                              (format-time-string
                               "%b %d %H:%M" mtime))
                          "")))
                  (concat
                   (propertize (format "%-10s" modes)
                               'face 'completions-annotations)
                   " "
                   (propertize (format "%6s" size-str)
                               'face 'font-lock-constant-face)
                   "  "
                   (propertize date-str
                               'face 'completions-annotations))))))
        (puthash full res vh-file-attr-cache)
        res))))

(defun vh-file-affixation (prospects)
  "Affix file attributes (mode, size, date) to PROSPECTS.
Do NOT pad candidate names here: completion UI already
right-pads candidates to max-width before suffix."
  (when prospects
    (mapcar
     (lambda (cand)
       (list cand ""
             (concat "   "
                     (vh-file-attrs-string cand))))
     prospects)))

;; --- Filter Lisp/compile artifacts from completion ---
(defvar vh-completion-ignore-extensions
  '(".fasl" ".lisp~" "~" ".elc" ".o" ".exe" ".dll")
  "Extensions hidden from fido file completion.")

(defun vh-filter-ignored-files (candidates dir)
  "Drop CANDIDATES in DIR whose name has ignored extension.
Directories are always kept.  Match is case-insensitive."
  (seq-remove
   (lambda (c)
     (let* ((raw (substring-no-properties c))
            (low (downcase raw)))
       (and (not (file-directory-p
                  (expand-file-name raw dir)))
            (seq-find
             (lambda (ext)
               (string-suffix-p (downcase ext) low))
             vh-completion-ignore-extensions))))
   candidates))

;; --- Sort file candidates: recent first, alphabetical ---
(defun vh-sort-file-candidates (candidates)
  "Sort file CANDIDATES: recent files first, then alphabetical."
  (let* ((dir (vh-completion-directory))
         (candidates (vh-filter-ignored-files
                      candidates dir))
         (lookup (make-hash-table :test #'equal))
         (idx 0))
    ;; Recency from portable list, then fallback to
    ;; Emacs `file-name-history'.
    (dolist (f (append vh-file-recency
                       (and (boundp 'file-name-history)
                            (cl-loop
                             for h in file-name-history
                             when (stringp h)
                             collect
                             (expand-file-name h dir)))))
      (when (and (stringp f)
                 (string-prefix-p
                  (downcase dir) (downcase f)))
        (let ((key (downcase (expand-file-name f))))
          (unless (gethash key lookup)
            (puthash key idx lookup)
            (setq idx (1+ idx))))))
    (sort (copy-sequence candidates)
          (lambda (a b)
            (let* ((ca (substring-no-properties a))
                   (cb (substring-no-properties b))
                   (fa (downcase
                        (expand-file-name ca dir)))
                   (fb (downcase
                        (expand-file-name cb dir)))
                   (ra (gethash fa lookup))
                   (rb (gethash fb lookup)))
              (cond
               ((and ra rb) (< ra rb))
               (ra t)
               (rb nil)
               (t (string< (downcase ca)
                           (downcase cb)))))))))

;; Register sorting and affixation for 'file completion.
(defun vh-install-file-completion-overrides ()
  "Configure `file' completion: recency sort + file props."
  (let ((entry (assq 'file
                     completion-category-overrides)))
    (if entry
        (setcdr entry
                (cons
                 '(display-sort-function
                   . vh-sort-file-candidates)
                 (cons
                  '(affixation-function
                    . vh-file-affixation)
                  (assq-delete-all
                   'affixation-function
                   (assq-delete-all
                    'display-sort-function
                    (assq-delete-all
                     'styles (cdr entry)))))))
      (push '(file
              (display-sort-function
               . vh-sort-file-candidates)
              (affixation-function
               . vh-file-affixation))
            completion-category-overrides))))

(add-hook 'icomplete-minibuffer-setup-hook
          #'vh-install-file-completion-overrides 90)

;; --- Persist last working directory for C-x C-f ---
(require 'subr-x)

(defvar vh-last-dir-file
  (expand-file-name ".last-dir" user-emacs-directory)
  "File to store the last working directory.")

(defvar vh-last-work-dir nil
  "Last directory the user worked in (files/Dired).")

(defun vh-remember-dir (&optional dir)
  "Remember DIR as the last working directory."
  (let ((d (or dir default-directory)))
    (when (and d (file-directory-p d))
      (setq vh-last-work-dir
            (file-name-as-directory
             (expand-file-name d))))))

(defun vh-remember-current-dir ()
  "Hook for find-file/dired: remember current buffer's dir."
  (vh-remember-dir default-directory))

(defun vh-save-last-dir ()
  "Save the last working directory on Emacs exit.
Store a path relative to `vh-root' when possible, so the
USB drive letter can change between machines."
  (let ((dir (or vh-last-work-dir
                 (and default-directory
                      (file-directory-p default-directory)
                      default-directory))))
    (when (and dir (file-directory-p dir))
      (condition-case nil
          (with-temp-file vh-last-dir-file
            (insert (vh-encode-path dir) "\n"))
        (error nil)))))

(defun vh-restore-last-dir ()
  "Restore the last working directory after startup.
Relative paths are resolved against the current `vh-root'.
If the saved path does not exist, keep `vh-root'."
  (when (file-exists-p vh-last-dir-file)
    (condition-case nil
        (let* ((content (with-temp-buffer
                          (insert-file-contents
                           vh-last-dir-file)
                          (string-trim (buffer-string))))
               (dir (vh-decode-path content)))
          (when (and (not (string-empty-p dir))
                     (file-directory-p dir))
            (setq dir
                  (file-name-as-directory
                   (expand-file-name dir)))
            (setq vh-last-work-dir dir)
            (setq default-directory dir)
            (setq-default default-directory dir)))
      (error nil))))

(add-hook 'find-file-hook #'vh-remember-current-dir)
(add-hook 'dired-mode-hook #'vh-remember-current-dir)
(add-hook 'kill-emacs-hook #'vh-save-last-dir)
(add-hook 'emacs-startup-hook #'vh-restore-last-dir)

(let* ((init-dir
        (file-name-directory
         (or load-file-name
             (buffer-file-name)
             default-directory)))
       (root-dir
        (file-name-directory
         (directory-file-name init-dir)))
       ;; Dynamic path to themes directory
       (themes-dir
        (expand-file-name ".emacs.d/themes" root-dir)))

  ;; Debug: show root directory
  (message "ROOT DIR: %s" root-dir)

  ;; Add themes folder to load-path so require can find it
  (add-to-list 'load-path themes-dir)
  ;; Add to custom-theme-load-path for load-theme
  (add-to-list 'custom-theme-load-path themes-dir)

  ;; Add SLIME paths to load-path
  (add-to-list 'load-path
               (expand-file-name "slime" root-dir))
  (add-to-list 'load-path
               (expand-file-name "slime/lib" root-dir))

  ;; Set SBCL as inferior Lisp program
  (let ((sbcl-path
         (expand-file-name "sbcl/bin/sbcl.exe" root-dir)))
    (if (file-exists-p sbcl-path)
        (setq inferior-lisp-program sbcl-path)
      (message "ERROR: SBCL not found at %s" sbcl-path)))

  ;; Load and initialize SLIME
  (condition-case err
      (progn
        (require 'slime)
        (slime-setup '(slime-repl))
        (message "SLIME ready"))
    (error
     (message "SLIME error: %s" err)))

  ;; Quick SLIME launch keybinding
  (global-set-key (kbd "C-c s") 'slime)

  ;; Friendly REPL welcome message
  (defun varhammer-slime-welcome ()
    "Show welcome message in SLIME REPL after connection."
    (when (and (featurep 'slime)
               (get-buffer "*slime-repl sbcl*"))
      (slime-eval
       `(swank:interactive-eval
         ,(format
           (concat
            "\"\n"
            ";; Welcome to varhammer REPL "
            "(SBCL %s)\n"
            ";; Theme: varhammer | "
            "Font: Cascadia Code\n"
            ";; Ready for hacking... NOW!\n"
            "\"")
           (slime-lisp-version))))))
  (add-hook 'slime-connected-hook
            'varhammer-slime-welcome)

  ;; --- BATPPUCCIN INFRASTRUCTURE ---
  ;; batppuccin-mocha-theme.el requires the shared
  ;; batppuccin.el.
  ;; Soft load: if missing, do not break startup.
  (condition-case err
      (progn
        (require 'batppuccin)
        (message "Batppuccin infrastructure loaded"))
    (error
     (message "batppuccin.el not found: %s" err)))

  ;; --- THEME TOGGLE FUNCTION (3 themes cyclic) ---
  (defun varhammer-toggle-theme ()
    "Cycle themes: varhammer -> spolsky -> batppuccin-mocha
     -> varhammer."
    (interactive)
    (cond
     ((memq 'varhammer custom-enabled-themes)
      (disable-theme 'varhammer)
      (load-theme 'spolsky t)
      (message "Theme: spolsky"))
     ((memq 'spolsky custom-enabled-themes)
      (disable-theme 'spolsky)
      (load-theme 'batppuccin-mocha t)
      (message "Theme: batppuccin-mocha"))
     (t
      (disable-theme 'batppuccin-mocha)
      (load-theme 'varhammer t)
      (message "Theme: varhammer"))))

  ;; Delay UI setup until startup (avoids 'Beginning of
  ;; buffer')
  (add-hook 'emacs-startup-hook
            (lambda ()
              ;; Disable GUI elements for a cleaner look
              (when (fboundp 'tool-bar-mode)
                (tool-bar-mode -1))

              ;; Frame title: "Varhammer — filename [Mode]"
              (setq frame-title-format
                    '("Varhammer — "
                      (:eval (if (buffer-file-name)
                                 (concat (buffer-name)
                                         " ["
                                         (symbol-name
                                          major-mode)
                                         "]")
                               "%b"))))

              ;; Set monospace font (fallback chain)
              (cl-loop for font in '("Cascadia Code"
                                     "CascadiaCode"
                                     "Noto Mono"
                                     "Courier New")
                       when (member font
                                    (font-family-list))
                       do (progn
                            (set-face-attribute 'default nil
                                                :family font
                                                :weight 'normal
                                                :height 140)
                            (message "Font: %s @ 14pt" font)
                            (cl-return)))
              ;; Load theme after frame creation
              (load-theme 'varhammer t)

              ;; Resize frame: one step below screen res.
              (vh-size-frame-one-step-down)

              ;; Friendly first-start reminder
              (unless (or (get-buffer "*slime-repl*")
                          (get-buffer "*inferior-lisp*"))
                (message
                 (concat "Start Lisp: M-x slime RET  |  "
                         "Quick: C-c s  |  Theme: C-c t")))
              ;; Theme toggle keybinding
              (global-set-key (kbd "C-c t")
                              'varhammer-toggle-theme)))
  ;; Minimal startup
  (setq inhibit-startup-screen t)
  (setq package-enable-at-startup nil))

(use-package dired
  :ensure nil
  :hook (dired-mode . dired-hide-details-mode)
  :config
  (require 'dired-x)

  ;; Hide Lisp/compile artifacts in Dired
  (add-to-list 'dired-omit-extensions ".lisp~")
  (add-hook 'dired-mode-hook #'dired-omit-mode)

  (setq dired-listing-switches
        "-alh --group-directories-first"
        dired-dwim-target t
        dired-recursive-copies 'always
        dired-recursive-deletes 'top
        dired-kill-when-opening-new-dired-buffer t
        dired-auto-revert-buffer t
        dired-create-destination-dirs 'ask
        delete-by-moving-to-trash t
        wdired-allow-to-change-permissions t
        ls-lisp-dirs-first t))