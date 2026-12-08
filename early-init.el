;;; early-init.el  -*- lexical-binding: t; -*-

;; Old libgccjit builds (e.g. the one bundled in emacsformacosx's Emacs.app)
;; turn Darwin 25+ into a bogus macOS version such as "18.0", which clang
;; rejects, so all native compilation fails. Tell it the real version.
(when (and (eq system-type 'darwin)
           (native-comp-available-p)
           (not (getenv "MACOSX_DEPLOYMENT_TARGET")))
  (setenv "MACOSX_DEPLOYMENT_TARGET"
          (string-trim (shell-command-to-string "sw_vers -productVersion"))))

;; Start full screen, but Emacs's own full screen, not macOS's native one.
;; In a native full-screen Space, child frames such as lsp-ui-doc's popup
;; make macOS switch to another Space every time they appear. Ordinary
;; frames (C-x 5 2) do not. Set here so the first frame starts full screen.
(when (eq system-type 'darwin)
  (setq ns-use-native-fullscreen nil)
  (add-to-list 'initial-frame-alist '(fullscreen . fullboth)))
