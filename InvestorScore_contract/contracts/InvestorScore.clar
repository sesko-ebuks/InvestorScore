;; title: InvestorScore
;; version: 1.0.0
;; summary: Investor reputation oracle for measuring portfolio performance, deal quality, and fund management
;; description: A comprehensive scoring system that tracks investor reputation through portfolio returns,
;;              deal sourcing quality, and fund management history with compound scoring and benchmarking.

;; ========================================
;; Constants
;; ========================================

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVESTOR-NOT-FOUND (err u101))
(define-constant ERR-INVESTOR-EXISTS (err u102))
(define-constant ERR-INVALID-SCORE (err u103))
(define-constant ERR-INVALID-WEIGHT (err u104))
(define-constant ERR-ORACLE-NOT-FOUND (err u105))
(define-constant ERR-ORACLE-EXISTS (err u106))
(define-constant ERR-BENCHMARK-NOT-FOUND (err u107))
(define-constant ERR-INVALID-PERFORMANCE (err u108))
(define-constant ERR-DEAL-NOT-FOUND (err u109))

;; Score bounds (0-10000 represents 0.00-100.00)
(define-constant MIN-SCORE u0)
(define-constant MAX-SCORE u10000)

;; Weight bounds (total should sum to 10000 for 100%)
(define-constant DEFAULT-PORTFOLIO-WEIGHT u4000)  ;; 40%
(define-constant DEFAULT-DEAL-WEIGHT u3500)       ;; 35%
(define-constant DEFAULT-MANAGEMENT-WEIGHT u2500) ;; 25%

;; ========================================
;; Data Variables
;; ========================================

;; Scoring weights (can be adjusted by admin)
(define-data-var portfolio-weight uint DEFAULT-PORTFOLIO-WEIGHT)
(define-data-var deal-weight uint DEFAULT-DEAL-WEIGHT)
(define-data-var management-weight uint DEFAULT-MANAGEMENT-WEIGHT)

;; Global benchmark (market average score)
(define-data-var global-benchmark uint u5000) ;; 50.00 as default

;; Total registered investors count
(define-data-var total-investors uint u0)

;; Total deals recorded
(define-data-var total-deals uint u0)

;; ========================================
;; Data Maps
;; ========================================

;; Authorized oracles that can submit scores
(define-map authorized-oracles principal bool)

;; Investor profile data
(define-map investor-profiles
    principal
    {
        registered-at: uint,
        total-investments: uint,
        total-exits: uint,
        is-active: bool
    }
)

;; Portfolio performance scores
(define-map portfolio-scores
    principal
    {
        returns-score: uint,        ;; Historical returns performance
        diversification-score: uint, ;; Portfolio diversification quality
        risk-adjusted-score: uint,  ;; Risk-adjusted returns (Sharpe-like)
        last-updated: uint
    }
)

;; Deal sourcing quality scores
(define-map deal-scores
    principal
    {
        sourcing-quality: uint,     ;; Quality of deal sourcing
        due-diligence-score: uint,  ;; Thoroughness of due diligence
        success-rate: uint,         ;; Percentage of successful deals
        deal-count: uint,
        last-updated: uint
    }
)

;; Fund management history scores
(define-map management-scores
    principal
    {
        fund-performance: uint,     ;; Historical fund performance
        investor-relations: uint,   ;; Quality of investor communications
        compliance-score: uint,     ;; Regulatory compliance track record
        years-experience: uint,
        last-updated: uint
    }
)

;; Compound scores (calculated from components)
(define-map compound-scores
    principal
    {
        total-score: uint,
        percentile-rank: uint,      ;; Rank among all investors (0-10000)
        tier: (string-ascii 10),    ;; "platinum", "gold", "silver", "bronze"
        last-calculated: uint
    }
)

;; Individual deal records
(define-map deals
    uint  ;; deal-id
    {
        investor: principal,
        investment-amount: uint,
        outcome-score: uint,        ;; How well the deal performed
        deal-type: (string-ascii 20),
        recorded-at: uint
    }
)

;; Investor deal history (list of deal IDs)
(define-map investor-deals
    principal
    (list 100 uint)
)

;; Category benchmarks
(define-map category-benchmarks
    (string-ascii 20)
    {
        average-score: uint,
        top-quartile: uint,
        updated-at: uint
    }
)

;; ========================================
;; Authorization Functions
;; ========================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT-OWNER)
)

;; Check if caller is authorized oracle
(define-private (is-authorized-oracle)
    (default-to false (map-get? authorized-oracles tx-sender))
)

;; Check if caller can submit scores (owner or oracle)
(define-private (can-submit-scores)
    (or (is-contract-owner) (is-authorized-oracle))
)

;; ========================================
;; Admin Functions
;; ========================================

