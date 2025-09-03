;; Decentralized Social Core - Follow System
;; Amaç: Kullanıcıların birbirini takip etmesi ve bırakması; sayaçları yönetmek.

(define-constant ERR-SELF-FOLLOW (err u200))           ;; Kendini takip edemezsin
(define-constant ERR-ALREADY-FOLLOWING (err u201))      ;; Zaten takip ediliyor
(define-constant ERR-NOT-FOLLOWING (err u202))          ;; Takip ilişkisi yok

;; Takip ilişkileri: (follower -> followee)
(define-map following
  { follower: principal, followee: principal }
  { since: uint }
)

;; Kullanıcı istatistikleri (takipçi/takip edilen sayıları)
(define-map user-stats
  { user: principal }
  { followers: uint, following: uint }
)

;; Yardımcı: stats oku (yoksa sıfırla)
(define-read-only (get-or-zero (user principal))
  (default-to { followers: u0, following: u0 }
    (map-get? user-stats { user: user }))
)

(define-private (inc-followers (user principal))
  (let ((s (get-or-zero user)))
    (map-set user-stats { user: user }
      { followers: (+ u1 (get followers s)), following: (get following s) })
  )
)

(define-private (dec-followers (user principal))
  (let ((s (get-or-zero user)))
    (map-set user-stats { user: user }
      { followers: (if (> (get followers s) u0) (- (get followers s) u1) u0), following: (get following s) })
  )
)

(define-private (inc-following (user principal))
  (let ((s (get-or-zero user)))
    (map-set user-stats { user: user }
      { followers: (get followers s), following: (+ u1 (get following s)) })
  )
)

(define-private (dec-following (user principal))
  (let ((s (get-or-zero user)))
    (map-set user-stats { user: user }
      { followers: (get followers s), following: (if (> (get following s) u0) (- (get following s) u1) u0) })
  )
)

;; Takip et
(define-public (follow (target principal))
  (begin
    (asserts! (not (is-eq tx-sender target)) ERR-SELF-FOLLOW)
    (match (map-get? following { follower: tx-sender, followee: target })
      some _ ERR-ALREADY-FOLLOWING
      none
        (begin
          (map-set following { follower: tx-sender, followee: target } { since: block-height })
          (inc-following tx-sender)
          (inc-followers target)
          (ok true)
        )
    )
  )
)

;; Takibi bırak
(define-public (unfollow (target principal))
  (match (map-get? following { follower: tx-sender, followee: target })
    none ERR-NOT-FOLLOWING
    some _
      (begin
        (map-delete following { follower: tx-sender, followee: target })
        (dec-following tx-sender)
        (dec-followers target)
        (ok true)
      )
  )
)

;; Okuyucular
(define-read-only (is-following (follower principal) (followee principal))
  (is-some (map-get? following { follower: follower, followee: followee }))
)

(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)
