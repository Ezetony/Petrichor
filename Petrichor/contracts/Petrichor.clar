;; Petrichor - Reputation Validation & Analytics Contract
;; A subsidiary contract to ReputaHealth for advanced reputation features
;; Version 1.0 - Clean implementation with comprehensive error handling

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-amount (err u203))
(define-constant err-invalid-parameter (err u204))
(define-constant err-already-exists (err u205))
(define-constant err-insufficient-balance (err u206))
(define-constant err-invalid-threshold (err u207))
(define-constant err-validation-failed (err u208))
(define-constant err-cooldown-active (err u209))
(define-constant err-contract-paused (err u210))

;; Validation and analytics constants
(define-constant min-validation-score u500)
(define-constant max-validation-score u10000)
(define-constant validation-reward u50)
(define-constant false-validation-penalty u75)
(define-constant analytics-fee u10)
(define-constant challenge-period u144) ;; 1 day in blocks
(define-constant validator-min-reputation u1500)

;; Data Variables
(define-data-var reputahealth-contract principal tx-sender)
(define-data-var contract-paused bool false)
(define-data-var total-validations uint u0)
(define-data-var total-challenges uint u0)
(define-data-var validation-fee uint u25)
(define-data-var challenge-fee uint u100)

;; Data Maps

;; Reputation validations - third party verification of reputation scores
(define-map reputation-validations
  { user: principal, validator: principal, sequence: uint }
  {
    validated-score: uint,
    actual-score: uint,
    validation-type: (string-ascii 50),
    status: (string-ascii 20), ;; "pending", "confirmed", "challenged", "resolved"
    timestamp: uint,
    reward-claimed: bool,
    challenge-id: (optional uint)
  }
)

;; Validation challenges - disputes against validations
(define-map validation-challenges
  { challenge-id: uint }
  {
    validation-key: { user: principal, validator: principal, sequence: uint },
    challenger: principal,
    evidence: (string-ascii 500),
    status: (string-ascii 20), ;; "active", "upheld", "dismissed"
    votes-for: uint,
    votes-against: uint,
    resolution-timestamp: (optional uint),
    resolved-by: (optional principal)
  }
)

;; Challenge votes - community voting on validation disputes
(define-map challenge-votes
  { challenge-id: uint, voter: principal }
  {
    vote: bool, ;; true = support challenge, false = support validation
    voting-power: uint,
    timestamp: uint
  }
)

;; Validator performance tracking
(define-map validator-stats
  { validator: principal }
  {
    total-validations: uint,
    successful-validations: uint,
    challenged-validations: uint,
    accuracy-score: uint,
    last-validation-block: uint,
    reputation-earned: uint
  }
)

;; Analytics data for reputation trends
(define-map reputation-analytics
  { user: principal, period: uint }
  {
    period-start-score: uint,
    period-end-score: uint,
    score-changes: uint,
    activity-count: uint,
    trend-direction: (string-ascii 10), ;; "up", "down", "stable"
    volatility-index: uint
  }
)

;; Sequence counters
(define-map user-validation-counter
  { user: principal, validator: principal }
  { counter: uint }
)

(define-map global-challenge-counter
  { id: uint }
  { counter: uint }
)

;; Private Functions

;; Get next validation sequence for user-validator pair
(define-private (get-next-validation-sequence (user principal) (validator principal))
  (let ((current-counter (default-to { counter: u0 } 
                          (map-get? user-validation-counter { user: user, validator: validator }))))
    (let ((new-counter (+ (get counter current-counter) u1)))
      (map-set user-validation-counter { user: user, validator: validator } { counter: new-counter })
      new-counter
    )
  )
)

;; Get next challenge ID
(define-private (get-next-challenge-id)
  (let ((current-counter (default-to { counter: u0 } 
                          (map-get? global-challenge-counter { id: u0 }))))
    (let ((new-counter (+ (get counter current-counter) u1)))
      (map-set global-challenge-counter { id: u0 } { counter: new-counter })
      new-counter
    )
  )
)

;; Calculate accuracy score for validator
(define-private (calculate-accuracy-score (successful uint) (total uint))
  (if (is-eq total u0)
    u1000 ;; Default score for new validators
    (/ (* successful u1000) total)
  )
)

;; Calculate reputation trend direction
(define-private (calculate-trend-direction (start-score uint) (end-score uint))
  (if (> end-score start-score)
    "up"
    (if (< end-score start-score)
      "down"
      "stable"
    )
  )
)

;; Calculate volatility index based on score changes
(define-private (calculate-volatility-index (score-changes uint) (activity-count uint))
  (if (is-eq activity-count u0)
    u0
    (/ (* score-changes u100) activity-count)
  )
)

;; Public Functions

;; Initialize Petrichor contract
(define-public (initialize-petrichor)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set total-validations u0)
    (var-set total-challenges u0)
    (ok true)
  )
)

