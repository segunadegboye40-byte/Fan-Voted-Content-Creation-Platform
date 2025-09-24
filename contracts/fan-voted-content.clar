(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_PROPOSAL_EXPIRED (err u102))
(define-constant ERR_PROPOSAL_NOT_ACTIVE (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_INSUFFICIENT_STAKE (err u105))
(define-constant ERR_PROPOSAL_ALREADY_EXECUTED (err u106))
(define-constant ERR_VOTING_PERIOD_NOT_ENDED (err u107))
(define-constant ERR_INSUFFICIENT_VOTES (err u108))
(define-constant ERR_CONTENT_ALREADY_MINTED (err u109))
(define-constant ERR_INVALID_PARAMETERS (err u110))

(define-constant MINIMUM_STAKE u1000000)
(define-constant VOTING_PERIOD u1008)
(define-constant MINIMUM_VOTES_FOR_EXECUTION u5)

(define-data-var proposal-counter uint u0)
(define-data-var platform-treasury uint u0)

(define-map proposals
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    content-type: (string-ascii 20),
    funding-amount: uint,
    stake-amount: uint,
    created-at: uint,
    voting-end: uint,
    total-votes: uint,
    executed: bool,
    minted: bool
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote-weight: uint, timestamp: uint }
)

(define-map user-stakes
  { user: principal, proposal-id: uint }
  uint
)

(define-map proposal-votes
  uint
  uint
)

(define-map content-tokens
  uint
  {
    proposal-id: uint,
    token-uri: (string-ascii 256),
    creator: principal,
    minted-at: uint
  }
)

(define-data-var next-token-id uint u1)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-user-stake (user principal) (proposal-id uint))
  (default-to u0 (map-get? user-stakes { user: user, proposal-id: proposal-id }))
)

(define-read-only (get-proposal-votes (proposal-id uint))
  (default-to u0 (map-get? proposal-votes proposal-id))
)

(define-read-only (get-content-token (token-id uint))
  (map-get? content-tokens token-id)
)

(define-read-only (get-platform-treasury)
  (var-get platform-treasury)
)

(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (and 
                (not (get executed proposal))
                (< (stacks-block-height) (get voting-end proposal))
              )
    false
  )
)

(define-read-only (can-execute-proposal (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (and 
                (not (get executed proposal))
                (>= (stacks-block-height) (get voting-end proposal))
                (>= (get total-votes proposal) MINIMUM_VOTES_FOR_EXECUTION)
              )
    false
  )
)

(define-public (create-proposal 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (content-type (string-ascii 20))
    (funding-amount uint)
  )
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (current-height (stacks-block-height))
      (voting-end (+ current-height VOTING_PERIOD))
    )
    (asserts! (>= funding-amount MINIMUM_STAKE) ERR_INSUFFICIENT_STAKE)
    (asserts! (> (len title) u0) ERR_INVALID_PARAMETERS)
    (asserts! (> (len description) u0) ERR_INVALID_PARAMETERS)
    (asserts! (> (len content-type) u0) ERR_INVALID_PARAMETERS)
    
    (try! (stx-transfer? MINIMUM_STAKE tx-sender (as-contract tx-sender)))
    
    (map-set proposals proposal-id {
      creator: tx-sender,
      title: title,
      description: description,
      content-type: content-type,
      funding-amount: funding-amount,
      stake-amount: MINIMUM_STAKE,
      created-at: current-height,
      voting-end: voting-end,
      total-votes: u0,
      executed: false,
      minted: false
    })
    
    (map-set user-stakes { user: tx-sender, proposal-id: proposal-id } MINIMUM_STAKE)
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-weight uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (current-height (stacks-block-height))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    (asserts! (is-none existing-vote) ERR_ALREADY_VOTED)
    (asserts! (< current-height (get voting-end proposal)) ERR_PROPOSAL_EXPIRED)
    (asserts! (not (get executed proposal)) ERR_PROPOSAL_ALREADY_EXECUTED)
    (asserts! (> vote-weight u0) ERR_INVALID_PARAMETERS)
    
    (try! (stx-transfer? vote-weight tx-sender (as-contract tx-sender)))
    
    (map-set votes 
      { proposal-id: proposal-id, voter: tx-sender }
      { vote-weight: vote-weight, timestamp: current-height }
    )
    
    (let
      (
        (current-votes (get-proposal-votes proposal-id))
        (new-vote-total (+ current-votes vote-weight))
        (updated-proposal (merge proposal { total-votes: new-vote-total }))
      )
      (map-set proposals proposal-id updated-proposal)
      (map-set proposal-votes proposal-id new-vote-total)
      (ok true)
    )
  )
)

