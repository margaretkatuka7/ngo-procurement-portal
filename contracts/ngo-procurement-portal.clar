;; NGO Procurement Portal Smart Contract
;; A transparent blockchain-based system for supplier vetting and competitive bidding

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-not-active (err u105))
(define-constant err-bidding-closed (err u106))
(define-constant err-bidding-not-started (err u107))
(define-constant err-already-awarded (err u108))
(define-constant err-invalid-status (err u109))
(define-constant err-insufficient-reputation (err u110))

;; Status constants
(define-constant status-pending u1)
(define-constant status-active u2)
(define-constant status-evaluation u3)
(define-constant status-awarded u4)
(define-constant status-completed u5)
(define-constant status-cancelled u6)

;; Data Variables
(define-data-var supplier-id-nonce uint u0)
(define-data-var request-id-nonce uint u0)
(define-data-var bid-id-nonce uint u0)
(define-data-var contract-id-nonce uint u0)
(define-data-var platform-fee-percentage uint u2)
(define-data-var minimum-reputation-score uint u50)

;; Data Maps

;; Supplier registry with comprehensive profile information
(define-map suppliers
  { supplier-id: uint }
  {
    principal: principal,
    business-name: (string-ascii 100),
    contact-email: (string-ascii 100),
    registration-number: (string-ascii 50),
    service-category: (string-ascii 50),
    reputation-score: uint,
    total-contracts-completed: uint,
    total-contracts-awarded: uint,
    verification-status: bool,
    registration-block: uint,
    is-active: bool
  }
)

;; Map principal to supplier ID for quick lookup
(define-map supplier-principals
  { principal: principal }
  { supplier-id: uint }
)

;; Procurement requests created by NGOs
(define-map procurement-requests
  { request-id: uint }
  {
    issuer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    budget: uint,
    quantity: uint,
    bidding-start-block: uint,
    bidding-end-block: uint,
    status: uint,
    total-bids-received: uint,
    winning-bid-id: (optional uint),
    creation-block: uint
  }
)

;; Bids submitted by suppliers
(define-map bids
  { bid-id: uint }
  {
    request-id: uint,
    supplier-id: uint,
    supplier-principal: principal,
    quoted-price: uint,
    delivery-timeline-days: uint,
    technical-proposal: (string-ascii 500),
    submission-block: uint,
    is-withdrawn: bool,
    evaluation-score: uint
  }
)

;; Track bids per request
(define-map request-bid-count
  { request-id: uint }
  { count: uint }
)

;; Awarded contracts
(define-map contracts
  { contract-id: uint }
  {
    request-id: uint,
    supplier-id: uint,
    supplier-principal: principal,
    contract-value: uint,
    delivery-timeline-days: uint,
    award-block: uint,
    completion-block: (optional uint),
    status: uint,
    performance-rating: (optional uint),
    payment-released: bool
  }
)

;; NGO administrator registry
(define-map ngo-administrators
  { admin: principal }
  { is-admin: bool, organization-name: (string-ascii 100) }
)

;; Supplier performance history
(define-map supplier-performance-records
  { supplier-id: uint, contract-id: uint }
  {
    on-time-delivery: bool,
    quality-rating: uint,
    compliance-rating: uint,
    overall-rating: uint,
    feedback: (string-ascii 300)
  }
)

;; Private Functions

;; Generate next supplier ID
(define-private (get-next-supplier-id)
  (let ((current-id (var-get supplier-id-nonce)))
    (var-set supplier-id-nonce (+ current-id u1))
    current-id
  )
)

;; Generate next request ID
(define-private (get-next-request-id)
  (let ((current-id (var-get request-id-nonce)))
    (var-set request-id-nonce (+ current-id u1))
    current-id
  )
)

;; Generate next bid ID
(define-private (get-next-bid-id)
  (let ((current-id (var-get bid-id-nonce)))
    (var-set bid-id-nonce (+ current-id u1))
    current-id
  )
)

;; Generate next contract ID
(define-private (get-next-contract-id)
  (let ((current-id (var-get contract-id-nonce)))
    (var-set contract-id-nonce (+ current-id u1))
    current-id
  )
)

;; Check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Check if caller is NGO administrator
(define-private (is-ngo-admin (admin principal))
  (default-to false (get is-admin (map-get? ngo-administrators { admin: admin })))
)

