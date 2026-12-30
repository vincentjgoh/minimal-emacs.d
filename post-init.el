;; Minimal Init file -*- lexical-binding: t; -*-
;; --------------------------------------------------------------------------------
;; Personal minimal init. Predicated on Cherti's Minimal init system

;; --------------------------------------------------------------------------------
;; User paths
;; Note: do I even USE home-dir for anything?
;; I do with the more complex emacs setups for searching files inside the .emacs.d directory.
(defvar home-dir "none")
(when (eq system-type 'windows-nt)
    (setq home-dir (getenv "HOME")))

;;--------------------------------------------------------------------------------
;; Platform specific settings

(let (system-paths)
  (pcase system-type
	('darwin
	 (defconst +macos-paths+ '("Users/jan/.local/bin" "/opt/homebrew/bin" "/Users/jan/Scripts" "/Library/Apple/usr/bin"))
	 (setq system-paths +macos-paths+))
	('windows-nt
	 ;; This disables the windows key while in emacs. Everything is blocked
	 ;; other than some mandatory bindings (Win-U and Win-L).
	 (setq w32-pass-rwindow-to-system nil)
	 (setq w32-rwindow-modifier 'super)
	 (w32-register-hot-key [s-])

	 (defconst +windows-paths+ '("c:/Utilities/LLVM/bin"
								 "c:/Utilities/Everything/"
								 "c:/Utilities/ripgrep/"
								 "c:/Program Files/Beyond Compare 4/"
								 "c:/Utilities/lsp-booster/"
								 "c:/Utilities/Python314/"
								 "c:/Utilities/Git/usr/bin/"
								 "C:/Program Files/ImageMagick-7.1.2-Q16-HDRI/"
								 "c:/Utilities/msys64/ucrt64/bin/"
								 "c:/Utilities/GnuPG/bin/"
								 "c:/Utilities/scripts/"
								 "~/.emacs.d/scripts/"
								 ))
	 (setq system-paths +windows-paths+))
	('gnu/linux
	 (defconst +linux-paths+ '("/home/jan/"))
	 (setq system-paths +linux-paths+))
	)
  (dolist (dir system-paths)
    (add-to-list 'exec-path (expand-file-name dir))
    (setenv "PATH" (concat (expand-file-name dir) path-separator (getenv "PATH")))))

;; Generic bootstrapping
;; --------------------------------------------------------------------------------
;; Environment settings
(setenv "RIPGREP_CONFIG_PATH" (expand-file-name "~/.ripgreprc"))

;; A useful human-readable timestamp format. This is also parseable using parse-time-string.
(defconst +default-timestamp-format+ "%Y-%m-%d %T")

;; This way if there's something in the clipboard, it goes into the kill ring
(setq save-interprogram-paste-before-kill t)

;; To disable the creation of #autosave# files globally
;; Source: https://www.gnu.org/software/emacs/manual/html_node/emacs/Auto-Save-Control.html
(setq auto-save-default nil)
(auto-save-visited-mode 1)

;; Turn on pixel precision scrolling, but don't let it override the
;; page up and page down keys, we use those for something else.
(pixel-scroll-precision-mode 1)

;; Variables that are NOT defcustoms or are buffer-local require setq/setq-default.
(setq-default header-line-format " ")

;; Turn on tab completion when no more indentation is possible
(setq tab-always-indent 'complete)

;; Un-disable these useful commands
(put 'erase-buffer 'disabled nil)
(put 'upcase-region 'disabled nil)

;; --------------------------------------------------------------------------------
;; Packages

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((command (styles basic substring))
				   (file (styles partial-completion)) ))
  (completion-pcm-leading-wildcard t)

  ;; orderless-literal: exact match
  ;; orderless-regexp: allow regex chars
  ;; orderless-flex: FUZZY (the typo-fixer)
  (orderless-matching-styles '(orderless-literal 
                               orderless-regexp)))

;; NOTE:
;; This is the most crucial package of all of them. Vertico is doing
;; the listing of items and showing them in the minibuffer.
(use-package vertico
  :commands vertico-mode
  :config
  (keymap-set vertico-map "M-q" #'vertico-quick-insert)
  (keymap-set vertico-map "C-q" #'vertico-quick-exit)
  :init
  (vertico-mode)
  )

;; Gotta have this otherwise we can't check ourselves in
(use-package magit
  :commands (magit-status))

;; Keybindings
;; --------------------------------------------------------------------------------
;; Generic
;; Unset

(unbind-key "C-\\")
(unbind-key "M-.")

;; Bind basic movements and convenience
(bind-key "M-a" 'backward-sexp)
(bind-key "M-e" 'forward-sexp)
(bind-key "C-c C-c" 'comment-dwim)

;; Note: one day, I'd like this to be the same as c-hungry-delete
(bind-key [backspace] 'backward-delete-char-untabify)
(bind-key [delete] 'delete-char)

(bind-key "C-x r" 'replace-string)
(bind-key "C-z" 'fill-paragraph)
(bind-key "M-t" 'read-only-mode)

(bind-key "M-C-n" 'narrow-to-defun)
(bind-key "M-C-w" 'widen)
(bind-key "C-x a a" 'align-entire)

(bind-key [M-wheel-up] 'text-scale-increase)
(bind-key [M-wheel-down] 'text-scale-decrease)
(bind-key [f11] 'toggle-frame-maximized)

(bind-key "M-C-r" 'revert-buffer)

(bind-key "C-x C-b" 'switch-to-buffer)
(bind-key "C-x b" 'switch-to-buffer-other-window)

;; Whether the theme is safe or not is set inside the custom file.
(load custom-file 'noerror 'no-message)
(load-theme 'challenger-deep)

;; If we don't do this, every time we go into the scratch buffer, it's in fundamental mode which is a huge pain in the butt.
(unless noninteractive
  ;;;###autoload
  (defun change-scratch-to-lisp-interaction-mode (window)
	"Change the scratch buffer to lisp interaction mode the first time
 we enter."
	(when (eq (current-buffer) (get-buffer "*scratch*"))
	  (setq initial-major-mode 'lisp-interaction-mode)
	  (lisp-interaction-mode)
	  ;; Only allow this hook to run once. It shouldn't be necessary after this.
	  (remove-hook 'window-buffer-change-functions #'change-scratch-to-lisp-interaction-mode)
	  )
	)

  ;; When we change to a scratch buffer for the first time, the initial major mode will be fundamental-mode because of startup-time
  ;; considerations. Undo that here.
  (defun post-init-lisp-interaction-hook ()
	(add-hook 'window-buffer-change-functions #'change-scratch-to-lisp-interaction-mode))
  (add-hook 'after-init-hook #'post-init-lisp-interaction-hook)
  )

(recentf-mode)
(when recentf-list
  (recentf-open-files))

(set-frame-font "-*-Maple Mono-regular-normal-normal-*-14-*-*-*-m-0-iso8859-1" t t)
(message "Startup took %s" (emacs-init-time))
;; --------------------------------------------------------------------------------
;; Local Variables:
;; no-byte-compile: t
;; no-native-compile: t
;; End:
