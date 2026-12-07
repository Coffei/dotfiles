;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets.
(setq user-full-name "Jonas Trantina"
      user-mail-address "trantina.jonas@gmail.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom. Here
;; are the three important ones:
;;
;; + `doom-font'
;; + `doom-variable-pitch-font'
;; + `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;;
;; They all accept either a font-spec, font string ("Input Mono-12"), or xlfd
;; font string. You generally only need these two:
;; (setq doom-font (font-spec :family "monospace" :size 12 :weight 'semi-light)
;;       doom-variable-pitch-font (font-spec :family "sans" :size 13))

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-gruvbox)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)


;; Here are some additional functions/macros that could help you configure Doom:
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(setq evil-escape-key-sequence "fd")
;; using mm height seems backwards but it works for my current setups, it should
;; use resolution or DPI but I couldn't make that work
(setq doom-font (font-spec :family "FiraCode Nerd Font" :size 15))

(setq evil-snipe-scope 'buffer)

(setq-default show-trailing-whitespace t)
(setq-hook! 'vterm-mode-hook show-trailing-whitespace nil)
(setq imenu-max-item-length 120)
(setq-default fill-column 100)

;; Likely improve performance
(add-to-list 'default-frame-alist '(inhibit-double-buffering . t))

;; Better title - includes project name now
(after! projectile
  (setq frame-title-format
        '("%b — "
          (:eval (let ((p (projectile-project-name)))
                   (if (string= p "-") (:eval (abbreviate-file-name default-directory)) p)))
          " — Doom Emacs")))


;; delete other window via ace
(map! :leader
      :desc "ace-delete-window"
      "w D" #'ace-delete-window)

;; switch windows with SPC-number
(map! :after winum :leader
      :n "0" #'treemacs-select-window
      :n "1" #'winum-select-window-1
      :n "2" #'winum-select-window-2
      :n "3" #'winum-select-window-3
      :n "4" #'winum-select-window-4
      :n "5" #'winum-select-window-5
      :n "6" #'winum-select-window-6
      :n "7" #'winum-select-window-7
      :n "8" #'winum-select-window-8
      :n "9" #'winum-select-window-9)

(map! :leader
      :desc "Save all files"
      "f a" #'save-some-buffers)
(map! :after projectile :leader
      :desc "toggle impl and test"
      "f t" #'projectile-toggle-between-implementation-and-test)
(defun run-credo-checker ()
  (interactive)
  ;;; Place your code below this line, but inside the bracket.
  (flycheck-compile 'elixir-credo)
  )

(map! :after elixir-mode :map elixir-mode-map :desc "credo" :localleader "C" #'run-credo-checker)
(map! :after elixir-ts-mode :map elixir-ts-mode-map :desc "credo" :localleader "C" #'run-credo-checker)
(map! :map flycheck :desc "Show all flychecks" :leader "cX" #'flycheck-list-errors)

;; Add missing helm mapping to open stuff in other window
(map! :map helm-map :desc "Open thing in other window" "C-c o" #'helm-ff-run-switch-other-window)
(map! :map helm-map :desc "Open thing in other window" "C-c C-o" #'helm-ff-run-switch-other-window)
;; And open in split to the right
(setq helm-split-window-default-side 'right)
(setq helm-split-window-other-side-when-one-window 'right)
(setq helm-window-prefer-horizontal-split t)

;; LSP and elixir stuff
;; Use Expert
;; (setq lsp-elixir-mix-env "dev")
;; (setq lsp-elixir-dialyzer-enabled nil)
;; (setq lsp-enable-file-watchers nil)
;; (add-hook 'lsp-after-initialize-hook
;;           (lambda ()
;;             (flycheck-add-next-checker 'lsp 'elixir-credo)))
;; (add-hook 'elixir-mode-hook
;;           (lambda ()
;;             (setq-local flycheck-check-syntax-automatically '(mode-enabled save))
;;             (setq lsp-flycheck-live-reporting nil)))
(with-eval-after-load 'lsp-mode
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection '("expert" "--stdio"))
    :priority -1
    :activation-fn (lsp-activate-on "elixir")
    :server-id 'expert))
  (add-to-list 'lsp-disabled-clients 'elixir-ls))


;; Set custom JS formatting rules
(setq lsp-javascript-format-insert-space-before-function-parenthesis t)
(setq lsp-javascript-format-insert-space-after-opening-and-before-closing-nonempty-braces t)
(setq lsp-javascript-format-insert-space-after-opening-and-before-closing-nonempty-parenthesis nil)
(setq lsp-javascript-format-insert-space-after-opening-and-before-closing-jsx-expression-braces t)

;; use categorized symbol view - e.g. in js it shows fun separately compared to uncategorized
(after! lsp-mode
  (setq lsp-imenu-index-function #'lsp-imenu-create-categorized-index))

;; Set up Biome LSP server
(use-package! lsp-biome :after lsp-mode)

;; Enable auto-formatting only for the modes where it doesn' cause any issues, e.g.:
;; - Elixir
;; - JS - we now use ts-ls formatter
;; Since (format +onsave) doesn't work well now (it uses non-lsp formatter) this should do the same
;; (setq +format-on-save-enabled-modes '(elixir-mode rjsx-mode))
(add-hook! elixir-mode (add-hook 'before-save-hook 'lsp-format-buffer nil t))
(add-hook! elixir-ts-mode (add-hook 'before-save-hook 'lsp-format-buffer nil t))
(add-hook! heex-ts-mode (add-hook 'before-save-hook 'lsp-format-buffer nil t))
;; (add-hook! rjsx-mode (add-hook 'before-save-hook 'lsp-format-buffer nil t))
;; (add-hook! typescript-mode (add-hook 'before-save-hook 'lsp-format-buffer nil t))
;; (setq-hook! 'web-mode-hook +format-with 'lsp)

;; Fix main mode for heex files
(delete '("\\.[lh]?eex\\'" . web-mode) auto-mode-alist)

;; Magit sort branches by last commit date
(setq magit-list-refs-sortby "-committerdate")

;; Add our Gitlab server
(with-eval-after-load 'forge
  (add-to-list 'forge-alist '("gitlab.dev.altworx.com" "gitlab.dev.altworx.com/api/v4" "gitlab.dev.altworx.com" forge-gitlab-repository))
  (add-to-list 'forge-alist '("gitlab.altworx" "gitlab.dev.altworx.com/api/v4" "gitlab.altworx" forge-gitlab-repository)))
(with-eval-after-load 'browse-at-remote
  (add-to-list 'browse-at-remote-remote-type-regexps '(:host "^gitlab\\.dev\\.altworx\\.com$" :type "gitlab"))
  (add-to-list 'browse-at-remote-remote-type-regexps '(:host "^gitlab\\.altworx$" :type "gitlab" :actual-host "gitlab.dev.altworx.com")))
(setq-default eglot-workspace-configuration
              '((:elixirLS :mixEnv "dev" :dialyzerEnabled :json-false)))

;; Enable flyspell everywhere!
(add-hook 'text-mode-hook
          (lambda () (flyspell-mode 1)))
(add-hook 'prog-mode-hook
          (lambda () (flyspell-mode 1)))

;; This avoided some perf issues on Elixir, but it does not work now.
;; (add-to-list 'doom-detect-indentation-excluded-modes 'elixir-mode)

;; Enable company numbers
(setq company-show-numbers 'left)

;; Exclude _ from word separators in Elixir
;; change to 'after-change-major-mode ti set it everywhere
(add-hook 'elixir-mode-hook (lambda ()
                              (modify-syntax-entry ?_ "w")))
(add-hook 'elixir-ts-mode-hook (lambda ()
                                 (modify-syntax-entry ?_ "w")))
;; Start LSP with Elixir TS Mode
(add-hook 'elixir-ts-mode-hook (lambda () (lsp)))
(add-hook 'heex-ts-mode-hook (lambda () (lsp)))
;; And add dabbrev company - doesn't work, the variable keeps getting edited by someone else
;; (add-hook 'elixir-mode-hook
;;           (lambda () (add-hook 'company-mode-hook
;;                                (lambda ()
;;                                  (setq-local company-backends '((:separate company-capf company-yasnippet company-dabbrev)))))))
(map! :after elixir-ts-mode
      :localleader
      :map elixir-ts-mode-map
      :prefix ("t" . "test")
      "a" #'exunit-verify-all
      "r" #'exunit-rerun
      "v" #'exunit-verify
      "T" #'exunit-toggle-file-and-test
      "t" #'exunit-toggle-file-and-test-other-window
      "s" #'exunit-verify-single)

(map!
 :map magit-status-mode-map
 :prefix "y"
 :desc "Copy current branch"
 "B" (lambda ()
       (interactive)
       (let ((branch-name (magit-get-current-branch)))
         (when branch-name
           (kill-new branch-name)
           (evil-echo (format "Current branch copied: %s" branch-name)))
         (unless branch-name
           (evil-echo "Could not determine current branch.")))))

;; Enable copying on wayland (and in terminal)
;; (use-package! xclip
;;   :config
;;   (setq xclip-program "wl-copy")
;;   (setq xclip-select-enable-clipboard t)
;;   (setq xclip-mode t)
;;   (setq xclip-method (quote wl-copy))
;; )

;; (use-package! xclip
;;   :demand t
;;   :config
;;   (setq xclip-program "wl-copy"
;;         xclip-select-enable-clipboard t
;;         xclip-method 'wl-copy)
;;   (xclip-mode 1))


;; Set Java 17 for LSP
(setq lsp-java-java-path "/usr/lib/jvm/java-17-openjdk-17.0.13.0.11-3.fc41.x86_64/bin/java")
(setq +lsp-company-backends '(:separate company-capf company-yasnippet company-dabbrev))

;; Remap embark-act since C-; does not work in terminal.
(after! vertico
  (map! :map vertico-map
        "C-c e" #'embark-act
        "M-a" #'embark-act))

(after! embark
  (define-key minibuffer-local-map (kbd "M-a") #'embark-act))

;; Set Dart SDK dir based on flutter
(after! lsp-dart
  (when-let* ((out (string-trim (shell-command-to-string "asdf where flutter")))
              ((file-directory-p out)))
    (setq lsp-dart-flutter-sdk-dir out
          lsp-dart-sdk-dir (expand-file-name "bin/cache/dart-sdk" out))))
(after! magit
  (defun my/magit-checkout-merge-request (remote number)
    "Fetch merge/pull request NUMBER from REMOTE and check it out."
    (interactive
     (list (magit-read-remote "Remote")
           (read-string "Merge request number: ")))
    (let ((refspec (format "+refs/merge-requests/%s/*:refs/remotes/%s/merge-requests/%s/*"
                           number remote number)))
      (magit-run-git "fetch" remote refspec)
      (magit-checkout "FETCH_HEAD")))

  (after! magit
    (transient-append-suffix 'magit-fetch "a"
      '("M" "merge request" my/magit-checkout-merge-request))))

;; Ignore whitespaces changes in ediff
(setq ediff-diff-options "-b")

;; Docker containers sort
(setq docker-container-default-sort-key '("Status" "Name"))

;; Code review config
;; (setq code-review-auth-login-marker 'forge)
;; (setq code-review-gitlab-host "gitlab.dev.altworx.com/api")
;; (setq code-review-gitlab-graphql-host "gitlab.dev.altworx.com/api")
;; (setq code-review-gitlab-base-url "gitlab.dev.altworx.com")
;; (add-hook 'code-review-mode-hook
;;           (lambda ()
;;             ;; include *Code-Review* buffer into current workspace
;;             (persp-add-buffer (current-buffer))))
(use-package! lab
  :defer t
  :init
  (map! :leader
        (:prefix ("g a" . "gitlab")
         :desc "My merge requests"      "m" #'lab-list-my-merge-requests
         :desc "Project merge requests" "p" #'lab-list-project-merge-requests
         :desc "Branch merge requests"  "b" #'lab-list-branch-merge-requests
         :desc "Create merge request"   "c" #'lab-create-merge-request
         :desc "Project pipelines"      "P" #'lab-list-project-pipelines))
  (map! :map lab-merge-request-overview-mode-map
        :localleader
        (:prefix ("R" . "Review")
         :desc "Approve"          "a" #'lab-approve-merge-request
         :desc "Unapprove"        "u" #'lab-unapprove-merge-request
         :desc "Open on web"      "o" #'lab-open-merge-request-on-web
         :desc "Edit thread"      "e" #'lab-edit-thread
         :desc "Reply to thread"  "r" #'lab-reply-thread
         :desc "Toggle resolved"  "t" #'lab-toggle-thread-resolve-status
         :desc "Delete thread"    "x" #'lab-delete-thread
         (:prefix ("i" . "inspect")
          :desc "Merge request"   "m" #'lab-inspect-merge-request
          :desc "Diffs"           "d" #'lab-inspect-merge-request-diffs
          :desc "Threads"         "t" #'lab-inspect-merge-request-threads
          :desc "Versions"        "v" #'lab-inspect-merge-request-versions)))
  (map! :map lab-merge-request-diff-mode-map
        :localleader
        (:prefix ("R" . "Review")
         :desc "Toggle thread at point"   "TAB" #'lab-toggle-thread-at-point
         :desc "Send review"              "RET" #'lab-send-review
         :desc "New thread"               "n"   #'lab-new-thread
         :desc "Edit thread"              "e"   #'lab-edit-thread
         :desc "Reply to thread"          "r"   #'lab-reply-thread
         :desc "Toggle resolved"          "t"   #'lab-toggle-thread-resolve-status
         :desc "Delete thread"            "x"   #'lab-delete-thread
         :desc "Collapse thread at point" "c"   #'lab-collapse-thread-at-point
         :desc "Collapse all threads"     "C"   #'lab-collapse-thread-all
         :desc "Expand thread at point"   "E"   #'lab-expand-thread-at-point
         :desc "Expand all threads"       "M-E" #'lab-expand-thread-all
         :desc "Previous thread"          "["   #'lab-backward-merge-request-thread
         :desc "Next thread"              "]"   #'lab-forward-merge-request-thread
         :desc "Approve"                  "a"   #'lab-approve-merge-request
         :desc "Unapprove"                "u"   #'lab-unapprove-merge-request
         :desc "Open on web"              "o"   #'lab-open-merge-request-on-web
         (:prefix ("i" . "inspect")
          :desc "Merge request"           "m"   #'lab-inspect-merge-request
          :desc "Diffs"                   "d"   #'lab-inspect-merge-request-diffs
          :desc "Threads"                 "t"   #'lab-inspect-merge-request-threads
          :desc "Versions"                "v"   #'lab-inspect-merge-request-versions)))
  :config
  (setq lab-host "https://gitlab.dev.altworx.com")
  (defun +lab-add-to-workspace ()
    (persp-add-buffer (current-buffer) (get-current-persp) nil t))
  (dolist (hook '(lab-merge-request-diff-mode-hook
                  lab-merge-request-overview-mode-hook
                  lab-trace-mode-hook))
    (add-hook hook #'+lab-add-to-workspace))
  )

;; Custom term programs for a project - run Claude, Squad or plain term. It keeps a single instance
;; per project, so you can go quickly back using the same binding.

;; One terminal buffer per (project, name) pair.  Re-invoking a binding
;; reattaches to the running session; invoking it from inside the buffer
;; restores the previous window layout.  Clean exits tear the buffer down,
;; crashes leave it up so the error stays readable.

(defconst +project-term--buffer-regexp "\\`\\*\\(claude\\|squad\\|term\\):"
  "Matches buffers created by `+project-term'.")

