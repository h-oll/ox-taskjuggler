;;; test-global-blocks.el --- Embedded TaskJuggler declarations -*- lexical-binding: t; -*-
(require 'ert)
(require 'cl-lib)
(require 'ox-taskjuggler)

(ert-deftest ox-taskjuggler-global-blocks-follow-export-rules ()
  "Emit TaskJuggler blocks before resources and skip excluded content."
  (with-temp-buffer
    (org-mode)
    (insert "#+title: Global block test\n"
            "* Project :taskjuggler_project:\n:PROPERTIES:\n:ID: demo\n:START: 2025-01-01\n:END: 2025-02-01\n:END:\n"
            "** Work\n:PROPERTIES:\n:TASK_ID: work\n:START: 2025-01-06\n:END: 2025-01-09\n:ALLOCATE: ${Pool}\n:END:\n"
            "* Resources :taskjuggler_resource:\n"
            "** Positions\n:PROPERTIES:\n:RESOURCE_ID: positions\n:END:\n"
            "#+begin_export taskjuggler\nmacro Pool [ position1 { alternative position2 mandatory } ]\n#+end_export\n"
            "*** One\n:PROPERTIES:\n:RESOURCE_ID: position1\n:END:\n"
            "*** Two\n:PROPERTIES:\n:RESOURCE_ID: position2\n:END:\n"
            "*** Excluded :noexport:\n#+begin_export taskjuggler\nmacro NotExported [ position1 ]\n#+end_export\n"
            "*** Other backend\n#+begin_export html\nMUST_NOT_APPEAR\n#+end_export\n")
    ;; Avoid relying on the unrelated recursive task-ID implementation here.
    (cl-letf (((symbol-function 'org-taskjuggler-assign-task-ids)
               (lambda (tasks info)
                 (org-element-map tasks 'headline
                   (lambda (node)
                     (cons node (or (org-element-property :TASK_ID node) "task")))
                   info nil 'headline))))
      (let* ((org-taskjuggler-keep-project-as-task nil)
             (org-taskjuggler-default-global-properties "")
             (org-taskjuggler-default-reports nil)
             (result (org-export-as 'taskjuggler))
             (macro-pos (string-match "macro Pool" result))
             (resource-pos (string-match "resource positions" result))
             (task-pos (string-match "task work" result)))
        (should macro-pos)
        (should resource-pos)
        (should task-pos)
        (should (< macro-pos resource-pos task-pos))
        (should (string-match-p (regexp-quote "allocate ${Pool}") result))
        (should-not (string-match-p "NotExported\\|MUST_NOT_APPEAR" result))))))
