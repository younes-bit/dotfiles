;;; early-init.el -*- lexical-binding: t; -*-

;; Do not activate downloaded packages.
(setq package-enable-at-startup nil
      inhibit-startup-screen t
      use-dialog-box nil)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
