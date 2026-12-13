;;; splash.el -*- lexical-binding: t -*-

(require 'svg)

(defface my/splash-logo '((t)) "Splash logo.")
(defface my/splash-key '((t)) "Splash shortcut keys.")
(defface my/splash-dim '((t)) "Splash secondary text.")

(defvar my/splash-logo
  '("       ███▄           "
    "      ▄█████          "
    "     ▄███████   ▄▄    "
    "   ▄█████████ ▄███    "
    " ▄█████▀  ▀████████   "
    " ████▀      ▀█████    "
    "████          ████▀   "
    "▀███▄        ▄██▀     "
    "   ▀██████████▀       "))

(defvar my/splash-items
  '(("o" "open folder" my/open-folder)
    ("e" "file tree" my/toggle-sidebar)
    ("f" "find file" my/find-file)
    ("/" "search" my/search-folder)
    ("r" "recent files" consult-recent-file)
    ("t" "terminal" my/terminal)
    ("c" "config" my/open-config)
    ("?" "shortcuts" my/show-keys)
    ("q" "quit" save-buffers-kill-terminal)))

(defvar my/splash-width 34)

(define-derived-mode my/splash-mode special-mode "splash"
  (setq-local mode-line-format nil
              line-spacing 0
              cursor-in-non-selected-windows nil)
  (visual-line-mode -1)
  (setq truncate-lines t)
  (add-hook 'window-size-change-functions #'my/splash-resize nil t))

(defun my/splash-center (width)
  (insert (propertize " " 'display `(space :align-to (- center ,(/ width 2.0))))))

(defun my/splash-text (text face)
  (my/splash-center (string-width text))
  (insert (propertize text 'face face) "\n"))

;; drawn as an image because the font leaves gaps between rows of blocks
(defun my/splash-insert-logo ()
  (let* ((w 11) (h 13)
         (color (face-foreground 'my/splash-logo nil t))
         (svg (svg-create (* w (string-width (car my/splash-logo)))
                          (* 2 h (length my/splash-logo))
                          :shape-rendering "crispEdges")))
    (seq-do-indexed
     (lambda (line row)
       (seq-do-indexed
        (lambda (char col)
          (unless (eq char ?\s)
            (svg-rectangle svg (* w col) (+ (* 2 h row) (if (eq char ?▄) h 0))
                           w (if (eq char ?█) (* 2 h) h) :fill color)))
        line))
     my/splash-logo)
    (let ((image (svg-image svg :scale 1)))
      (insert (propertize " " 'display `(space :align-to (- center (0.5 . ,image)))))
      (insert-image image)
      (insert "\n"))))

(defun my/splash-button (key label action)
  (my/splash-center my/splash-width)
  (insert-text-button
   (concat (propertize (string-pad label (- my/splash-width (length key))) 'face 'default)
           (propertize key 'face 'my/splash-key))
   'mouse-face 'highlight 'follow-link t
   'action action)
  (insert (propertize "\n" 'line-spacing 0.4)))

(defun my/splash-recent ()
  (seq-take (seq-filter #'file-directory-p my/recent-folders) 5))

(defun my/splash-open-recent ()
  (interactive)
  (let ((folder (nth (- last-command-event ?1) (my/splash-recent))))
    (when folder (my/switch-folder folder))))

(defun my/splash-draw (height)
  (let* ((inhibit-read-only t)
         (recent (my/splash-recent))
         (lines (+ (length my/splash-logo) (* 1.4 (length my/splash-items))
                   (if recent (+ 2 (* 1.4 (length recent))) 0) 5)))
    (erase-buffer)
    (insert (make-string (max 1 (floor (- height lines) 2)) ?\n))
    (my/splash-insert-logo)
    (insert "\n\n")
    (dolist (item my/splash-items)
      (my/splash-button (nth 0 item) (nth 1 item)
                        (lambda (_) (call-interactively (nth 2 item)))))
    (when recent
      (insert "\n")
      (seq-do-indexed
       (lambda (folder i)
         (my/splash-button (number-to-string (1+ i))
                           (truncate-string-to-width (file-name-nondirectory (directory-file-name folder))
                                                     (- my/splash-width 4) nil nil "…")
                           (lambda (_) (my/switch-folder folder))))
       recent))
    (insert "\n")
    (my/splash-text (format "%d packages in %s" (length package-activated-list)
                            (emacs-init-time "%.2fs"))
                    'my/splash-dim)
    (goto-char (point-min))
    (forward-button 1)))

(defun my/splash-resize (window)
  (with-current-buffer (window-buffer window)
    (my/splash-draw (window-body-height window))
    (set-window-point window (point))
    (set-window-start window (point-min))))

(defun my/splash ()
  (interactive)
  (let ((buffer (get-buffer-create "*splash*")))
    (with-current-buffer buffer
      (unless (derived-mode-p 'my/splash-mode) (my/splash-mode))
      (my/splash-draw (window-body-height)))
    (when (called-interactively-p 'any) (switch-to-buffer buffer))
    buffer))

(evil-set-initial-state 'my/splash-mode 'motion)
(dolist (item my/splash-items)
  (evil-define-key* 'motion my/splash-mode-map (kbd (nth 0 item)) (nth 2 item)))
(dolist (n '("1" "2" "3" "4" "5"))
  (evil-define-key* 'motion my/splash-mode-map (kbd n) #'my/splash-open-recent))
(evil-define-key* 'motion my/splash-mode-map
  "j" #'forward-button
  "k" #'backward-button
  (kbd "<down>") #'forward-button
  (kbd "<up>") #'backward-button
  (kbd "RET") #'push-button)

(provide 'splash)
