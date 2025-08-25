;; Project: AidChain Emergency Relief Fund Distribution Contract
;; A blockchain-powered disaster relief system that ensures transparent, 
;; fair, and accountable distribution of emergency aid to verified victims.

;; Define constants
(define-constant RELIEF-ORGANIZATION tx-sender)
(define-constant ERROR-NOT-RELIEF-ORGANIZATION (err u100))
(define-constant ERROR-AID-ALREADY-RECEIVED (err u101))
(define-constant ERROR-VICTIM-NOT-VERIFIED (err u102))
(define-constant ERROR-INSUFFICIENT-RELIEF-FUNDS (err u103))
(define-constant ERROR-RELIEF-PROGRAM-INACTIVE (err u104))
(define-constant ERROR-INVALID-AID-AMOUNT (err u105))
(define-constant ERROR-RECOVERY-PERIOD-NOT-ENDED (err u106))
(define-constant ERROR-INVALID-VICTIM (err u107))
(define-constant ERROR-INVALID-RELIEF-PERIOD (err u108))

;; Define data variables
(define-data-var is-relief-program-active bool true)
(define-data-var total-aid-distributed uint u0)
(define-data-var aid-amount-per-victim uint u100)
(define-data-var disaster-declaration-block uint stacks-block-height)
(define-data-var recovery-phase-duration uint u10000) ;; Number of blocks after which unused funds can be reallocated

;; Define data maps
(define-map verified-disaster-victims principal bool)
(define-map distributed-aid-amounts principal uint)

;; Define fungible token
(define-fungible-token emergency-relief-token)

;; Define events
(define-data-var next-incident-id uint u0)
(define-map relief-incidents uint {incident-type: (string-ascii 20), details: (string-ascii 256)})

;; Incident logging function
(define-private (log-relief-incident (incident-type (string-ascii 20)) (details (string-ascii 256)))
  (let ((incident-id (var-get next-incident-id)))
    (map-set relief-incidents incident-id {incident-type: incident-type, details: details})
    (var-set next-incident-id (+ incident-id u1))
    incident-id))

;; Relief organization functions

(define-public (verify-disaster-victim (victim-address principal))
  (begin
    (asserts! (is-eq tx-sender RELIEF-ORGANIZATION) ERROR-NOT-RELIEF-ORGANIZATION)
    (asserts! (is-none (map-get? verified-disaster-victims victim-address)) ERROR-INVALID-VICTIM)
    (log-relief-incident "victim-verified" "new disaster victim verified")
    (ok (map-set verified-disaster-victims victim-address true))))

(define-public (remove-victim-verification (victim-address principal))
  (begin
    (asserts! (is-eq tx-sender RELIEF-ORGANIZATION) ERROR-NOT-RELIEF-ORGANIZATION)
    (asserts! (is-some (map-get? verified-disaster-victims victim-address)) ERROR-VICTIM-NOT-VERIFIED)
    (log-relief-incident "verification-removed" "victim verification revoked")
    (ok (map-delete verified-disaster-victims victim-address))))

(define-public (bulk-verify-victims (victim-addresses (list 200 principal)))
  (begin
    (asserts! (is-eq tx-sender RELIEF-ORGANIZATION) ERROR-NOT-RELIEF-ORGANIZATION)
    (log-relief-incident "bulk-verification" "multiple victims verified")
    (ok (map verify-disaster-victim victim-addresses))))

(define-public (update-aid-amount (new-amount uint))
  (begin
    (asserts! (is-eq tx-sender RELIEF-ORGANIZATION) ERROR-NOT-RELIEF-ORGANIZATION)
    (asserts! (> new-amount u0) ERROR-INVALID-AID-AMOUNT)
    (var-set aid-amount-per-victim new-amount)
    (log-relief-incident "aid-amount-updated" "relief aid amount per victim changed")
    (ok new-amount)))

(define-public (update-recovery-duration (new-duration uint))
  (begin
    (asserts! (is-eq tx-sender RELIEF-ORGANIZATION) ERROR-NOT-RELIEF-ORGANIZATION)
    (asserts! (> new-duration u0) ERROR-INVALID-RELIEF-PERIOD)
    (var-set recovery-phase-duration new-duration)
    (log-relief-incident "duration-updated" "recovery phase duration changed")
    (ok new-duration)))

;; Aid distribution function

(define-public (claim-relief-assistance)
  (let (
    (victim-address tx-sender)
    (assistance-amount (var-get aid-amount-per-victim))
  )
    (asserts! (var-get is-relief-program-active) ERROR-RELIEF-PROGRAM-INACTIVE)
    (asserts! (is-some (map-get? verified-disaster-victims victim-address)) ERROR-VICTIM-NOT-VERIFIED)
    (asserts! (is-none (map-get? distributed-aid-amounts victim-address)) ERROR-AID-ALREADY-RECEIVED)
    (asserts! (<= assistance-amount (ft-get-balance emergency-relief-token RELIEF-ORGANIZATION)) ERROR-INSUFFICIENT-RELIEF-FUNDS)
    (try! (ft-transfer? emergency-relief-token assistance-amount RELIEF-ORGANIZATION victim-address))
    (map-set distributed-aid-amounts victim-address assistance-amount)
    (var-set total-aid-distributed (+ (var-get total-aid-distributed) assistance-amount))
    (log-relief-incident "aid-distributed" "emergency relief assistance provided")
    (ok assistance-amount)))

;; Fund reallocation function

(define-public (reallocate-unused-funds)
  (let (
    (current-block stacks-block-height)
    (reallocation-allowed-after (+ (var-get disaster-declaration-block) (var-get recovery-phase-duration)))
  )
    (asserts! (is-eq tx-sender RELIEF-ORGANIZATION) ERROR-NOT-RELIEF-ORGANIZATION)
    (asserts! (>= current-block reallocation-allowed-after) ERROR-RECOVERY-PERIOD-NOT-ENDED)
    (let (
      (total-minted (ft-get-supply emergency-relief-token))
      (total-distributed (var-get total-aid-distributed))
      (unused-amount (- total-minted total-distributed))
    )
      (try! (ft-burn? emergency-relief-token unused-amount RELIEF-ORGANIZATION))
      (log-relief-incident "funds-reallocated" "unused relief funds reallocated")
      (ok unused-amount))))

;; Read-only functions

(define-read-only (get-relief-program-status)
  (var-get is-relief-program-active))

(define-read-only (is-victim-verified (victim-address principal))
  (default-to false (map-get? verified-disaster-victims victim-address)))

(define-read-only (has-victim-received-aid (victim-address principal))
  (is-some (map-get? distributed-aid-amounts victim-address)))

(define-read-only (get-victim-aid-amount (victim-address principal))
  (default-to u0 (map-get? distributed-aid-amounts victim-address)))

(define-read-only (get-total-aid-distributed)
  (var-get total-aid-distributed))

(define-read-only (get-aid-amount-per-victim)
  (var-get aid-amount-per-victim))

(define-read-only (get-recovery-duration)
  (var-get recovery-phase-duration))

(define-read-only (get-disaster-declaration-block)
  (var-get disaster-declaration-block))

(define-read-only (get-relief-incident (incident-id uint))
  (map-get? relief-incidents incident-id))

;; Contract initialization

(begin
  (ft-mint? emergency-relief-token u1000000000 RELIEF-ORGANIZATION))