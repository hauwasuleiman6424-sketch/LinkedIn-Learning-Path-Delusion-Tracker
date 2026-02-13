;; title: certificate-screenshot-to-skill-ratio
;; version: 1.0.0
;; summary: Tracks the relationship between course certificates and actual skill implementations
;; description: A smart contract that records course completions and validates them against
;;              real project implementations to calculate meaningful skill-to-certificate ratios

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-confidence (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-rating (err u105))
(define-constant err-cannot-review-own (err u106))

;; Data Variables
(define-data-var certificate-id-nonce uint u0)
(define-data-var project-id-nonce uint u0)
(define-data-var review-id-nonce uint u0)
(define-data-var total-certificates uint u0)
(define-data-var total-projects uint u0)

;; Data Maps

;; Certificate records
(define-map certificates
  { certificate-id: uint }
  {
    owner: principal,
    course-name: (string-ascii 100),
    course-provider: (string-ascii 50),
    completion-date: uint,
    certificate-hash: (string-ascii 64),
    confidence-level: uint,
    active: bool
  }
)

;; User certificate index
(define-map user-certificates
  { user: principal, index: uint }
  { certificate-id: uint }
)

(define-map user-certificate-count
  { user: principal }
  { count: uint }
)

;; Project implementations
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    certificate-id: uint,
    project-name: (string-ascii 100),
    project-description: (string-ascii 500),
    repository-url: (string-ascii 200),
    submission-date: uint,
    verified: bool
  }
)

;; Certificate to projects mapping
(define-map certificate-projects
  { certificate-id: uint, index: uint }
  { project-id: uint }
)

(define-map certificate-project-count
  { certificate-id: uint }
  { count: uint }
)

;; Peer reviews
(define-map reviews
  { review-id: uint }
  {
    reviewer: principal,
    project-id: uint,
    rating: uint,
    comment: (string-ascii 300),
    review-date: uint
  }
)

(define-map project-reviews
  { project-id: uint, index: uint }
  { review-id: uint }
)

(define-map project-review-count
  { project-id: uint }
  { count: uint }
)

;; Public Functions

;; Register a new certificate
(define-public (register-certificate 
    (course-name (string-ascii 100))
    (course-provider (string-ascii 50))
    (certificate-hash (string-ascii 64))
    (confidence-level uint))
  (let
    (
      (new-certificate-id (+ (var-get certificate-id-nonce) u1))
      (user-cert-count (default-to u0 (get count (map-get? user-certificate-count { user: tx-sender }))))
    )
    (asserts! (and (>= confidence-level u1) (<= confidence-level u10)) err-invalid-confidence)
    (map-set certificates
      { certificate-id: new-certificate-id }
      {
        owner: tx-sender,
        course-name: course-name,
        course-provider: course-provider,
        completion-date: stacks-block-height,
        certificate-hash: certificate-hash,
        confidence-level: confidence-level,
        active: true
      }
    )
    (map-set user-certificates
      { user: tx-sender, index: user-cert-count }
      { certificate-id: new-certificate-id }
    )
    (map-set user-certificate-count
      { user: tx-sender }
      { count: (+ user-cert-count u1) }
    )
    (var-set certificate-id-nonce new-certificate-id)
    (var-set total-certificates (+ (var-get total-certificates) u1))
    (ok new-certificate-id)
  )
)

;; Submit a project implementation
(define-public (submit-project
    (certificate-id uint)
    (project-name (string-ascii 100))
    (project-description (string-ascii 500))
    (repository-url (string-ascii 200)))
  (let
    (
      (certificate (unwrap! (map-get? certificates { certificate-id: certificate-id }) err-not-found))
      (new-project-id (+ (var-get project-id-nonce) u1))
      (cert-project-count (default-to u0 (get count (map-get? certificate-project-count { certificate-id: certificate-id }))))
    )
    (asserts! (is-eq (get owner certificate) tx-sender) err-unauthorized)
    (asserts! (get active certificate) err-not-found)
    (map-set projects
      { project-id: new-project-id }
      {
        owner: tx-sender,
        certificate-id: certificate-id,
        project-name: project-name,
        project-description: project-description,
        repository-url: repository-url,
        submission-date: stacks-block-height,
        verified: false
      }
    )
    (map-set certificate-projects
      { certificate-id: certificate-id, index: cert-project-count }
      { project-id: new-project-id }
    )
    (map-set certificate-project-count
      { certificate-id: certificate-id }
      { count: (+ cert-project-count u1) }
    )
    (var-set project-id-nonce new-project-id)
    (var-set total-projects (+ (var-get total-projects) u1))
    (ok new-project-id)
  )
)

