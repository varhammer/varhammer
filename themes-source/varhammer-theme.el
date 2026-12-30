;;; varhammer-theme.el --- Minimal version of varhammer theme

(deftheme varhammer
  "Dark theme with deep blue background and vibrant accents")

(let ((bg "#1B2845")          ; deep blue background
      (fg "#E6E8FF")          ; light foreground text
      (magenta "#D72483")     ; magenta for keywords/cursor
      (green "#9CEC5B")       ; green for names/prompts/sizes
      (blue "#5899E2")        ; blue for types/lazy highlight
      (blue-alt "#335C81")    ; muted blue for comments
      (cyan "#94C9FF")        ; cyan for strings/annotations
      (highlight "#2A3655")   ; subtle background highlight
      )

  (custom-theme-set-faces
   'varhammer

   `(default ((t (:background ,bg :foreground ,fg))))
   `(cursor ((t (:background ,magenta))))
   `(region ((t (:background ,highlight))))
   `(hl-line ((t (:background ,highlight))))
   `(shadow ((t (:foreground ,blue-alt))))

   ;; Syntax highlighting
   `(font-lock-comment-face ((t (:foreground ,blue-alt
                                 :slant italic))))
   `(font-lock-keyword-face ((t (:foreground ,magenta
                                 :weight bold))))
   `(font-lock-string-face ((t (:foreground ,cyan))))
   `(font-lock-function-name-face ((t (:foreground ,green))))
   ;; file size in fido/dired
   `(font-lock-constant-face ((t (:foreground ,green))))
   `(font-lock-type-face ((t (:foreground ,blue))))
   `(font-lock-warning-face ((t (:foreground ,green
                                 :weight bold)))) ; warnings

   ;; Minibuffer prompts (Find file:, M-x, 1/153 counter, etc.)
   `(minibuffer-prompt ((t (:foreground ,green))))

   ;; Completion metadata and matching
   `(completions-annotations ((t (:foreground ,cyan))))
   `(completions-common-part ((t (:foreground ,fg))))
   `(completions-first-difference ((t (:foreground ,magenta
                                      :weight bold))))
   `(icomplete-selected-match ((t (:background ,highlight
                                    :foreground ,green
                                    :weight bold))))

   ;; Process List buffer names & links
   `(process-menu-buffer ((t (:foreground ,green))))
   `(link ((t (:foreground ,green :underline t))))
   `(link-visited ((t (:foreground ,blue-alt
                       :underline t))))

   ;; UI elements
   `(mode-line ((t (:background "#274060"
                    :foreground ,fg))))
   `(mode-line-inactive ((t (:background "#1B1F36"
                             :foreground ,blue-alt))))
   `(line-number ((t (:foreground ,blue-alt))))
   `(line-number-current-line ((t (:foreground ,magenta
                                   :weight bold))))

   ;; Search & navigation
   `(isearch ((t (:background ,green
                  :foreground ,bg
                  :weight bold))))
   `(lazy-highlight ((t (:background ,blue
                         :foreground ,bg))))

   ;; Parentheses matching
   `(show-paren-match ((t (:background ,magenta
                           :foreground ,fg
                           :weight bold))))
   `(show-paren-mismatch ((t (:background ,green
                              :foreground ,bg
                              :weight bold))))))

(provide-theme 'varhammer)

;;; varhammer-theme.el ends here