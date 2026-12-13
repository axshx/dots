;;; images.el -*- lexical-binding: t -*-

;; shows ![](link) and <img> images under their line, web ones are downloaded once

(require 'xdg)
(defvar my/image-dir (expand-file-name "emacs/images/" (xdg-cache-home)))

;; a deleted image is downloaded again the next time its note is opened
(when (file-directory-p my/image-dir)
  (dolist (file (directory-files my/image-dir t "\\`[0-9a-f]"))
    (when (time-less-p (days-to-time 30)
                       (time-since (file-attribute-modification-time (file-attributes file))))
      (delete-file file))))

(defvar my/image-started (make-hash-table :test 'equal))
(defvar my/image-problems (make-hash-table :test 'equal))

(defun my/image-download (url file buffer)
  (unless (gethash url my/image-started)
    (puthash url t my/image-started)
    (make-directory my/image-dir t)
    (let ((part (concat file ".part")))
      (make-process
       :name "image" :noquery t
       :command (list "curl" "-sfL" "--max-time" "60" "--max-filesize" "50M"
                      "-w" "%{http_code}" "-o" part url)
       :filter (lambda (process code) (process-put process 'code code))
       :sentinel (lambda (process _)
                   (when (eq (process-status process) 'exit)
                     (if (zerop (process-exit-status process))
                         (rename-file part file t)
                       (let ((code (process-get process 'code)))
                         (puthash url (if (member code '(nil "000" "200"))
                                          "couldn't download"
                                        (concat "site refused, error " code))
                                  my/image-problems)))
                     (when (buffer-live-p buffer)
                       (with-current-buffer buffer (font-lock-flush)))))))))

(defun my/image-file (link)
  (if (string-match-p "\\`https?://" link)
      (let ((file (expand-file-name (md5 link) my/image-dir)))
        (if (file-exists-p file)
            file
          (my/image-download link file (current-buffer))
          nil))
    (let ((file (expand-file-name (url-unhex-string link t))))
      (if (file-regular-p file)
          file
        (puthash link "file not found" my/image-problems)
        nil))))

(defun my/image-string (link width)
  (let* ((file (my/image-file link))
         (column (min (* 90 (frame-char-width))
                      (window-body-width (get-buffer-window nil t) t)))
         (image (and file (ignore-errors
                            (create-image file nil nil :max-width (min column (or width column))))))
         (problem (if (and file (not image)) "not an image" (gethash link my/image-problems))))
    (cond (image (concat "\n" (propertize " " 'display image)))
          (problem (propertize (format "  (%s)" problem) 'face 'shadow)))))

(defun my/show-images (limit)
  (remove-overlays (point) limit 'my/image t)
  (while (re-search-forward
          "!\\[[^]\n]*\\](\\([^)\n]+\\))\\|<img[^>\n]*src=[\"']\\([^\"'\n]+\\)[^>\n]*>" limit t)
    (unless (get-text-property (match-beginning 0) 'markdown-gfm-code)
      (let* ((link (or (match-string-no-properties 1) (match-string-no-properties 2)))
             (tag (match-string-no-properties 0))
             (width (and (string-match " width=[\"']?\\([0-9]+\\)[\"' >]" tag)
                         (string-to-number (match-string 1 tag))))
             (end (line-end-position))
             (string (save-match-data (my/image-string link width))))
        (when string
          (let ((overlay (make-overlay end end)))
            (overlay-put overlay 'my/image t)
            (overlay-put overlay 'after-string string))))))
  nil)

(add-hook 'markdown-mode-hook
          (lambda () (font-lock-add-keywords nil '((my/show-images)) t)))

(provide 'images)
