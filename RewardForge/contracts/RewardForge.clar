;; RewardForge - A Bitcoin-native incentive and loyalty engine on Stacks
;; This contract manages participant profiles, campaign tracking, and prize distribution

(define-constant REWARDS-MANAGER tx-sender)
(define-constant ERR-ACCESS-DENIED (err u401))
(define-constant ERR-INSUFFICIENT-ENGAGEMENT (err u402))
(define-constant ERR-INVALID-CAMPAIGN (err u403))
(define-constant ERR-PRIZE-CLAIMED (err u404))
(define-constant ERR-CAMPAIGN-INACTIVE (err u405))

;; Data structures
(define-map participants
  { participant: principal }
  {
    loyalty-tier: uint,
    engagement-score: uint,
    prizes-won: uint,
    campaigns-completed: uint,
    last-activity: uint
  }
)

(define-map campaigns
  { campaign-id: uint }
  {
    description: (string-ascii 50),
    prize-amount: uint,
    engagement-requirement: uint,
    is-active: bool
  }
)

(define-map participant-campaign-history
  { participant: principal, campaign-id: uint }
  {
    completion-status: uint,
    prize-awarded: bool,
    claim-block: uint
  }
)

(define-data-var campaign-registry uint u0)
(define-data-var total-prizes-distributed uint u0)

;; Initialize a new participant
(define-public (join-program)
  (let ((participant-found (map-get? participants { participant: tx-sender })))
    (if (is-some participant-found)
      (err u406) ;; Participant already joined
      (ok (map-set participants
        { participant: tx-sender }
        {
          loyalty-tier: u1,
          engagement-score: u0,
          prizes-won: u0,
          campaigns-completed: u0,
          last-activity: u0
        }
      ))
    )
  )
)

;; Create a new campaign (manager only)
(define-public (create-campaign (description (string-ascii 50)) (prize-amount uint) (engagement-requirement uint))
  (if (is-eq tx-sender REWARDS-MANAGER)
    (let ((new-campaign-id (var-get campaign-registry)))
      (map-set campaigns
        { campaign-id: new-campaign-id }
        {
          description: description,
          prize-amount: prize-amount,
          engagement-requirement: engagement-requirement,
          is-active: true
        }
      )
      (var-set campaign-registry (+ new-campaign-id u1))
      (ok new-campaign-id)
    )
    ERR-ACCESS-DENIED
  )
)

;; Start working toward campaign
(define-public (enter-campaign (campaign-id uint))
  (let ((campaign-details (map-get? campaigns { campaign-id: campaign-id })))
    (if (is-none campaign-details)
      ERR-INVALID-CAMPAIGN
      (if (not (get is-active (unwrap! campaign-details ERR-INVALID-CAMPAIGN)))
        ERR-CAMPAIGN-INACTIVE
        (ok (map-set participant-campaign-history
          { participant: tx-sender, campaign-id: campaign-id }
          {
            completion-status: u0,
            prize-awarded: false,
            claim-block: u0
          }
        ))
      )
    )
  )
)

;; Complete campaign and earn prize
(define-public (complete-campaign (campaign-id uint) (participation-score uint))
  (let (
    (campaign-details (map-get? campaigns { campaign-id: campaign-id }))
    (participant-profile (map-get? participants { participant: tx-sender }))
    (campaign-history (map-get? participant-campaign-history { participant: tx-sender, campaign-id: campaign-id }))
  )
    (if (is-none campaign-details)
      ERR-INVALID-CAMPAIGN
      (if (is-none participant-profile)
        (err u407) ;; Participant not joined
        (if (is-none campaign-history)
          (err u408) ;; Campaign not entered
          (if (get prize-awarded (unwrap! campaign-history ERR-CAMPAIGN-INACTIVE))
            ERR-PRIZE-CLAIMED
            (let (
              (prize (get prize-amount (unwrap! campaign-details ERR-INVALID-CAMPAIGN)))
              (current-participant (unwrap! participant-profile (err u407)))
              (new-engagement (+ (get engagement-score current-participant) u35))
              (new-prizes (+ (get prizes-won current-participant) prize))
              (new-tier (/ new-engagement u100))
            )
              (map-set participant-campaign-history
                { participant: tx-sender, campaign-id: campaign-id }
                {
                  completion-status: u100,
                  prize-awarded: true,
                  claim-block: u1
                }
              )
              (map-set participants
                { participant: tx-sender }
                {
                  loyalty-tier: (if (> new-tier (get loyalty-tier current-participant)) new-tier (get loyalty-tier current-participant)),
                  engagement-score: new-engagement,
                  prizes-won: new-prizes,
                  campaigns-completed: (+ (get campaigns-completed current-participant) u1),
                  last-activity: u0
                }
              )
              (var-set total-prizes-distributed (+ (var-get total-prizes-distributed) prize))
              (ok { prize: prize, new-tier: new-tier })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated prizes
(define-public (redeem-prizes)
  (let ((participant-profile (map-get? participants { participant: tx-sender })))
    (if (is-none participant-profile)
      (err u407)
      (let ((redeemable-prizes (get prizes-won (unwrap! participant-profile (err u407)))))
        (if (> redeemable-prizes u0)
          (ok {
            redeemed-prizes: redeemable-prizes,
            remaining-prizes: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-participant-profile (participant principal))
  (map-get? participants { participant: participant })
)

(define-read-only (get-campaign-details (campaign-id uint))
  (map-get? campaigns { campaign-id: campaign-id })
)

(define-read-only (get-participant-campaign-history (participant principal) (campaign-id uint))
  (map-get? participant-campaign-history { participant: participant, campaign-id: campaign-id })
)

(define-read-only (get-total-prizes-distributed)
  (var-get total-prizes-distributed)
)