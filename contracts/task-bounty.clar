;; =========================================================
;; Task Bounty System - Clean Version (ASCII only)
;; Author: Cleaned and corrected for Clarity LSP
;; Description: Allows creation, claiming, approval, and cancellation of bounty tasks.
;; =========================================================

(define-data-var task-counter uint u0)

(define-map tasks
  { id: uint }
  {
    creator: principal,
    worker: (optional principal),
    bounty: uint,
    active: bool,
    approved: bool
  }
)

;; Error Codes
;; u100: invalid bounty
;; u101: task not active
;; u102: task already claimed
;; u103: unauthorized (not creator)
;; u104: no worker to approve
;; u105: already approved
;; u106: already claimed (cannot cancel)
;; u107: task not active (cannot cancel)
;; u404: task not found

;; ---------------------------------------------------------
;; Create a new task with bounty (STX)
;; ---------------------------------------------------------
(define-public (create-task (bounty uint))
  (begin
    (asserts! (> bounty u0) (err u100))
    (let ((new-id (+ (var-get task-counter) u1)))
      (try! (stx-transfer? bounty tx-sender (as-contract tx-sender)))

      (map-set tasks {id: new-id}
        {
          creator: tx-sender,
          worker: none,
          bounty: bounty,
          active: true,
          approved: false
        })

      (var-set task-counter new-id)
      (ok new-id)
    )
  )
)

;; ---------------------------------------------------------
;; Claim a task (unclaimed only)
;; ---------------------------------------------------------
(define-public (claim-task (task-id uint))
  (match (map-get? tasks {id: task-id})
    task-data
      (begin
        (asserts! (is-eq (get active task-data) true) (err u101))
        (asserts! (is-none (get worker task-data)) (err u102))

        (map-set tasks {id: task-id}
          {
            creator: (get creator task-data),
            worker: (some tx-sender),
            bounty: (get bounty task-data),
            active: (get active task-data),
            approved: (get approved task-data)
          })
        (ok task-id)
      )
    (err u404)
  )
)

;; ---------------------------------------------------------
;; Approve a task and pay the bounty to the worker
;; ---------------------------------------------------------
(define-public (approve-task (task-id uint))
  (match (map-get? tasks {id: task-id})
    task-data
      (begin
        (asserts! (is-eq (get creator task-data) tx-sender) (err u103))
        (asserts! (is-some (get worker task-data)) (err u104))
        (asserts! (is-eq (get approved task-data) false) (err u105))

        (let (
              (recipient (unwrap-panic (get worker task-data)))
              (amount (get bounty task-data))
             )
          (try! (as-contract (stx-transfer? amount tx-sender recipient)))

          (map-set tasks {id: task-id}
            {
              creator: (get creator task-data),
              worker: (some recipient),
              bounty: amount,
              active: false,
              approved: true
            })
          (ok task-id)
        )
      )
    (err u404)
  )
)

;; ---------------------------------------------------------
;; Cancel a task and refund the bounty to creator
;; ---------------------------------------------------------
(define-public (cancel-task (task-id uint))
  (match (map-get? tasks {id: task-id})
    task-data
      (begin
        (asserts! (is-eq (get creator task-data) tx-sender) (err u103))
        (asserts! (is-none (get worker task-data)) (err u106))
        (asserts! (is-eq (get active task-data) true) (err u107))

        (let (
              (amount (get bounty task-data))
              (creator-pr (get creator task-data))
             )
          (try! (as-contract (stx-transfer? amount tx-sender creator-pr)))

          (map-set tasks {id: task-id}
            {
              creator: creator-pr,
              worker: none,
              bounty: amount,
              active: false,
              approved: (get approved task-data)
            })
          (ok task-id)
        )
      )
    (err u404)
  )
)

;; ---------------------------------------------------------
;; Read-only functions
;; ---------------------------------------------------------
(define-read-only (get-task (task-id uint))
  (map-get? tasks {id: task-id})
)

(define-read-only (get-task-counter)
  (var-get task-counter)
)
