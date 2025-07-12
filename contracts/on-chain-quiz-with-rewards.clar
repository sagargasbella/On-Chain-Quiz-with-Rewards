(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-answered (err u102))
(define-constant err-invalid-answer (err u103))
(define-constant err-quiz-not-active (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-quiz-expired (err u106))

(define-fungible-token quiz-token)

(define-data-var next-quiz-id uint u1)
(define-data-var reward-pool uint u0)

(define-map quizzes
  { quiz-id: uint }
  {
    question: (string-ascii 200),
    option-a: (string-ascii 100),
    option-b: (string-ascii 100),
    option-c: (string-ascii 100),
    option-d: (string-ascii 100),
    correct-answer: uint,
    reward-amount: uint,
    is-active: bool,
    creator: principal,
    expiry-block: uint,
    bonus-window: uint,
    early-bonus-multiplier: uint
  }
)

(define-map user-answers
  { user: principal, quiz-id: uint }
  {
    answer: uint,
    is-correct: bool,
    stacks-block-height: uint
  }
)

(define-map user-scores
  { user: principal }
  {
    total-correct: uint,
    total-answered: uint,
    total-earned: uint
  }
)

(define-read-only (get-quiz (quiz-id uint))
  (map-get? quizzes { quiz-id: quiz-id })
)

(define-read-only (get-user-answer (user principal) (quiz-id uint))
  (map-get? user-answers { user: user, quiz-id: quiz-id })
)

(define-read-only (get-user-score (user principal))
  (default-to
    { total-correct: u0, total-answered: u0, total-earned: u0 }
    (map-get? user-scores { user: user })
  )
)

(define-read-only (get-next-quiz-id)
  (var-get next-quiz-id)
)

(define-read-only (get-reward-pool)
  (var-get reward-pool)
)

(define-read-only (get-token-balance (user principal))
  (ft-get-balance quiz-token user)
)

(define-read-only (calculate-accuracy (user principal))
  (let
    (
      (score (get-user-score user))
      (correct (get total-correct score))
      (total (get total-answered score))
    )
    (if (is-eq total u0)
      u0
      (* (/ correct total) u100)
    )
  )
)

(define-read-only (is-quiz-expired (quiz-id uint))
  (match (get-quiz quiz-id)
    quiz (> stacks-block-height (get expiry-block quiz))
    false
  )
)

(define-read-only (calculate-time-bonus (quiz-id uint))
  (match (get-quiz quiz-id)
    quiz
      (let
        (
          (creation-block (- (get expiry-block quiz) (get bonus-window quiz)))
          (current-block stacks-block-height)
          (bonus-window (get bonus-window quiz))
          (multiplier (get early-bonus-multiplier quiz))
        )
        (if (> current-block creation-block)
          (if (<= (- current-block creation-block) bonus-window)
            (+ u100 (* multiplier (- bonus-window (- current-block creation-block))))
            u100
          )
          (+ u100 (* multiplier bonus-window))
        )
      )
    u100
  )
)

(define-public (create-quiz
  (question (string-ascii 200))
  (option-a (string-ascii 100))
  (option-b (string-ascii 100))
  (option-c (string-ascii 100))
  (option-d (string-ascii 100))
  (correct-answer uint)
  (reward-amount uint)
)
  (create-timed-quiz question option-a option-b option-c option-d correct-answer reward-amount u0 u0 u0)
)

(define-public (create-timed-quiz
  (question (string-ascii 200))
  (option-a (string-ascii 100))
  (option-b (string-ascii 100))
  (option-c (string-ascii 100))
  (option-d (string-ascii 100))
  (correct-answer uint)
  (reward-amount uint)
  (duration-blocks uint)
  (bonus-window uint)
  (early-bonus-multiplier uint)
)
  (let
    (
      (quiz-id (var-get next-quiz-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= correct-answer u1) (<= correct-answer u4)) err-invalid-answer)
    (asserts! (> reward-amount u0) err-invalid-answer)
    
    (map-set quizzes
      { quiz-id: quiz-id }
      {
        question: question,
        option-a: option-a,
        option-b: option-b,
        option-c: option-c,
        option-d: option-d,
        correct-answer: correct-answer,
        reward-amount: reward-amount,
        is-active: true,
        creator: tx-sender,
        expiry-block: (if (> duration-blocks u0) (+ stacks-block-height duration-blocks) u999999999),
        bonus-window: bonus-window,
        early-bonus-multiplier: early-bonus-multiplier
      }
    )
    
    (var-set next-quiz-id (+ quiz-id u1))
    (ok quiz-id)
  )
)

(define-public (answer-quiz (quiz-id uint) (answer uint))
  (let
    (
      (quiz (unwrap! (get-quiz quiz-id) err-not-found))
      (existing-answer (get-user-answer tx-sender quiz-id))
      (correct-answer (get correct-answer quiz))
      (is-correct (is-eq answer correct-answer))
      (reward-amount (get reward-amount quiz))
      (current-score (get-user-score tx-sender))
    )
    (asserts! (get is-active quiz) err-quiz-not-active)
    (asserts! (is-none existing-answer) err-already-answered)
    (asserts! (and (>= answer u1) (<= answer u4)) err-invalid-answer)
    (asserts! (not (is-quiz-expired quiz-id)) err-quiz-expired)
    
    (map-set user-answers
      { user: tx-sender, quiz-id: quiz-id }
      {
        answer: answer,
        is-correct: is-correct,
        stacks-block-height: stacks-block-height
      }
    )
    
    (map-set user-scores
      { user: tx-sender }
      {
        total-correct: (if is-correct (+ (get total-correct current-score) u1) (get total-correct current-score)),
        total-answered: (+ (get total-answered current-score) u1),
        total-earned: (if is-correct (+ (get total-earned current-score) (/ (* reward-amount (calculate-time-bonus quiz-id)) u100)) (get total-earned current-score))
      }
    )
    
    (if is-correct
      (let
        (
          (time-bonus (calculate-time-bonus quiz-id))
          (final-reward (/ (* reward-amount time-bonus) u100))
        )
        (try! (ft-mint? quiz-token final-reward tx-sender))
        (ok { correct: true, earned: final-reward, time-bonus: time-bonus })
      )
      (ok { correct: false, earned: u0, time-bonus: u100 })
    )
  )
)

(define-public (deactivate-quiz (quiz-id uint))
  (let
    (
      (quiz (unwrap! (get-quiz quiz-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set quizzes
      { quiz-id: quiz-id }
      (merge quiz { is-active: false })
    )
    
    (ok true)
  )
)

(define-public (fund-reward-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set reward-pool (+ (var-get reward-pool) amount))
    (ok true)
  )
)

(define-public (transfer-tokens (amount uint) (recipient principal))
  (ft-transfer? quiz-token amount tx-sender recipient)
)

(define-read-only (get-leaderboard-data (users (list 10 principal)))
  (map get-user-score users)
)

(define-read-only (get-quiz-stats (quiz-id uint))
  (let
    (
      (quiz (unwrap! (get-quiz quiz-id) err-not-found))
    )
    (ok {
      question: (get question quiz),
      is-active: (get is-active quiz),
      reward-amount: (get reward-amount quiz),
      expiry-block: (get expiry-block quiz),
      is-expired: (is-quiz-expired quiz-id),
      current-time-bonus: (calculate-time-bonus quiz-id)
    })
  )
)

(define-public (batch-create-quizzes (quiz-data (list 5 {
  question: (string-ascii 200),
  option-a: (string-ascii 100),
  option-b: (string-ascii 100),
  option-c: (string-ascii 100),
  option-d: (string-ascii 100),
  correct-answer: uint,
  reward-amount: uint
})))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map create-single-quiz quiz-data))
  )
)

