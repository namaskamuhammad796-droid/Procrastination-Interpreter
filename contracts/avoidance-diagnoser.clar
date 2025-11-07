;; title: avoidance-diagnoser
;; version: 1.0.0
;; summary: Classifies task avoidance patterns into ambiguous, aversive, or overwhelming categories
;; description: This contract analyzes task characteristics and identifies the root cause of procrastination

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-task-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-exists (err u104))

;; Classification types
(define-constant classification-ambiguous u1)
(define-constant classification-aversive u2)
(define-constant classification-overwhelming u3)

;; Task status types
(define-constant status-pending u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)
(define-constant status-abandoned u4)

;; data vars
(define-data-var task-counter uint u0)
(define-data-var total-tasks-diagnosed uint u0)
(define-data-var contract-active bool true)

;; data maps
(define-map tasks
  { task-id: uint }
  {
    owner: principal,
    description: (string-ascii 256),
    difficulty: uint,
    emotional-resistance: uint,
    clarity-score: uint,
    estimated-time: uint,
    classification: uint,
    status: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map user-task-list
  { user: principal }
  { task-ids: (list 100 uint) }
)

(define-map classification-stats
  { classification-type: uint }
  { count: uint }
)

(define-map task-notes
  { task-id: uint }
  { notes: (string-ascii 512) }
)

;; private functions

(define-private (calculate-classification (difficulty uint) (emotional-resistance uint) (clarity-score uint))
  ;; Returns classification based on weighted factors
  ;; Ambiguous: low clarity (< 4)
  ;; Aversive: high emotional resistance (> 6)
  ;; Overwhelming: high difficulty (> 7) with moderate other factors
  (if (< clarity-score u4)
    classification-ambiguous
    (if (> emotional-resistance u6)
      classification-aversive
      (if (> difficulty u7)
        classification-overwhelming
        classification-ambiguous
      )
    )
  )
)

(define-private (increment-classification-count (classification uint))
  (let
    (
      (current-stats (default-to { count: u0 } (map-get? classification-stats { classification-type: classification })))
      (new-count (+ (get count current-stats) u1))
    )
    (map-set classification-stats
      { classification-type: classification }
      { count: new-count }
    )
    new-count
  )
)

(define-private (add-task-to-user-list (user principal) (task-id uint))
  (let
    (
      (current-list (default-to { task-ids: (list) } (map-get? user-task-list { user: user })))
      (updated-list (unwrap-panic (as-max-len? (append (get task-ids current-list) task-id) u100)))
    )
    (map-set user-task-list
      { user: user }
      { task-ids: updated-list }
    )
    true
  )
)

(define-private (validate-input-ranges (difficulty uint) (emotional-resistance uint) (clarity-score uint) (estimated-time uint))
  (and
    (<= difficulty u10)
    (> difficulty u0)
    (<= emotional-resistance u10)
    (> emotional-resistance u0)
    (<= clarity-score u10)
    (> clarity-score u0)
    (> estimated-time u0)
  )
)

;; public functions

(define-public (submit-task (description (string-ascii 256)) (difficulty uint) (emotional-resistance uint) (clarity-score uint) (estimated-time uint))
  (let
    (
      (task-id (+ (var-get task-counter) u1))
      (classification (calculate-classification difficulty emotional-resistance clarity-score))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (var-get contract-active) err-owner-only)
    (asserts! (validate-input-ranges difficulty emotional-resistance clarity-score estimated-time) err-invalid-input)
    
    (map-set tasks
      { task-id: task-id }
      {
        owner: caller,
        description: description,
        difficulty: difficulty,
        emotional-resistance: emotional-resistance,
        clarity-score: clarity-score,
        estimated-time: estimated-time,
        classification: classification,
        status: status-pending,
        created-at: current-block,
        updated-at: current-block
      }
    )
    
    (add-task-to-user-list caller task-id)
    (increment-classification-count classification)
    (var-set task-counter task-id)
    (var-set total-tasks-diagnosed (+ (var-get total-tasks-diagnosed) u1))
    
    (ok { task-id: task-id, classification: classification })
  )
)

(define-public (update-task-status (task-id uint) (new-status uint))
  (let
    (
      (task (unwrap! (map-get? tasks { task-id: task-id }) err-task-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner task) caller) err-unauthorized)
    (asserts! (<= new-status u4) err-invalid-input)
    (asserts! (> new-status u0) err-invalid-input)
    
    (map-set tasks
      { task-id: task-id }
      (merge task { status: new-status, updated-at: stacks-block-height })
    )
    
    (ok true)
  )
)

(define-public (add-task-notes (task-id uint) (notes (string-ascii 512)))
  (let
    (
      (task (unwrap! (map-get? tasks { task-id: task-id }) err-task-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner task) caller) err-unauthorized)
    
    (map-set task-notes
      { task-id: task-id }
      { notes: notes }
    )
    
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

(define-read-only (get-task (task-id uint))
  (ok (map-get? tasks { task-id: task-id }))
)

(define-read-only (get-task-classification (task-id uint))
  (match (map-get? tasks { task-id: task-id })
    task (ok (get classification task))
    err-task-not-found
  )
)

(define-read-only (get-user-tasks (user principal))
  (ok (map-get? user-task-list { user: user }))
)

(define-read-only (get-task-notes-by-id (task-id uint))
  (ok (map-get? task-notes { task-id: task-id }))
)

(define-read-only (get-classification-stats (classification-type uint))
  (ok (map-get? classification-stats { classification-type: classification-type }))
)

(define-read-only (get-total-tasks)
  (ok (var-get total-tasks-diagnosed))
)

(define-read-only (get-contract-status)
  (ok (var-get contract-active))
)

(define-read-only (get-classification-name (classification-type uint))
  (ok
    (if (is-eq classification-type classification-ambiguous)
      "ambiguous"
      (if (is-eq classification-type classification-aversive)
        "aversive"
        (if (is-eq classification-type classification-overwhelming)
          "overwhelming"
          "unknown"
        )
      )
    )
  )
)

