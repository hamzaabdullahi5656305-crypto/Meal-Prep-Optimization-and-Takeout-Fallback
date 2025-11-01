;; takeout-eta-regret-model
;; Predicts when hunger overrules frugality based on hunger, ETA and budget pressure.
;; No cross-contract calls.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Constants and error codes
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-constant MAX-HUNGER u100)
(define-constant MAX-BUDGET-PRESS u100)
(define-constant MAX-ETA u720) ;; 12 hours cap for sanity

(define-constant ERR-INPUT-RANGE u200)

;; Scoring parameters (simple, fixed)
(define-constant WEIGHT-HUNGER 2)      ;; hunger contributes positively (x2)
(define-constant WEIGHT-BUDGET 1)      ;; budget pressure reduces (-1)
(define-constant ETA-DIVISOR 2)        ;; eta penalty = eta/2
(define-constant ORDER-THRESHOLD 50)   ;; score >= 50 => order now

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Storage for simple per-user decision logs
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-map decisions
  { user: principal, id: uint }
  { hunger: uint, budget: uint, eta: uint, score: int, ordered: bool })

(define-map counters
  { user: principal }
  { next: uint })

(define-private (next-id (who principal))
  (let ((curr (default-to { next: u0 } (map-get? counters { user: who }))))
    (map-set counters { user: who } { next: (+ u1 (get next curr)) })
    (get next curr)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Helpers
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-private (valid-inputs (h uint) (b uint) (e uint))
  (and (<= h MAX-HUNGER)
       (<= b MAX-BUDGET-PRESS)
       (<= e MAX-ETA)))

(define-private (calc-score (h uint) (b uint) (e uint))
  ;; score = h*WEIGHT-HUNGER - b*WEIGHT-BUDGET - (e/ETA-DIVISOR)
  (let ((hi (* (to-int h) WEIGHT-HUNGER))
        (bi (* (to-int b) WEIGHT-BUDGET))
        (ei (/ (to-int e) ETA-DIVISOR)))
    (- (- hi bi) ei)))

(define-private (recommend? (score int))
  (>= score ORDER-THRESHOLD))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Public entrypoints
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-public (record-decision (hunger uint) (budget-pressure uint) (eta-mins uint) (ordered bool))
  (if (not (valid-inputs hunger budget-pressure eta-mins))
      (err ERR-INPUT-RANGE)
      (let ((score (calc-score hunger budget-pressure eta-mins))
            (id    (next-id tx-sender)))
        (map-set decisions { user: tx-sender, id: id }
                 { hunger: hunger,
                   budget: budget-pressure,
                   eta: eta-mins,
                   score: score,
                   ordered: ordered })
        (ok id))))

(define-public (decide-now (hunger uint) (budget-pressure uint) (eta-mins uint))
  ;; Returns whether to order now based on current inputs (no logging)
  (if (not (valid-inputs hunger budget-pressure eta-mins))
      (err ERR-INPUT-RANGE)
      (ok (recommend? (calc-score hunger budget-pressure eta-mins)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Read-only views
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-read-only (get-score (hunger uint) (budget-pressure uint) (eta-mins uint))
  (if (not (valid-inputs hunger budget-pressure eta-mins))
      { ok: false, score: u0 }
      { ok: true, score: (to-uint (calc-score hunger budget-pressure eta-mins)) }))

(define-read-only (get-decision (who principal) (id uint))
  (default-to { hunger: u0, budget: u0, eta: u0, score: 0, ordered: false }
              (map-get? decisions { user: who, id: id })))

(define-read-only (next-id-of (who principal))
  (get next (default-to { next: u0 } (map-get? counters { user: who }))))

