;; BioNet Blockchain Biodiversity Registry
;; An immutable conservation records system for tracking biodiversity data,
;; species conservation status, and scientific observations.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_SPECIES_NOT_FOUND (err u101))
(define-constant ERR_OBSERVATION_NOT_FOUND (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_ALREADY_EXISTS (err u104))
(define-constant ERR_INVALID_COORDINATES (err u105))
(define-constant ERR_INVALID_POPULATION (err u106))
(define-constant ERR_INVALID_TIMESTAMP (err u107))

;; Data Variables
(define-data-var species-id-nonce uint u0)
(define-data-var observation-id-nonce uint u0)
(define-data-var total-species uint u0)
(define-data-var total-observations uint u0)
(define-data-var contract-paused bool false)

;; Data Maps

;; Species registry - maps species ID to species data
(define-map species-registry uint {
    scientific-name: (string-ascii 100),
    common-name: (string-ascii 100),
    conservation-status: (string-ascii 30),
    population-estimate: uint,
    habitat-region: (string-ascii 50),
    registration-date: uint,
    registered-by: principal,
    last-updated: uint,
    observation-count: uint
})

;; Observation records - maps observation ID to observation data
(define-map observation-records uint {
    species-id: uint,
    observer: principal,
    latitude: uint,
    longitude: uint,
    observation-date: uint,
    population-count: uint,
    notes: (string-ascii 500),
    verified: bool,
    habitat-type: (string-ascii 50)
})

;; Species name to ID mapping for quick lookups
(define-map species-name-to-id (string-ascii 100) uint)

;; Conservation status history - tracks status changes
(define-map conservation-history { species-id: uint, update-id: uint } {
    old-status: (string-ascii 30),
    new-status: (string-ascii 30),
    updated-by: principal,
    update-date: uint,
    reason: (string-ascii 200)
})

;; Authorized observers - principals allowed to log observations
(define-map authorized-observers principal bool)

;; Species population trends - yearly population data
(define-map population-trends { species-id: uint, year: uint } {
    population-estimate: uint,
    confidence-level: uint,
    data-source: (string-ascii 100),
    recorded-by: principal
})

;; Public Functions

;; Register a new species in the biodiversity registry
(define-public (register-species (scientific-name (string-ascii 100))
                                 (common-name (string-ascii 100))
                                 (conservation-status (string-ascii 30))
                                 (population-estimate uint)
                                 (habitat-region (string-ascii 50)))
    (let ((new-species-id (+ (var-get species-id-nonce) u1)))
        ;; Check if contract is paused
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        ;; Verify the species doesn't already exist
        (asserts! (is-none (map-get? species-name-to-id scientific-name)) ERR_ALREADY_EXISTS)
        ;; Validate conservation status
        (asserts! (is-valid-conservation-status conservation-status) ERR_INVALID_STATUS)
        ;; Validate population estimate
        (asserts! (> population-estimate u0) ERR_INVALID_POPULATION)
        
        ;; Register the species
        (map-set species-registry new-species-id {
            scientific-name: scientific-name,
            common-name: common-name,
            conservation-status: conservation-status,
            population-estimate: population-estimate,
            habitat-region: habitat-region,
            registration-date: stacks-block-height,
            registered-by: tx-sender,
            last-updated: stacks-block-height,
            observation-count: u0
        })
        
        ;; Create name-to-ID mapping
        (map-set species-name-to-id scientific-name new-species-id)
        
        ;; Update counters
        (var-set species-id-nonce new-species-id)
        (var-set total-species (+ (var-get total-species) u1))
        
        (ok new-species-id)
    )
)

;; Log a biodiversity observation
(define-public (log-observation (species-id uint)
                               (latitude uint)
                               (longitude uint)
                               (observation-date uint)
                               (population-count uint)
                               (notes (string-ascii 500))
                               (habitat-type (string-ascii 50)))
    (let ((new-observation-id (+ (var-get observation-id-nonce) u1))
          (species-data (unwrap! (map-get? species-registry species-id) ERR_SPECIES_NOT_FOUND)))
        ;; Check if contract is paused
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        ;; Validate coordinates (simplified validation)
        (asserts! (and (> latitude u0) (> longitude u0)) ERR_INVALID_COORDINATES)
        ;; Validate observation date
        (asserts! (<= observation-date stacks-block-height) ERR_INVALID_TIMESTAMP)
        ;; Validate population count
        (asserts! (> population-count u0) ERR_INVALID_POPULATION)
        
        ;; Log the observation
        (map-set observation-records new-observation-id {
            species-id: species-id,
            observer: tx-sender,
            latitude: latitude,
            longitude: longitude,
            observation-date: observation-date,
            population-count: population-count,
            notes: notes,
            verified: false,
            habitat-type: habitat-type
        })
        
        ;; Update species observation count
        (map-set species-registry species-id
            (merge species-data { observation-count: (+ (get observation-count species-data) u1) })
        )
        
        ;; Update counters
        (var-set observation-id-nonce new-observation-id)
        (var-set total-observations (+ (var-get total-observations) u1))
        
        (ok new-observation-id)
    )
)

;; Update conservation status of a species
(define-public (update-conservation-status (species-id uint)
                                          (new-status (string-ascii 30))
                                          (reason (string-ascii 200)))
    (let ((species-data (unwrap! (map-get? species-registry species-id) ERR_SPECIES_NOT_FOUND))
          (old-status (get conservation-status species-data)))
        ;; Check if contract is paused
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        ;; Validate new conservation status
        (asserts! (is-valid-conservation-status new-status) ERR_INVALID_STATUS)
        ;; Check if status is actually changing
        (asserts! (not (is-eq old-status new-status)) ERR_INVALID_STATUS)
        
        ;; Update species conservation status
        (map-set species-registry species-id
            (merge species-data {
                conservation-status: new-status,
                last-updated: stacks-block-height
            })
        )
        
        ;; Record conservation status history
        (map-set conservation-history { species-id: species-id, update-id: stacks-block-height } {
            old-status: old-status,
            new-status: new-status,
            updated-by: tx-sender,
            update-date: stacks-block-height,
            reason: reason
        })
        
        (ok true)
    )
)

;; Verify an observation (only authorized observers)
(define-public (verify-observation (observation-id uint))
    (let ((observation-data (unwrap! (map-get? observation-records observation-id) ERR_OBSERVATION_NOT_FOUND)))
        ;; Check if sender is authorized
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER)
                      (default-to false (map-get? authorized-observers tx-sender)))
                  ERR_UNAUTHORIZED)
        ;; Check if contract is paused
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        
        ;; Mark observation as verified
        (map-set observation-records observation-id
            (merge observation-data { verified: true })
        )
        
        (ok true)
    )
)

