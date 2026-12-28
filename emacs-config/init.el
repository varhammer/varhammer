;; init.el — Varhammer 1.2.1 "Midnight" portable dev env:
;; Emacs 30.2 + SBCL 2.6.0 + SLIME 2.32
(let* ((init-dir (file-name-directory (or load-file-name
                                          (buffer-file-name)
                                          default-directory)))
       (root-dir (file-name-directory
                  (directory-file-name init-dir)))
       ;; Dynamic path to themes directory
       (themes-dir (expand-file-name ".emacs.d/themes" root-dir)))

  ;; Debug: show root directory
  (message "ROOT DIR: %s" root-dir)

  ;; Add themes folder to load-path so require can find it
  (add-to-list 'load-path themes-dir)
  ;; Add to custom-theme-load-path for load-theme
  (add-to-list 'custom-theme-load-path themes-dir)

  ;; Add SLIME paths to load-path
  (add-to-list 'load-path (expand-file-name "slime" root-dir))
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
         ,(format (concat
                   "\"\n"
                   ";; Welcome to varhammer REPL "
                   "(SBCL %s)\n"
                   ";; Theme: varhammer | "
                   "Font: Cascadia Code\n"
                   ";; Ready for hacking... NOW!\n"
                   "\"")
                  (slime-lisp-version))))))
  (add-hook 'slime-connected-hook 'varhammer-slime-welcome)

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

  ;; Delay UI setup until startup (avoids 'Beginning of buffer')
  (add-hook 'emacs-startup-hook
            (lambda ()
              ;; Disable GUI elements for a cleaner look
              (when (fboundp 'tool-bar-mode)
                (tool-bar-mode -1))
              
              ;; Set monospace font (fallback chain)
              (cl-loop for font in '("Cascadia Code"
                                     "CascadiaCode"
                                     "Noto Mono"
                                     "Courier New")
                       when (member font (font-family-list))
                       do (progn
                            (set-face-attribute 'default nil
                                                :family font
                                                :weight 'normal
                                                :height 140)
                            (message "Font: %s @ 14pt" font)
                            (cl-return)))
              ;; Load theme after frame creation
              ;; Path removed (themes-dir is set above)
              (load-theme 'varhammer t)
              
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
  (setq dired-listing-switches "-alh --group-directories-first"
        dired-dwim-target t
        dired-recursive-copies 'always
        dired-recursive-deletes 'top
        dired-kill-when-opening-new-dired-buffer t
        dired-auto-revert-buffer t
        dired-create-destination-dirs 'ask
        delete-by-moving-to-trash t
        wdired-allow-to-change-permissions t
        ls-lisp-dirs-first t))