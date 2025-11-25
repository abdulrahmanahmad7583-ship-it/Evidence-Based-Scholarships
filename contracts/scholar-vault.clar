;; title: scholar-vault
;; version: 1.0.0
;; summary: Manages locked scholarship balances and GPA/credits-based disbursements.
;; description: This contract holds scholarship balances for students and
;;   releases funds based on academic standing rules. It does not perform
;;   any cross-contract calls; an off-chain agent is expected to coordinate
;;   with an academic records oracle.

(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-NO-SUCH-SCHOLAR (err u201))
(define-constant ERR-INSUFFICIENT-LOCKED (err u202))
(define-constant ERR-NOT-ELIGIBLE (err u203))

;; GPA is stored as integer * 100 (e.g. 3.5 -> 350)
(define-constant MIN-GPA-TIMES-100 u300)
(define-constant MIN-CREDITS u12)

;; The vault administrator that configures scholarships and eligibility
(define-data-var admin principal tx-sender)

;; Scholarship configuration per student
(define-map scholar-config
  { student: principal }
  {
    total-award: uint,        ;; Total promised scholarship amount
    disbursed: uint,          ;; Total amount already disbursed
    min-gpa-times-100: uint,  ;; Minimum GPA * 100
    min-credits: uint         ;; Minimum earned credits
  }
)

;; Track liquid balances held on behalf of each student inside the vault
(define-map scholar-balances
  { student: principal }
  {
    locked: uint,
    unlocked: uint
  }
)

;; PUBLIC FUNCTIONS

(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (var-set admin new-admin))
  )
)

(define-public (configure-scholarship
    (student principal)
    (total-award uint)
    (min-gpa-times-100 uint)
    (min-credits uint)
  )
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (map-set scholar-config
      { student: student }
      {
        total-award: total-award,
        disbursed: u0,
        min-gpa-times-100: min-gpa-times-100,
        min-credits: min-credits
      }
    )
    (ok true)
  )
)

(define-public (fund-scholarship (student principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (let
      ((current (default-to { locked: u0, unlocked: u0 }
                   (map-get? scholar-balances { student: student }))))
      (map-set scholar-balances
        { student: student }
        {
          locked: (+ (get locked current) amount),
          unlocked: (get unlocked current)
        }
      )
    )
    (ok true)
  )
)

(define-public (mark-eligible-and-unlock
    (student principal)
    (current-gpa-times-100 uint)
    (current-credits uint)
    (amount-to-unlock uint)
  )
  (let ((config-opt (map-get? scholar-config { student: student })))
    (match config-opt
      config
      (if (and
            (>= current-gpa-times-100 (get min-gpa-times-100 config))
            (>= current-credits (get min-credits config))
          )
          (let
            ((bal (default-to { locked: u0, unlocked: u0 }
                        (map-get? scholar-balances { student: student }))))
            (if (>= (get locked bal) amount-to-unlock)
                (begin
                  (map-set scholar-balances
                    { student: student }
                    {
                      locked: (- (get locked bal) amount-to-unlock),
                      unlocked: (+ (get unlocked bal) amount-to-unlock)
                    }
                  )
                  (map-set scholar-config
                    { student: student }
                    {
                      total-award: (get total-award config),
                      disbursed: (+ (get disbursed config) amount-to-unlock),
                      min-gpa-times-100: (get min-gpa-times-100 config),
                      min-credits: (get min-credits config)
                    }
                  )
                  (ok true)
                )
                ERR-INSUFFICIENT-LOCKED)
          )
          ERR-NOT-ELIGIBLE)
      ERR-NO-SUCH-SCHOLAR
    )
  )
)

(define-public (withdraw-unlocked (amount uint))
  (let
    ((bal (default-to { locked: u0, unlocked: u0 }
                (map-get? scholar-balances { student: tx-sender }))))
    (asserts! (>= (get unlocked bal) amount) ERR-INSUFFICIENT-LOCKED)
    (map-set scholar-balances
      { student: tx-sender }
      {
        locked: (get locked bal),
        unlocked: (- (get unlocked bal) amount)
      }
    )
    ;; In a real deployment this function would also transfer assets to
    ;; the student. For this example we only track balances logically.
    (ok true)
  )
)

;; READ-ONLY FUNCTIONS

(define-read-only (get-admin)
  (ok (var-get admin))
)

(define-read-only (get-scholar-config (student principal))
  (match (map-get? scholar-config { student: student })
    config (ok config)
    (err ERR-NO-SUCH-SCHOLAR)
  )
)

(define-read-only (get-balance (student principal))
  (ok (default-to { locked: u0, unlocked: u0 }
        (map-get? scholar-balances { student: student })))
)

(define-read-only (is-eligible
    (student principal)
    (current-gpa-times-100 uint)
    (current-credits uint)
  )
  (let ((config-opt (map-get? scholar-config { student: student })))
    (match config-opt
      config
      (ok (and
            (>= current-gpa-times-100 (get min-gpa-times-100 config))
            (>= current-credits (get min-credits config))
          ))
      (ok false)
    )
  )
)