;; Add authorized oracle
(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? authorized-oracles oracle)) ERR-ORACLE-EXISTS)
        (ok (map-set authorized-oracles oracle true))
    )
)

;; Remove authorized oracle
(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? authorized-oracles oracle)) ERR-ORACLE-NOT-FOUND)
        (ok (map-delete authorized-oracles oracle))
    )
)

;; Update scoring weights
(define-public (update-weights (new-portfolio-weight uint) (new-deal-weight uint) (new-management-weight uint))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        ;; Weights must sum to 10000 (100%)
        (asserts! (is-eq (+ new-portfolio-weight (+ new-deal-weight new-management-weight)) u10000) ERR-INVALID-WEIGHT)
        (var-set portfolio-weight new-portfolio-weight)
        (var-set deal-weight new-deal-weight)
        (var-set management-weight new-management-weight)
        (ok true)
    )
)

;; Update global benchmark
(define-public (update-global-benchmark (new-benchmark uint))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= new-benchmark MIN-SCORE) (<= new-benchmark MAX-SCORE)) ERR-INVALID-SCORE)
        (var-set global-benchmark new-benchmark)
        (ok true)
    )
)

;; Update category benchmark
(define-public (update-category-benchmark (category (string-ascii 20)) (avg-score uint) (top-quartile uint))
    (begin
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= avg-score MIN-SCORE) (<= avg-score MAX-SCORE)) ERR-INVALID-SCORE)
        (asserts! (and (>= top-quartile MIN-SCORE) (<= top-quartile MAX-SCORE)) ERR-INVALID-SCORE)
        (ok (map-set category-benchmarks category {
            average-score: avg-score,
            top-quartile: top-quartile,
            updated-at: stacks-block-height
        }))
    )
)

;; ========================================
;; Investor Registration Functions
;; ========================================

;; Register a new investor
(define-public (register-investor (investor principal))
    (begin
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? investor-profiles investor)) ERR-INVESTOR-EXISTS)

        ;; Create investor profile
        (map-set investor-profiles investor {
            registered-at: stacks-block-height,
            total-investments: u0,
            total-exits: u0,
            is-active: true
        })

        ;; Initialize empty scores
        (map-set portfolio-scores investor {
            returns-score: u5000,
            diversification-score: u5000,
            risk-adjusted-score: u5000,
            last-updated: stacks-block-height
        })

        (map-set deal-scores investor {
            sourcing-quality: u5000,
            due-diligence-score: u5000,
            success-rate: u5000,
            deal-count: u0,
            last-updated: stacks-block-height
        })

        (map-set management-scores investor {
            fund-performance: u5000,
            investor-relations: u5000,
            compliance-score: u5000,
            years-experience: u0,
            last-updated: stacks-block-height
        })

        (map-set compound-scores investor {
            total-score: u5000,
            percentile-rank: u5000,
            tier: "silver",
            last-calculated: stacks-block-height
        })

        ;; Initialize empty deal list
        (map-set investor-deals investor (list))

        ;; Increment total investors
        (var-set total-investors (+ (var-get total-investors) u1))

        (ok true)
    )
)

;; Deactivate an investor
(define-public (deactivate-investor (investor principal))
    (let ((profile (unwrap! (map-get? investor-profiles investor) ERR-INVESTOR-NOT-FOUND)))
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (ok (map-set investor-profiles investor (merge profile { is-active: false })))
    )
)

;; Reactivate an investor
(define-public (reactivate-investor (investor principal))
    (let ((profile (unwrap! (map-get? investor-profiles investor) ERR-INVESTOR-NOT-FOUND)))
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (ok (map-set investor-profiles investor (merge profile { is-active: true })))
    )
)

;; ========================================
;; Score Submission Functions
;; ========================================

;; Helper to validate score range
(define-private (is-valid-score (score uint))
    (and (>= score MIN-SCORE) (<= score MAX-SCORE))
)

;; Submit portfolio performance scores
(define-public (submit-portfolio-score
    (investor principal)
    (returns-score uint)
    (diversification-score uint)
    (risk-adjusted-score uint))
    (begin
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? investor-profiles investor)) ERR-INVESTOR-NOT-FOUND)
        (asserts! (is-valid-score returns-score) ERR-INVALID-SCORE)
        (asserts! (is-valid-score diversification-score) ERR-INVALID-SCORE)
        (asserts! (is-valid-score risk-adjusted-score) ERR-INVALID-SCORE)

        (ok (map-set portfolio-scores investor {
            returns-score: returns-score,
            diversification-score: diversification-score,
            risk-adjusted-score: risk-adjusted-score,
            last-updated: stacks-block-height
        }))
    )
)