;; Submit reputation validation
(define-public (submit-validation 
  (user principal) 
  (validated-score uint)
  (actual-score uint)
  (validation-type (string-ascii 50)))
  (let ((validator tx-sender)
        (sequence (get-next-validation-sequence user validator)))
    
    ;; Pre-condition checks
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (not (is-eq validator user)) err-invalid-parameter)
    (asserts! (and (>= validated-score min-validation-score) 
                   (<= validated-score max-validation-score)) err-invalid-parameter)
    (asserts! (and (>= actual-score min-validation-score) 
                   (<= actual-score max-validation-score)) err-invalid-parameter)
    
    ;; Check validator qualifications (this would typically call ReputaHealth)
    ;; For now, we'll assume basic reputation check
    (asserts! (>= validated-score validator-min-reputation) err-unauthorized)
    
    ;; Create validation record
    (map-set reputation-validations
      { user: user, validator: validator, sequence: sequence }
      {
        validated-score: validated-score,
        actual-score: actual-score,
        validation-type: validation-type,
        status: "pending",
        timestamp: stacks-block-height,
        reward-claimed: false,
        challenge-id: none
      }
    )
    
    ;; Update validator stats
    (let ((current-stats (default-to 
                          { total-validations: u0, successful-validations: u0, 
                            challenged-validations: u0, accuracy-score: u1000,
                            last-validation-block: u0, reputation-earned: u0 }
                          (map-get? validator-stats { validator: validator }))))
      (map-set validator-stats
        { validator: validator }
        (merge current-stats {
          total-validations: (+ (get total-validations current-stats) u1),
          last-validation-block: stacks-block-height
        })
      )
    )
    
    ;; Update global counter
    (var-set total-validations (+ (var-get total-validations) u1))
    
    (ok sequence)
  )
)

;; Challenge a validation
(define-public (challenge-validation 
  (user principal)
  (validator principal)
  (sequence uint)
  (evidence (string-ascii 500)))
  (let ((challenger tx-sender)
        (challenge-id (get-next-challenge-id)))
    
    ;; Pre-condition checks
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (not (is-eq challenger validator)) err-invalid-parameter)
    
    ;; Check if validation exists and is challengeable
    (match (map-get? reputation-validations { user: user, validator: validator, sequence: sequence })
      validation-data
      (begin
        (asserts! (is-eq (get status validation-data) "pending") err-invalid-parameter)
        (asserts! (< (- stacks-block-height (get timestamp validation-data)) challenge-period) 
                  err-invalid-parameter)
        
        ;; Create challenge
        (map-set validation-challenges
          { challenge-id: challenge-id }
          {
            validation-key: { user: user, validator: validator, sequence: sequence },
            challenger: challenger,
            evidence: evidence,
            status: "active",
            votes-for: u0,
            votes-against: u0,
            resolution-timestamp: none,
            resolved-by: none
          }
        )
        
        ;; Update validation status
        (map-set reputation-validations
          { user: user, validator: validator, sequence: sequence }
          (merge validation-data {
            status: "challenged",
            challenge-id: (some challenge-id)
          })
        )
        
        ;; Update global counter
        (var-set total-challenges (+ (var-get total-challenges) u1))
        
        (ok challenge-id)
      )
      err-not-found
    )
  )
)

;; Vote on validation challenge
(define-public (vote-on-challenge (challenge-id uint) (support-challenge bool))
  (let ((voter tx-sender)
        (voting-power u1)) ;; Simplified - could be based on reputation
    
    ;; Pre-condition checks
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    
    ;; Check if challenge exists and is active
    (match (map-get? validation-challenges { challenge-id: challenge-id })
      challenge-data
      (begin
        (asserts! (is-eq (get status challenge-data) "active") err-invalid-parameter)
        
        ;; Check if voter already voted
        (asserts! (is-none (map-get? challenge-votes { challenge-id: challenge-id, voter: voter }))
                  err-already-exists)
        
        ;; Record vote
        (map-set challenge-votes
          { challenge-id: challenge-id, voter: voter }
          {
            vote: support-challenge,
            voting-power: voting-power,
            timestamp: stacks-block-height
          }
        )
        
        ;; Update challenge vote counts
        (if support-challenge
          (map-set validation-challenges
            { challenge-id: challenge-id }
            (merge challenge-data {
              votes-for: (+ (get votes-for challenge-data) voting-power)
            })
          )
          (map-set validation-challenges
            { challenge-id: challenge-id }
            (merge challenge-data {
              votes-against: (+ (get votes-against challenge-data) voting-power)
            })
          )
        )
        
        (ok true)
      )
      err-not-found
    )
  )
)

