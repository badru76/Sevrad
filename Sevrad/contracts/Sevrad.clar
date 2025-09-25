;; Sevra - Digital Garden Preservation System
;; A secure way to plant STX and fungible tokens with botanic steward system

(define-data-var head-gardener principal tx-sender)

;; Constants for validation
(define-constant MIN-GERMINATION-CYCLE u144) ;; Minimum 1 day germination period (assuming 144 blocks per day)
(define-constant MAX-GERMINATION-CYCLE u52560) ;; Maximum 1 year germination cycle
(define-constant MIN-HARVEST-SEASON u144) ;; Minimum 1 day harvest season
(define-constant DEFAULT-HARVEST-SEASON u4320) ;; Default 30 days harvest season

;; Steward Status
(define-constant STEWARD-CERTIFIED u1)
(define-constant STEWARD-APPRENTICE u2)
(define-constant STEWARD-RETIRED u0)

;; Garden structure
(define-map seed-banks
    { gardener: principal }
    {
        seeds: uint,
        bloom-height: uint,
        germination-cycle: uint,
        steward: (optional principal),
        steward-status: uint,
        harvest-season: uint,
        last-watering: uint,
        seed-variety: (string-ascii 32)
    }
)

;; Error codes
(define-constant ERR-ACCESS-FORBIDDEN (err u100))
(define-constant ERR-NO-GARDEN (err u101))
(define-constant ERR-GARDEN-EXISTS (err u102))
(define-constant ERR-STILL-GROWING (err u103))
(define-constant ERR-HARVEST-FINISHED (err u104))
(define-constant ERR-INSUFFICIENT-SEEDS (err u105))
(define-constant ERR-INVALID-GERMINATION-CYCLE (err u106))
(define-constant ERR-EXTENSION-TOO-BRIEF (err u107))
(define-constant ERR-INVALID-STEWARD (err u108))
(define-constant ERR-NO-STEWARD (err u109))
(define-constant ERR-STEWARD-NOT-CERTIFIED (err u110))

;; Read-only functions
(define-read-only (get-garden-status (gardener principal))
    (map-get? seed-banks { gardener: gardener })
)

(define-read-only (has-bloomed (gardener principal))
    (let (
        (garden (unwrap! (get-garden-status gardener) false))
        (current-height block-height)
    )
    (>= current-height (get bloom-height garden)))
)

(define-read-only (get-remaining-growth-time (gardener principal))
    (let (
        (garden (unwrap! (get-garden-status gardener) u0))
        (current-height block-height)
    )
    (if (>= current-height (get bloom-height garden))
        u0
        (- (get bloom-height garden) current-height)))
)

(define-read-only (can-perform-rescue-harvest (gardener principal) (steward principal))
    (let (
        (garden (unwrap! (get-garden-status gardener) false))
        (current-height block-height)
        (harvest-end (+ (get bloom-height garden) (get harvest-season garden)))
        (drought-period (- current-height (get last-watering garden)))
    )
    (and
        (is-eq (some steward) (get steward garden))
        (is-eq (get steward-status garden) STEWARD-CERTIFIED)
        (or 
            (>= current-height harvest-end)
            (>= drought-period (get harvest-season garden))
        )
    ))
)

;; Public functions
(define-public (plant-garden (germination-cycle uint) (steward (optional principal)) (harvest-season uint))
    (let (
        (bloom-height (+ block-height germination-cycle))
        (actual-harvest-season (if (< harvest-season MIN-HARVEST-SEASON) 
                                DEFAULT-HARVEST-SEASON 
                                harvest-season))
    )
    (asserts! (is-none (get-garden-status tx-sender)) ERR-GARDEN-EXISTS)
    (asserts! (and (>= germination-cycle MIN-GERMINATION-CYCLE) (<= germination-cycle MAX-GERMINATION-CYCLE)) ERR-INVALID-GERMINATION-CYCLE)
    
    (map-set seed-banks
        { gardener: tx-sender }
        {
            seeds: u0,
            bloom-height: bloom-height,
            germination-cycle: germination-cycle,
            steward: steward,
            steward-status: (if (is-some steward) STEWARD-CERTIFIED STEWARD-RETIRED),
            harvest-season: actual-harvest-season,
            last-watering: block-height,
            seed-variety: "STX"
        }
    )
    (ok true))
)

