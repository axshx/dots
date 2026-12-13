;;; init.el -*- lexical-binding: t -*-

;; the open folder, remembered between restarts
(defvar my/folder "~/")
(defvar my/recent-folders (list my/folder))

;;; looks

(add-to-list 'custom-theme-load-path (locate-user-emacs-file "themes"))
(load-theme 'ember t)
(set-face-attribute 'default nil
                    :family "JetBrainsMono Nerd Font Mono" :weight 'light :height 150)
(setq-default line-spacing 0.15)

(setq-default mode-line-format
              '((:eval (propertize (or evil-mode-line-tag "") 'face 'minibuffer-prompt)) " %b"
                (:eval (if (and buffer-file-name (buffer-modified-p)) " ●" ""))
                mode-line-format-right-align
                mode-name "  %l:%c "))

;; blank line pinned above the text, as top padding
(defun my/top-padding ()
  (setq-local header-line-format " "))
(add-hook 'text-mode-hook #'my/top-padding)
(add-hook 'prog-mode-hook #'my/top-padding)

;;; behaviour

;; settings changed through emacs menus land here, not in this file
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file t)

;; keeps foo~ and #foo# files out of the notes folder
(defvar my/backup-dir (locate-user-emacs-file "backups/"))
(make-directory my/backup-dir t)
(setq backup-directory-alist `(("." . ,my/backup-dir))
      auto-save-file-name-transforms `((".*" ,my/backup-dir t))
      create-lockfiles nil)

(setq inhibit-startup-screen t
      use-short-answers t
      ring-bell-function 'ignore
      delete-by-moving-to-trash t
      recentf-max-saved-items 100
      recentf-exclude '("/elpa/" "/custom\\.el"))
(setq-default indent-tabs-mode nil)
(fset 'display-startup-echo-area-message #'ignore)

(recentf-mode 1)
(setq savehist-additional-variables '(my/folder my/recent-folders))
(savehist-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)     ; picks up edits made in obsidian or zed
(global-visual-line-mode 1)
(pixel-scroll-precision-mode 1)
(setq which-key-idle-delay 0.4)
(which-key-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'electric-pair-local-mode)

;;; right click menu

(defun my/split-menu (menu _click)
  (define-key-after menu [split-separator] menu-bar-separator)
  (define-key-after menu [split-right] '(menu-item "Split Right" split-window-right))
  (define-key-after menu [split-down] '(menu-item "Split Down" split-window-below))
  (define-key-after menu [close-split] '(menu-item "Close Split" delete-window))
  menu)
(context-menu-mode 1)
(add-hook 'context-menu-functions #'my/split-menu t)

;;; packages

(require 'package)
(setq use-package-always-ensure t)

;; evil 1.15.0 errors on emacs 31, the fix is only in the dev archive
;; melpa is only here for treemacs
(add-to-list 'package-archives '("nongnu-devel" . "https://elpa.nongnu.org/nongnu-devel/"))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(setq package-archive-priorities '(("nongnu-devel" . -2) ("melpa" . -1))
      package-pinned-packages '((evil . "nongnu-devel")))

(use-package evil
  :init
  (setq evil-undo-system 'undo-redo
        evil-want-C-u-scroll t
        evil-mode-line-format nil)
  :config
  (evil-mode 1))

(use-package vertico :config (vertico-mode 1))
(use-package marginalia :config (marginalia-mode 1))
(use-package orderless
  :config (setq completion-styles '(orderless basic)))
(use-package consult)

(use-package visual-fill-column
  :hook (text-mode . visual-fill-column-mode)
  :config
  (setq-default visual-fill-column-width 90
                visual-fill-column-center-text t))

(use-package markdown-mode
  :init
  (setq markdown-enable-wiki-links t
        markdown-wiki-link-alias-first nil   ; obsidian writes [[file|alias]]
        markdown-wiki-link-search-type '(sub-directories parent-directories)
        markdown-link-space-sub-char " "
        markdown-fontify-code-blocks-natively t)
  :config
  ;; the older cards are in ```ini blocks
  (dolist (lang '("card" "charcard" "ini" "ini-custom"))
    (add-to-list 'markdown-code-lang-modes (cons lang 'card-mode))))
(load (locate-user-emacs-file "card") nil t)
(load (locate-user-emacs-file "images") nil t)
(load (locate-user-emacs-file "code") nil t)

;;; tabs

(require 'tab-line)
(setq tab-line-new-button-show nil
      tab-line-close-button (propertize "× " 'keymap tab-line-tab-close-map
                                        'mouse-face 'tab-line-close-highlight)
      tab-line-close-tab-function #'kill-buffer
      tab-line-tab-name-function (lambda (buffer &optional _) (format "  %s " (buffer-name buffer)))
      tab-line-tabs-function (lambda ()
                               (seq-filter #'buffer-file-name (tab-line-tabs-fixed-window-buffers))))
(add-hook 'find-file-hook #'tab-line-mode)

;;; folders and files

(use-package treemacs
  :config
  (setq treemacs-width 30
        treemacs-show-hidden-files nil
        treemacs-user-mode-line-format 'none)
  (define-key treemacs-mode-map [mouse-1] #'treemacs-single-click-expand-action)
  (add-hook 'treemacs-mode-hook #'my/top-padding)
  (treemacs-git-mode 'deferred)
  (treemacs-filewatch-mode 1)
  (treemacs-create-theme "ember"
    :config
    (progn
      (treemacs-create-icon :icon "" :extensions (root-open root-closed) :fallback "")
      (treemacs-create-icon :icon "▾ " :extensions (dir-open tag-open) :fallback "▾ ")
      (treemacs-create-icon :icon "▸ " :extensions (dir-closed tag-closed) :fallback "▸ ")
      (treemacs-create-icon :icon "  " :extensions (fallback tag-leaf) :fallback "  ")))
  (treemacs-load-theme "ember"))
(use-package treemacs-evil
  :after (treemacs evil)
  :demand t
  :config
  ;; context-menu-mode would otherwise hide treemacs' own right click menu
  (evil-define-key* 'treemacs treemacs-mode-map
    [down-mouse-3] #'ignore
    [mouse-3] #'treemacs-rightclick-menu))

;; treemacs sees edited files but not commits or branch switches, git logs both here
(defvar my/git-watch nil)
(defun my/watch-git ()
  (when my/git-watch (file-notify-rm-watch my/git-watch))
  (let* ((default-directory (expand-file-name my/folder))
         (log (car (process-lines-ignore-status "git" "rev-parse" "--git-path" "logs/HEAD"))))
    (setq my/git-watch
          (and log (file-exists-p log)
               (file-notify-add-watch (expand-file-name log) '(change)
                                      (lambda (_) (run-at-time 0.5 nil #'my/refresh-sidebar)))))))

(defun my/refresh-sidebar ()
  (when (treemacs-get-local-window)
    (with-selected-window (treemacs-get-local-window)
      (treemacs-refresh))))

(defun my/show-sidebar ()
  (let ((path (directory-file-name (expand-file-name my/folder))))
    (treemacs--show-single-project path (file-name-nondirectory path))
    (my/watch-git)))

(defun my/toggle-sidebar ()
  (interactive)
  (require 'treemacs)
  (if (treemacs-get-local-window)
      (delete-window (treemacs-get-local-window))
    (my/show-sidebar)))

(defun my/switch-folder (folder)
  (setq my/folder (abbreviate-file-name (file-name-as-directory (expand-file-name folder))))
  (setq my/recent-folders (seq-take (cons my/folder (delete my/folder my/recent-folders)) 10))
  (require 'treemacs)
  (my/show-sidebar))

(defun my/open-folder ()
  (interactive)
  (let ((choice (completing-read "Open folder: " (cons "browse..." my/recent-folders) nil t)))
    (when (equal choice "browse...")
      (setq choice (read-directory-name "Folder: " "~/" nil t)))
    (my/switch-folder choice)))

(defun my/new-file (name)
  (interactive "sNew file (.md if you leave it off): ")
  (find-file (expand-file-name (if (file-name-extension name) name (concat name ".md"))
                               my/folder)))

(defun my/find-file ()
  (interactive)
  (let ((default-directory my/folder))
    (find-file (completing-read "Find: " (process-lines-ignore-status "rg" "--files") nil t))))

(defun my/search-folder ()
  (interactive)
  (consult-ripgrep my/folder))

(defun my/open-config ()
  (interactive)
  (find-file (locate-user-emacs-file "init.el")))

(defun my/show-keys ()
  (interactive)
  (setq unread-command-events (listify-key-sequence (kbd "SPC"))))

;;; keys

(global-set-key (kbd "C-=") #'global-text-scale-adjust)
(global-set-key (kbd "C--") #'global-text-scale-adjust)
(global-set-key (kbd "C-0") #'global-text-scale-adjust)

;; normal editor keys, so nothing surprising happens mid-meeting
(evil-global-set-key 'normal (kbd "C-s") #'save-buffer)
(evil-global-set-key 'insert (kbd "C-s") #'save-buffer)
(evil-global-set-key 'normal (kbd "C-z") #'evil-undo)
(evil-global-set-key 'insert (kbd "C-z") #'evil-undo)
(evil-global-set-key 'insert (kbd "C-v") #'yank)
(evil-global-set-key 'visual (kbd "C-c") #'evil-yank)

;; move by what you see, not by file line, since long lines wrap
(dolist (state '(normal visual))
  (evil-global-set-key state "j" #'evil-next-visual-line)
  (evil-global-set-key state "k" #'evil-previous-visual-line))

(evil-global-set-key 'normal "gt" #'tab-line-switch-to-next-tab)
(evil-global-set-key 'normal "gT" #'tab-line-switch-to-prev-tab)
(global-set-key (kbd "C-<tab>") #'tab-line-switch-to-next-tab)

;; by default escape is a prefix here, and pressing it three times closes every split
(global-set-key [escape] #'keyboard-quit)
(define-key minibuffer-local-map [escape] #'abort-minibuffers)

(evil-set-leader '(normal visual motion treemacs) (kbd "SPC"))
(dolist (key '(("e" "file tree" my/toggle-sidebar)
               ("o" "open folder" my/open-folder)
               ("f" "find file" my/find-file)
               ("/" "search in files" my/search-folder)
               ("n" "new file" my/new-file)
               ("r" "recent files" consult-recent-file)
               ("b" "open files" consult-buffer)
               ("y" "copy code block" my/copy-block)
               ("t" "terminal" my/terminal)
               ("T" "terminal in this split" my/terminal-here)
               ("a" "quick fix" eglot-code-actions)
               ("R" "rename symbol" eglot-rename)
               ("p" "problems" consult-flymake)
               ("w" "close tab" kill-current-buffer)
               ("m" "menu bar" menu-bar-mode)
               ("v" "split right" split-window-right)
               ("s" "split down" split-window-below)
               ("x" "close split" delete-window)
               ("d" "splash" my/splash)
               ("c" "config" my/open-config)))
  (evil-define-key* '(normal visual motion treemacs) 'global
    (kbd (concat "<leader>" (nth 0 key))) (cons (nth 1 key) (nth 2 key))))

;;; splash

(load (locate-user-emacs-file "splash") nil t)
;; `emacs some-folder` opens it like `zed some-folder`, `emacs some-file` just the file
(add-hook 'command-line-functions
          (lambda ()
            (when (file-directory-p argi)
              (switch-to-buffer (my/splash))
              (my/switch-folder argi)
              t)))
(unless (seq-some #'file-exists-p (cdr command-line-args))
  (setq initial-buffer-choice #'my/splash))