;; Calculate updated reputation score
(define-private (calculate-new-reputation (current-score uint) (performance-rating uint) (total-contracts uint))
  (let
    (
      (weighted-performance (/ (* performance-rating u100) u10))
      (new-score (/ (+ (* current-score total-contracts) weighted-performance) (+ total-contracts u1)))
    )
    (if (> new-score u100) u100 new-score)
  )
)

;; Public Functions

;; Register NGO administrator
(define-public (register-ngo-admin (admin principal) (org-name (string-ascii 100)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> (len org-name) u0) err-invalid-input)
    (ok (map-set ngo-administrators
      { admin: admin }
      { is-admin: true, organization-name: org-name }
    ))
  )
)

;; Register as a supplier
(define-public (register-supplier 
  (business-name (string-ascii 100))
  (contact-email (string-ascii 100))
  (registration-number (string-ascii 50))
  (service-category (string-ascii 50))
)
  (let
    (
      (supplier-id (get-next-supplier-id))
      (existing-supplier (map-get? supplier-principals { principal: tx-sender }))
    )
    (asserts! (is-none existing-supplier) err-already-exists)
    (asserts! (> (len business-name) u0) err-invalid-input)
    (asserts! (> (len contact-email) u0) err-invalid-input)
    (asserts! (> (len registration-number) u0) err-invalid-input)
    
    (map-set suppliers
      { supplier-id: supplier-id }
      {
        principal: tx-sender,
        business-name: business-name,
        contact-email: contact-email,
        registration-number: registration-number,
        service-category: service-category,
        reputation-score: u50,
        total-contracts-completed: u0,
        total-contracts-awarded: u0,
        verification-status: false,
        registration-block: stacks-block-height,
        is-active: true
      }
    )
    
    (map-set supplier-principals
      { principal: tx-sender }
      { supplier-id: supplier-id }
    )
    
    (ok supplier-id)
  )
)

;; Verify supplier (admin only)
(define-public (verify-supplier (supplier-id uint))
  (let
    (
      (supplier (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-ngo-admin tx-sender)) err-unauthorized)
    
    (ok (map-set suppliers
      { supplier-id: supplier-id }
      (merge supplier { verification-status: true })
    ))
  )
)

;; Create procurement request
(define-public (create-procurement-request
  (title (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))
  (budget uint)
  (quantity uint)
  (bidding-start-block uint)
  (bidding-end-block uint)
)
  (let
    (
      (request-id (get-next-request-id))
    )
    (asserts! (is-ngo-admin tx-sender) err-unauthorized)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> budget u0) err-invalid-input)
    (asserts! (> quantity u0) err-invalid-input)
    (asserts! (> bidding-end-block bidding-start-block) err-invalid-input)
    (asserts! (>= bidding-start-block stacks-block-height) err-invalid-input)
    
    (map-set procurement-requests
      { request-id: request-id }
      {
        issuer: tx-sender,
        title: title,
        description: description,
        category: category,
        budget: budget,
        quantity: quantity,
        bidding-start-block: bidding-start-block,
        bidding-end-block: bidding-end-block,
        status: status-active,
        total-bids-received: u0,
        winning-bid-id: none,
        creation-block: stacks-block-height
      }
    )
    
    (ok request-id)
  )
)

;; Submit bid for procurement request
(define-public (submit-bid
  (request-id uint)
  (quoted-price uint)
  (delivery-timeline-days uint)
  (technical-proposal (string-ascii 500))
)
  (let
    (
      (bid-id (get-next-bid-id))
      (request (unwrap! (map-get? procurement-requests { request-id: request-id }) err-not-found))
      (supplier-data (unwrap! (map-get? supplier-principals { principal: tx-sender }) err-unauthorized))
      (supplier-id (get supplier-id supplier-data))
      (supplier (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found))
    )
    (asserts! (is-eq (get status request) status-active) err-not-active)
    (asserts! (>= stacks-block-height (get bidding-start-block request)) err-bidding-not-started)
    (asserts! (<= stacks-block-height (get bidding-end-block request)) err-bidding-closed)
    (asserts! (get is-active supplier) err-unauthorized)
    (asserts! (> quoted-price u0) err-invalid-input)
    (asserts! (> delivery-timeline-days u0) err-invalid-input)
    (asserts! (<= quoted-price (get budget request)) err-invalid-input)
    
    (map-set bids
      { bid-id: bid-id }
      {
        request-id: request-id,
        supplier-id: supplier-id,
        supplier-principal: tx-sender,
        quoted-price: quoted-price,
        delivery-timeline-days: delivery-timeline-days,
        technical-proposal: technical-proposal,
        submission-block: stacks-block-height,
        is-withdrawn: false,
        evaluation-score: u0
      }
    )
    
    (map-set procurement-requests
      { request-id: request-id }
      (merge request { total-bids-received: (+ (get total-bids-received request) u1) })
    )
    
    (ok bid-id)
  )
)

