;; title: autoplay-next-video-trap-counter
;; version: 1.0.0
;; summary: Monitors and tracks video watching patterns to detect autoplay traps
;; description: A smart contract that records learning sessions, tracks playback behavior,
;;              and measures content retention to promote mindful learning practices

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-speed (err u202))
(define-constant err-session-active (err u203))
(define-constant err-session-not-active (err u204))
(define-constant err-unauthorized (err u205))
(define-constant err-invalid-retention (err u206))
(define-constant err-invalid-duration (err u207))

;; Playback speed multipliers (in basis points, e.g., 100 = 1.0x, 200 = 2.0x)
(define-constant min-speed u50)   ;; 0.5x
(define-constant max-speed u300)  ;; 3.0x

;; Data Variables
(define-data-var session-id-nonce uint u0)
(define-data-var checkpoint-id-nonce uint u0)
(define-data-var total-sessions uint u0)
(define-data-var total-watch-time uint u0)

;; Data Maps

;; Learning sessions
(define-map sessions
  { session-id: uint }
  {
    user: principal,
    content-title: (string-ascii 150),
    content-provider: (string-ascii 50),
    start-time: uint,
    end-time: uint,
    duration-minutes: uint,
    playback-speed: uint,
    consecutive-count: uint,
    active: bool
  }
)

;; User session tracking
(define-map user-sessions
  { user: principal, index: uint }
  { session-id: uint }
)

(define-map user-session-count
  { user: principal }
  { count: uint }
)

;; Active session tracker (one per user)
(define-map active-sessions
  { user: principal }
  { session-id: uint }
)

;; Consecutive session counter
(define-map user-consecutive-sessions
  { user: principal }
  { count: uint }
)

;; Retention checkpoints
(define-map checkpoints
  { checkpoint-id: uint }
  {
    session-id: uint,
    user: principal,
    checkpoint-time: uint,
    retention-score: uint,
    notes: (string-ascii 200)
  }
)

;; Session checkpoints mapping
(define-map session-checkpoints
  { session-id: uint, index: uint }
  { checkpoint-id: uint }
)

(define-map session-checkpoint-count
  { session-id: uint }
  { count: uint }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-sessions: uint,
    total-watch-time: uint,
    average-speed: uint,
    max-consecutive: uint,
    total-checkpoints: uint
  }
)

;; Public Functions

;; Start a new learning session
(define-public (start-session
    (content-title (string-ascii 150))
    (content-provider (string-ascii 50))
    (playback-speed uint))
  (let
    (
      (new-session-id (+ (var-get session-id-nonce) u1))
      (user-sess-count (default-to u0 (get count (map-get? user-session-count { user: tx-sender }))))
      (consecutive (default-to u0 (get count (map-get? user-consecutive-sessions { user: tx-sender }))))
    )
    ;; Check if user already has an active session
    (asserts! (is-none (map-get? active-sessions { user: tx-sender })) err-session-active)
    ;; Validate playback speed
    (asserts! (and (>= playback-speed min-speed) (<= playback-speed max-speed)) err-invalid-speed)
    
    ;; Create new session
    (map-set sessions
      { session-id: new-session-id }
      {
        user: tx-sender,
        content-title: content-title,
        content-provider: content-provider,
        start-time: stacks-block-height,
        end-time: u0,
        duration-minutes: u0,
        playback-speed: playback-speed,
        consecutive-count: (+ consecutive u1),
        active: true
      }
    )
    
    ;; Update user session index
    (map-set user-sessions
      { user: tx-sender, index: user-sess-count }
      { session-id: new-session-id }
    )
    
    (map-set user-session-count
      { user: tx-sender }
      { count: (+ user-sess-count u1) }
    )
    
    ;; Mark session as active
    (map-set active-sessions
      { user: tx-sender }
      { session-id: new-session-id }
    )
    
    ;; Update consecutive counter
    (map-set user-consecutive-sessions
      { user: tx-sender }
      { count: (+ consecutive u1) }
    )
    
    (var-set session-id-nonce new-session-id)
    (var-set total-sessions (+ (var-get total-sessions) u1))
    (ok new-session-id)
  )
)