(define-public (stake-on-proposal (proposal-id uint) (stake-amount uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (current-stake (get-user-stake tx-sender proposal-id))
    )
    (asserts! (is-proposal-active proposal-id) ERR_PROPOSAL_NOT_ACTIVE)
    (asserts! (> stake-amount u0) ERR_INVALID_PARAMETERS)
    
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
    
    (let
      (
        (new-stake (+ current-stake stake-amount))
      )
      (map-set user-stakes { user: tx-sender, proposal-id: proposal-id } new-stake)
      (ok new-stake)
    )
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (current-height (stacks-block-height))
    )
    (asserts! (not (get executed proposal)) ERR_PROPOSAL_ALREADY_EXECUTED)
    (asserts! (>= current-height (get voting-end proposal)) ERR_VOTING_PERIOD_NOT_ENDED)
    (asserts! (>= (get total-votes proposal) MINIMUM_VOTES_FOR_EXECUTION) ERR_INSUFFICIENT_VOTES)
    
    (let
      (
        (funding-amount (get funding-amount proposal))
        (creator (get creator proposal))
        (updated-proposal (merge proposal { executed: true }))
      )
      (map-set proposals proposal-id updated-proposal)
      
      (try! (as-contract (stx-transfer? funding-amount tx-sender creator)))
      
      (var-set platform-treasury (+ (var-get platform-treasury) funding-amount))
      (ok true)
    )
  )
)

(define-public (mint-content-token (proposal-id uint) (token-uri (string-ascii 256)))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (current-height (stacks-block-height))
      (token-id (var-get next-token-id))
    )
    (asserts! (is-eq tx-sender (get creator proposal)) ERR_NOT_AUTHORIZED)
    (asserts! (get executed proposal) ERR_PROPOSAL_NOT_ACTIVE)
    (asserts! (not (get minted proposal)) ERR_CONTENT_ALREADY_MINTED)
    (asserts! (> (len token-uri) u0) ERR_INVALID_PARAMETERS)
    
    (map-set content-tokens token-id {
      proposal-id: proposal-id,
      token-uri: token-uri,
      creator: tx-sender,
      minted-at: current-height
    })
    
    (let
      (
        (updated-proposal (merge proposal { minted: true }))
      )
      (map-set proposals proposal-id updated-proposal)
      (var-set next-token-id (+ token-id u1))
      (ok token-id)
    )
  )
)

(define-public (withdraw-stake (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (user-stake (get-user-stake tx-sender proposal-id))
      (current-height (stacks-block-height))
    )
    (asserts! (> user-stake u0) ERR_INSUFFICIENT_STAKE)
    (asserts! (or 
                (>= current-height (get voting-end proposal))
                (get executed proposal)
              ) ERR_VOTING_PERIOD_NOT_ENDED)
    
    (map-delete user-stakes { user: tx-sender, proposal-id: proposal-id })
    (try! (as-contract (stx-transfer? user-stake tx-sender tx-sender)))
    (ok user-stake)
  )
)

(define-read-only (get-proposal-status (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal 
      (if (get executed proposal)
        "executed"
        (if (< (stacks-block-height) (get voting-end proposal))
          "active"
          (if (>= (get total-votes proposal) MINIMUM_VOTES_FOR_EXECUTION)
            "ready-for-execution"
            "failed"
          )
        )
      )
    "not-found"
  )
)

(define-read-only (get-all-proposal-data (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal 
      (some {
        proposal: proposal,
        votes: (get-proposal-votes proposal-id),
        status: (get-proposal-status proposal-id),
        can-execute: (can-execute-proposal proposal-id),
        is-active: (is-proposal-active proposal-id)
      })
    none
  )
)

(define-public (emergency-withdraw)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (let
      (
        (contract-balance (stx-get-balance (as-contract tx-sender)))
      )
      (try! (as-contract (stx-transfer? contract-balance tx-sender CONTRACT_OWNER)))
      (ok contract-balance)
    )
  )
)

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (get-user-voting-power (user principal) (proposal-id uint))
  (let
    (
      (user-stake (get-user-stake user proposal-id))
      (vote-data (map-get? votes { proposal-id: proposal-id, voter: user }))
    )
    (match vote-data
      vote (+ user-stake (get vote-weight vote))
      user-stake
    )
  )
)