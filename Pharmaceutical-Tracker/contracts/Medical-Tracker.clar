;; Pharmaceutical Development Lifecycle Management Contract
;; A comprehensive blockchain-based system for managing the complete pharmaceutical drug development process
;; from discovery through regulatory approval, including clinical trials, research data verification,
;; funding management, and regulatory compliance tracking

;; System error constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-PHARMACEUTICAL-NOT-FOUND (err u101))
(define-constant ERR-INVALID-DEVELOPMENT-PHASE (err u102))
(define-constant ERR-INSUFFICIENT-FUNDING-BALANCE (err u103))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u104))
(define-constant ERR-INVALID-STATUS-TRANSITION (err u105))
(define-constant ERR-REGULATORY-APPROVAL-REQUIRED (err u106))
(define-constant ERR-CLINICAL-TRIAL-IN-PROGRESS (err u107))
(define-constant ERR-INVALID-INPUT-PARAMETERS (err u108))
(define-constant ERR-INVALID-WALLET-ADDRESS (err u109))

;; Contract administrator
(define-constant contract-administrator tx-sender)

;; Drug development lifecycle phases
(define-constant discovery-phase u0)
(define-constant preclinical-testing-phase u1)
(define-constant phase-one-clinical-trials u2)
(define-constant phase-two-clinical-trials u3)
(define-constant phase-three-clinical-trials u4)
(define-constant regulatory-review-phase u5)
(define-constant market-approved-phase u6)

;; Clinical trial status indicators
(define-constant trial-status-planned u0)
(define-constant trial-status-actively-running u1)
(define-constant trial-status-successfully-completed u2)
(define-constant trial-status-temporarily-suspended u3)
(define-constant trial-status-permanently-terminated u4)

;; System validation limits
(define-constant maximum-patent-duration-blocks u5256000)
(define-constant maximum-trial-participants u100000)
(define-constant maximum-funding-amount-microstx u1000000000000)
(define-constant minimum-name-character-length u1)

;; Core pharmaceutical development data structure
(define-map pharmaceutical-compounds
  { pharmaceutical-id: uint }
  {
    compound-name: (string-ascii 100),
    primary-developer: principal,
    current-development-phase: uint,
    accumulated-total-funding: uint,
    intellectual-property-expires-at: uint,
    regulatory-approval-status: bool,
    development-initiated-at: uint
  }
)

;; Clinical trial management data structure
(define-map clinical-trial-records
  { clinical-trial-id: uint }
  {
    associated-pharmaceutical-id: uint,
    trial-development-phase: uint,
    enrolled-participants-count: uint,
    current-trial-status: uint,
    trial-commencement-block: uint,
    trial-completion-block: (optional uint),
    documented-trial-results: (optional (string-ascii 500)),
    estimated-trial-expenditure: uint
  }
)

;; Research data verification system
(define-map scientific-research-records
  { research-data-id: uint }
  {
    linked-pharmaceutical-id: uint,
    contributing-researcher: principal,
    cryptographic-data-hash: (buff 32),
    data-submission-timestamp: uint,
    peer-review-verification-status: bool
  }
)

;; Investment and funding tracking
(define-map pharmaceutical-funding-rounds
  { funding-round-id: uint }
  {
    target-pharmaceutical-id: uint,
    investment-amount: uint,
    contributing-investor: principal,
    funding-development-phase: uint,
    investment-timestamp: uint
  }
)

;; Regulatory submission and approval tracking
(define-map regulatory-approval-submissions
  { regulatory-submission-id: uint }
  {
    pharmaceutical-under-review: uint,
    regulatory-submission-category: (string-ascii 50),
    submission-timestamp: uint,
    approval-decision-status: bool,
    reviewing-regulatory-authority: principal
  }
)

;; System counters for unique identification
(define-data-var next-pharmaceutical-id uint u0)
(define-data-var next-clinical-trial-id uint u0)
(define-data-var next-research-data-id uint u0)
(define-data-var next-funding-round-id uint u0)
(define-data-var next-regulatory-submission-id uint u0)

;; Access control authorization maps
(define-map verified-research-scientists principal bool)
(define-map authorized-regulatory-officials principal bool)

;; Initialize contract with administrator privileges
(map-set verified-research-scientists contract-administrator true)
(map-set authorized-regulatory-officials contract-administrator true)

