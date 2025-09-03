;; Decentralized Social Core - Reputation System
;; Amaç: Basit itibar sistemi; pozitif/negatif puanlar, self-rate engeli ve hız sınırlaması.

(define-constant ERR-SELF-RATE (err u400))              ;; Kendini oylayamazsın
(define-constant ERR-TOO-SOON (err u401))               ;; Çok sık oy verildi
(define-constant ERR-NOT-AUTHORIZED (err u402))         ;; Yetki yok

(define-constant MIN-BLOCK-GAP u10)                     ;; Aynı çifte min blok aralığı

(define-data-var admin principal tx-sender)

;; Kullanıcı itibar kayıtları
(define-map reputations
  { user: principal }
  { positive: uint, negative: uint }
)

;; Rater->Ratee son oy zamanı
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