(defvar +project-term--wconf nil
  "Window configuration to restore when a project terminal is dismissed.")

(defvar-local +project-term--dead nil
  "Non-nil when this buffer's program exited abnormally.")


;;; Core

(defun +project-term (name &optional program args)
  "Open a maximized ghostel buffer NAME scoped to the current project.
PROGRAM defaults to `ghostel-shell'; ARGS are its arguments."
  (require 'ghostel)
  (let* ((root (or (doom-project-root) default-directory))
         (bufname (format "*%s:%s*" name
                          (file-name-nondirectory (directory-file-name root))))
         (buf (get-buffer bufname)))

    ;; A buffer left over from a crash is evidence, not a session.  Once you
    ;; ask for the terminal again you've finished reading it, so start fresh.
    (when (and buf (buffer-local-value '+project-term--dead buf))
      (kill-buffer buf)
      (setq buf nil))

    (if (eq (current-buffer) buf)
        ;; Already focused: toggle back to whatever was on screen before.
        (when +project-term--wconf
          (set-window-configuration +project-term--wconf))

      (unless (buffer-live-p buf)
        (let* ((shell (ensure-list ghostel-shell))
               (prog (or program (car shell)))
               (prog-args (if program args (cdr shell)))
               (default-directory root))
          (setq buf (get-buffer-create bufname))
          (with-current-buffer buf
            (setq-local default-directory root)
            (ghostel-exec buf prog prog-args))))

      ;; get-buffer-create never triggers persp-mode's auto-add, so the
      ;; buffer would otherwise be invisible to SPC b b.
      (when (and (bound-and-true-p persp-mode) (get-current-persp))
        (persp-add-buffer buf (get-current-persp) nil))

      (setq +project-term--wconf (current-window-configuration))
      (switch-to-buffer buf)
      (delete-other-windows))))


;;; Teardown

(defun +project-term--on-exit (buf event)
  "Kill BUF on a clean exit; keep it for inspection otherwise."
  (when (and (buffer-live-p buf)
             (string-match-p +project-term--buffer-regexp (buffer-name buf)))
    (if (not (string-match-p "\\`finished" event))
        (with-current-buffer buf
          (setq +project-term--dead t)
          (message "%s exited: %s" (buffer-name buf) (string-trim event)))
      (let ((visible (get-buffer-window buf))
            (wconf +project-term--wconf))
        ;; Deferred: killing a buffer from inside its own still-unwinding
        ;; sentinel produces spurious errors.
        (run-at-time
         0 nil
         (lambda ()
           (when (buffer-live-p buf)
             (let ((ghostel-query-before-killing nil))
               (kill-buffer buf)
               ))
           (when (and visible wconf)
             (set-window-configuration wconf)
             (setq +project-term--wconf nil))))))))