(define-public (batch-create-timed-quizzes (quiz-data (list 5 {
  question: (string-ascii 200),
  option-a: (string-ascii 100),
  option-b: (string-ascii 100),
  option-c: (string-ascii 100),
  option-d: (string-ascii 100),
  correct-answer: uint,
  reward-amount: uint,
  duration-blocks: uint,
  bonus-window: uint,
  early-bonus-multiplier: uint
})))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map create-single-timed-quiz quiz-data))
  )
)

(define-private (create-single-quiz (quiz {
  question: (string-ascii 200),
  option-a: (string-ascii 100),
  option-b: (string-ascii 100),
  option-c: (string-ascii 100),
  option-d: (string-ascii 100),
  correct-answer: uint,
  reward-amount: uint
}))
  (let
    (
      (quiz-id (var-get next-quiz-id))
    )
    (map-set quizzes
      { quiz-id: quiz-id }
      {
        question: (get question quiz),
        option-a: (get option-a quiz),
        option-b: (get option-b quiz),
        option-c: (get option-c quiz),
        option-d: (get option-d quiz),
        correct-answer: (get correct-answer quiz),
        reward-amount: (get reward-amount quiz),
        is-active: true,
        creator: tx-sender,
        expiry-block: u999999999,
        bonus-window: u0,
        early-bonus-multiplier: u0
      }
    )
    (var-set next-quiz-id (+ quiz-id u1))
    quiz-id
  )
)

(define-private (create-single-timed-quiz (quiz {
  question: (string-ascii 200),
  option-a: (string-ascii 100),
  option-b: (string-ascii 100),
  option-c: (string-ascii 100),
  option-d: (string-ascii 100),
  correct-answer: uint,
  reward-amount: uint,
  duration-blocks: uint,
  bonus-window: uint,
  early-bonus-multiplier: uint
}))
  (let
    (
      (quiz-id (var-get next-quiz-id))
    )
    (map-set quizzes
      { quiz-id: quiz-id }
      {
        question: (get question quiz),
        option-a: (get option-a quiz),
        option-b: (get option-b quiz),
        option-c: (get option-c quiz),
        option-d: (get option-d quiz),
        correct-answer: (get correct-answer quiz),
        reward-amount: (get reward-amount quiz),
        is-active: true,
        creator: tx-sender,
        expiry-block: (if (> (get duration-blocks quiz) u0) (+ stacks-block-height (get duration-blocks quiz)) u999999999),
        bonus-window: (get bonus-window quiz),
        early-bonus-multiplier: (get early-bonus-multiplier quiz)
      }
    )
    (var-set next-quiz-id (+ quiz-id u1))
    quiz-id
  )
)

(define-read-only (get-user-quiz-history (user principal) (quiz-ids (list 20 uint)))
  (map get-user-answer-for-quiz (map add-user-to-quiz-id quiz-ids))
)

(define-private (add-user-to-quiz-id (quiz-id uint))
  { user: tx-sender, quiz-id: quiz-id }
)

(define-private (get-user-answer-for-quiz (data { user: principal, quiz-id: uint }))
  (get-user-answer (get user data) (get quiz-id data))
)