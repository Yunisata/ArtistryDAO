;; ArtistryDAO
;; A decentralized creative project funding platform with milestone-based releases and patron consensus

;; Constants (optimized for creative funding)
(define-constant GALLERY_CURATOR tx-sender)
(define-constant MIN_PATRON_CONTRIBUTION u25000) ;; 0.025 STX minimum contribution
(define-constant CRITIQUE_PERIOD u1440) ;; ~15 days in blocks
(define-constant PATRON_CONSENSUS u750) ;; 75.0% represented as 750/1000
(define-constant MAX_PROJECT_BUDGET u1200000000) ;; 12,000 STX maximum
(define-constant MIN_CONCEPT_LENGTH u15)
(define-constant MIN_VISION_LENGTH u40)

;; Error codes (creative platform specific)
(define-constant ERR_CURATOR_ONLY (err u700))
(define-constant ERR_INVALID_PROJECT (err u701))
(define-constant ERR_DUPLICATE_PATRONAGE (err u702))
(define-constant ERR_INSUFFICIENT_CONTRIBUTION (err u703))
(define-constant ERR_CRITIQUE_PERIOD_ENDED (err u704))
(define-constant ERR_INVALID_MILESTONE (err u705))
(define-constant ERR_PROJECT_NOT_SPONSORED (err u706))
(define-constant ERR_INVALID_BUDGET_RANGE (err u707))
(define-constant ERR_INVALID_MILESTONE_COUNT (err u708))
(define-constant ERR_INVALID_CONCEPT (err u709))
(define-constant ERR_INVALID_VISION (err u710))

;; Data Maps and Variables
(define-map CreativeProjects
    { project-id: uint }
    {
        artist: principal,
        concept-title: (string-ascii 100),
        artistic-vision: (string-ascii 500),
        total-sponsorship: uint,
        milestone-count: uint,
        current-milestone: uint,
        submission-block-height: uint,
        critique-deadline: uint,
        status: (string-ascii 20),
        total-appreciation: uint,
        total-criticism: uint,
        total-patron-weight: uint
    }
)

(define-map ArtisticMilestones
    { project-id: uint, milestone-id: uint }
    {
        milestone-budget: uint,
        creative-roadmap: (string-ascii 200),
        status: (string-ascii 20),
        artwork-showcase: (optional (string-ascii 200))
    }
)

(define-map PatronSupport
    { project-id: uint, patron: principal }
    {
        contribution-amount: uint,
        appreciates-art: bool,
        pledged-amount: uint
    }
)

(define-map PatronPledges
    { patron: principal }
    { total-pledged: uint }
)

(define-data-var project-counter uint u0)

;; Helper function to get current burn block height
(define-private (current-block-height)
    burn-block-height
)

;; Private functions
(define-private (is-curator)
    (is-eq tx-sender GALLERY_CURATOR)
)

(define-private (calculate-patron-weight (contribution-amount uint))
    ;; Direct-proportional patron weight (can be enhanced with reputation later)
    contribution-amount
)

(define-private (is-valid-project-id (project-id uint))
    (and (> project-id u0) (<= project-id (var-get project-counter)))
)

(define-private (is-valid-milestone-id (milestone-id uint) (milestone-count uint))
    (< milestone-id milestone-count)
)

(define-private (is-valid-budget-range (amount uint))
    (and (> amount u0) (<= amount MAX_PROJECT_BUDGET))
)

(define-private (validate-concept-title (concept (string-ascii 100)))
    (>= (len concept) MIN_CONCEPT_LENGTH)
)

(define-private (validate-artistic-vision (vision (string-ascii 500)))
    (>= (len vision) MIN_VISION_LENGTH)
)

(define-private (validate-appreciation (appreciates bool))
    (if appreciates true false)
)

(define-private (update-support-tallies (appreciates bool) (weight uint) (project-data (tuple (total-appreciation uint) (total-criticism uint) (total-patron-weight uint))))
    (let (
        (valid-appreciation (validate-appreciation appreciates))
        (current-appreciation (get total-appreciation project-data))
        (current-criticism (get total-criticism project-data))
        (current-weight (get total-patron-weight project-data))
    )
        {
            total-appreciation: (if valid-appreciation (+ current-appreciation weight) current-appreciation),
            total-criticism: (if valid-appreciation current-criticism (+ current-criticism weight)),
            total-patron-weight: (+ current-weight weight)
        }
    )
)