;; Submit deal sourcing scores
(define-public (submit-deal-score
    (investor principal)
    (sourcing-quality uint)
    (due-diligence-score uint)
    (success-rate uint))
    (let ((current-deal-data (unwrap! (map-get? deal-scores investor) ERR-INVESTOR-NOT-FOUND)))
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-score sourcing-quality) ERR-INVALID-SCORE)
        (asserts! (is-valid-score due-diligence-score) ERR-INVALID-SCORE)
        (asserts! (is-valid-score success-rate) ERR-INVALID-SCORE)

        (ok (map-set deal-scores investor {
            sourcing-quality: sourcing-quality,
            due-diligence-score: due-diligence-score,
            success-rate: success-rate,
            deal-count: (get deal-count current-deal-data),
            last-updated: stacks-block-height
        }))
    )
)

;; Submit management history scores
(define-public (submit-management-score
    (investor principal)
    (fund-performance uint)
    (investor-relations uint)
    (compliance-score uint)
    (years-experience uint))
    (begin
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? investor-profiles investor)) ERR-INVESTOR-NOT-FOUND)
        (asserts! (is-valid-score fund-performance) ERR-INVALID-SCORE)
        (asserts! (is-valid-score investor-relations) ERR-INVALID-SCORE)
        (asserts! (is-valid-score compliance-score) ERR-INVALID-SCORE)

        (ok (map-set management-scores investor {
            fund-performance: fund-performance,
            investor-relations: investor-relations,
            compliance-score: compliance-score,
            years-experience: years-experience,
            last-updated: stacks-block-height
        }))
    )
)

;; ========================================
;; Deal Recording Functions
;; ========================================

;; Record a new deal for an investor
(define-public (record-deal
    (investor principal)
    (investment-amount uint)
    (outcome-score uint)
    (deal-type (string-ascii 20)))
    (let (
        (deal-id (+ (var-get total-deals) u1))
        (current-deals (default-to (list) (map-get? investor-deals investor)))
        (profile (unwrap! (map-get? investor-profiles investor) ERR-INVESTOR-NOT-FOUND))
        (deal-data (unwrap! (map-get? deal-scores investor) ERR-INVESTOR-NOT-FOUND))
    )
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-score outcome-score) ERR-INVALID-SCORE)

        ;; Record the deal
        (map-set deals deal-id {
            investor: investor,
            investment-amount: investment-amount,
            outcome-score: outcome-score,
            deal-type: deal-type,
            recorded-at: stacks-block-height
        })

        ;; Update investor's deal list (append new deal)
        (map-set investor-deals investor
            (unwrap! (as-max-len? (append current-deals deal-id) u100) ERR-INVALID-PERFORMANCE))

        ;; Update profile investment count
        (map-set investor-profiles investor
            (merge profile { total-investments: (+ (get total-investments profile) u1) }))

        ;; Update deal count in deal scores
        (map-set deal-scores investor
            (merge deal-data { deal-count: (+ (get deal-count deal-data) u1) }))

        ;; Increment total deals
        (var-set total-deals deal-id)

        (ok deal-id)
    )
)

;; Record an exit for an investor
(define-public (record-exit (investor principal))
    (let ((profile (unwrap! (map-get? investor-profiles investor) ERR-INVESTOR-NOT-FOUND)))
        (asserts! (can-submit-scores) ERR-NOT-AUTHORIZED)
        (ok (map-set investor-profiles investor
            (merge profile { total-exits: (+ (get total-exits profile) u1) })))
    )
)

;; ========================================
;; Compound Score Calculation
;; ========================================

;; Calculate weighted average for portfolio component
(define-private (calculate-portfolio-component (investor principal))
    (match (map-get? portfolio-scores investor)
        scores (/ (+ (get returns-score scores)
                    (+ (get diversification-score scores)
                       (get risk-adjusted-score scores))) u3)
        u5000) ;; Default if not found
)

;; Calculate weighted average for deal component
(define-private (calculate-deal-component (investor principal))
    (match (map-get? deal-scores investor)
        scores (/ (+ (get sourcing-quality scores)
                    (+ (get due-diligence-score scores)
                       (get success-rate scores))) u3)
        u5000)
)

;; Calculate weighted average for management component
(define-private (calculate-management-component (investor principal))
    (match (map-get? management-scores investor)
        scores (/ (+ (get fund-performance scores)
                    (+ (get investor-relations scores)
                       (get compliance-score scores))) u3)
        u5000)
)

;; Determine tier based on score
(define-private (determine-tier (score uint))
    (if (>= score u8500)
        "platinum"
        (if (>= score u7000)
            "gold"
            (if (>= score u5000)
                "silver"
                "bronze")))
)