;; Resolve validation challenge
(define-public (resolve-challenge (challenge-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    
    (match (map-get? validation-challenges { challenge-id: challenge-id })
      challenge-data
      (begin
        (asserts! (is-eq (get status challenge-data) "active") err-invalid-parameter)
        
        (let ((votes-for (get votes-for challenge-data))
              (votes-against (get votes-against challenge-data))
              (validation-key (get validation-key challenge-data))
              (challenge-upheld (> votes-for votes-against)))
          
          ;; Update challenge status
          (map-set validation-challenges
            { challenge-id: challenge-id }
            (merge challenge-data {
              status: (if challenge-upheld "upheld" "dismissed"),
              resolution-timestamp: (some stacks-block-height),
              resolved-by: (some tx-sender)
            })
          )
          
          ;; Update validation status
          (match (map-get? reputation-validations validation-key)
            validation-data
            (begin
              (map-set reputation-validations
                validation-key
                (merge validation-data {
                  status: (if challenge-upheld "challenged" "confirmed")
                })
              )
              
              ;; Update validator stats
              (match (map-get? validator-stats { validator: (get validator validation-key) })
                validator-data
                (if challenge-upheld
                  ;; Challenge upheld - penalize validator
                  (map-set validator-stats
                    { validator: (get validator validation-key) }
                    (merge validator-data {
                      challenged-validations: (+ (get challenged-validations validator-data) u1),
                      accuracy-score: (calculate-accuracy-score 
                                       (get successful-validations validator-data)
                                       (get total-validations validator-data))
                    })
                  )
                  ;; Challenge dismissed - reward validator
                  (map-set validator-stats
                    { validator: (get validator validation-key) }
                    (merge validator-data {
                      successful-validations: (+ (get successful-validations validator-data) u1),
                      accuracy-score: (calculate-accuracy-score 
                                       (+ (get successful-validations validator-data) u1)
                                       (get total-validations validator-data))
                    })
                  )
                )
                true
              )
              
              (ok challenge-upheld)
            )
            err-not-found
          )
        )
      )
      err-not-found
    )
  )
)

;; Generate analytics for user reputation
(define-public (generate-analytics (user principal) (period uint))
  (let ((period-key { user: user, period: period }))
    
    ;; Pre-condition checks
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    
    ;; This would typically fetch data from ReputaHealth contract
    ;; For demonstration, we'll use placeholder values
    (let ((start-score u1000)
          (end-score u1200)
          (score-changes u5)
          (activity-count u10))
      
      (map-set reputation-analytics
        period-key
        {
          period-start-score: start-score,
          period-end-score: end-score,
          score-changes: score-changes,
          activity-count: activity-count,
          trend-direction: (calculate-trend-direction start-score end-score),
          volatility-index: (calculate-volatility-index score-changes activity-count)
        }
      )
      
      (ok true)
    )
  )
)

;; Read-only Functions

(define-read-only (get-validation 
  (user principal) 
  (validator principal) 
  (sequence uint))
  (map-get? reputation-validations { user: user, validator: validator, sequence: sequence })
)

(define-read-only (get-challenge (challenge-id uint))
  (map-get? validation-challenges { challenge-id: challenge-id })
)

(define-read-only (get-validator-stats (validator principal))
  (map-get? validator-stats { validator: validator })
)

(define-read-only (get-analytics (user principal) (period uint))
  (map-get? reputation-analytics { user: user, period: period })
)

(define-read-only (get-challenge-vote (challenge-id uint) (voter principal))
  (map-get? challenge-votes { challenge-id: challenge-id, voter: voter })
)

(define-read-only (get-contract-stats)
  {
    total-validations: (var-get total-validations),
    total-challenges: (var-get total-challenges),
    validation-fee: (var-get validation-fee),
    challenge-fee: (var-get challenge-fee),
    contract-paused: (var-get contract-paused)
  }
)

(define-read-only (is-validator-qualified (validator principal))
  (match (map-get? validator-stats { validator: validator })
    stats (>= (get accuracy-score stats) u750) ;; 75% accuracy threshold
    false ;; New validators are not qualified until they build reputation
  )
)

;; Admin Functions

(define-public (set-reputahealth-contract (contract principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set reputahealth-contract contract)
    (ok true)
  )
)

(define-public (set-validation-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u100) err-invalid-amount)
    (var-set validation-fee new-fee)
    (ok true)
  )
)

(define-public (set-challenge-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u500) err-invalid-amount)
    (var-set challenge-fee new-fee)
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

(define-public (emergency-resolve-challenge (challenge-id uint) (resolution bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (match (map-get? validation-challenges { challenge-id: challenge-id })
      challenge-data
      (begin
        (map-set validation-challenges
          { challenge-id: challenge-id }
          (merge challenge-data {
            status: (if resolution "upheld" "dismissed"),
            resolution-timestamp: (some stacks-block-height),
            resolved-by: (some tx-sender)
          })
        )
        (ok true)
      )
      err-not-found
    )
  )
)