;; Add authorized observer (only contract owner)
(define-public (add-authorized-observer (observer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-observers observer true)
        (ok true)
    )
)

;; Remove authorized observer (only contract owner)
(define-public (remove-authorized-observer (observer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete authorized-observers observer)
        (ok true)
    )
)

;; Record population trend data
(define-public (record-population-trend (species-id uint)
                                       (year uint)
                                       (population-estimate uint)
                                       (confidence-level uint)
                                       (data-source (string-ascii 100)))
    (begin
        ;; Verify species exists
        (asserts! (is-some (map-get? species-registry species-id)) ERR_SPECIES_NOT_FOUND)
        ;; Check if contract is paused
        (asserts! (not (var-get contract-paused)) ERR_UNAUTHORIZED)
        ;; Validate inputs
        (asserts! (> population-estimate u0) ERR_INVALID_POPULATION)
        (asserts! (<= confidence-level u100) ERR_INVALID_STATUS)
        (asserts! (<= year u2100) ERR_INVALID_TIMESTAMP)
        
        ;; Record population trend
        (map-set population-trends { species-id: species-id, year: year } {
            population-estimate: population-estimate,
            confidence-level: confidence-level,
            data-source: data-source,
            recorded-by: tx-sender
        })
        
        (ok true)
    )
)

;; Emergency pause function (only contract owner)
(define-public (toggle-contract-pause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set contract-paused (not (var-get contract-paused)))
        (ok (var-get contract-paused))
    )
)

;; Read-only Functions

;; Get species information by ID
(define-read-only (get-species-by-id (species-id uint))
    (map-get? species-registry species-id)
)

;; Get species ID by scientific name
(define-read-only (get-species-id-by-name (scientific-name (string-ascii 100)))
    (map-get? species-name-to-id scientific-name)
)

;; Get observation details by ID
(define-read-only (get-observation-by-id (observation-id uint))
    (map-get? observation-records observation-id)
)

;; Get conservation status history
(define-read-only (get-conservation-history (species-id uint) (update-id uint))
    (map-get? conservation-history { species-id: species-id, update-id: update-id })
)

;; Get population trend data
(define-read-only (get-population-trend (species-id uint) (year uint))
    (map-get? population-trends { species-id: species-id, year: year })
)

;; Get registry statistics
(define-read-only (get-registry-stats)
    {
        total-species: (var-get total-species),
        total-observations: (var-get total-observations),
        contract-paused: (var-get contract-paused)
    }
)

;; Check if observer is authorized
(define-read-only (is-authorized-observer (observer principal))
    (default-to false (map-get? authorized-observers observer))
)

;; Get current species ID nonce
(define-read-only (get-species-nonce)
    (var-get species-id-nonce)
)

;; Get current observation ID nonce
(define-read-only (get-observation-nonce)
    (var-get observation-id-nonce)
)

;; Private Functions

;; Validate conservation status against IUCN Red List categories
(define-private (is-valid-conservation-status (status (string-ascii 30)))
    (or (is-eq status "LC")  ;; Least Concern
        (is-eq status "NT")  ;; Near Threatened
        (is-eq status "VU")  ;; Vulnerable
        (is-eq status "EN")  ;; Endangered
        (is-eq status "CR")  ;; Critically Endangered
        (is-eq status "EW")  ;; Extinct in the Wild
        (is-eq status "EX")  ;; Extinct
        (is-eq status "DD")  ;; Data Deficient
        (is-eq status "NE")  ;; Not Evaluated
        (is-eq status "Least Concern")
        (is-eq status "Near Threatened")
        (is-eq status "Vulnerable")
        (is-eq status "Endangered")
        (is-eq status "Critically Endangered")
        (is-eq status "Extinct in Wild")
        (is-eq status "Extinct")
        (is-eq status "Data Deficient")
        (is-eq status "Not Evaluated"))
)

;; Calculate conservation priority score (higher score = higher priority)
(define-private (calculate-priority-score (conservation-status (string-ascii 30)) (population-estimate uint))
    (let ((status-score (if (is-eq conservation-status "CR") u100
                           (if (is-eq conservation-status "EN") u80
                              (if (is-eq conservation-status "VU") u60
                                 (if (is-eq conservation-status "NT") u40
                                    u20)))))
          (population-score (if (< population-estimate u100) u50
                               (if (< population-estimate u1000) u30
                                  (if (< population-estimate u10000) u20
                                     u10)))))
        (+ status-score population-score))
)

;; Validate geographic coordinates (simplified)
(define-private (is-valid-coordinate (lat uint) (lon uint))
    (and (<= lat u90000000)    ;; Max latitude 90 degrees * 1000000 for precision
         (<= lon u180000000)   ;; Max longitude 180 degrees * 1000000 for precision
         (> lat u0)
         (> lon u0))
)

