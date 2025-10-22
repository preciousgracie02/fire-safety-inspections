;; title: fire-inspector
;; version: 1.0.0
;; summary: Fire safety inspection system for code compliance and certification
;; description: Manages building inspections, code compliance tracking, violation management, and certificate issuance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-has-violations (err u105))
(define-constant err-not-compliant (err u106))

;; Compliance status constants
(define-constant compliance-pending u1)
(define-constant compliance-passed u2)
(define-constant compliance-failed u3)
(define-constant compliance-expired u4)

;; Violation severity constants
(define-constant severity-minor u1)
(define-constant severity-major u2)
(define-constant severity-critical u3)

;; Data Variables
(define-data-var building-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var violation-counter uint u0)

;; Data Maps
(define-map buildings
    { building-id: (string-ascii 50) }
    {
        owner: principal,
        address: (string-utf8 200),
        building-type: (string-ascii 50),
        registered-at: uint,
        last-inspection: (optional uint),
        compliance-status: uint
    }
)

(define-map inspections
    { inspection-id: (string-ascii 50) }
    {
        building-id: (string-ascii 50),
        inspector: principal,
        scheduled-date: uint,
        conducted-date: (optional uint),
        result: (optional uint),
        notes: (string-utf8 500)
    }
)

(define-map violations
    { violation-id: (string-ascii 50) }
    {
        inspection-id: (string-ascii 50),
        building-id: (string-ascii 50),
        description: (string-utf8 500),
        severity: uint,
        recorded-at: uint,
        resolved: bool,
        resolved-at: (optional uint)
    }
)

(define-map authorized-inspectors
    { inspector: principal }
    { authorized: bool, added-at: uint }
)

(define-map certificates
    { building-id: (string-ascii 50) }
    {
        issued-at: uint,
        expires-at: uint,
        certificate-number: (string-ascii 50),
        issued-by: principal,
        valid: bool
    }
)

(define-map inspection-history
    { building-id: (string-ascii 50), index: uint }
    { inspection-id: (string-ascii 50) }
)

(define-map inspection-counts
    { building-id: (string-ascii 50) }
    { count: uint }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-inspector (inspector principal))
    (default-to false (get authorized (map-get? authorized-inspectors { inspector: inspector })))
)

(define-private (get-inspection-count (building-id (string-ascii 50)))
    (default-to u0 (get count (map-get? inspection-counts { building-id: building-id })))
)

(define-private (increment-inspection-count (building-id (string-ascii 50)))
    (let ((current-count (get-inspection-count building-id)))
        (map-set inspection-counts
            { building-id: building-id }
            { count: (+ current-count u1) }
        )
        current-count
    )
)

;; Public Functions
(define-public (register-building
    (building-id (string-ascii 50))
    (owner principal)
    (address (string-utf8 200))
    (building-type (string-ascii 50)))
    (begin
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (is-none (map-get? buildings { building-id: building-id })) err-already-exists)
        (map-set buildings
            { building-id: building-id }
            {
                owner: owner,
                address: address,
                building-type: building-type,
                registered-at: block-height,
                last-inspection: none,
                compliance-status: compliance-pending
            }
        )
        (map-set inspection-counts { building-id: building-id } { count: u0 })
        (var-set building-counter (+ (var-get building-counter) u1))
        (ok true)
    )
)

(define-public (schedule-inspection
    (inspection-id (string-ascii 50))
    (building-id (string-ascii 50))
    (scheduled-date uint)
    (notes (string-utf8 500)))
    (begin
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? buildings { building-id: building-id })) err-not-found)
        (asserts! (is-none (map-get? inspections { inspection-id: inspection-id })) err-already-exists)
        (map-set inspections
            { inspection-id: inspection-id }
            {
                building-id: building-id,
                inspector: tx-sender,
                scheduled-date: scheduled-date,
                conducted-date: none,
                result: none,
                notes: notes
            }
        )
        (let ((index (increment-inspection-count building-id)))
            (map-set inspection-history
                { building-id: building-id, index: index }
                { inspection-id: inspection-id }
            )
        )
        (var-set inspection-counter (+ (var-get inspection-counter) u1))
        (ok true)
    )
)