;; Calculate and update compound score for an investor
(define-public (calculate-compound-score (investor principal))
    (let (
        (portfolio-component (calculate-portfolio-component investor))
        (deal-component (calculate-deal-component investor))
        (management-component (calculate-management-component investor))
        (pw (var-get portfolio-weight))
        (dw (var-get deal-weight))
        (mw (var-get management-weight))
        ;; Weighted calculation: (component * weight) / 10000
        (weighted-portfolio (/ (* portfolio-component pw) u10000))
        (weighted-deal (/ (* deal-component dw) u10000))
        (weighted-management (/ (* management-component mw) u10000))
        (total (+ weighted-portfolio (+ weighted-deal weighted-management)))
        (tier (determine-tier total))
    )
        (asserts! (is-some (map-get? investor-profiles investor)) ERR-INVESTOR-NOT-FOUND)

        ;; Note: Percentile rank would need off-chain calculation for accuracy
        ;; Here we use a simplified comparison to global benchmark
        (let ((percentile (if (> total (var-get global-benchmark))
                             (+ u5000 (/ (* (- total (var-get global-benchmark)) u5000)
                                        (- MAX-SCORE (var-get global-benchmark))))
                             (/ (* total u5000) (var-get global-benchmark)))))
            (ok (map-set compound-scores investor {
                total-score: total,
                percentile-rank: percentile,
                tier: tier,
                last-calculated: stacks-block-height
            }))
        )
    )
)

;; ========================================
;; Read-Only Functions
;; ========================================

;; Get investor profile
(define-read-only (get-investor-profile (investor principal))
    (map-get? investor-profiles investor)
)

;; Get portfolio scores
(define-read-only (get-portfolio-scores (investor principal))
    (map-get? portfolio-scores investor)
)

;; Get deal scores
(define-read-only (get-deal-scores (investor principal))
    (map-get? deal-scores investor)
)

;; Get management scores
(define-read-only (get-management-scores (investor principal))
    (map-get? management-scores investor)
)

;; Get compound score
(define-read-only (get-compound-score (investor principal))
    (map-get? compound-scores investor)
)

;; Get investor's deal list
(define-read-only (get-investor-deals (investor principal))
    (map-get? investor-deals investor)
)

;; Get specific deal details
(define-read-only (get-deal (deal-id uint))
    (map-get? deals deal-id)
)

;; Get current scoring weights
(define-read-only (get-scoring-weights)
    {
        portfolio-weight: (var-get portfolio-weight),
        deal-weight: (var-get deal-weight),
        management-weight: (var-get management-weight)
    }
)

;; Get global benchmark
(define-read-only (get-global-benchmark)
    (var-get global-benchmark)
)

;; Get category benchmark
(define-read-only (get-category-benchmark (category (string-ascii 20)))
    (map-get? category-benchmarks category)
)

;; Get total registered investors
(define-read-only (get-total-investors)
    (var-get total-investors)
)

;; Get total deals recorded
(define-read-only (get-total-deals)
    (var-get total-deals)
)

;; Check if address is authorized oracle
(define-read-only (is-oracle (address principal))
    (default-to false (map-get? authorized-oracles address))
)

;; Get comprehensive investor report
(define-read-only (get-investor-report (investor principal))
    (let (
        (profile (map-get? investor-profiles investor))
        (portfolio (map-get? portfolio-scores investor))
        (deal-data (map-get? deal-scores investor))
        (management (map-get? management-scores investor))
        (compound (map-get? compound-scores investor))
    )
        {
            profile: profile,
            portfolio-scores: portfolio,
            deal-scores: deal-data,
            management-scores: management,
            compound-score: compound,
            global-benchmark: (var-get global-benchmark)
        }
    )
)

;; Compare investor score to benchmark
(define-read-only (compare-to-benchmark (investor principal))
    (match (map-get? compound-scores investor)
        score-data (let (
            (investor-score (get total-score score-data))
            (benchmark (var-get global-benchmark))
            (difference (if (> investor-score benchmark)
                           (- investor-score benchmark)
                           (- benchmark investor-score)))
            (is-above (> investor-score benchmark))
        )
            (some {
                investor-score: investor-score,
                benchmark: benchmark,
                difference: difference,
                is-above-benchmark: is-above,
                percentile: (get percentile-rank score-data),
                tier: (get tier score-data)
            })
        )
        none
    )
)

;; Calculate portfolio health score (quick assessment)
(define-read-only (get-portfolio-health (investor principal))
    (match (map-get? portfolio-scores investor)
        scores (let (
            (avg-score (/ (+ (get returns-score scores)
                           (+ (get diversification-score scores)
                              (get risk-adjusted-score scores))) u3))
        )
            (some {
                health-score: avg-score,
                status: (if (>= avg-score u7500)
                           "excellent"
                           (if (>= avg-score u5000)
                               "good"
                               (if (>= avg-score u2500)
                                   "fair"
                                   "poor"))),
                last-updated: (get last-updated scores)
            })
        )
        none
    )
)
