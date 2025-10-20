;; Social Graph (Friend Request) - Clarity v2
;; Simple friend-request / social-graph contract suitable for Clarinet
;; Implements: send-request, accept-request, reject-request, remove-friend, query helpers

(define-constant contract-owner tx-sender)
(define-constant err-self-friend (err u100))
(define-constant err-already-friends (err u101))
(define-constant err-request-exists (err u102))
(define-constant err-incoming-request (err u103))
(define-constant err-no-pending (err u200))
(define-constant err-no-request (err u300))
(define-constant err-not-friends (err u400))
(define-constant err-unauthorized (err u500))
(define-constant err-invalid-principal (err u600))

(define-map friends
  { user: principal, peer: principal }
  { exists: bool })

(define-map pending-requests
  { from: principal, to: principal }
  { exists: bool })

(define-read-only (is-friend (u principal) (v principal))
  (default-to false 
    (get exists (map-get? friends { user: u, peer: v }))))

(define-read-only (has-pending (from principal) (to principal))
  (default-to false 
    (get exists (map-get? pending-requests { from: from, to: to }))))

(define-public (send-request (to principal))
  (let ((from tx-sender))
    (begin
      (asserts! (not (is-eq from to)) err-self-friend)
      (asserts! (not (is-friend from to)) err-already-friends)
      (asserts! (not (has-pending from to)) err-request-exists)
      (asserts! (not (has-pending to from)) err-incoming-request)
      (map-set pending-requests { from: from, to: to } { exists: true })
      (ok true))))

(define-public (accept-request (from principal))
  (let ((to tx-sender))
    (begin
      (asserts! (has-pending from to) err-no-pending)
      ;; create friendship in both directions
      (map-set friends { user: to, peer: from } { exists: true })
      (map-set friends { user: from, peer: to } { exists: true })
      ;; remove pending request
      (map-delete pending-requests { from: from, to: to })
      (ok true))))

(define-public (reject-request (from principal))
  (let ((to tx-sender))
    (begin
      (asserts! (has-pending from to) err-no-request)
      (map-delete pending-requests { from: from, to: to })
      (ok true))))

(define-public (remove-friend (peer principal))
  (let ((me tx-sender))
    (begin
      (asserts! (is-friend me peer) err-not-friends)
      (map-delete friends { user: me, peer: peer })
      (map-delete friends { user: peer, peer: me })
      (ok true))))

;; Added validation to check principals are not equal before deletion
(define-public (admin-clear-pending (from principal) (to principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (not (is-eq from to)) err-invalid-principal)
    (map-delete pending-requests { from: from, to: to })
    (ok true)))

;; Added validation to ensure user and peer are not the same
(define-read-only (check-friendship (user principal) (peer principal))
  (if (is-eq user peer)
    false
    (is-friend user peer)))

;; Added validation to ensure from and to are not the same
(define-read-only (check-sent-request (from principal) (to principal))
  (if (is-eq from to)
    false
    (has-pending from to)))

;; Added validation to ensure from and to are not the same
(define-read-only (check-received-request (from principal) (to principal))
  (if (is-eq from to)
    false
    (has-pending from to)))