(define-public (conduct-inspection
    (inspection-id (string-ascii 50))
    (result uint))
    (let (
        (inspection (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
        (building-id (get building-id inspection))
        (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
    )
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (<= result compliance-expired) err-invalid-status)
        (map-set inspections
            { inspection-id: inspection-id }
            (merge inspection {
                conducted-date: (some block-height),
                result: (some result)
            })
        )
        (map-set buildings
            { building-id: building-id }
            (merge building {
                last-inspection: (some block-height),
                compliance-status: result
            })
        )
        (ok true)
    )
)

(define-public (record-violation
    (violation-id (string-ascii 50))
    (inspection-id (string-ascii 50))
    (building-id (string-ascii 50))
    (description (string-utf8 500))
    (severity uint))
    (begin
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? inspections { inspection-id: inspection-id })) err-not-found)
        (asserts! (is-some (map-get? buildings { building-id: building-id })) err-not-found)
        (asserts! (<= severity severity-critical) err-invalid-status)
        (map-set violations
            { violation-id: violation-id }
            {
                inspection-id: inspection-id,
                building-id: building-id,
                description: description,
                severity: severity,
                recorded-at: block-height,
                resolved: false,
                resolved-at: none
            }
        )
        (var-set violation-counter (+ (var-get violation-counter) u1))
        (ok true)
    )
)

(define-public (resolve-violation (violation-id (string-ascii 50)))
    (let ((violation (unwrap! (map-get? violations { violation-id: violation-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (map-set violations
            { violation-id: violation-id }
            (merge violation {
                resolved: true,
                resolved-at: (some block-height)
            })
        )
        (ok true)
    )
)

(define-public (issue-certificate
    (building-id (string-ascii 50))
    (certificate-number (string-ascii 50))
    (validity-days uint))
    (let ((building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get compliance-status building) compliance-passed) err-not-compliant)
        (map-set certificates
            { building-id: building-id }
            {
                issued-at: block-height,
                expires-at: (+ block-height validity-days),
                certificate-number: certificate-number,
                issued-by: tx-sender,
                valid: true
            }
        )
        (ok true)
    )
)

(define-public (revoke-certificate (building-id (string-ascii 50)))
    (let ((certificate (unwrap! (map-get? certificates { building-id: building-id }) err-not-found)))
        (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
        (map-set certificates
            { building-id: building-id }
            (merge certificate { valid: false })
        )
        (ok true)
    )
)

(define-public (authorize-inspector (inspector principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-inspectors
            { inspector: inspector }
            { authorized: true, added-at: block-height }
        )
        (ok true)
    )
)

(define-public (revoke-inspector (inspector principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-inspectors
            { inspector: inspector }
            { authorized: false, added-at: block-height }
        )
        (ok true)
    )
)

;; Read-Only Functions
(define-read-only (get-building-info (building-id (string-ascii 50)))
    (ok (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
)

(define-read-only (get-inspection-details (inspection-id (string-ascii 50)))
    (ok (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
)

(define-read-only (get-compliance-status (building-id (string-ascii 50)))
    (ok (get compliance-status (unwrap! (map-get? buildings { building-id: building-id }) err-not-found)))
)

(define-read-only (get-violation-info (violation-id (string-ascii 50)))
    (ok (unwrap! (map-get? violations { violation-id: violation-id }) err-not-found))
)

(define-read-only (get-certificate-status (building-id (string-ascii 50)))
    (ok (unwrap! (map-get? certificates { building-id: building-id }) err-not-found))
)

(define-read-only (is-inspector-authorized (inspector principal))
    (ok (is-authorized-inspector inspector))
)

(define-read-only (get-total-buildings)
    (ok (var-get building-counter))
)

(define-read-only (get-total-inspections)
    (ok (var-get inspection-counter))
)

(define-read-only (get-total-violations)
    (ok (var-get violation-counter))
)

(define-read-only (get-building-inspection-history
    (building-id (string-ascii 50))
    (index uint))
    (ok (unwrap! (map-get? inspection-history { building-id: building-id, index: index }) err-not-found))
)

