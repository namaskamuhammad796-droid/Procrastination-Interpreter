;; title: antidote-generator
;; version: 1.0.0
;; summary: Creates one antidote per avoidance class (clarify, shrink, swap cue)
;; description: Generates personalized actionable strategies to overcome procrastination based on classification

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-antidote-not-found (err u201))
(define-constant err-invalid-classification (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-already-generated (err u204))

;; Antidote types
(define-constant antidote-clarify u1)
(define-constant antidote-shrink u2)
(define-constant antidote-swap-cue u3)

;; Effectiveness ratings
(define-constant rating-very-effective u5)
(define-constant rating-effective u4)
(define-constant rating-neutral u3)
(define-constant rating-ineffective u2)
(define-constant rating-very-ineffective u1)

;; data vars
(define-data-var antidote-counter uint u0)
(define-data-var total-antidotes-generated uint u0)
(define-data-var contract-active bool true)

;; data maps
(define-map antidotes
  { antidote-id: uint }
  {
    owner: principal,
    classification: uint,
    antidote-type: uint,
    strategy: (string-ascii 512),
    implementation-steps: (string-ascii 1024),
    estimated-effectiveness: uint,
    actual-effectiveness: (optional uint),
    times-applied: uint,
    success-count: uint,
    created-at: uint,
    last-used: uint
  }
)

(define-map user-antidote-list
  { user: principal }
  { antidote-ids: (list 50 uint) }
)

(define-map antidote-effectiveness-stats
  { antidote-type: uint }
  {
    total-uses: uint,
    success-count: uint,
    average-rating: uint
  }
)

(define-map task-antidote-link
  { task-id: uint }
  { antidote-id: uint }
)

(define-map antidote-feedback
  { antidote-id: uint, user: principal }
  {
    rating: uint,
    feedback: (string-ascii 256),
    timestamp: uint
  }
)

;; private functions

(define-private (get-antidote-type (classification uint))
  ;; Maps classification to appropriate antidote
  ;; Ambiguous -> Clarify
  ;; Aversive -> Swap Cue
  ;; Overwhelming -> Shrink
  (if (is-eq classification u1)
    antidote-clarify
    (if (is-eq classification u2)
      antidote-swap-cue
      (if (is-eq classification u3)
        antidote-shrink
        u0
      )
    )
  )
)

(define-private (generate-strategy (antidote-type uint))
  (if (is-eq antidote-type antidote-clarify)
    "Break down the ambiguous task into specific, measurable components. Define clear success criteria and concrete next steps."
    (if (is-eq antidote-type antidote-shrink)
      "Reduce the overwhelming task to its smallest actionable unit. Commit to just 5 minutes of focused work to build momentum."
      "Replace the negative emotional cue with a positive trigger. Associate the task with a reward or pleasant environment."
    )
  )
)

(define-private (generate-implementation-steps (antidote-type uint))
  (if (is-eq antidote-type antidote-clarify)
    "1. Write down what 'done' looks like in specific terms. 2. List all unknowns and research them. 3. Create a step-by-step action plan. 4. Identify the single next physical action. 5. Schedule that action on your calendar."
    (if (is-eq antidote-type antidote-shrink)
      "1. Set a timer for 5 minutes only. 2. Prepare your workspace before starting. 3. Remove all distractions. 4. Do the easiest part first. 5. Celebrate completing the mini-session. 6. Take a break, then optionally continue."
      "1. Identify the negative emotion associated with the task. 2. Choose a positive replacement cue (music, location, reward). 3. Practice the new association 3 times. 4. Use the positive cue before starting the task. 5. Reinforce the positive association after completion."
    )
  )
)

(define-private (estimate-effectiveness (antidote-type uint))
  ;; Returns estimated effectiveness score (1-5)
  ;; Based on research-backed success rates
  (if (is-eq antidote-type antidote-clarify)
    u4
    (if (is-eq antidote-type antidote-shrink)
      u5
      u4
    )
  )
)

(define-private (add-antidote-to-user-list (user principal) (antidote-id uint))
  (let
    (
      (current-list (default-to { antidote-ids: (list) } (map-get? user-antidote-list { user: user })))
      (updated-list (unwrap-panic (as-max-len? (append (get antidote-ids current-list) antidote-id) u50)))
    )
    (map-set user-antidote-list
      { user: user }
      { antidote-ids: updated-list }
    )
    true
  )
)

(define-private (update-effectiveness-stats (antidote-type uint) (success bool) (rating uint))
  (let
    (
      (current-stats (default-to
        { total-uses: u0, success-count: u0, average-rating: u3 }
        (map-get? antidote-effectiveness-stats { antidote-type: antidote-type })
      ))
      (new-uses (+ (get total-uses current-stats) u1))
      (new-success (if success (+ (get success-count current-stats) u1) (get success-count current-stats)))
      (new-avg (/ (+ (* (get average-rating current-stats) (get total-uses current-stats)) rating) new-uses))
    )
    (map-set antidote-effectiveness-stats
      { antidote-type: antidote-type }
      {
        total-uses: new-uses,
        success-count: new-success,
        average-rating: new-avg
      }
    )
    true
  )
)

;; public functions

(define-public (generate-antidote (classification uint) (task-id uint))
  (let
    (
      (antidote-id (+ (var-get antidote-counter) u1))
      (antidote-type (get-antidote-type classification))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (> antidote-type u0) err-invalid-classification)
    (asserts! (<= classification u3) err-invalid-classification)
    (asserts! (> classification u0) err-invalid-classification)
    
    (map-set antidotes
      { antidote-id: antidote-id }
      {
        owner: caller,
        classification: classification,
        antidote-type: antidote-type,
        strategy: (generate-strategy antidote-type),
        implementation-steps: (generate-implementation-steps antidote-type),
        estimated-effectiveness: (estimate-effectiveness antidote-type),
        actual-effectiveness: none,
        times-applied: u0,
        success-count: u0,
        created-at: current-block,
        last-used: current-block
      }
    )
    
    (map-set task-antidote-link
      { task-id: task-id }
      { antidote-id: antidote-id }
    )
    
    (add-antidote-to-user-list caller antidote-id)
    (var-set antidote-counter antidote-id)
    (var-set total-antidotes-generated (+ (var-get total-antidotes-generated) u1))
    
    (ok { antidote-id: antidote-id, antidote-type: antidote-type })
  )
)

(define-public (mark-antidote-used (antidote-id uint) (was-successful bool))
  (let
    (
      (antidote (unwrap! (map-get? antidotes { antidote-id: antidote-id }) err-antidote-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner antidote) caller) err-unauthorized)
    
    (map-set antidotes
      { antidote-id: antidote-id }
      (merge antidote {
        times-applied: (+ (get times-applied antidote) u1),
        success-count: (if was-successful (+ (get success-count antidote) u1) (get success-count antidote)),
        last-used: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (rate-antidote-effectiveness (antidote-id uint) (rating uint) (feedback (string-ascii 256)))
  (let
    (
      (antidote (unwrap! (map-get? antidotes { antidote-id: antidote-id }) err-antidote-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner antidote) caller) err-unauthorized)
    (asserts! (<= rating u5) err-invalid-classification)
    (asserts! (> rating u0) err-invalid-classification)
    
    (map-set antidotes
      { antidote-id: antidote-id }
      (merge antidote { actual-effectiveness: (some rating) })
    )
    
    (map-set antidote-feedback
      { antidote-id: antidote-id, user: caller }
      {
        rating: rating,
        feedback: feedback,
        timestamp: stacks-block-height
      }
    )
    
    (update-effectiveness-stats (get antidote-type antidote) (>= rating u4) rating)
    
    (ok true)
  )
)

(define-public (toggle-contract-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; read only functions

(define-read-only (get-antidote (antidote-id uint))
  (ok (map-get? antidotes { antidote-id: antidote-id }))
)

(define-read-only (get-antidote-by-task (task-id uint))
  (match (map-get? task-antidote-link { task-id: task-id })
    link (ok (map-get? antidotes { antidote-id: (get antidote-id link) }))
    (ok none)
  )
)

(define-read-only (get-user-antidotes (user principal))
  (ok (map-get? user-antidote-list { user: user }))
)

(define-read-only (get-effectiveness-stats (antidote-type uint))
  (ok (map-get? antidote-effectiveness-stats { antidote-type: antidote-type }))
)

(define-read-only (get-antidote-feedback-data (antidote-id uint) (user principal))
  (ok (map-get? antidote-feedback { antidote-id: antidote-id, user: user }))
)

(define-read-only (get-total-antidotes)
  (ok (var-get total-antidotes-generated))
)

(define-read-only (get-contract-status)
  (ok (var-get contract-active))
)

(define-read-only (get-antidote-type-name (antidote-type uint))
  (ok
    (if (is-eq antidote-type antidote-clarify)
      "clarify"
      (if (is-eq antidote-type antidote-shrink)
        "shrink"
        (if (is-eq antidote-type antidote-swap-cue)
          "swap-cue"
          "unknown"
        )
      )
    )
  )
)

(define-read-only (calculate-success-rate (antidote-id uint))
  (match (map-get? antidotes { antidote-id: antidote-id })
    antidote
      (ok
        (if (> (get times-applied antidote) u0)
          (/ (* (get success-count antidote) u100) (get times-applied antidote))
          u0
        )
      )
    err-antidote-not-found
  )
)

