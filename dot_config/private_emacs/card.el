;;; card.el -*- lexical-binding: t -*-

;; ```card blocks, same rules as shiki-languages/card.json in the vault

(defface card-heading '((t)) "Card headings.")
(defface card-key '((t)) "Card keys, the part before the colon.")
(defface card-bullet '((t)) "Card list bullets.")
(defface card-macro '((t)) "{{char}} and {{user}}.")
(defface card-tag '((t)) "<tags>.")
(defface card-bold '((t)) "**bold**.")
(defface card-italic '((t)) "*italic*.")
(defface card-quote '((t)) "Quoted speech.")

(defvar card-font-lock-keywords
  '(("^#\\{1,6\\}[ \t]+.*$" 0 'card-heading)
    ("^[ \t]*\\([-*+]\\|[0-9]+\\.\\)[ \t]+\\([^:\n]+?\\)\\(:\\)"
     (1 'card-bullet) (2 'card-key) (3 'shadow))
    ("^[ \t]*\\([-*+]\\|[0-9]+\\.\\)[ \t]" 1 'card-bullet)
    ("\"[^\"\n]*\"" 0 'card-quote keep)
    ("\\*\\*[^*\n]+\\*\\*" 0 'card-bold prepend)
    ("\\(?:^\\|[^*[:word:]]\\)\\(\\*[^*[:space:]][^*\n]*\\*\\)\\(?:$\\|[^*[:word:]]\\)"
     1 'card-italic prepend)
    ("</?[A-Za-z_][A-Za-z0-9_-]*>" 0 'card-tag t)
    ("{{[^}\n]+}}" 0 'card-macro t)))

(define-derived-mode card-mode nil "Card"
  (setq font-lock-defaults '(card-font-lock-keywords t)))

;;; "speech" in notes, outside code and html

(defface my/quote '((t)) "Text in double quotes.")

(defun my/match-quote (limit)
  (let (found)
    (while (and (not found)
                (re-search-forward "\"[^\"\n]+\"\\|“[^”\n]+”" limit t))
      (let ((start (match-beginning 0)))
        (setq found (not (or (get-text-property start 'markdown-gfm-code)
                             (seq-intersection
                              (ensure-list (get-text-property start 'face))
                              '(markdown-inline-code-face markdown-html-attr-value-face
                                markdown-url-face markdown-link-title-face)))))))
    found))

(add-hook 'markdown-mode-hook
          (lambda () (font-lock-add-keywords nil '((my/match-quote 0 'my/quote prepend)) t)))

;;; wrapping, code block padding and copy button

(defvar my/block-pad (propertize "  " 'face 'markdown-code-face))

(defun my/copy-block (pos)
  (interactive "d")
  (save-excursion
    (goto-char pos)
    (end-of-line)
    (if (not (re-search-backward "^[ \t]*```[^`\n]*$" nil t))
        (message "not in a code block")
      (forward-line 1)
      (let ((start (point)))
        (if (not (re-search-forward "^[ \t]*```[ \t]*$" nil t))
            (message "not in a code block")
          (kill-new (buffer-substring-no-properties
                     start (max start (1- (line-beginning-position)))))
          (message "copied"))))))

(defun my/copy-block-click (event)
  (interactive "e")
  (with-current-buffer (window-buffer (posn-window (event-start event)))
    (my/copy-block (posn-point (event-start event)))))

(defvar my/copy-button
  (concat (propertize " " 'display '(space :align-to (- right 6)) 'face 'markdown-code-face)
          (propertize "copy" 'face '(shadow markdown-code-face) 'mouse-face 'highlight
                      'pointer 'hand
                      'keymap (define-keymap "<mouse-1>" #'my/copy-block-click
                                "<down-mouse-1>" #'ignore))))

(defun my/style-lines (limit)
  (remove-overlays (point) limit 'my/copy t)
  (while (< (point) limit)
    (let* ((bol (line-beginning-position))
           (eol (line-end-position))
           (next (min (point-max) (1+ eol)))
           (begin (get-text-property bol 'markdown-gfm-block-begin))
           (end (get-text-property bol 'markdown-gfm-block-end)))
      ;; wrapped lines start under the text of their bullet or quote
      (let ((code (or begin end (get-text-property bol 'markdown-gfm-code)))
            (indent (save-excursion
                      (goto-char bol)
                      (looking-at "[ \t]*\\(?:\\(?:[-*+>]\\|[0-9]+\\.\\)[ \t]+\\)?")
                      (- (match-end 0) bol))))
        (when code
          (put-text-property bol next 'line-prefix my/block-pad))
        (put-text-property bol next 'wrap-prefix
                           (if code
                               (concat my/block-pad
                                       (propertize (make-string indent ?\s)
                                                   'face 'markdown-code-face))
                             (make-string indent ?\s))))
      (when (and begin (< eol next))
        (put-text-property eol next 'line-height 1.4)
        (let ((button (make-overlay eol eol)))
          (overlay-put button 'my/copy t)
          (overlay-put button 'after-string
                       ;; buttons sharing one string all highlight the first when hovered
                       (copy-sequence my/copy-button))))
      (when (and end (< eol next))
        (put-text-property eol next 'line-spacing 0.5)))
    (forward-line 1)
    (when (eobp) (goto-char limit)))
  nil)

(defun my/style-lines-setup ()
  (setq-local font-lock-extra-managed-props
              (append '(line-prefix wrap-prefix line-height line-spacing) font-lock-extra-managed-props))
  (font-lock-add-keywords nil '((my/style-lines)) t))

(add-hook 'markdown-mode-hook #'my/style-lines-setup)

(provide 'card)