(add-hook 'ghostel-exit-functions #'+project-term--on-exit)


;;; Buffer setup

;; ghostel-buffer-name-function is the load-bearing one: its default renames
;; the buffer from the OSC 2 title, which would break the get-buffer lookup
;; above and spawn duplicates.  Must live here rather than before
;; `ghostel-exec', since enabling the major mode clears buffer-locals.
(add-hook! 'ghostel-mode-hook
  (setq-local ghostel-buffer-name-function nil
              ghostel-kill-buffer-on-exit nil   ; teardown handled above
              show-trailing-whitespace nil      ; TUI padding gets highlighted
              truncate-lines t)                 ; stop status bars smearing
  (hl-line-mode -1)
  (display-line-numbers-mode -1))

;; Doom's popup manager fights delete-other-windows and imposes a TTL.
(set-popup-rule! +project-term--buffer-regexp :ignore t)


;;; Bindings

(map! :leader
      :desc "Claude Code"  "o c" (cmd! (+project-term "claude" "claude-yolo"))
      ;; Claude Squad runs tmux, which mangles C-q under the Kitty keyboard
      ;; protocol.  Scoped downgrade: the inner panes see tmux-256color
      ;; regardless, so little is actually lost here.
      :desc "Claude Squad" "o s" (cmd! (let ((ghostel-term "xterm-256color"))
                                         (+project-term "squad" "cs")))
      :desc "Project term" "o T" (cmd! (+project-term "term")))


;; To make gitlab code-review work, since these funs were removed from ghub package.
(require 'ghub)

(defun glab-request (method resource &optional params &rest args)
  (apply #'ghub-request method resource params :forge 'gitlab args))
(defun glab-get (resource &optional params &rest args)
  (apply #'ghub-request "GET" resource params :forge 'gitlab args))
(defun glab-put (resource &optional params &rest args)
  (apply #'ghub-request "PUT" resource params :forge 'gitlab args))
(defun glab-post (resource &optional params &rest args)
  (apply #'ghub-request "POST" resource params :forge 'gitlab args))
(defun glab-patch (resource &optional params &rest args)
  (apply #'ghub-request "PATCH" resource params :forge 'gitlab args))
(defun glab-delete (resource &optional params &rest args)
  (apply #'ghub-request "DELETE" resource params :forge 'gitlab args))

;; Lower js-indent to 2
;; So far make it global and see whether this is a good global config. If not it can be reverted to 4 and made per-project.
(setq js-indent-level 2)
(setq js-jsx-indent-level 2)
(setq typescript-indent-level 2)
