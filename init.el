;;; init.el  -*- lexical-binding: t; -*-

(when (eq system-type 'cygwin)
  ;; For native Cygwin Emacs-w32 we want to use login shells
  (setenv "PATH" (shell-command-to-string "source ~/.bash_profile; echo -n $PATH"))
  (setenv "PATH" (concat "/usr/bin" path-separator
                       (getenv "PATH")))
  (setq shell-file-name "bash")
  (setenv "SHELL" shell-file-name)
  (setq explicit-shell-file-name shell-file-name)

  (setq explicit-bash-args '("--login" "-i"))
  (setq exec-path (cons "/bin" exec-path))
  )

;;; Packages
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(require 'cl-lib)

(use-package exec-path-from-shell
  :ensure t
  :if (memq window-system '(mac ns x))
  :config (exec-path-from-shell-initialize))

(use-package cov :ensure t :defer t)
(use-package lsp-mode :ensure t :defer t)
(use-package which-key :defer t)          ; built in since Emacs 30
(use-package magit :ensure t :defer t)
(use-package flycheck :ensure t :defer t)
(use-package adoc-mode :ensure t :defer t)
(use-package cmake-mode :ensure t :defer t)
(use-package clang-format :ensure t :defer t)
(use-package structurizr-mode
  :vc (:url "https://github.com/gilesp/structurizr-mode")
  :mode "\\.dsl\\'")

;;; c-xrefactory, a clone of the stable branch of
;;; https://github.com/thoni56/c-xrefactory
(let ((c-xref-load (expand-file-name "~/.local/share/c-xrefactory/load.el")))
  (if (file-exists-p c-xref-load)
      (load c-xref-load)
    (message "c-xrefactory is not cloned to %s" c-xref-load)))

;;; Formatting and indentation
(setq-default tab-width 4)
(setq c-basic-offset 4)
(setq c-tab-always-indent t)
(setq-default indent-tabs-mode nil)

(add-hook 'before-save-hook 'whitespace-cleanup)

;; Compilation keys
(global-set-key [f10] 'compile)
(global-set-key [f9] 'next-error)
(global-set-key [S-f9] 'previous-error)
(setq compilation-scroll-output t)

(defun move-text-internal (arg)
   (cond
    ((and mark-active transient-mark-mode)
     (if (> (point) (mark))
        (exchange-point-and-mark))
     (let ((column (current-column))
          (text (delete-and-extract-region (point) (mark))))
       (forward-line arg)
       (move-to-column column t)
       (set-mark (point))
       (insert text)
       (exchange-point-and-mark)
       (setq deactivate-mark nil)))
    (t
     (beginning-of-line)
     (when (or (> arg 0) (not (bobp)))
       (forward-line)
       (when (or (< arg 0) (not (eobp)))
        (transpose-lines arg))
       (forward-line -1)))))
(defun move-text-down (arg)
   "Move region (transient-mark-mode active) or current line
  arg lines down."
   (interactive "*p")
   (move-text-internal arg))
(defun move-text-up (arg)
   "Move region (transient-mark-mode active) or current line
  arg lines up."
   (interactive "*p")
   (move-text-internal (- arg)))

(global-set-key [\M-\S-up] 'move-text-up)
(global-set-key [\M-\S-down] 'move-text-down)


(global-set-key [kp-delete] 'delete-char)
(if (eq system-type 'darwin)
    (setq mac-option-modifier nil
      mac-command-modifier 'meta
      x-select-enable-clipboard t
      shell-file-name "/opt/homebrew/bin/bash"))

;; Colorize compilation buffer
(ignore-errors
  (require 'ansi-color)
  (defun my-colorize-compilation-buffer ()
    (when (eq major-mode 'compilation-mode)
      (ansi-color-apply-on-region compilation-filter-start (point-max))))
  (add-hook 'compilation-filter-hook 'my-colorize-compilation-buffer))

;; Extra c-mode patterns
(add-to-list 'auto-mode-alist '("\\.mock\\'" . c-mode))

;; Extra c-mode hooks
(defun my-c-mode-common-hook ()
  ;; my customizations for all of c-mode and related modes
  (cov-mode)
  (lsp)
  )
(add-hook 'c-mode-common-hook 'my-c-mode-common-hook)

;; Extra Makefile-mode pattern
(setq auto-mode-alist
        (cons '("Makefile\\.*" . makefile-mode) auto-mode-alist))

;; Magit
(global-set-key (kbd "C-x g") 'magit-status)

;; Cov-mode
(setq cov-coverage-mode t)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(ansi-color-faces-vector
   [default default default italic underline success warning error])
 '(column-number-indicator-zero-based nil)
 '(compilation-auto-jump-to-first-error t)
 '(compilation-scroll-output 'first-error)
 '(custom-enabled-themes '(tango-dark))
 '(package-selected-packages
   '(ansi clang-format clang-format+ commander cov dap-mode elquery epl f
          git lsp-mode lsp-ui magit php-mode realgud realgud-lldb
          shut-up))
 '(safe-local-variable-values
   '((eval when (boundp 'todotxt-file)
           (setq todotxt-file
                 (expand-file-name "todo.txt"
                                   (dir-locals-find-file "."))))
     (eval when (boundp 'todo-txt-done-file)
           (setq todotxt-done-file
                 (expand-file-name "done.txt"
                                   (dir-locals-find-file "."))))
     (eval when (boundp 'todo-txt-file)
           (setq todotxt-file
                 (expand-file-name "todo.txt"
                                   (dir-locals-find-file "."))))
     (eval when (boundp 'todo-txt-done-file)
           (setq todotxt-done-file
                 (expand-file-name "done.txt" __dir__)))
     (eval when (boundp 'todo-txt-file)
           (setq todotxt-file (expand-file-name "todo.txt" __dir__)))
     (eval when (boundp 'todo-txt-done-file)
           (setq todo-txt-done-file
                 (expand-file-name "done.txt"
                                   (projectile-project-root))))
     (eval when (boundp 'todo-txt-file)
           (setq todo-txt-file
                 (expand-file-name "todo.txt"
                                   (projectile-project-root))))
     (org-todo-keyword-faces ("DOING" . "orange")
                             ("REQUIRES" . "dark orange"))
     (eval c-set-offset 'arglist-close '0) (c-default-style . "k&r")
     (org-todo-keyword-faces ("DOING" . "orange")))))

;; Increase/Decrease font size for all buffers
(global-set-key (kbd "C-+")
                (lambda ()
                  (interactive)
                  (let ((h (face-attribute 'default :height)))
                    (set-face-attribute 'default nil :height (+ h 10)))))

(global-set-key (kbd "C--")
                (lambda ()
                  (interactive)
                  (let ((h (face-attribute 'default :height)))
                    (set-face-attribute 'default nil :height (- h 10)))))


(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;; Make compile-buffer reset errors when a string is found
;; It's purpose is to be able to run change detection and execution
;; using M-x compile using fswatch/watchexec,extr etc.
;; See https://emacs.stackexchange.com/a/64883/11598
;; This runs with the *compilation* buffer current.  see the documentation
;; for `compilation-filter-hook'
(defun my/forget-compilation-errors ()
  (let ((inserted-string (buffer-substring-no-properties
                          compilation-filter-start (point))))
    (when (string-match-p "Starting..." inserted-string)
      (compilation-forget-errors))))
(add-hook 'compilation-filter-hook #'my/forget-compilation-errors)

(defadvice compilation-forget-errors (after reset-num-errors-found activate)
  (progn
    (setq-local compilation-num-errors-found 0)
    (setq-local compilation-num-warnings-found 0)
    (setq-local compilation-num-infos-found 0)))

;; lsp-ui-doc's popup on mouse hover also tracks the mouse and clears the
;; echo area. Its hover child frame is also the likely reason macOS switched
;; to another Space with Emacs full screen.
(setq lsp-ui-doc-show-with-mouse nil)
;; Show it instead when the cursor rests on a symbol. That doesn't track the mouse.
(setq lsp-ui-doc-show-with-cursor t
      lsp-ui-doc-delay 0.5)

;; dap-mode's mouse-hover tooltip makes every mouse movement in an lsp
;; buffer run a command, which clears the echo area, e.g. right after
;; a menu choice. Keep the other auto-configured debug windows.
(setq dap-auto-configure-features
      '(sessions locals breakpoints expressions controls))

(with-eval-after-load 'lsp-mode
  (progn
    (add-hook 'lsp-mode-hook #'lsp-enable-which-key-integration)
    (define-key lsp-mode-map (kbd "C-c l") lsp-command-map)))