;; Submit a peer review for a project
(define-public (submit-review
    (project-id uint)
    (rating uint)
    (comment (string-ascii 300)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (new-review-id (+ (var-get review-id-nonce) u1))
      (proj-review-count (default-to u0 (get count (map-get? project-review-count { project-id: project-id }))))
    )
    (asserts! (not (is-eq (get owner project) tx-sender)) err-cannot-review-own)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (map-set reviews
      { review-id: new-review-id }
      {
        reviewer: tx-sender,
        project-id: project-id,
        rating: rating,
        comment: comment,
        review-date: stacks-block-height
      }
    )
    (map-set project-reviews
      { project-id: project-id, index: proj-review-count }
      { review-id: new-review-id }
    )
    (map-set project-review-count
      { project-id: project-id }
      { count: (+ proj-review-count u1) }
    )
    (var-set review-id-nonce new-review-id)
    (ok new-review-id)
  )
)

;; Verify a project (owner only)
(define-public (verify-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set projects
      { project-id: project-id }
      (merge project { verified: true })
    )
    (ok true)
  )
)

;; Deactivate a certificate
(define-public (deactivate-certificate (certificate-id uint))
  (let
    (
      (certificate (unwrap! (map-get? certificates { certificate-id: certificate-id }) err-not-found))
    )
    (asserts! (is-eq (get owner certificate) tx-sender) err-unauthorized)
    (map-set certificates
      { certificate-id: certificate-id }
      (merge certificate { active: false })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get certificate details
(define-read-only (get-certificate (certificate-id uint))
  (map-get? certificates { certificate-id: certificate-id })
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get review details
(define-read-only (get-review (review-id uint))
  (map-get? reviews { review-id: review-id })
)

;; Get user's certificate count
(define-read-only (get-user-certificate-count (user principal))
  (default-to u0 (get count (map-get? user-certificate-count { user: user })))
)

;; Get certificate's project count
(define-read-only (get-certificate-project-count (certificate-id uint))
  (default-to u0 (get count (map-get? certificate-project-count { certificate-id: certificate-id })))
)

;; Get project's review count
(define-read-only (get-project-review-count (project-id uint))
  (default-to u0 (get count (map-get? project-review-count { project-id: project-id })))
)

;; Calculate skill ratio (projects per certificate)
(define-read-only (calculate-skill-ratio (certificate-id uint))
  (let
    (
      (project-count (get-certificate-project-count certificate-id))
    )
    (ok project-count)
  )
)

;; Get user certificate by index
(define-read-only (get-user-certificate-by-index (user principal) (index uint))
  (map-get? user-certificates { user: user, index: index })
)

;; Get certificate project by index
(define-read-only (get-certificate-project-by-index (certificate-id uint) (index uint))
  (map-get? certificate-projects { certificate-id: certificate-id, index: index })
)

;; Get project review by index
(define-read-only (get-project-review-by-index (project-id uint) (index uint))
  (map-get? project-reviews { project-id: project-id, index: index })
)

;; Get total statistics
(define-read-only (get-total-certificates)
  (var-get total-certificates)
)

(define-read-only (get-total-projects)
  (var-get total-projects)
)

;; Get current nonces
(define-read-only (get-certificate-nonce)
  (var-get certificate-id-nonce)
)

(define-read-only (get-project-nonce)
  (var-get project-id-nonce)
)

(define-read-only (get-review-nonce)
  (var-get review-id-nonce)
)
