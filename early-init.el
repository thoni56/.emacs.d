;;; early-init.el  -*- lexical-binding: t; -*-

;; Old libgccjit builds (e.g. the one bundled in emacsformacosx's Emacs.app)
;; turn Darwin 25+ into a bogus macOS version such as "18.0", which clang
;; rejects, so all native compilation fails. Tell it the real version.
(when (and (eq system-type 'darwin)
           (native-comp-available-p)
           (not (getenv "MACOSX_DEPLOYMENT_TARGET")))
  (setenv "MACOSX_DEPLOYMENT_TARGET"
          (string-trim (shell-command-to-string "sw_vers -productVersion"))))
