;;; j.el

(require 'cl-lib)

(require 'quail)

(quail-define-package "j-dot" "UTF-8" "•" t
                      "J dot+letter replacement"
                      '(("\t" . quail-completion))
                      t                 ; forget-last-selection
                      nil               ; deterministic
                      nil               ; kbd-translate
                      t                 ; show-layout
                      nil               ; create-decode-map
                      nil               ; maximum-shortest
                      nil               ; overlay-plist
                      nil               ; update-translation-function
                      nil               ; conversion-keys
                      t                 ; simple
                      )

(defvar j-dot--transcription-alist
  '(("\\raze" . ";")
    ("`link" . ";")
    ("`box" . "<")
    ("\\box" . "<")
    ("`open" . ">")
    ("`head" . "{.")
    ("\\and" . "*.")
    ("\\or" . "+.")
    ("\\atop" . "@")
    ("`key" . "/.")
    ("\\grade" . "/:")
    ("\\except" . "-.")
    ("\\without" . "-.")
    ("`nub" . "~.")

    ))

(quail-select-package "j-dot")
(quail-install-map
 (quail-map-from-table
  '((default j-dot--transcription-alist))))

;; To use: C-\ then select "j-dot", then type "\𝕨" for 𝕨, "\𝕩" for 𝕩, etc.

(make-comint-in-buffer "J" "*J*" "/opt/homebrew/bin/jconsole")

(with-current-buffer "*J*"
  (setq-local
   comint-input-sender
   (lambda (proc input)
     (comint-send-string proc input)
     (comint-send-string proc "\r"))))

(pop-to-buffer "*J*")

(set-input-method "j-dot")

(defun my-send-line-to-j ()
  (interactive)

  (let ((text (string-trim
               (if (use-region-p)
                   (buffer-substring (region-beginning) (region-end))
                 (thing-at-point 'line t))))
        (win (get-buffer-window "*J*")))

    (with-current-buffer (get-buffer "*J*")
      (goto-char (point-max))
      (insert text)
      (comint-send-input))

    (when win
      (set-window-point win (with-current-buffer "*J*" (point-max))))))

(global-set-key (kbd "TAB") #'my-send-line-to-j)
