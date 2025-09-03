;; Decentralized Social Core - Messaging
;; Purpose: Timestamped on-chain messaging with spam limits and admin moderation.

(define-constant ERR-INVALID-LENGTH (err u300))         ;; Invalid message length
(define-constant ERR-SELF-MESSAGE (err u301))           ;; Cannot message yourself
(define-constant ERR-BLOCKED-SENDER (err u302))         ;; Sender is blocked
(define-constant ERR-NOT-AUTHORIZED (err u303))         ;; Not authorized
(define-constant ERR-NOT-FOUND (err u304))              ;; Message not found

(define-constant MAX-MESSAGE-LEN u256)

(define-data-var admin principal tx-sender)             ;; Administrator for moderation
(define-data-var next-id uint u1)                       ;; Message ID counter

;; Message records
(define-map messages
  { id: uint }
  { from: principal, to: principal, body: (string-utf8 256), timestamp: uint, deleted: bool }
)

;; Senders blocked by admin
(define-map blocked-senders
  { sender: principal }
  { blocked: bool }
)

;; Last message ID per recipient (helps with listing)
(define-map last-received
  { user: principal }
  { last-id: uint }
)

;; Helper: length validation
(define-read-only (valid-body? (s (string-utf8 256)))
  (and (> (len s) u0) (<= (len s) MAX-MESSAGE-LEN))
)

;; Admin operations
(define-public (set-admin (new-admin principal))
  (if (is-eq tx-sender (var-get admin))
      (begin (var-set admin new-admin) (ok true))
      ERR-NOT-AUTHORIZED)
)

(define-public (block-sender (sender principal) (flag bool))
  (if (is-eq tx-sender (var-get admin))
      (begin
        (map-set blocked-senders { sender: sender } { blocked: flag })
        (ok true)
      )
      ERR-NOT-AUTHORIZED)
)

(define-public (admin-delete (id uint))
  (if (is-eq tx-sender (var-get admin))
      (match (map-get? messages { id: id })
        none ERR-NOT-FOUND
        some m (begin
                  (map-set messages { id: id }
                    { from: (get from m), to: (get to m), body: (get body m), timestamp: (get timestamp m), deleted: true })
                  (ok true)
                ))
      ERR-NOT-AUTHORIZED)
)

;; Send message
(define-public (send (to principal) (body (string-utf8 256)))
  (begin
    (asserts! (not (is-eq tx-sender to)) ERR-SELF-MESSAGE)
    (asserts! (valid-body? body) ERR-INVALID-LENGTH)
    (asserts!
      (let ((blk (map-get? blocked-senders { sender: tx-sender })))
        (or (is-none blk) (= (get blocked (unwrap! blk (err u999))) false)))
      ERR-BLOCKED-SENDER)

    (let (
      (id (var-get next-id))
    )
      (map-set messages { id: id }
        { from: tx-sender, to: to, body: body, timestamp: block-height, deleted: false })
      (map-set last-received { user: to } { last-id: id })
      (var-set next-id (+ id u1))
      (ok id)
    )
  )
)

;; Read-only endpoints
(define-read-only (get-message (id uint))
  (map-get? messages { id: id })
)

(define-read-only (get-last-received-id (user principal))
  (default-to { last-id: u0 } (map-get? last-received { user: user }))
)
