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
(use-package lsp-mode :ensure t :defer t
  :init (setq lsp-keymap-prefix "C-c l"))
(use-package lsp-ui :ensure t :defer t)     ; lsp-mode turns it on
(use-package bison-mode :ensure t :defer t)
;; lsp's own recommendation, it allocates a lot
(setq gc-cons-threshold 100000000)
(use-package which-key :config (which-key-mode))   ; built in since Emacs 30
(use-package magit :ensure t :defer t)
(use-package flycheck :ensure t :defer t
  ;; Leave next-error (F9) to compilation
  :init (setq flycheck-standard-error-navigation nil))
(use-package adoc-mode :ensure t :defer t)
(use-package markdown-mode :ensure t :defer t)
(use-package cmake-mode :ensure t :defer t)
(use-package clang-format :ensure t :bind ("C-c TAB" . clang-format-region))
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
(setq-default fill-column 88)
(setq sgml-basic-offset 4
      nxml-child-indent 4
      org-enforce-todo-dependencies t)

;; Clean up whitespace on save, but only in program buffers
(add-hook 'prog-mode-hook
          (lambda ()
            (add-hook 'before-save-hook 'whitespace-cleanup nil 'local)))

;; Compilation keys
(global-set-key [f10] 'compile)
(global-set-key [f9] 'next-error)
(global-set-key [S-f9] 'previous-error)
(setq compilation-scroll-output 'first-error
      compilation-auto-jump-to-first-error t)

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

(global-set-key [\M-up] 'move-text-up)
(global-set-key [\M-down] 'move-text-down)
(global-set-key [\M-\S-up] 'move-text-up)
(global-set-key [\M-\S-down] 'move-text-down)


(global-set-key [kp-delete] 'delete-char)
(setq column-number-indicator-zero-based nil)
(load-theme 'tango-dark t)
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
      (compilation-forget-errors)
      ;; Follow the new run in every window that shows the buffer
      (goto-char (point-max))
      (dolist (win (get-buffer-window-list (current-buffer) nil t))
        (set-window-point win (point))))))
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
      lsp-ui-doc-delay 0.5
      lsp-ui-doc-position 'at-point)

;; at-point puts the box flush against the symbol, starting at its left
;; edge. Place it diagonally off the symbol's right end instead, with a gap
;; of the same size both ways.
;; This advises an internal lsp-ui function, which a new lsp-ui may change.
(defvar my/lsp-ui-doc-gap-lines 1
  "Gap between the lsp-ui-doc box and the symbol, in lines.
The same distance is used horizontally.")
(defun my/lsp-ui-doc-gap (orig frame width height start-x start-y)
  "Place the box from ORIG diagonally off the symbol's right end.
It stays above or below the symbol, as ORIG chose, and inside the frame."
  (let* ((pos (funcall orig frame width height start-x start-y))
         (bounds (or lsp-ui-doc--bounds (bounds-of-thing-at-point 'symbol)))
         (start-xy (and bounds (posn-x-y (posn-at-point (car bounds)))))
         (end-xy (and bounds (posn-x-y (posn-at-point (cdr bounds)))))
         (gap (* my/lsp-ui-doc-gap-lines (frame-char-height))))
    (if (not (and start-xy end-xy))
        pos
      (cons (max 0 (min (+ start-x (car end-xy) gap)
                        (- (frame-outer-width) width)))
            (if (< (cdr pos) (+ start-y (cdr start-xy)))   ; the box is above
                (max 0 (- (cdr pos) gap))
              (+ (cdr pos) gap))))))
(with-eval-after-load 'lsp-ui-doc
  (advice-add 'lsp-ui-doc--mv-at-point :around #'my/lsp-ui-doc-gap))

(with-eval-after-load 'lsp-mode
  (progn
    (add-hook 'lsp-mode-hook #'lsp-enable-which-key-integration)
    (define-key lsp-mode-map (kbd "C-c l f") 'lsp-execute-code-action)
    (add-to-list 'lsp-language-id-configuration '(bison-mode . "yacc"))))

;; Server, so emacsclient can open files here (e.g. from Claude)
(require 'server)
;; WSL can leave /run/user/UID owned by root, so use /tmp/emacsUID then
(unless (file-writable-p server-socket-dir)
  (setq server-socket-dir (format "/tmp/emacs%d" (user-uid))))
(unless (server-running-p)
  (server-start))

;;; Per machine, neither is in git: Customize writes to custom.el, and
;;; local.el holds this machine's own settings. local.el comes last, so
;;; it can override anything above.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)
(load (expand-file-name "local.el" user-emacs-directory) 'noerror)