;; Input validation utility functions
(define-private (validate-wallet-address (wallet-address principal))
  (not (is-eq wallet-address 'SP000000000000000000002Q6VF78))
)

(define-private (validate-compound-name (compound-name (string-ascii 100)))
  (> (len compound-name) u0)
)

(define-private (validate-submission-category (category-name (string-ascii 50)))
  (> (len category-name) u0)
)

(define-private (validate-development-phase (phase-number uint))
  (and (>= phase-number discovery-phase) (<= phase-number market-approved-phase))
)

(define-private (validate-clinical-trial-phase (trial-phase uint))
  (and (>= trial-phase phase-one-clinical-trials) (<= trial-phase phase-three-clinical-trials))
)

(define-private (validate-patent-duration (duration-in-blocks uint))
  (and (> duration-in-blocks u0) (<= duration-in-blocks maximum-patent-duration-blocks))
)

(define-private (validate-participant-count (participant-count uint))
  (and (> participant-count u0) (<= participant-count maximum-trial-participants))
)

(define-private (validate-monetary-amount (amount uint))
  (and (> amount u0) (<= amount maximum-funding-amount-microstx))
)

(define-private (validate-pharmaceutical-id (pharma-id uint))
  (and (> pharma-id u0) (<= pharma-id (var-get next-pharmaceutical-id)))
)

(define-private (validate-trial-id (trial-id uint))
  (and (> trial-id u0) (<= trial-id (var-get next-clinical-trial-id)))
)

(define-private (validate-research-data-id (data-id uint))
  (and (> data-id u0) (<= data-id (var-get next-research-data-id)))
)

(define-private (validate-submission-id (submission-id uint))
  (and (> submission-id u0) (<= submission-id (var-get next-regulatory-submission-id)))
)

(define-private (validate-cryptographic-hash (data-hash (buff 32)))
  (not (is-eq data-hash 0x0000000000000000000000000000000000000000000000000000000000000000))
)

;; Access control management functions
(define-public (grant-researcher-authorization (scientist-address principal))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-wallet-address scientist-address) ERR-INVALID-WALLET-ADDRESS)
    (ok (map-set verified-research-scientists scientist-address true))
  )
)

(define-public (grant-regulatory-authorization (regulatory-official-address principal))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-wallet-address regulatory-official-address) ERR-INVALID-WALLET-ADDRESS)
    (ok (map-set authorized-regulatory-officials regulatory-official-address true))
  )
)

;; Authorization verification helper functions
(define-private (verify-researcher-credentials (scientist-address principal))
  (default-to false (map-get? verified-research-scientists scientist-address))
)

(define-private (verify-regulatory-credentials (official-address principal))
  (default-to false (map-get? authorized-regulatory-officials official-address))
)

;; Core pharmaceutical development functions
(define-public (initiate-pharmaceutical-development (compound-name (string-ascii 100)) (intellectual-property-duration uint))
  (let
    (
      (new-pharmaceutical-id (+ (var-get next-pharmaceutical-id) u1))
      (current-blockchain-height block-height)
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-compound-name compound-name) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-patent-duration intellectual-property-duration) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (is-none (map-get? pharmaceutical-compounds { pharmaceutical-id: new-pharmaceutical-id })) ERR-RESOURCE-ALREADY-EXISTS)
    
    (map-set pharmaceutical-compounds
      { pharmaceutical-id: new-pharmaceutical-id }
      {
        compound-name: compound-name,
        primary-developer: tx-sender,
        current-development-phase: discovery-phase,
        accumulated-total-funding: u0,
        intellectual-property-expires-at: (+ current-blockchain-height intellectual-property-duration),
        regulatory-approval-status: false,
        development-initiated-at: current-blockchain-height
      }
    )
    (var-set next-pharmaceutical-id new-pharmaceutical-id)
    (ok new-pharmaceutical-id)
  )
)

;; Research data management functions
(define-public (submit-research-findings (pharmaceutical-id uint) (research-data-hash (buff 32)))
  (let
    (
      (new-research-data-id (+ (var-get next-research-data-id) u1))
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-pharmaceutical-id pharmaceutical-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-cryptographic-hash research-data-hash) ERR-INVALID-INPUT-PARAMETERS)
    
    (map-set scientific-research-records
      { research-data-id: new-research-data-id }
      {
        linked-pharmaceutical-id: pharmaceutical-id,
        contributing-researcher: tx-sender,
        cryptographic-data-hash: research-data-hash,
        data-submission-timestamp: block-height,
        peer-review-verification-status: false
      }
    )
    (var-set next-research-data-id new-research-data-id)
    (ok new-research-data-id)
  )
)

