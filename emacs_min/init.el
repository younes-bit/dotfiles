;;; init.el -*- lexical-binding: t; -*-

;; Built-in features only: no package manager, LSP or external checkers.
(setq package-enable-at-startup nil)

;; Keep generated files separate from the configuration.
(defvar my/offline-state-directory
  (expand-file-name "var/" user-emacs-directory))
(dolist (directory '("" "backup/" "auto-save/"))
  (make-directory (expand-file-name directory my/offline-state-directory) t))
(setq custom-file (expand-file-name "custom.el" my/offline-state-directory)
      savehist-file (expand-file-name "history.el" my/offline-state-directory)
      save-place-file (expand-file-name "places.el" my/offline-state-directory)
      backup-directory-alist
      `(("." . ,(expand-file-name "backup/" my/offline-state-directory)))
      auto-save-file-name-transforms
      `((".*" ,(expand-file-name "auto-save/" my/offline-state-directory) t))
      auto-save-list-file-prefix
      (expand-file-name "auto-save/.saves-" my/offline-state-directory)
      backup-by-copying t
      version-control t
      delete-old-versions t
      kept-new-versions 10
      kept-old-versions 2)
(load custom-file t t)

;; Built-in minibuffer completion, with a fallback for Emacs 27.
(require 'icomplete)
(setq completion-styles '(basic partial-completion flex)
      completion-cycle-threshold 3
      tab-always-indent 'complete)
(cond ((fboundp 'fido-vertical-mode) (fido-vertical-mode 1))
      ((fboundp 'fido-mode) (fido-mode 1))
      (t (icomplete-mode 1)))
(require 'dabbrev)
(when (fboundp 'dabbrev-capf)
  (add-hook 'completion-at-point-functions #'dabbrev-capf t))

;; History and cursor positions, without failing on malformed history.
(require 'savehist)
(condition-case err
    (savehist-mode 1)
  ((end-of-file invalid-read-syntax)
   (let ((backup (make-temp-name (concat savehist-file ".corrupt-"))))
     (rename-file savehist-file backup)
     (savehist-mode 1)
     (display-warning 'savehist
                      (format "History backed up to %s: %s"
                              backup (error-message-string err))))))
(save-place-mode 1)
(global-auto-revert-mode 1)

;; Editing and appearance.
(setq-default indent-tabs-mode nil
              tab-width 4)
(setq show-paren-delay 0)
(show-paren-mode 1)
(electric-pair-mode 1)
(column-number-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(windmove-default-keybindings 'meta)
(cua-mode 1)
(setq cua-keep-region-after-copy nil)
(when (display-graphic-p)
  (load-theme (if (>= emacs-major-version 28) 'modus-vivendi 'wombat) t))

;; Reuse native modes; R has no dedicated built-in mode.
(add-to-list 'auto-mode-alist '("\\.cuh?\\'" . c++-mode))
(add-to-list 'auto-mode-alist '("\\.[rR]\\'" . text-mode))
