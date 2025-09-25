;; BondForge Smart Contract
;; Theme: Decentralized bond issuance and trading platform
;; Where Trust Bonds with Capital

;; Define constants
(define-constant ERR-NOT-BOND-ISSUER (err u100))
(define-constant ERR-BOND-SUBSCRIBED (err u101))
(define-constant ERR-INSUFFICIENT-FUNDS (err u102))
(define-constant ERR-BOND-INACTIVE (err u103))
(define-constant ERR-BOND-NOT-MATURED (err u104))

;; Initialize BondForge instrument counter (moved to top for proper initialization)
(define-data-var bondforge-instrument-counter uint u0)

;; Define data maps
(define-map bondforge-instruments 
  { instrument-id: uint }
  {
    bond-issuer: principal,
    yield-investor: (optional principal),
    principal-amount: uint,
    coupon-rate: uint,
    maturity-period: uint,
    issue-block: (optional uint),
    bond-status: (string-ascii 25)  ;; Increased from 20 to 25 to accommodate longer status strings
  }
)

(define-map bondforge-treasury principal uint)

;; Define functions
(define-public (issue-bond-offering (principal-amount uint) (coupon-rate uint) (maturity-period uint))
  (let ((instrument-id (+ (var-get bondforge-instrument-counter) u1)))
    (map-set bondforge-instruments 
      { instrument-id: instrument-id }
      {
        bond-issuer: tx-sender,
        yield-investor: none,  ;; none is a literal, not a function
        principal-amount: principal-amount,
        coupon-rate: coupon-rate,
        maturity-period: maturity-period,
        issue-block: none,  ;; none is a literal, not a function
        bond-status: "OPEN_FOR_SUBSCRIPTION"  ;; This is 21 characters, now fits in string-ascii 25
      }
    )
    (var-set bondforge-instrument-counter instrument-id)
    (ok instrument-id)
  )
)

(define-public (subscribe-to-bond (instrument-id uint))
  (let (
    (instrument (unwrap! (map-get? bondforge-instruments { instrument-id: instrument-id }) ERR-BOND-INACTIVE))
    (subscriber-funds (default-to u0 (map-get? bondforge-treasury tx-sender)))
  )
    (asserts! (is-none (get yield-investor instrument)) ERR-BOND-SUBSCRIBED)
    (asserts! (>= subscriber-funds (get principal-amount instrument)) ERR-INSUFFICIENT-FUNDS)
    
    (map-set bondforge-instruments { instrument-id: instrument-id }
      (merge instrument { 
        yield-investor: (some tx-sender),
        issue-block: (some block-height),
        bond-status: "ACTIVE"
      })
    )
    (map-set bondforge-treasury tx-sender (- subscriber-funds (get principal-amount instrument)))
    (map-set bondforge-treasury (get bond-issuer instrument) (+ (default-to u0 (map-get? bondforge-treasury (get bond-issuer instrument))) (get principal-amount instrument)))
    (ok true)
  )
)

(define-public (redeem-at-maturity (instrument-id uint))
  (let (
    (instrument (unwrap! (map-get? bondforge-instruments { instrument-id: instrument-id }) ERR-BOND-INACTIVE))
    (issuer-funds (default-to u0 (map-get? bondforge-treasury tx-sender)))
    (maturity-value (+ (get principal-amount instrument) (/ (* (get principal-amount instrument) (get coupon-rate instrument)) u100)))
  )
    (asserts! (is-eq (get bond-issuer instrument) tx-sender) ERR-NOT-BOND-ISSUER)
    (asserts! (is-eq (get bond-status instrument) "ACTIVE") ERR-BOND-INACTIVE)
    (asserts! (>= (- block-height (unwrap! (get issue-block instrument) ERR-BOND-INACTIVE)) (get maturity-period instrument)) ERR-BOND-NOT-MATURED)
    (asserts! (>= issuer-funds maturity-value) ERR-INSUFFICIENT-FUNDS)
    
    (map-set bondforge-treasury tx-sender (- issuer-funds maturity-value))
    (map-set bondforge-treasury (unwrap! (get yield-investor instrument) ERR-BOND-INACTIVE) (+ (default-to u0 (map-get? bondforge-treasury (unwrap! (get yield-investor instrument) ERR-BOND-INACTIVE))) maturity-value))
    (map-set bondforge-instruments { instrument-id: instrument-id } (merge instrument { bond-status: "MATURED" }))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-bond-details (instrument-id uint))
  (map-get? bondforge-instruments { instrument-id: instrument-id })
)

(define-read-only (get-treasury-balance (participant principal))
  (default-to u0 (map-get? bondforge-treasury participant))
)

(define-read-only (get-bondforge-overview)
  {
    total-instruments: (var-get bondforge-instrument-counter),
    contract-name: "BondForge - Where Trust Bonds with Capital"
  }
)