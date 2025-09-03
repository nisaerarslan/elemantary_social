;; Decentralized Social Core - Profile Registry
;; Purpose: Enable users to create and update profiles on-chain.
;; Security: Access control, input validation, length limits, and meaningful error codes.

(define-constant ERR-NOT-AUTHORIZED (err u100))        ;; Unauthorized operation
(define-constant ERR-ALREADY-REGISTERED (err u101))     ;; User already registered
(define-constant ERR-NOT-REGISTERED (err u102))         ;; User not registered
(define-constant ERR-INVALID-LENGTH (err u103))         ;; Field length out of bounds

(define-constant MAX-NAME-LEN u64)
(define-constant MAX-BIO-LEN u280)
(define-constant MAX-URL-LEN u128)

(define-data-var admin principal tx-sender)             ;; Contract administrator

;; Data map for user profiles
(define-map profiles
  { user: principal }
  {
    name: (optional (string-utf8 64)),
    bio: (optional (string-utf8 280)),
    avatar-url: (optional (string-utf8 128)),
    created-at: uint,
    updated-at: (optional uint)
  }
)

;; Helper: length validation (none => valid)
(define-read-only (is-valid-length (maybe (optional (string-utf8 280))) (max uint))
  (match maybe
    none true
    some-val (<= (len some-val) max)
  )
)

;; Change administrator (only current admin)
(define-public (set-admin (new-admin principal))
  (if (is-eq tx-sender (var-get admin))
      (begin (var-set admin new-admin) (ok true))
      ERR-NOT-AUTHORIZED)
)

;; Register: user creates their own profile
(define-public (register (name (optional (string-utf8 64))) (bio (optional (string-utf8 280))) (avatar-url (optional (string-utf8 128))))
  (begin
    ;; length validations
    (asserts! (is-valid-length name MAX-NAME-LEN) ERR-INVALID-LENGTH)
    (asserts! (is-valid-length bio MAX-BIO-LEN) ERR-INVALID-LENGTH)
    (asserts! (is-valid-length avatar-url MAX-URL-LEN) ERR-INVALID-LENGTH)

    (match (map-get? profiles { user: tx-sender })
      some _ ERR-ALREADY-REGISTERED
      none
        (begin
          (map-set profiles { user: tx-sender }
            {
              name: name,
              bio: bio,
              avatar-url: avatar-url,
              created-at: block-height,
              updated-at: none
            }
          )
          (ok true)
        )
    )
  )
)

;; Update: user updates their own profile (partial update)
(define-public (update (name (optional (string-utf8 64))) (bio (optional (string-utf8 280))) (avatar-url (optional (string-utf8 128))))
  (begin
    (asserts! (is-valid-length name MAX-NAME-LEN) ERR-INVALID-LENGTH)
    (asserts! (is-valid-length bio MAX-BIO-LEN) ERR-INVALID-LENGTH)
    (asserts! (is-valid-length avatar-url MAX-URL-LEN) ERR-INVALID-LENGTH)

    (match (map-get? profiles { user: tx-sender })
      none ERR-NOT-REGISTERED
      some current
        (begin
          (map-set profiles { user: tx-sender }
            {
              name: (if (is-some name) name (get name current)),
              bio: (if (is-some bio) bio (get bio current)),
              avatar-url: (if (is-some avatar-url) avatar-url (get avatar-url current)),
              created-at: (get created-at current),
              updated-at: (some block-height)
            }
          )
          (ok true)
        )
    )
  )
)

;; Read-only endpoints
(define-read-only (get-profile (user principal))
  (map-get? profiles { user: user })
)

(define-read-only (is-registered (user principal))
  (is-some (map-get? profiles { user: user }))
)
