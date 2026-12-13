;;; code.el -*- lexical-binding: t -*-

;;; languages

(setopt treesit-enabled-modes
        '(rust-ts-mode python-ts-mode typescript-ts-mode tsx-ts-mode js-ts-mode json-ts-mode
          go-ts-mode go-mod-ts-mode c-ts-mode c++-ts-mode bash-ts-mode css-ts-mode toml-ts-mode
          yaml-ts-mode lua-ts-mode dockerfile-ts-mode))
(setq treesit-font-lock-level 4)

(use-package fish-mode)

(define-derived-mode my/qml-mode js-mode "QML")
(font-lock-add-keywords
 'my/qml-mode
 '(("\\_<\\(property\\|signal\\|readonly\\|required\\|component\\|pragma\\|alias\\)\\_>" . 'font-lock-keyword-face)
   ("\\_<\\([A-Z][A-Za-z0-9_.]*\\)[ \t]*{" 1 'font-lock-type-face)
   ("^[ \t]*\\([a-z][A-Za-z0-9_.]*\\)[ \t]*:" 1 'font-lock-property-use-face)))
(add-to-list 'auto-mode-alist '("\\.qml\\'" . my/qml-mode))

;;; language servers: completion, errors, jumping around

(use-package eglot
  :ensure nil
  :hook ((rust-ts-mode python-ts-mode typescript-ts-mode tsx-ts-mode js-ts-mode go-ts-mode
          c-ts-mode c++-ts-mode my/qml-mode)
         . eglot-ensure)
  :config
  (setq eglot-autoshutdown t
        eglot-events-buffer-config '(:size 0)   ; logging every message is slow
        eglot-ignored-server-capabilities '(:inlayHintProvider))
  (add-to-list 'eglot-server-programs '(my/qml-mode . ("qmlls6")))
  (add-to-list 'eglot-server-programs '(markdown-mode . ("harper-ls" "--stdio"))))

;;; spelling and grammar in notes

(setq-default eglot-workspace-configuration
              '(:harper-ls (:dialect "American"
                            :linters (:AvoidCurses :json-false
                                      :UseTitleCase :json-false
                                      :UseEllipsisCharacter :json-false
                                      :Wanna :json-false))))

(defface my/spelling '((t)) "Mistakes in notes.")

(defun my/spell-check ()
  (face-remap-add-relative 'flymake-note 'my/spelling)
  (setq-local flymake-show-diagnostics-at-end-of-line nil)
  (when (executable-find "harper-ls")
    (eglot-ensure)))
(add-hook 'markdown-mode-hook #'my/spell-check)

;; the folder open in the sidebar is the project, even without git
(defun my/project (dir)
  (when (file-in-directory-p dir my/folder)
    (cons 'transient (expand-file-name my/folder))))
(add-hook 'project-find-functions #'my/project)

(setq flymake-show-diagnostics-at-end-of-line 'short
      eldoc-echo-area-use-multiline-p nil)

(use-package corfu
  :config
  (setq corfu-auto t
        corfu-auto-delay 0.1
        corfu-auto-prefix 2
        corfu-auto-trigger "."
        corfu-cycle t
        corfu-preselect 'first
        corfu-popupinfo-delay '(0.3 . 0.1))
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1)
  (corfu-mouse-mode 1)
  (add-hook 'evil-insert-state-exit-hook #'corfu-quit)
  ;; evil's own completion on these keys would hide corfu's next and previous
  (evil-global-set-key 'insert (kbd "C-n") nil)
  (evil-global-set-key 'insert (kbd "C-p") nil))

(use-package eldoc-box)

(setq evil-goto-definition-functions '(evil-goto-definition-xref evil-goto-definition-search)
      xref-show-xrefs-function #'consult-xref
      xref-show-definitions-function #'consult-xref)

;; same keys as zed's vim mode
(dolist (key '(("gr" . xref-find-references)
               ("gI" . eglot-find-implementation)
               ("gy" . eglot-find-typeDefinition)
               ("gh" . eldoc-box-help-at-point)
               ("K" . eldoc-box-help-at-point)
               ("g." . eglot-code-actions)
               ("]d" . flymake-goto-next-error)
               ("[d" . flymake-goto-prev-error)))
  (evil-define-key* 'normal prog-mode-map (kbd (car key)) (cdr key)))
(evil-define-key* '(normal insert) prog-mode-map
  [C-down-mouse-1] #'ignore
  [C-mouse-1] #'xref-find-definitions-at-mouse)

(defun my/code-menu (menu click)
  (when (bound-and-true-p eglot--managed-mode)
    (when (and (mouse-event-p click) (not (use-region-p)))
      (mouse-set-point click))
    (define-key-after menu [code-separator] menu-bar-separator)
    (define-key-after menu [fix] '(menu-item "Quick Fix" eglot-code-actions)))
  (when (and (bound-and-true-p eglot--managed-mode) (derived-mode-p 'prog-mode))
    (define-key-after menu [definition] '(menu-item "Go to Definition" xref-find-definitions))
    (define-key-after menu [implementation] '(menu-item "Go to Implementation" eglot-find-implementation))
    (define-key-after menu [references] '(menu-item "Find References" xref-find-references))
    (define-key-after menu [rename] '(menu-item "Rename Symbol" eglot-rename)))
  menu)
(add-hook 'context-menu-functions #'my/code-menu t)

;;; terminal

(use-package eat
  :config
  (setq eat-kill-buffer-on-exit t
        explicit-shell-file-name "/usr/bin/fish")
  (evil-set-initial-state 'eat-mode 'emacs)   ; every key goes to the shell
  (keymap-set eat-semi-char-mode-map "<escape>"
              (lambda () (interactive) (eat-self-input 1 ?\e)))
  (keymap-set eat-semi-char-mode-map "C-S-v" #'eat-yank)
  (keymap-set eat-semi-char-mode-map "C-S-c" #'kill-ring-save))

(setq window-sides-vertical t)   ; file tree keeps full height beside the terminal

(defun my/terminal ()
  (interactive)
  (let* ((folder (directory-file-name (expand-file-name my/folder)))
         (eat-buffer-name (format "*terminal %s*" folder))
         (window (get-buffer-window eat-buffer-name)))
    (if window
        (delete-window window)
      (unless (get-buffer eat-buffer-name)
        (let ((default-directory (file-name-as-directory folder)))
          (save-window-excursion (eat))))
      (select-window (display-buffer-in-side-window
                      (get-buffer eat-buffer-name) '((side . bottom) (window-height . 0.3)))))))

(defun my/terminal-here ()
  (interactive)
  (let ((default-directory (expand-file-name my/folder)))
    (eat nil t)))

(global-set-key (kbd "C-`") #'my/terminal)
(evil-global-set-key 'emacs (kbd "C-`") #'my/terminal)

(provide 'code)
