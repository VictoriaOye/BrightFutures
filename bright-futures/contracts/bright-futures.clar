;; Bright Futures - Community Scholarship Fund
;; A decentralized scholarship fund where community members contribute and vote on scholarship recipients

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-voting-closed (err u106))
(define-constant err-unauthorized (err u107))

;; Data Variables
(define-data-var fund-balance uint u0)
(define-data-var total-contributors uint u0)
(define-data-var total-scholarships-awarded uint u0)
(define-data-var application-counter uint u0)

;; Data Maps
(define-map contributors principal uint)
(define-map scholarship-applications
    uint
    {
        applicant: principal,
        amount-requested: uint,
        description: (string-ascii 500),
        votes-for: uint,
        votes-against: uint,
        status: (string-ascii 20),
        created-at: uint
    }
)
(define-map voter-record {application-id: uint, voter: principal} bool)
(define-map contributor-voting-power principal uint)

;; Public Functions

;; Contribute to the scholarship fund
(define-public (contribute (amount uint))
    (let
        (
            (current-contribution (default-to u0 (map-get? contributors tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set fund-balance (+ (var-get fund-balance) amount))
        (map-set contributors tx-sender (+ current-contribution amount))
        (map-set contributor-voting-power tx-sender (+ current-contribution amount))
        (if (is-eq current-contribution u0)
            (var-set total-contributors (+ (var-get total-contributors) u1))
            true
        )
        (ok true)
    )
)

;; Submit scholarship application
(define-public (submit-application (amount uint) (description (string-ascii 500)))
    (let
        (
            (application-id (+ (var-get application-counter) u1))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount (var-get fund-balance)) err-insufficient-funds)
        (map-set scholarship-applications application-id
            {
                applicant: tx-sender,
                amount-requested: amount,
                description: description,
                votes-for: u0,
                votes-against: u0,
                status: "pending",
                created-at: stacks-block-height
            }
        )
        (var-set application-counter application-id)
        (ok application-id)
    )
)

;; Vote on scholarship application
(define-public (vote-on-application (application-id uint) (vote-for bool))
    (let
        (
            (application (unwrap! (map-get? scholarship-applications application-id) err-not-found))
            (voter-power (default-to u0 (map-get? contributor-voting-power tx-sender)))
            (has-voted (default-to false (map-get? voter-record {application-id: application-id, voter: tx-sender})))
        )
        (asserts! (> voter-power u0) err-unauthorized)
        (asserts! (not has-voted) err-already-voted)
        (asserts! (is-eq (get status application) "pending") err-voting-closed)
        
        (map-set voter-record {application-id: application-id, voter: tx-sender} true)
        
        (if vote-for
            (map-set scholarship-applications application-id
                (merge application {votes-for: (+ (get votes-for application) voter-power)})
            )
            (map-set scholarship-applications application-id
                (merge application {votes-against: (+ (get votes-against application) voter-power)})
            )
        )
        (ok true)
    )
)

;; Disburse scholarship (contract owner only, after voting period)
(define-public (disburse-scholarship (application-id uint))
    (let
        (
            (application (unwrap! (map-get? scholarship-applications application-id) err-not-found))
            (applicant (get applicant application))
            (amount (get amount-requested application))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status application) "pending") err-voting-closed)
        (asserts! (>= (get votes-for application) (get votes-against application)) err-unauthorized)
        (asserts! (<= amount (var-get fund-balance)) err-insufficient-funds)
        
        (try! (as-contract (stx-transfer? amount tx-sender applicant)))
        (var-set fund-balance (- (var-get fund-balance) amount))
        (var-set total-scholarships-awarded (+ (var-get total-scholarships-awarded) u1))
        (map-set scholarship-applications application-id
            (merge application {status: "approved"})
        )
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-fund-balance)
    (ok (var-get fund-balance))
)

(define-read-only (get-contributor-amount (contributor principal))
    (ok (default-to u0 (map-get? contributors contributor)))
)

(define-read-only (get-application-details (application-id uint))
    (ok (map-get? scholarship-applications application-id))
)

(define-read-only (get-total-contributors)
    (ok (var-get total-contributors))
)

(define-read-only (get-total-scholarships)
    (ok (var-get total-scholarships-awarded))
)

(define-read-only (has-voted (application-id uint) (voter principal))
    (ok (default-to false (map-get? voter-record {application-id: application-id, voter: voter})))
)