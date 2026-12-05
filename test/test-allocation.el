;;; test-allocation.el --- Allocation inheritance regression -*- lexical-binding: t; -*-
(require 'ert)
(require 'cl-lib)
(require 'ox-taskjuggler)

(ert-deftest ox-taskjuggler-allocations-do-not-purge-parents ()
  "Both parent and child allocations are emitted without implicit purge."
  (with-temp-buffer
    (org-mode)
    (insert "* PhD\n:PROPERTIES:\n:ALLOCATE: alex, desk {mandatory}\n:END:\n** Funding\n:PROPERTIES:\n:ALLOCATE: slot {mandatory}\n:START: 2025-01-01\n:END: 2025-02-01\n:END:\n")
    (let* ((tree (org-element-parse-buffer))
           (parent (org-element-map tree 'headline #'identity nil t))
           (result (cl-letf (((symbol-function 'org-taskjuggler-get-id)
                              (lambda (item _info)
                                (downcase (org-element-property :raw-value item)))))
                     (org-taskjuggler--build-task parent nil))))
      (should (string-match-p "allocate alex, desk {mandatory}" result))
      (should (string-match-p "allocate slot {mandatory}" result))
      (should-not (string-match-p "purge allocat" result)))))
