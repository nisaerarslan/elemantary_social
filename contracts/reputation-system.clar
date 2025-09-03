;; Decentralized Social Core - Reputation System
;; Purpose: Simple reputation system; positive/negative points, self-rate prevention, and rate limiting.

(define-constant ERR-SELF-RATE (err u400))              ;; Cannot rate yourself
(define-constant ERR-TOO-SOON (err u401))               ;; Rated too frequently
(define-constant ERR-NOT-AUTHORIZED (err u402))         ;; Not authorized

(define-constant MIN-BLOCK-GAP u10)                     ;; Minimum block gap for same pair

(define-data-var admin principal tx-sender)

;; User reputation records
(define-map reputations
  { user: principal }
  { positive: uint, negative: uint }
)

;; Last rating height per (rater -> ratee)
(define-map last-rated
  { rater: principal, ratee: principal }
  { height: uint }
)

(define-read-only (get-reputation (user principal))
  (default-to { positive: u0, negative: u0 } (map-get? reputations { user: user }))
)

(define-private (can-rate? (rater principal) (ratee principal))
  (and (not (is-eq rater ratee))
       (let ((rec (map-get? last-rated { rater: rater, ratee: ratee })))
         (match rec
           none true
           some r (>= (- block-height (get height r)) MIN-BLOCK-GAP))))
)

(define-private (touch-last-rated (rater principal) (ratee principal))
  (map-set last-rated { rater: rater, ratee: ratee } { height: block-height })
)

(define-public (add-positive (user principal))
  (begin
    (asserts! (can-rate? tx-sender user) (if (is-eq tx-sender user) ERR-SELF-RATE ERR-TOO-SOON))
    (let ((rep (get-reputation user)))
      (map-set reputations { user: user } { positive: (+ (get positive rep) u1), negative: (get negative rep) })
      (touch-last-rated tx-sender user)
      (ok true)
    )
  )
)

(define-public (add-negative (user principal))
  (begin
    (asserts! (can-rate? tx-sender user) (if (is-eq tx-sender user) ERR-SELF-RATE ERR-TOO-SOON))
    (let ((rep (get-reputation user)))
      (map-set reputations { user: user } { positive: (get positive rep), negative: (+ (get negative rep) u1) })
      (touch-last-rated tx-sender user)
      (ok true)
    )
  )
)

(define-public (admin-set (user principal) (positive uint) (negative uint))
  (if (is-eq tx-sender (var-get admin))
      (begin (map-set reputations { user: user } { positive: positive, negative: negative }) (ok true))
      ERR-NOT-AUTHORIZED)
)
