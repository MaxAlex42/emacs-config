;;; package -- Summary
;;; Max's Emacs config
;;; Commentary:
;;; This config holds Support for:
;;; Java, Cobol, Ada, C, C++, Typescript, Go, Latex

(setq inhibit-startup-screen t)
(setq inhibit-startup-message t)
(setq inhibit-startup-echo-area-message t)

;;; Start Emacs maximized
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;;; Also start in a simple empty buffer if no file is given
(setq initial-buffer-choice nil)
(setq initial-scratch-message "")

(set-face-background 'default "white")
(set-face-foreground 'default "black")

(add-to-list 'default-frame-alist '(background-color . "white"))
(add-to-list 'default-frame-alist '(foreground-color . "black"))

(menu-bar-mode 1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;;; ------------------------------------------------------------
;;; Package setup
;;; ------------------------------------------------------------

(require 'package)

(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))

(unless package-archive-contents
  (package-refresh-contents))

(setq custom-file "~/.emacs.d/custom.el")

(when (file-exists-p custom-file)
  (load custom-file))

;;; ------------------------------------------------------------
;;; Install/load PDF Tools
;;; ------------------------------------------------------------

(unless (package-installed-p 'pdf-tools)
  (package-install 'pdf-tools))

(require 'pdf-tools)
(pdf-tools-install)

;;; ------------------------------------------------------------
;;; AUCTeX setup
;;; ------------------------------------------------------------

(require 'tex-site)

(setq TeX-auto-save t)
(setq TeX-parse-self t)
(setq-default TeX-master nil)

;; Compile to PDF.
(setq TeX-PDF-mode t)

;; Use SyncTeX so source and PDF can talk to each other.
(setq TeX-source-correlate-mode t)
(setq TeX-source-correlate-start-server t)


;;; ------------------------------------------------------------
;;; RefTeX citations for LaTeX
;;; ------------------------------------------------------------

(setq reftex-plug-into-AUCTeX t)

(with-eval-after-load 'reftex
  ;; Use citation keys from .bib files found through your LaTeX document.
  (setq reftex-default-bibliography '("~/bib/references.bib"))

  ;; Show useful info in citation selection.
  (setq reftex-cite-format 'natbib))

(setq TeX-command-default "LatexMk")

(with-eval-after-load 'tex
  (add-to-list 'TeX-command-list
               '("LatexMk"
                 "latexmk -pdf -interaction=nonstopmode -synctex=1 %t"
                 TeX-run-TeX nil t
                 :help "Run latexmk to build PDF")))

(defun my-auctex-use-pdf-tools ()
  "Force AUCTeX to open compiled PDFs inside Emacs."
  (setq-local TeX-view-program-selection
              '((output-pdf "PDF Tools")))
  (setq-local TeX-view-program-list
              '(("PDF Tools" TeX-pdf-tools-sync-view))))

(with-eval-after-load 'tex
  (setq TeX-view-program-selection
        '((output-pdf "PDF Tools")))
  (setq TeX-view-program-list
        '(("PDF Tools" TeX-pdf-tools-sync-view))))

(add-hook 'LaTeX-mode-hook #'my-auctex-use-pdf-tools)
(add-hook 'latex-mode-hook #'my-auctex-use-pdf-tools)

;; Auto-refresh the PDF buffer after compilation.
(add-hook 'TeX-after-compilation-finished-functions
          #'TeX-revert-document-buffer)


;;; ------------------------------------------------------------
;;; Inline LaTeX previews inside the .tex buffer
;;; ------------------------------------------------------------

(with-eval-after-load 'latex
  (setq preview-scale-function 1.2))

;; Helpful on some openSUSE/AUCTeX setups if inline previews fail.
(with-eval-after-load 'preview
  (setopt preview-LaTeX-command-replacements
          '(preview-LaTeX-disable-pdfoutput)))


;;; ------------------------------------------------------------
;;; LaTeX editing behavior
;;; ------------------------------------------------------------

(add-hook 'LaTeX-mode-hook
          (lambda ()
            (turn-on-reftex)
            (LaTeX-math-mode)
            (visual-line-mode 1)
            (flyspell-mode 1)

            ;; Force again inside each LaTeX buffer.
            (my-auctex-use-pdf-tools)))


;;; ------------------------------------------------------------
;;; General programming packages
;;; ------------------------------------------------------------

(defun my-install-package-safely (pkg)
  "Install PKG, but do not break Emacs startup if installation fails."
  (unless (package-installed-p pkg)
    (condition-case err
        (package-install pkg)
      (error
       (message "Could not install package %s: %s" pkg err)))))

(dolist (pkg '(company
               flycheck
               magit
               ada-mode
               cobol-mode
               rust-mode
               go-mode
               cmake-mode
               markdown-mode
               ess
               eglot-java
               web-mode
               typescript-mode
               json-mode
               treesit-auto))
  (my-install-package-safely pkg))


;;; ------------------------------------------------------------
;;; Tree-sitter experiment
;;; ------------------------------------------------------------

(require 'treesit-auto nil t)

(when (featurep 'treesit-auto)
  (setq treesit-auto-install 'prompt)
  (global-treesit-auto-mode))


;;; Built-in Eglot setup
(require 'eglot)

;;; Completion popup
(require 'company)
(add-hook 'prog-mode-hook #'company-mode)

;;; Syntax/error checking
(require 'flycheck)
(add-hook 'prog-mode-hook #'flycheck-mode)

;;; Auto-start Eglot for common programming modes
(add-hook 'c-mode-hook #'eglot-ensure)
(add-hook 'c++-mode-hook #'eglot-ensure)
(add-hook 'c-ts-mode-hook #'eglot-ensure)
(add-hook 'c++-ts-mode-hook #'eglot-ensure)
(add-hook 'python-mode-hook #'eglot-ensure)

(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)

;;; C/C++ style
(setq c-default-style "linux")
(setq c-basic-offset 4)

;;; Show matching parentheses
(show-paren-mode 1)

;;; Line numbers in programming buffers
(add-hook 'prog-mode-hook #'display-line-numbers-mode)


;;; ------------------------------------------------------------
;;; Magit / Git support
;;; ------------------------------------------------------------

(require 'magit nil t)

(when (featurep 'magit)
  (global-set-key (kbd "C-x g") #'magit-status)
  (global-set-key (kbd "C-c g") #'magit-status))


;;; ------------------------------------------------------------
;;; C / C++ programming
;;; ------------------------------------------------------------

(add-hook 'c-mode-hook
          (lambda ()
            (setq-local compile-command "make")
            (setq-local c-basic-offset 4)))

(add-hook 'c++-mode-hook
          (lambda ()
            (setq-local compile-command "make")
            (setq-local c-basic-offset 4)))

(add-hook 'c-ts-mode-hook
          (lambda ()
            (setq-local compile-command "make")
            (setq-local c-basic-offset 4)))

(add-hook 'c++-ts-mode-hook
          (lambda ()
            (setq-local compile-command "make")
            (setq-local c-basic-offset 4)))


;;; ------------------------------------------------------------
;;; Ada support
;;; ------------------------------------------------------------

(require 'ada-mode nil t)

(add-to-list 'auto-mode-alist '("\\.adb\\'" . ada-mode))
(add-to-list 'auto-mode-alist '("\\.ads\\'" . ada-mode))
(add-to-list 'auto-mode-alist '("\\.gpr\\'" . ada-mode))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(ada-mode . ("ada_language_server"))))

(add-hook 'ada-mode-hook
          (lambda ()
            (setq-local compile-command "gprbuild")
            ;; Uncomment this when ada_language_server is installed:
            ;; (eglot-ensure)
            ))


;;; ------------------------------------------------------------
;;; COBOL support
;;; ------------------------------------------------------------

(require 'cobol-mode nil t)

(add-to-list 'auto-mode-alist '("\\.cob\\'" . cobol-mode))
(add-to-list 'auto-mode-alist '("\\.cbl\\'" . cobol-mode))
(add-to-list 'auto-mode-alist '("\\.cpy\\'" . cobol-mode))

(add-hook 'cobol-mode-hook
          (lambda ()
            (setq-local tab-width 4)
            (setq-local indent-tabs-mode nil)
            (setq-local compile-command "cobc -x")))


;;; ------------------------------------------------------------
;;; Rust support
;;; ------------------------------------------------------------

(require 'rust-mode nil t)

(when (featurep 'rust-mode)
  (add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-mode))

  (add-hook 'rust-mode-hook
            (lambda ()
              (setq-local compile-command "cargo build")
              ;; Requires rust-analyzer to be installed.
              (when (executable-find "rust-analyzer")
                (eglot-ensure)))))

(add-hook 'rust-ts-mode-hook
          (lambda ()
            (setq-local compile-command "cargo build")
            (when (executable-find "rust-analyzer")
              (eglot-ensure))))

(defun my-cargo-build ()
  "Run cargo build."
  (interactive)
  (compile "cargo build"))

(defun my-cargo-test ()
  "Run cargo test."
  (interactive)
  (compile "cargo test"))


;;; ------------------------------------------------------------
;;; Go support
;;; ------------------------------------------------------------

(require 'go-mode nil t)

(when (featurep 'go-mode)
  (add-to-list 'auto-mode-alist '("\\.go\\'" . go-mode))

  (add-hook 'go-mode-hook
            (lambda ()
              (setq-local tab-width 4)
              (setq-local compile-command "go test ./...")
              ;; Requires gopls to be installed.
              (when (executable-find "gopls")
                (eglot-ensure)))))

(add-hook 'go-ts-mode-hook
          (lambda ()
            (setq-local tab-width 4)
            (setq-local compile-command "go test ./...")
            (when (executable-find "gopls")
              (eglot-ensure))))

(defun my-go-test ()
  "Run go test ./..."
  (interactive)
  (compile "go test ./..."))

(defun my-go-run ()
  "Run go run ."
  (interactive)
  (compile "go run ."))

(global-set-key (kbd "C-c r b") #'my-cargo-build)
(global-set-key (kbd "C-c r t") #'my-cargo-test)
(global-set-key (kbd "C-c o t") #'my-go-test)
(global-set-key (kbd "C-c o r") #'my-go-run)


;;; ------------------------------------------------------------
;;; Org mode basics
;;; ------------------------------------------------------------

(require 'org)
(add-to-list 'auto-mode-alist '("\\.org\\'" . org-mode))

(setq org-directory "~/org")
(setq org-agenda-files '("~/org/inbox.org"))

(setq org-todo-keywords
      '((sequence "TODO(t)" "NEXT(n)" "WAIT(w)" "|" "DONE(d)" "CANCELLED(c)")))

(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)


;;; ------------------------------------------------------------
;;; Dashboard startup page
;;; ------------------------------------------------------------

(my-install-package-safely 'dashboard)

(require 'dashboard)

(setq dashboard-center-content t)
(setq dashboard-startup-banner "")
(setq dashboard-banner-logo-title nil)

;; Hide the title text if you want a cleaner look.
(setq dashboard-banner-logo-title nil)

(setq dashboard-items '((agenda . 7)
                        (recents . 5)
                        (bookmarks . 5)))

(setq dashboard-week-agenda t)
(setq dashboard-filter-agenda-entry 'dashboard-no-filter-agenda)

(dashboard-setup-startup-hook)


;;; ------------------------------------------------------------
;;; Java / Maven
;;; ------------------------------------------------------------

(require 'eglot-java)

(add-hook 'java-mode-hook #'eglot-java-mode)

(add-hook 'java-mode-hook
          (lambda ()
            (setq-local compile-command "mvn compile")
            (display-line-numbers-mode 1)))

(defun my-maven-compile ()
  "Run mvn compile."
  (interactive)
  (compile "mvn compile"))

(defun my-maven-test ()
  "Run mvn test."
  (interactive)
  (compile "mvn test"))

(defun my-maven-package ()
  "Run mvn package."
  (interactive)
  (compile "mvn package"))

(global-set-key (kbd "<f5>") #'my-maven-compile)
(global-set-key (kbd "<f6>") #'my-maven-test)
(global-set-key (kbd "<f7>") #'my-maven-package)


;;; ------------------------------------------------------------
;;; Web development: JS, TS, React, Angular, HTML, CSS
;;; ------------------------------------------------------------

(require 'web-mode nil t)
(require 'typescript-mode nil t)
(require 'json-mode nil t)

;; File associations
(add-to-list 'auto-mode-alist '("\\.html\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.css\\'" . css-mode))
(add-to-list 'auto-mode-alist '("\\.scss\\'" . css-mode))
(add-to-list 'auto-mode-alist '("\\.js\\'" . js-mode))
(add-to-list 'auto-mode-alist '("\\.jsx\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.json\\'" . json-mode))

;; Angular templates
(add-to-list 'auto-mode-alist '("\\.component.html\\'" . web-mode))

;; Indentation
(setq js-indent-level 2)
(setq typescript-indent-level 2)
(setq css-indent-offset 2)

(setq web-mode-markup-indent-offset 2)
(setq web-mode-css-indent-offset 2)
(setq web-mode-code-indent-offset 2)

;; React/JSX/TSX support in web-mode
(setq web-mode-content-types-alist
      '(("jsx" . "\\.js[x]?\\'")
        ("tsx" . "\\.ts[x]?\\'")))

;; Make Emacs see npm global language servers
(add-to-list 'exec-path (expand-file-name "~/.local/npm-global/bin"))
(setenv "PATH" (concat (expand-file-name "~/.local/npm-global/bin")
                       path-separator
                       (getenv "PATH")))

;; Eglot LSP
(add-hook 'js-mode-hook #'eglot-ensure)
(add-hook 'js-ts-mode-hook #'eglot-ensure)
(add-hook 'typescript-mode-hook #'eglot-ensure)
(add-hook 'typescript-ts-mode-hook #'eglot-ensure)
(add-hook 'tsx-ts-mode-hook #'eglot-ensure)
(add-hook 'web-mode-hook #'eglot-ensure)
(add-hook 'css-mode-hook #'eglot-ensure)
(add-hook 'css-ts-mode-hook #'eglot-ensure)

(defun my-npm-dev ()
  "Run npm run dev."
  (interactive)
  (compile "npm run dev"))

(defun my-npm-install ()
  "Run npm install."
  (interactive)
  (compile "npm install"))

(defun my-npm-test ()
  "Run npm test."
  (interactive)
  (compile "npm test"))

(defun my-npm-build ()
  "Run npm run build."
  (interactive)
  (compile "npm run build"))

(global-set-key (kbd "<f8>") #'my-npm-dev)
(global-set-key (kbd "<f9>") #'my-npm-test)
(global-set-key (kbd "<f10>") #'my-npm-build)

;;; ------------------------------------------------------------
;;; SQL / database support
;;; ------------------------------------------------------------

(add-hook 'sql-mode-hook
          (lambda ()
            (display-line-numbers-mode 1)
            (setq-local tab-width 2)))

;;; ------------------------------------------------------------
;;; German / multilingual spell checking
;;; ------------------------------------------------------------

(setq ispell-program-name "aspell")
(setq ispell-dictionary "en_GB")

(add-hook 'text-mode-hook #'flyspell-mode)
(add-hook 'org-mode-hook #'flyspell-mode)
(add-hook 'LaTeX-mode-hook #'flyspell-mode)
(add-hook 'markdown-mode-hook #'flyspell-mode)

(defun my-set-spellcheck-english ()
  "Use English spell checking."
  (interactive)
  (ispell-change-dictionary "en_GB")
  (message "Spell checking: English"))

(defun my-set-spellcheck-german ()
  "Use German spell checking."
  (interactive)
  (ispell-change-dictionary "de_DE")
  (message "Spell checking: German"))

(global-set-key (kbd "C-c s e") #'my-set-spellcheck-english)
(global-set-key (kbd "C-c s d") #'my-set-spellcheck-german)