(define-public (approve-research-data-verification (research-data-id uint))
  (let
    (
      (research-information (unwrap! (map-get? scientific-research-records { research-data-id: research-data-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-research-data-id research-data-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (not (get peer-review-verification-status research-information)) ERR-INVALID-STATUS-TRANSITION)
    
    (map-set scientific-research-records
      { research-data-id: research-data-id }
      (merge research-information { peer-review-verification-status: true })
    )
    (ok true)
  )
)

;; Clinical trial management functions
(define-public (commence-clinical-trial (pharmaceutical-id uint) (trial-phase uint) (participant-count uint) (projected-expenditure uint))
  (let
    (
      (new-trial-id (+ (var-get next-clinical-trial-id) u1))
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get primary-developer pharmaceutical-information) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-pharmaceutical-id pharmaceutical-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-clinical-trial-phase trial-phase) ERR-INVALID-DEVELOPMENT-PHASE)
    (asserts! (validate-participant-count participant-count) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-monetary-amount projected-expenditure) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (>= (get accumulated-total-funding pharmaceutical-information) projected-expenditure) ERR-INSUFFICIENT-FUNDING-BALANCE)
    
    (map-set clinical-trial-records
      { clinical-trial-id: new-trial-id }
      {
        associated-pharmaceutical-id: pharmaceutical-id,
        trial-development-phase: trial-phase,
        enrolled-participants-count: participant-count,
        current-trial-status: trial-status-actively-running,
        trial-commencement-block: block-height,
        trial-completion-block: none,
        documented-trial-results: none,
        estimated-trial-expenditure: projected-expenditure
      }
    )
    (var-set next-clinical-trial-id new-trial-id)
    (ok new-trial-id)
  )
)

(define-public (finalize-clinical-trial-with-results (clinical-trial-id uint) (trial-outcome-results (string-ascii 500)))
  (let
    (
      (trial-information (unwrap! (map-get? clinical-trial-records { clinical-trial-id: clinical-trial-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: (get associated-pharmaceutical-id trial-information) }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get primary-developer pharmaceutical-information) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-trial-id clinical-trial-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (> (len trial-outcome-results) u0) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (is-eq (get current-trial-status trial-information) trial-status-actively-running) ERR-INVALID-STATUS-TRANSITION)
    
    (map-set clinical-trial-records
      { clinical-trial-id: clinical-trial-id }
      (merge trial-information {
        current-trial-status: trial-status-successfully-completed,
        trial-completion-block: (some block-height),
        documented-trial-results: (some trial-outcome-results)
      })
    )
    (ok true)
  )
)

;; Investment and funding management functions
(define-public (contribute-development-funding (pharmaceutical-id uint) (investment-amount uint))
  (let
    (
      (new-funding-round-id (+ (var-get next-funding-round-id) u1))
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (validate-pharmaceutical-id pharmaceutical-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-monetary-amount investment-amount) ERR-INVALID-INPUT-PARAMETERS)
    
    (map-set pharmaceutical-funding-rounds
      { funding-round-id: new-funding-round-id }
      {
        target-pharmaceutical-id: pharmaceutical-id,
        investment-amount: investment-amount,
        contributing-investor: tx-sender,
        funding-development-phase: (get current-development-phase pharmaceutical-information),
        investment-timestamp: block-height
      }
    )
    
    (map-set pharmaceutical-compounds
      { pharmaceutical-id: pharmaceutical-id }
      (merge pharmaceutical-information {
        accumulated-total-funding: (+ (get accumulated-total-funding pharmaceutical-information) investment-amount)
      })
    )
    
    (var-set next-funding-round-id new-funding-round-id)
    (ok new-funding-round-id)
  )
)

;; Development phase progression functions
(define-public (progress-to-next-development-phase (pharmaceutical-id uint))
  (let
    (
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
      (current-phase (get current-development-phase pharmaceutical-information))
      (subsequent-phase (+ current-phase u1))
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get primary-developer pharmaceutical-information) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-pharmaceutical-id pharmaceutical-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (<= subsequent-phase market-approved-phase) ERR-INVALID-DEVELOPMENT-PHASE)
    
    (map-set pharmaceutical-compounds
      { pharmaceutical-id: pharmaceutical-id }
      (merge pharmaceutical-information { current-development-phase: subsequent-phase })
    )
    (ok subsequent-phase)
  )
)

;; Regulatory approval process functions
(define-public (file-regulatory-approval-request (pharmaceutical-id uint) (submission-category (string-ascii 50)))
  (let
    (
      (new-submission-id (+ (var-get next-regulatory-submission-id) u1))
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (verify-researcher-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get primary-developer pharmaceutical-information) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-pharmaceutical-id pharmaceutical-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (validate-submission-category submission-category) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (>= (get current-development-phase pharmaceutical-information) regulatory-review-phase) ERR-INVALID-DEVELOPMENT-PHASE)
    
    (map-set regulatory-approval-submissions
      { regulatory-submission-id: new-submission-id }
      {
        pharmaceutical-under-review: pharmaceutical-id,
        regulatory-submission-category: submission-category,
        submission-timestamp: block-height,
        approval-decision-status: false,
        reviewing-regulatory-authority: tx-sender
      }
    )
    (var-set next-regulatory-submission-id new-submission-id)
    (ok new-submission-id)
  )
)

(define-public (grant-regulatory-approval (regulatory-submission-id uint))
  (let
    (
      (submission-information (unwrap! (map-get? regulatory-approval-submissions { regulatory-submission-id: regulatory-submission-id }) ERR-PHARMACEUTICAL-NOT-FOUND))
      (pharmaceutical-information (unwrap! (map-get? pharmaceutical-compounds { pharmaceutical-id: (get pharmaceutical-under-review submission-information) }) ERR-PHARMACEUTICAL-NOT-FOUND))
    )
    (asserts! (verify-regulatory-credentials tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-submission-id regulatory-submission-id) ERR-INVALID-INPUT-PARAMETERS)
    (asserts! (not (get approval-decision-status submission-information)) ERR-INVALID-STATUS-TRANSITION)
    
    (map-set regulatory-approval-submissions
      { regulatory-submission-id: regulatory-submission-id }
      (merge submission-information {
        approval-decision-status: true,
        reviewing-regulatory-authority: tx-sender
      })
    )
    
    (map-set pharmaceutical-compounds
      { pharmaceutical-id: (get pharmaceutical-under-review submission-information) }
      (merge pharmaceutical-information {
        regulatory-approval-status: true,
        current-development-phase: market-approved-phase
      })
    )
    (ok true)
  )
)

;; Public data access functions
(define-read-only (retrieve-pharmaceutical-information (pharmaceutical-id uint))
  (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id })
)

(define-read-only (retrieve-clinical-trial-information (clinical-trial-id uint))
  (map-get? clinical-trial-records { clinical-trial-id: clinical-trial-id })
)

(define-read-only (retrieve-research-data-information (research-data-id uint))
  (map-get? scientific-research-records { research-data-id: research-data-id })
)

(define-read-only (retrieve-funding-information (funding-round-id uint))
  (map-get? pharmaceutical-funding-rounds { funding-round-id: funding-round-id })
)

(define-read-only (retrieve-regulatory-submission-information (regulatory-submission-id uint))
  (map-get? regulatory-approval-submissions { regulatory-submission-id: regulatory-submission-id })
)

(define-read-only (get-total-pharmaceutical-count)
  (var-get next-pharmaceutical-id)
)

(define-read-only (get-total-clinical-trial-count)
  (var-get next-clinical-trial-id)
)

(define-read-only (check-pharmaceutical-approval-status (pharmaceutical-id uint))
  (match (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id })
    pharmaceutical-info (get regulatory-approval-status pharmaceutical-info)
    false
  )
)

(define-read-only (get-pharmaceutical-development-phase (pharmaceutical-id uint))
  (match (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id })
    pharmaceutical-info (some (get current-development-phase pharmaceutical-info))
    none
  )
)

(define-read-only (get-pharmaceutical-total-funding (pharmaceutical-id uint))
  (match (map-get? pharmaceutical-compounds { pharmaceutical-id: pharmaceutical-id })
    pharmaceutical-info (some (get accumulated-total-funding pharmaceutical-info))
    none
  )
)