;;; early-init.el -*- lexical-binding: t -*-

;; set before the first window opens so it never flashes white
(setq default-frame-alist
      '((tool-bar-lines . 0)
        (menu-bar-lines . 0)
        (vertical-scroll-bars . nil)
        (background-color . "#1c1b19")
        (foreground-color . "#d8d0c0")))
;; fewer pauses while language servers talk
(setq gc-cons-threshold (* 64 1024 1024)
      read-process-output-max (* 1024 1024))

(setq tool-bar-mode nil
      menu-bar-mode nil
      scroll-bar-mode nil
      frame-resize-pixelwise t)
