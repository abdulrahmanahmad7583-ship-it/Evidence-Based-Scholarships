;; title: edu-records-oracle
;; version: 1.0.0
;; summary: On-chain storage of verified academic records for scholarship decisions.
;; description: This contract records GPA, completed credits, and attendance status
;;   for student principals. It is intentionally self-contained with no
;;   cross-contract calls.

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NO-RECORD (err u101))

;; The oracle administrator who is allowed to write and update records.
(define-data-var admin principal tx-sender)

;; Each student principal can have a single academic record.
(define-map academic-records
  { student: principal }
  {
    gpa: uint,               ;; GPA multiplied by 100 (e.g. 3.75 -> 375)
    earned-credits: uint,    ;; Total completed and verified credits
    good-attendance: bool    ;; True if attendance threshold is met
  }
)

;; PUBLIC FUNCTIONS

(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (var-set admin new-admin))
  )
)

(define-public (upsert-record
    (student principal)
    (gpa-times-100 uint)
    (earned-credits uint)
    (good-attendance bool)
  )
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (map-set academic-records
      { student: student }
      {
        gpa: gpa-times-100,
        earned-credits: earned-credits,
        good-attendance: good-attendance
      }
    )
    (ok true)
  )
)

(define-public (delete-record (student principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (map-delete academic-records { student: student })
    (ok true)
  )
)

;; READ-ONLY FUNCTIONS

(define-read-only (get-record (student principal))
  (match (map-get? academic-records { student: student })
    record (ok record)
    (err ERR-NO-RECORD)
  )
)

(define-read-only (get-gpa (student principal))
  (match (map-get? academic-records { student: student })
    record (ok (get gpa record))
    (err ERR-NO-RECORD)
  )
)

(define-read-only (get-earned-credits (student principal))
  (match (map-get? academic-records { student: student })
    record (ok (get earned-credits record))
    (err ERR-NO-RECORD)
  )
)

(define-read-only (has-good-attendance (student principal))
  (match (map-get? academic-records { student: student })
    record (ok (get good-attendance record))
    (err ERR-NO-RECORD)
  )
)

(define-read-only (get-admin)
  (ok (var-get admin))
)

;; PRIVATE HELPERS

(define-read-only (is-admin (who principal))
  (is-eq who (var-get admin))
)