(define-private (merge-project-data (project {
        artist: principal,
        concept-title: (string-ascii 100),
        artistic-vision: (string-ascii 500),
        total-sponsorship: uint,
        milestone-count: uint,
        current-milestone: uint,
        submission-block-height: uint,
        critique-deadline: uint,
        status: (string-ascii 20),
        total-appreciation: uint,
        total-criticism: uint,
        total-patron-weight: uint
    })
    (support-updates {
        total-appreciation: uint,
        total-criticism: uint,
        total-patron-weight: uint
    }))
    (merge project
        {
            total-appreciation: (get total-appreciation support-updates),
            total-criticism: (get total-criticism support-updates),
            total-patron-weight: (get total-patron-weight support-updates)
        }
    )
)

;; Public entrypoints

(define-public (submit-creative-project (concept-title (string-ascii 100))
                                        (artistic-vision (string-ascii 500))
                                        (total-sponsorship uint)
                                        (milestone-count uint))
    (begin
        (asserts! (validate-concept-title concept-title) ERR_INVALID_CONCEPT)
        (asserts! (validate-artistic-vision artistic-vision) ERR_INVALID_VISION)
        (asserts! (is-valid-budget-range total-sponsorship) ERR_INVALID_BUDGET_RANGE)
        (asserts! (and (> milestone-count u0) (<= milestone-count u8)) ERR_INVALID_MILESTONE_COUNT)

        (let (
              (new-project-id (+ (var-get project-counter) u1))
              (current-height (current-block-height))
        )
            (map-set CreativeProjects
                { project-id: new-project-id }
                {
                    artist: tx-sender,
                    concept-title: concept-title,
                    artistic-vision: artistic-vision,
                    total-sponsorship: total-sponsorship,
                    milestone-count: milestone-count,
                    current-milestone: u0,
                    submission-block-height: current-height,
                    critique-deadline: (+ current-height CRITIQUE_PERIOD),
                    status: "CRITIQUE_OPEN",
                    total-appreciation: u0,
                    total-criticism: u0,
                    total-patron-weight: u0
                }
            )
            (var-set project-counter new-project-id)
            (ok new-project-id)
        )
    )
)

(define-public (design-artistic-milestone (project-id uint)
                                          (milestone-id uint)
                                          (milestone-budget uint)
                                          (creative-roadmap (string-ascii 200)))
    (begin
        (asserts! (>= (len creative-roadmap) MIN_VISION_LENGTH) ERR_INVALID_VISION)
        (let ((project (unwrap! (map-get? CreativeProjects {project-id: project-id}) ERR_INVALID_PROJECT)))
            (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
            (asserts! (is-valid-budget-range milestone-budget) ERR_INVALID_BUDGET_RANGE)
            (asserts! (is-valid-milestone-id milestone-id (get milestone-count project)) ERR_INVALID_MILESTONE)
            (asserts! (is-eq (get artist project) tx-sender) ERR_CURATOR_ONLY)

            (map-set ArtisticMilestones
                { project-id: project-id, milestone-id: milestone-id }
                {
                    milestone-budget: milestone-budget,
                    creative-roadmap: creative-roadmap,
                    status: "CONCEPTUALIZING",
                    artwork-showcase: none
                }
            )
            (ok true)
        )
    )
)

(define-public (express-patron-support (project-id uint) (appreciate-art bool) (contribution-amount uint))
    (let (
        (project (unwrap! (map-get? CreativeProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (current-height (current-block-height))
        (patron-weight (calculate-patron-weight contribution-amount))
        (validated-appreciation (validate-appreciation appreciate-art))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (>= contribution-amount MIN_PATRON_CONTRIBUTION) ERR_INSUFFICIENT_CONTRIBUTION)
        (asserts! (<= current-height (get critique-deadline project)) ERR_CRITIQUE_PERIOD_ENDED)
        (asserts! (is-none (map-get? PatronSupport {project-id: project-id, patron: tx-sender})) ERR_DUPLICATE_PATRONAGE)

        (try! (stx-transfer? contribution-amount tx-sender (as-contract tx-sender)))

        (map-set PatronSupport
            {project-id: project-id, patron: tx-sender}
            {
                contribution-amount: contribution-amount,
                appreciates-art: validated-appreciation,
                pledged-amount: contribution-amount
            }
        )

        (let (
            (updated-tallies (update-support-tallies
                validated-appreciation
                patron-weight
                {
                    total-appreciation: (get total-appreciation project),
                    total-criticism: (get total-criticism project),
                    total-patron-weight: (get total-patron-weight project)
                }
            ))
        )
            (map-set CreativeProjects
                {project-id: project-id}
                (merge-project-data project updated-tallies)
            )
            (ok true)
        )
    )
)

(define-public (showcase-milestone-artwork (project-id uint) (milestone-id uint) (artwork-showcase (string-ascii 200)))
    (let (
        (project (unwrap! (map-get? CreativeProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (milestone (unwrap! (map-get? ArtisticMilestones {project-id: project-id, milestone-id: milestone-id}) ERR_INVALID_MILESTONE))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (is-valid-milestone-id milestone-id (get milestone-count project)) ERR_INVALID_MILESTONE)
        (asserts! (is-eq (get artist project) tx-sender) ERR_CURATOR_ONLY)
        (asserts! (is-eq milestone-id (get current-milestone project)) ERR_INVALID_MILESTONE)

        (map-set ArtisticMilestones
            {project-id: project-id, milestone-id: milestone-id}
            (merge milestone
                {
                    status: "GALLERY_REVIEW",
                    artwork-showcase: (some artwork-showcase)
                }
            )
        )
        (ok true)
    )
)

(define-public (release-milestone-sponsorship (project-id uint) (milestone-id uint))
    (let (
        (project (unwrap! (map-get? CreativeProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (milestone (unwrap! (map-get? ArtisticMilestones {project-id: project-id, milestone-id: milestone-id}) ERR_INVALID_MILESTONE))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (is-valid-milestone-id milestone-id (get milestone-count project)) ERR_INVALID_MILESTONE)
        (asserts! (is-curator) ERR_CURATOR_ONLY)

        (try! (as-contract (stx-transfer? (get milestone-budget milestone) tx-sender (get artist project))))

        (map-set ArtisticMilestones
            {project-id: project-id, milestone-id: milestone-id}
            (merge milestone {status: "SPONSORED"})
        )

        (map-set CreativeProjects
            {project-id: project-id}
            (merge project
                {
                    current-milestone: (+ milestone-id u1),
                    status: (if (>= (+ milestone-id u1) (get milestone-count project))
                        "MASTERPIECE"
                        "IN_CREATION"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only view functions
(define-read-only (get-creative-project (project-id uint))
    (map-get? CreativeProjects {project-id: project-id})
)

(define-read-only (get-artistic-milestone (project-id uint) (milestone-id uint))
    (map-get? ArtisticMilestones {project-id: project-id, milestone-id: milestone-id})
)

(define-read-only (get-patron-support (project-id uint) (patron principal))
    (map-get? PatronSupport {project-id: project-id, patron: patron})
)

(define-read-only (get-sponsorship-decision (project-id uint))
    (let ((project (unwrap! (map-get? CreativeProjects {project-id: project-id}) ERR_INVALID_PROJECT))
          (current-height (current-block-height)))
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (if (>= current-height (get critique-deadline project))
            (let (
                (total-weight (get total-patron-weight project))
                (appreciation (get total-appreciation project))
            )
                (if (and
                    (> total-weight u0)
                    (>= (* appreciation u1000) (* total-weight PATRON_CONSENSUS))
                )
                    (ok "SPONSORED")
                    (ok "DECLINED")
                )
            )
            (ok "CRITIQUE_OPEN")
        )
    )
)

(define-read-only (get-total-projects)
    (var-get project-counter)
)

(define-read-only (get-patron-pledges (patron principal))
    (default-to { total-pledged: u0 } (map-get? PatronPledges { patron: patron }))
)