;; End a learning session
(define-public (end-session (duration-minutes uint))
  (let
    (
      (active-session-data (unwrap! (map-get? active-sessions { user: tx-sender }) err-session-not-active))
      (session-id (get session-id active-session-data))
      (session (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
      (user-statistics (default-to
        { total-sessions: u0, total-watch-time: u0, average-speed: u100, max-consecutive: u0, total-checkpoints: u0 }
        (map-get? user-stats { user: tx-sender })
      ))
      (consecutive (get consecutive-count session))
      (new-total-time (+ (get total-watch-time user-statistics) duration-minutes))
      (new-session-count (+ (get total-sessions user-statistics) u1))
    )
    (asserts! (> duration-minutes u0) err-invalid-duration)
    (asserts! (is-eq (get user session) tx-sender) err-unauthorized)
    
    ;; Update session with end data
    (map-set sessions
      { session-id: session-id }
      (merge session {
        end-time: stacks-block-height,
        duration-minutes: duration-minutes,
        active: false
      })
    )
    
    ;; Remove active session
    (map-delete active-sessions { user: tx-sender })
    
    ;; Update user statistics
    (map-set user-stats
      { user: tx-sender }
      {
        total-sessions: new-session-count,
        total-watch-time: new-total-time,
        average-speed: (get playback-speed session),
        max-consecutive: (if (> consecutive (get max-consecutive user-statistics))
                            consecutive
                            (get max-consecutive user-statistics)),
        total-checkpoints: (get total-checkpoints user-statistics)
      }
    )
    
    (var-set total-watch-time (+ (var-get total-watch-time) duration-minutes))
    (ok true)
  )
)

;; Reset consecutive session counter (user manually breaks the chain)
(define-public (break-consecutive-chain)
  (begin
    (map-set user-consecutive-sessions
      { user: tx-sender }
      { count: u0 }
    )
    (ok true)
  )
)

;; Record a retention checkpoint during a session
(define-public (record-checkpoint
    (retention-score uint)
    (notes (string-ascii 200)))
  (let
    (
      (active-session-data (unwrap! (map-get? active-sessions { user: tx-sender }) err-session-not-active))
      (session-id (get session-id active-session-data))
      (new-checkpoint-id (+ (var-get checkpoint-id-nonce) u1))
      (checkpoint-count (default-to u0 (get count (map-get? session-checkpoint-count { session-id: session-id }))))
      (user-statistics (default-to
        { total-sessions: u0, total-watch-time: u0, average-speed: u100, max-consecutive: u0, total-checkpoints: u0 }
        (map-get? user-stats { user: tx-sender })
      ))
    )
    ;; Validate retention score (0-100)
    (asserts! (<= retention-score u100) err-invalid-retention)
    
    ;; Create checkpoint
    (map-set checkpoints
      { checkpoint-id: new-checkpoint-id }
      {
        session-id: session-id,
        user: tx-sender,
        checkpoint-time: stacks-block-height,
        retention-score: retention-score,
        notes: notes
      }
    )
    
    ;; Update session checkpoint index
    (map-set session-checkpoints
      { session-id: session-id, index: checkpoint-count }
      { checkpoint-id: new-checkpoint-id }
    )
    
    (map-set session-checkpoint-count
      { session-id: session-id }
      { count: (+ checkpoint-count u1) }
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      (merge user-statistics { total-checkpoints: (+ (get total-checkpoints user-statistics) u1) })
    )
    
    (var-set checkpoint-id-nonce new-checkpoint-id)
    (ok new-checkpoint-id)
  )
)

;; Admin function to reset a user's consecutive count (intervention)
(define-public (admin-reset-consecutive (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set user-consecutive-sessions
      { user: user }
      { count: u0 }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get session details
(define-read-only (get-session (session-id uint))
  (map-get? sessions { session-id: session-id })
)

;; Get checkpoint details
(define-read-only (get-checkpoint (checkpoint-id uint))
  (map-get? checkpoints { checkpoint-id: checkpoint-id })
)

;; Get user's active session
(define-read-only (get-active-session (user principal))
  (map-get? active-sessions { user: user })
)

;; Get user session count
(define-read-only (get-user-session-count (user principal))
  (default-to u0 (get count (map-get? user-session-count { user: user })))
)

;; Get user consecutive count
(define-read-only (get-user-consecutive-count (user principal))
  (default-to u0 (get count (map-get? user-consecutive-sessions { user: user })))
)

;; Get session checkpoint count
(define-read-only (get-session-checkpoint-count (session-id uint))
  (default-to u0 (get count (map-get? session-checkpoint-count { session-id: session-id })))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get user session by index
(define-read-only (get-user-session-by-index (user principal) (index uint))
  (map-get? user-sessions { user: user, index: index })
)

;; Get session checkpoint by index
(define-read-only (get-session-checkpoint-by-index (session-id uint) (index uint))
  (map-get? session-checkpoints { session-id: session-id, index: index })
)

;; Calculate autoplay trap score (high consecutive sessions with high speed)
(define-read-only (calculate-trap-score (user principal))
  (let
    (
      (stats (default-to
        { total-sessions: u0, total-watch-time: u0, average-speed: u100, max-consecutive: u0, total-checkpoints: u0 }
        (map-get? user-stats { user: user })
      ))
      (consecutive (get-user-consecutive-count user))
      (avg-speed (get average-speed stats))
    )
    ;; Simple trap score: (consecutive * speed) / 100
    (ok (/ (* consecutive avg-speed) u100))
  )
)

;; Get global statistics
(define-read-only (get-total-sessions)
  (var-get total-sessions)
)

(define-read-only (get-total-watch-time)
  (var-get total-watch-time)
)

;; Get current nonces
(define-read-only (get-session-nonce)
  (var-get session-id-nonce)
)

(define-read-only (get-checkpoint-nonce)
  (var-get checkpoint-id-nonce)
)

;; Check if user is in an autoplay trap (consecutive > 5 and speed > 1.5x)
(define-read-only (is-in-autoplay-trap (user principal))
  (let
    (
      (consecutive (get-user-consecutive-count user))
      (stats (map-get? user-stats { user: user }))
    )
    (match stats
      user-data
        (ok (and (> consecutive u5) (> (get average-speed user-data) u150)))
      (ok false)
    )
  )
)
