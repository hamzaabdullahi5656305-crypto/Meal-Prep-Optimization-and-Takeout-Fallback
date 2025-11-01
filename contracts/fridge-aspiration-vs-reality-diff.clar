;; fridge-aspiration-vs-reality-diff
;; Diffs kale intentions against leftover pizza states.
;; No cross-contract calls; per-user state only.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Constants and Errors
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-constant MAX-ITEMS u50)
(define-constant ITEM-MAX-LEN 32) ;; for (string-ascii 32)
(define-constant ERR-LIST-TOO-LONG u100)
(define-constant ERR-EMPTY-ITEM u101)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Storage
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Per-user intentions vs actuals
(define-map user-stock
  { user: principal }
  { intentions: (list 50 (string-ascii 32)),
    actuals:    (list 50 (string-ascii 32)) })

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Helpers
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-private (non-empty (s (string-ascii 32)))
  (> (len s) u0))

(define-private (get-or-default (who principal))
  (match (map-get? user-stock { user: who })
    some-rec some-rec
    (let ((empty (list)))
      { intentions: empty, actuals: empty })))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Public entrypoints
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-public (set-intentions (items (list 50 (string-ascii 32))))
  (if (> (len items) MAX-ITEMS)
      (err ERR-LIST-TOO-LONG)
      (if (<= (len (filter non-empty items)) u0)
          (err ERR-EMPTY-ITEM)
          (let ((rec (get-or-default tx-sender)))
            (map-set user-stock { user: tx-sender }
                     { intentions: items,
                       actuals:    (get actuals rec) })
            (ok true)))))

(define-public (set-actuals (items (list 50 (string-ascii 32))))
  (if (> (len items) MAX-ITEMS)
      (err ERR-LIST-TOO-LONG)
      (if (<= (len (filter non-empty items)) u0)
          (err ERR-EMPTY-ITEM)
          (let ((rec (get-or-default tx-sender)))
            (map-set user-stock { user: tx-sender }
                     { intentions: (get intentions rec),
                       actuals:    items })
            (ok true)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Read-only views and summary
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-read-only (get-record (who principal))
  (get-or-default who))

(define-read-only (get-summary (who principal))
  (let ((rec (get-or-default who)))
    (let ((planned (get intentions rec))
          (actual  (get actuals rec)))
      (let ((pc (len planned))
            (ac (len actual)))
        { planned-count: pc,
          actual-count: ac,
          delta: (- (to-int pc) (to-int ac)) }))))