(define-public (extend-germination (additional-blocks uint))
    (let (
        (garden (unwrap! (get-garden-status tx-sender) ERR-NO-GARDEN))
        (current-height block-height)
        (new-bloom-height (+ (get bloom-height garden) additional-blocks))
        (new-cycle (+ (get germination-cycle garden) additional-blocks))
    )
    (asserts! (>= additional-blocks MIN-GERMINATION-CYCLE) ERR-EXTENSION-TOO-BRIEF)
    (asserts! (<= new-cycle MAX-GERMINATION-CYCLE) ERR-INVALID-GERMINATION-CYCLE)
    
    (map-set seed-banks
        { gardener: tx-sender }
        (merge garden {
            bloom-height: new-bloom-height,
            germination-cycle: new-cycle,
            last-watering: block-height
        })
    )
    (ok true))
)

(define-public (assign-steward (new-steward (optional principal)))
    (let (
        (garden (unwrap! (get-garden-status tx-sender) ERR-NO-GARDEN))
    )
    (map-set seed-banks
        { gardener: tx-sender }
        (merge garden {
            steward: new-steward,
            steward-status: (if (is-some new-steward) STEWARD-CERTIFIED STEWARD-RETIRED),
            last-watering: block-height
        })
    )
    (ok true))
)

(define-public (sow-seeds (amount uint))
    (let (
        (garden (unwrap! (get-garden-status tx-sender) ERR-NO-GARDEN))
    )
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set seed-banks
        { gardener: tx-sender }
        (merge garden {
            seeds: (+ (get seeds garden) amount),
            last-watering: block-height
        })
    )
    (ok true))
)

(define-public (harvest-seeds (amount uint))
    (let (
        (garden (unwrap! (get-garden-status tx-sender) ERR-NO-GARDEN))
        (current-height block-height)
    )
    (asserts! (>= current-height (get bloom-height garden)) ERR-STILL-GROWING)
    (asserts! (<= amount (get seeds garden)) ERR-INSUFFICIENT-SEEDS)
    
    (try! (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender)))
    (map-set seed-banks
        { gardener: tx-sender }
        (merge garden {
            seeds: (- (get seeds garden) amount),
            last-watering: block-height
        })
    )
    (ok true))
)

(define-public (rescue-harvest (gardener principal))
    (let (
        (garden (unwrap! (get-garden-status gardener) ERR-NO-GARDEN))
        (current-height block-height)
        (harvest-end (+ (get bloom-height garden) (get harvest-season garden)))
        (drought-period (- current-height (get last-watering garden)))
    )
    ;; Verify steward status and conditions
    (asserts! (is-some (get steward garden)) ERR-NO-STEWARD)
    (asserts! (is-eq (some tx-sender) (get steward garden)) ERR-ACCESS-FORBIDDEN)
    (asserts! (is-eq (get steward-status garden) STEWARD-CERTIFIED) ERR-STEWARD-NOT-CERTIFIED)
    (asserts! (or 
        (>= current-height harvest-end)
        (>= drought-period (get harvest-season garden))
    ) ERR-STILL-GROWING)
    
    ;; Transfer seeds and close garden
    (try! (as-contract (stx-transfer? (get seeds garden) (as-contract tx-sender) tx-sender)))
    (map-delete seed-banks { gardener: gardener })
    (ok true))
)

(define-public (water-garden)
    (let (
        (garden (unwrap! (get-garden-status tx-sender) ERR-NO-GARDEN))
    )
    (map-set seed-banks
        { gardener: tx-sender }
        (merge garden { last-watering: block-height })
    )
    (ok true))
)