;; Evaluate and score a bid (admin only)
(define-public (evaluate-bid (bid-id uint) (score uint))
  (let
    (
      (bid (unwrap! (map-get? bids { bid-id: bid-id }) err-not-found))
      (request (unwrap! (map-get? procurement-requests { request-id: (get request-id bid) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get issuer request)) err-unauthorized)
    (asserts! (<= score u100) err-invalid-input)
    (asserts! (> stacks-block-height (get bidding-end-block request)) err-invalid-status)
    
    (ok (map-set bids
      { bid-id: bid-id }
      (merge bid { evaluation-score: score })
    ))
  )
)

;; Award contract to winning bid
(define-public (award-contract (request-id uint) (winning-bid-id uint))
  (let
    (
      (request (unwrap! (map-get? procurement-requests { request-id: request-id }) err-not-found))
      (bid (unwrap! (map-get? bids { bid-id: winning-bid-id }) err-not-found))
      (contract-id (get-next-contract-id))
      (supplier (unwrap! (map-get? suppliers { supplier-id: (get supplier-id bid) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get issuer request)) err-unauthorized)
    (asserts! (is-eq (get request-id bid) request-id) err-invalid-input)
    (asserts! (is-eq (get status request) status-active) err-not-active)
    (asserts! (> stacks-block-height (get bidding-end-block request)) err-invalid-status)
    (asserts! (is-none (get winning-bid-id request)) err-already-awarded)
    (asserts! (not (get is-withdrawn bid)) err-invalid-status)
    
    (map-set contracts
      { contract-id: contract-id }
      {
        request-id: request-id,
        supplier-id: (get supplier-id bid),
        supplier-principal: (get supplier-principal bid),
        contract-value: (get quoted-price bid),
        delivery-timeline-days: (get delivery-timeline-days bid),
        award-block: stacks-block-height,
        completion-block: none,
        status: status-awarded,
        performance-rating: none,
        payment-released: false
      }
    )
    
    (map-set procurement-requests
      { request-id: request-id }
      (merge request { 
        status: status-awarded,
        winning-bid-id: (some winning-bid-id)
      })
    )
    
    (map-set suppliers
      { supplier-id: (get supplier-id bid) }
      (merge supplier { 
        total-contracts-awarded: (+ (get total-contracts-awarded supplier) u1)
      })
    )
    
    (ok contract-id)
  )
)

;; Update contract status
(define-public (update-contract-status (contract-id uint) (new-status uint))
  (let
    (
      (contract (unwrap! (map-get? contracts { contract-id: contract-id }) err-not-found))
      (request (unwrap! (map-get? procurement-requests { request-id: (get request-id contract) }) err-not-found))
    )
    (asserts! (or 
      (is-eq tx-sender (get issuer request))
      (is-eq tx-sender (get supplier-principal contract))
    ) err-unauthorized)
    (asserts! (<= new-status status-cancelled) err-invalid-input)
    (asserts! (>= new-status status-pending) err-invalid-input)
    
    (ok (map-set contracts
      { contract-id: contract-id }
      (merge contract { 
        status: new-status,
        completion-block: (if (is-eq new-status status-completed)
          (some stacks-block-height)
          (get completion-block contract)
        )
      })
    ))
  )
)

;; Rate supplier performance after contract completion
(define-public (rate-supplier-performance
  (contract-id uint)
  (on-time bool)
  (quality-rating uint)
  (compliance-rating uint)
  (feedback (string-ascii 300))
)
  (let
    (
      (contract (unwrap! (map-get? contracts { contract-id: contract-id }) err-not-found))
      (request (unwrap! (map-get? procurement-requests { request-id: (get request-id contract) }) err-not-found))
      (supplier (unwrap! (map-get? suppliers { supplier-id: (get supplier-id contract) }) err-not-found))
      (overall-rating (/ (+ quality-rating compliance-rating) u2))
      (new-reputation (calculate-new-reputation 
        (get reputation-score supplier)
        overall-rating
        (get total-contracts-completed supplier)
      ))
    )
    (asserts! (is-eq tx-sender (get issuer request)) err-unauthorized)
    (asserts! (is-eq (get status contract) status-completed) err-invalid-status)
    (asserts! (<= quality-rating u10) err-invalid-input)
    (asserts! (<= compliance-rating u10) err-invalid-input)
    
    (map-set supplier-performance-records
      { supplier-id: (get supplier-id contract), contract-id: contract-id }
      {
        on-time-delivery: on-time,
        quality-rating: quality-rating,
        compliance-rating: compliance-rating,
        overall-rating: overall-rating,
        feedback: feedback
      }
    )
    
    (map-set contracts
      { contract-id: contract-id }
      (merge contract { performance-rating: (some overall-rating) })
    )
    
    (map-set suppliers
      { supplier-id: (get supplier-id contract) }
      (merge supplier { 
        reputation-score: new-reputation,
        total-contracts-completed: (+ (get total-contracts-completed supplier) u1)
      })
    )
    
    (ok true)
  )
)

;; Withdraw bid before bidding ends
(define-public (withdraw-bid (bid-id uint))
  (let
    (
      (bid (unwrap! (map-get? bids { bid-id: bid-id }) err-not-found))
      (request (unwrap! (map-get? procurement-requests { request-id: (get request-id bid) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get supplier-principal bid)) err-unauthorized)
    (asserts! (<= stacks-block-height (get bidding-end-block request)) err-bidding-closed)
    (asserts! (not (get is-withdrawn bid)) err-invalid-status)
    
    (ok (map-set bids
      { bid-id: bid-id }
      (merge bid { is-withdrawn: true })
    ))
  )
)

;; Read-only Functions

;; Get supplier details
(define-read-only (get-supplier-details (supplier-id uint))
  (ok (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found))
)

;; Get supplier by principal
(define-read-only (get-supplier-by-principal (supplier-principal principal))
  (let
    (
      (supplier-data (unwrap! (map-get? supplier-principals { principal: supplier-principal }) err-not-found))
    )
    (ok (unwrap! (map-get? suppliers { supplier-id: (get supplier-id supplier-data) }) err-not-found))
  )
)

;; Get procurement request details
(define-read-only (get-procurement-request (request-id uint))
  (ok (unwrap! (map-get? procurement-requests { request-id: request-id }) err-not-found))
)

;; Get bid details
(define-read-only (get-bid-details (bid-id uint))
  (ok (unwrap! (map-get? bids { bid-id: bid-id }) err-not-found))
)

;; Get contract details
(define-read-only (get-contract-details (contract-id uint))
  (ok (unwrap! (map-get? contracts { contract-id: contract-id }) err-not-found))
)

;; Get supplier reputation score
(define-read-only (get-supplier-reputation (supplier-id uint))
  (ok (get reputation-score (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found)))
)

;; Get performance record
(define-read-only (get-performance-record (supplier-id uint) (contract-id uint))
  (ok (unwrap! (map-get? supplier-performance-records 
    { supplier-id: supplier-id, contract-id: contract-id }
  ) err-not-found))
)

;; Check if principal is NGO admin
(define-read-only (is-admin (principal-address principal))
  (ok (is-ngo-admin principal-address))
)

;; Get total suppliers registered
(define-read-only (get-total-suppliers)
  (ok (var-get supplier-id-nonce))
)

;; Get total procurement requests
(define-read-only (get-total-requests)
  (ok (var-get request-id-nonce))
)

;; Get total bids submitted
(define-read-only (get-total-bids)
  (ok (var-get bid-id-nonce))
)

;; Get total contracts awarded
(define-read-only (get-total-contracts)
  (ok (var-get contract-id-nonce))
)

;; title: ngo-procurement-portal
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

