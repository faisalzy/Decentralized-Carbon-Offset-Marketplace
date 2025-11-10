;; title: Decentralized-Carbon-Offset-Marketplace

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-project-not-verified (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-not-authorized (err u106))
(define-constant err-invalid-price (err u107))
(define-constant err-listing-not-active (err u108))

(define-fungible-token carbon-credit)

(define-map projects
  { project-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    verified: bool,
    total-credits: uint,
    credits-sold: uint,
    registration-height: uint
  }
)

(define-map project-verifiers
  { verifier: principal }
  { active: bool }
)

(define-map credit-listings
  { listing-id: uint }
  {
    seller: principal,
    project-id: uint,
    amount: uint,
    price-per-credit: uint,
    active: bool,
    created-height: uint
  }
)

(define-map company-purchases
  { company: principal, project-id: uint }
  { total-purchased: uint }
)

(define-map retired-credits
  { company: principal, project-id: uint }
  { 
    total-retired: uint,
    last-retirement-height: uint
  }
)

(define-map retirement-certificates
  { certificate-id: uint }
  {
    company: principal,
    project-id: uint,
    amount: uint,
    retirement-height: uint,
    reason: (string-ascii 200)
  }
)

(define-data-var next-project-id uint u1)
(define-data-var next-listing-id uint u1)
(define-data-var platform-fee-percentage uint u2)
(define-data-var next-certificate-id uint u1)

(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-listing (listing-id uint))
  (map-get? credit-listings { listing-id: listing-id })
)

(define-read-only (get-credit-balance (account principal))
  (ok (ft-get-balance carbon-credit account))
)

(define-read-only (get-company-purchase-history (company principal) (project-id uint))
  (default-to { total-purchased: u0 }
    (map-get? company-purchases { company: company, project-id: project-id }))
)

(define-read-only (is-verifier (account principal))
  (default-to false
    (get active (map-get? project-verifiers { verifier: account })))
)

(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (get-retired-credits (company principal) (project-id uint))
  (default-to { total-retired: u0, last-retirement-height: u0 }
    (map-get? retired-credits { company: company, project-id: project-id }))
)

(define-read-only (get-retirement-certificate (certificate-id uint))
  (map-get? retirement-certificates { certificate-id: certificate-id })
)

(define-read-only (get-total-company-retirements (company principal) (project-id uint))
  (ok (get total-retired (get-retired-credits company project-id)))
)

(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set project-verifiers { verifier: verifier } { active: true }))
  )
)

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set project-verifiers { verifier: verifier } { active: false }))
  )
)

(define-public (register-project (name (string-ascii 100)))
  (let
    (
      (project-id (var-get next-project-id))
    )
    (asserts! (is-none (map-get? projects { project-id: project-id })) err-already-exists)
    (map-set projects
      { project-id: project-id }
      {
        owner: tx-sender,
        name: name,
        verified: false,
        total-credits: u0,
        credits-sold: u0,
        registration-height: stacks-block-height
      }
    )
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

(define-public (verify-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-verifier tx-sender) err-not-authorized)
    (ok (map-set projects
      { project-id: project-id }
      (merge project { verified: true })
    ))
  )
)

(define-public (mint-credits (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-not-authorized)
    (asserts! (get verified project) err-project-not-verified)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-mint? carbon-credit amount tx-sender))
    (ok (map-set projects
      { project-id: project-id }
      (merge project { total-credits: (+ (get total-credits project) amount) })
    ))
  )
)

(define-public (create-listing (project-id uint) (amount uint) (price-per-credit uint))
  (let
    (
      (listing-id (var-get next-listing-id))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> price-per-credit u0) err-invalid-price)
    (asserts! (>= (ft-get-balance carbon-credit tx-sender) amount) err-insufficient-balance)
    (asserts! (get verified project) err-project-not-verified)
    (map-set credit-listings
      { listing-id: listing-id }
      {
        seller: tx-sender,
        project-id: project-id,
        amount: amount,
        price-per-credit: price-per-credit,
        active: true,
        created-height: stacks-block-height
      }
    )
    (var-set next-listing-id (+ listing-id u1))
    (ok listing-id)
  )
)

(define-public (purchase-credits (listing-id uint) (amount uint))
  (let
    (
      (listing (unwrap! (map-get? credit-listings { listing-id: listing-id }) err-not-found))
      (total-cost (* amount (get price-per-credit listing)))
      (platform-fee (/ (* total-cost (var-get platform-fee-percentage)) u100))
      (seller-amount (- total-cost platform-fee))
      (project (unwrap! (map-get? projects { project-id: (get project-id listing) }) err-not-found))
      (current-purchase (get-company-purchase-history tx-sender (get project-id listing)))
    )
    (asserts! (get active listing) err-listing-not-active)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount (get amount listing)) err-invalid-amount)
    (try! (stx-transfer? seller-amount tx-sender (get seller listing)))
    (try! (stx-transfer? platform-fee tx-sender contract-owner))
    (try! (ft-transfer? carbon-credit amount (get seller listing) tx-sender))
    (map-set company-purchases
      { company: tx-sender, project-id: (get project-id listing) }
      { total-purchased: (+ (get total-purchased current-purchase) amount) }
    )
    (if (is-eq amount (get amount listing))
      (map-set credit-listings
        { listing-id: listing-id }
        (merge listing { active: false, amount: u0 })
      )
      (map-set credit-listings
        { listing-id: listing-id }
        (merge listing { amount: (- (get amount listing) amount) })
      )
    )
    (map-set projects
      { project-id: (get project-id listing) }
      (merge project { credits-sold: (+ (get credits-sold project) amount) })
    )
    (ok true)
  )
)

(define-public (cancel-listing (listing-id uint))
  (let
    (
      (listing (unwrap! (map-get? credit-listings { listing-id: listing-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get seller listing)) err-not-authorized)
    (asserts! (get active listing) err-listing-not-active)
    (ok (map-set credit-listings
      { listing-id: listing-id }
      (merge listing { active: false })
    ))
  )
)

(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u10) err-invalid-amount)
    (ok (var-set platform-fee-percentage new-fee))
  )
)

(define-public (transfer-credits (amount uint) (recipient principal))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? carbon-credit amount tx-sender recipient))
    (ok true)
  )
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply carbon-credit))
)

(define-public (retire-credits (project-id uint) (amount uint) (reason (string-ascii 200)))
  (let
    (
      (certificate-id (var-get next-certificate-id))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (current-retirements (get-retired-credits tx-sender project-id))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (ft-get-balance carbon-credit tx-sender) amount) err-insufficient-balance)
    (try! (ft-burn? carbon-credit amount tx-sender))
    (map-set retired-credits
      { company: tx-sender, project-id: project-id }
      {
        total-retired: (+ (get total-retired current-retirements) amount),
        last-retirement-height: stacks-block-height
      }
    )
    (map-set retirement-certificates
      { certificate-id: certificate-id }
      {
        company: tx-sender,
        project-id: project-id,
        amount: amount,
        retirement-height: stacks-block-height,
        reason: reason
      }
    )
    (var-set next-certificate-id (+ certificate-id u1))
    (ok certificate-id)
  )
)
