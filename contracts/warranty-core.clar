;; title: warranty-core
;; version: 1.0.0
;; summary: Tamper-proof warranty registration and claim system
;; description: Smart contract for managing product warranties, claims, and service partners

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-warranty-exists (err u101))
(define-constant err-warranty-not-found (err u102))
(define-constant err-warranty-expired (err u103))
(define-constant err-claim-exists (err u104))
(define-constant err-claim-not-found (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-not-owner (err u107))
(define-constant err-partner-not-found (err u108))
(define-constant err-partner-exists (err u109))
(define-constant err-invalid-duration (err u110))

;; Claim status constants
(define-constant status-pending u0)
(define-constant status-approved u1)
(define-constant status-rejected u2)
(define-constant status-completed u3)

;; Data Variables
(define-data-var warranty-nonce uint u0)
(define-data-var claim-nonce uint u0)
(define-data-var partner-nonce uint u0)

;; Data Maps

;; Warranty storage: product-id -> warranty details
(define-map warranties
  { product-id: (string-ascii 64) }
  {
    owner: principal,
    manufacturer: principal,
    product-name: (string-utf8 100),
    purchase-date: uint,
    warranty-duration: uint,
    expiration-date: uint,
    category: (string-ascii 50),
    serial-number: (string-ascii 100),
    is-active: bool
  }
)

;; Claim storage: claim-id -> claim details
(define-map claims
  { claim-id: uint }
  {
    product-id: (string-ascii 64),
    claimant: principal,
    issue-description: (string-utf8 500),
    claim-date: uint,
    status: uint,
    assigned-partner: (optional uint),
    resolution-notes: (optional (string-utf8 500))
  }
)

;; Service partner registry: partner-id -> partner details
(define-map service-partners
  { partner-id: uint }
  {
    partner-address: principal,
    company-name: (string-utf8 100),
    specialization: (string-ascii 50),
    is-active: bool,
    total-claims-handled: uint
  }
)

;; Product claims tracking: product-id -> list of claim IDs
(define-map product-claims
  { product-id: (string-ascii 64) }
  { claim-ids: (list 50 uint) }
)

;; Public Functions

;; Register a new warranty
(define-public (register-warranty
    (product-id (string-ascii 64))
    (manufacturer principal)
    (product-name (string-utf8 100))
    (purchase-date uint)
    (warranty-duration uint)
    (category (string-ascii 50))
    (serial-number (string-ascii 100))
  )
  (begin
    ;; Check if warranty already exists
    (asserts! (is-none (map-get? warranties { product-id: product-id })) err-warranty-exists)
    ;; Validate warranty duration
    (asserts! (> warranty-duration u0) err-invalid-duration)
    
    (let
      (
        (expiration-date (+ purchase-date warranty-duration))
      )
      ;; Store warranty
      (map-set warranties
        { product-id: product-id }
        {
          owner: tx-sender,
          manufacturer: manufacturer,
          product-name: product-name,
          purchase-date: purchase-date,
          warranty-duration: warranty-duration,
          expiration-date: expiration-date,
          category: category,
          serial-number: serial-number,
          is-active: true
        }
      )
      ;; Initialize empty claims list
      (map-set product-claims
        { product-id: product-id }
        { claim-ids: (list) }
      )
      ;; Increment nonce
      (var-set warranty-nonce (+ (var-get warranty-nonce) u1))
      (ok true)
    )
  )
)

;; Submit a warranty claim
(define-public (submit-claim
    (product-id (string-ascii 64))
    (issue-description (string-utf8 500))
  )
  (let
    (
      (warranty-data (unwrap! (map-get? warranties { product-id: product-id }) err-warranty-not-found))
      (current-claim-id (var-get claim-nonce))
      (current-block-height stacks-block-height)
    )
    ;; Verify warranty owner
    (asserts! (is-eq tx-sender (get owner warranty-data)) err-not-owner)
    ;; Check if warranty is active
    (asserts! (get is-active warranty-data) err-warranty-expired)
    ;; Check if warranty has not expired
    (asserts! (<= current-block-height (get expiration-date warranty-data)) err-warranty-expired)
    
    ;; Create claim
    (map-set claims
      { claim-id: current-claim-id }
      {
        product-id: product-id,
        claimant: tx-sender,
        issue-description: issue-description,
        claim-date: current-block-height,
        status: status-pending,
        assigned-partner: none,
        resolution-notes: none
      }
    )
    
    ;; Update product claims list
    (match (map-get? product-claims { product-id: product-id })
      existing-claims
        (map-set product-claims
          { product-id: product-id }
          { claim-ids: (unwrap-panic (as-max-len? (append (get claim-ids existing-claims) current-claim-id) u50)) }
        )
      (map-set product-claims
        { product-id: product-id }
        { claim-ids: (list current-claim-id) }
      )
    )
    
    ;; Increment claim nonce
    (var-set claim-nonce (+ current-claim-id u1))
    (ok current-claim-id)
  )
)

;; Approve or reject a claim (manufacturer only)
(define-public (update-claim-status
    (claim-id uint)
    (new-status uint)
    (resolution-notes (optional (string-utf8 500)))
  )
  (let
    (
      (claim-data (unwrap! (map-get? claims { claim-id: claim-id }) err-claim-not-found))
      (warranty-data (unwrap! (map-get? warranties { product-id: (get product-id claim-data) }) err-warranty-not-found))
    )
    ;; Only manufacturer can update claim status
    (asserts! (is-eq tx-sender (get manufacturer warranty-data)) err-not-authorized)
    ;; Validate status
    (asserts! (or (is-eq new-status status-approved) 
                  (is-eq new-status status-rejected)
                  (is-eq new-status status-completed)) err-invalid-status)
    
    ;; Update claim
    (map-set claims
      { claim-id: claim-id }
      (merge claim-data {
        status: new-status,
        resolution-notes: resolution-notes
      })
    )
    (ok true)
  )
)

;; Register a service partner (contract owner only)
(define-public (register-service-partner
    (partner-address principal)
    (company-name (string-utf8 100))
    (specialization (string-ascii 50))
  )
  (begin
    ;; Only contract owner can register partners
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    
    (let
      (
        (partner-id (var-get partner-nonce))
      )
      ;; Register partner
      (map-set service-partners
        { partner-id: partner-id }
        {
          partner-address: partner-address,
          company-name: company-name,
          specialization: specialization,
          is-active: true,
          total-claims-handled: u0
        }
      )
      ;; Increment partner nonce
      (var-set partner-nonce (+ partner-id u1))
      (ok partner-id)
    )
  )
)

;; Assign service partner to a claim (manufacturer only)
(define-public (assign-service-partner
    (claim-id uint)
    (partner-id uint)
  )
  (let
    (
      (claim-data (unwrap! (map-get? claims { claim-id: claim-id }) err-claim-not-found))
      (partner-data (unwrap! (map-get? service-partners { partner-id: partner-id }) err-partner-not-found))
      (warranty-data (unwrap! (map-get? warranties { product-id: (get product-id claim-data) }) err-warranty-not-found))
    )
    ;; Only manufacturer can assign partners
    (asserts! (is-eq tx-sender (get manufacturer warranty-data)) err-not-authorized)
    ;; Partner must be active
    (asserts! (get is-active partner-data) err-not-authorized)
    ;; Claim must be approved
    (asserts! (is-eq (get status claim-data) status-approved) err-invalid-status)
    
    ;; Assign partner to claim
    (map-set claims
      { claim-id: claim-id }
      (merge claim-data { assigned-partner: (some partner-id) })
    )
    
    ;; Update partner's handled claims count
    (map-set service-partners
      { partner-id: partner-id }
      (merge partner-data { total-claims-handled: (+ (get total-claims-handled partner-data) u1) })
    )
    (ok true)
  )
)

;; Deactivate a warranty (owner only)
(define-public (deactivate-warranty (product-id (string-ascii 64)))
  (let
    (
      (warranty-data (unwrap! (map-get? warranties { product-id: product-id }) err-warranty-not-found))
    )
    ;; Only owner can deactivate
    (asserts! (is-eq tx-sender (get owner warranty-data)) err-not-owner)
    
    ;; Deactivate warranty
    (map-set warranties
      { product-id: product-id }
      (merge warranty-data { is-active: false })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get warranty details
(define-read-only (get-warranty (product-id (string-ascii 64)))
  (ok (map-get? warranties { product-id: product-id }))
)

;; Get claim details
(define-read-only (get-claim (claim-id uint))
  (ok (map-get? claims { claim-id: claim-id }))
)

;; Get service partner details
(define-read-only (get-service-partner (partner-id uint))
  (ok (map-get? service-partners { partner-id: partner-id }))
)

;; Check if warranty is valid
(define-read-only (is-warranty-valid (product-id (string-ascii 64)))
  (match (map-get? warranties { product-id: product-id })
    warranty-data
      (ok (and
        (get is-active warranty-data)
        (<= stacks-block-height (get expiration-date warranty-data))
      ))
    (ok false)
  )
)

;; Get all claims for a product
(define-read-only (get-product-claims (product-id (string-ascii 64)))
  (ok (map-get? product-claims { product-id: product-id }))
)

;; Get current nonce values
(define-read-only (get-warranty-nonce)
  (ok (var-get warranty-nonce))
)

(define-read-only (get-claim-nonce)
  (ok (var-get claim-nonce))
)

(define-read-only (get-partner-nonce)
  (ok (var-get partner-nonce))
)

