;; TravelPass - Decentralized Travel Experience Platform
;; A blockchain-based platform for travel booking, experience sharing,
;; and community-driven travel rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-tokens (err u105))

;; Token constants
(define-constant token-name "TravelPass Journey Token")
(define-constant token-symbol "TPJ")
(define-constant token-decimals u6)
(define-constant token-max-supply u300000000000) ;; 300k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-review u3000000) ;; 3 TPJ
(define-constant reward-checkin u1500000) ;; 1.5 TPJ
(define-constant reward-guide u12000000) ;; 12 TPJ
(define-constant reward-milestone u22000000) ;; 22 TPJ
(define-constant reward-hosting u18000000) ;; 18 TPJ

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-destination-id uint u1)
(define-data-var next-experience-id uint u1)
(define-data-var next-trip-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Traveler profiles
(define-map traveler-profiles
  principal
  {
    username: (string-ascii 32),
    traveler-type: (string-ascii 16), ;; "explorer", "adventurer", "backpacker", "luxury", "business"
    countries-visited: uint,
    total-reviews: uint,
    total-checkins: uint,
    guide-sessions: uint,
    traveler-level: uint, ;; 1-10
    reputation-score: uint,
    join-date: uint,
    last-activity: uint
  }
)

;; Destination categories
(define-map destination-categories
  (string-ascii 32)
  {
    category-type: (string-ascii 16), ;; "urban", "nature", "beach", "mountain", "cultural"
    visit-points: uint,
    difficulty-level: uint, ;; 1-5
    active: bool
  }
)

;; Travel destinations
(define-map travel-destinations
  uint
  {
    creator: principal,
    destination-name: (string-ascii 64),
    country: (string-ascii 32),
    city: (string-ascii 32),
    category: (string-ascii 32),
    description: (string-ascii 256),
    average-rating: uint, ;; 1-100
    total-reviews: uint,
    total-visitors: uint,
    coordinates: (string-ascii 32),
    verified: bool
  }
)

;; Travel experiences
(define-map travel-experiences
  uint
  {
    traveler: principal,
    destination-id: uint,
    experience-title: (string-ascii 64),
    experience-type: (string-ascii 16), ;; "review", "guide", "tips", "story"
    content: (string-ascii 512),
    rating: uint, ;; 1-100
    photos-count: uint,
    helpful-votes: uint,
    experience-date: uint,
    verified: bool
  }
)

;; Check-ins
(define-map destination-checkins
  { destination-id: uint, traveler: principal }
  {
    checkin-date: uint,
    stay-duration: uint, ;; days
    travel-companions: uint,
    experience-rating: uint,
    notes: (string-ascii 128)
  }
)

;; Travel itineraries
(define-map travel-itineraries
  uint
  {
    creator: principal,
    trip-title: (string-ascii 64),
    trip-description: (string-ascii 256),
    duration-days: uint,
    budget-range: (string-ascii 16), ;; "budget", "mid-range", "luxury"
    destinations-count: uint,
    trip-type: (string-ascii 16), ;; "solo", "couple", "family", "group"
    difficulty: uint, ;; 1-5
    bookings: uint,
    active: bool
  }
)

;; Itinerary bookings
(define-map itinerary-bookings
  { trip-id: uint, traveler: principal }
  {
    booking-date: uint,
    travel-date: uint,
    group-size: uint,
    status: (string-ascii 12), ;; "booked", "completed", "cancelled"
    feedback-given: bool
  }
)

;; Local guide services
(define-map guide-services
  { guide: principal, destination-id: uint }
  {
    service-title: (string-ascii 64),
    service-description: (string-ascii 200),
    specialties: (string-ascii 128),
    hourly-rate: uint,
    languages: (string-ascii 64),
    total-bookings: uint,
    average-rating: uint,
    active: bool
  }
)

;; Guide bookings
(define-map guide-bookings
  { guide: principal, client: principal, booking-id: uint }
  {
    destination-id: uint,
    booking-date: uint,
    service-date: uint,
    duration-hours: uint,
    total-cost: uint,
    status: (string-ascii 12),
    client-rating: uint
  }
)

;; Travel challenges
(define-map travel-challenges
  { traveler: principal, challenge: (string-ascii 32) }
  {
    challenge-description: (string-ascii 128),
    target-value: uint,
    current-progress: uint,
    completion-date: uint,
    completed: bool
  }
)

;; Travel milestones
(define-map travel-milestones
  { traveler: principal, milestone: (string-ascii 32) }
  {
    achievement-date: uint,
    milestone-value: uint,
    reward-earned: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (traveler principal))
  (match (map-get? traveler-profiles traveler)
    profile profile
    {
      username: "",
      traveler-type: "explorer",
      countries-visited: u0,
      total-reviews: u0,
      total-checkins: u0,
      guide-sessions: u0,
      traveler-level: u1,
      reputation-score: u100,
      join-date: stacks-block-height,
      last-activity: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Initialize destination categories
(define-public (init-destination-categories)
  (begin
    (map-set destination-categories "city-exploration" {category-type: "urban", visit-points: u15, difficulty-level: u2, active: true})
    (map-set destination-categories "nature-hiking" {category-type: "nature", visit-points: u25, difficulty-level: u4, active: true})
    (map-set destination-categories "beach-relaxation" {category-type: "beach", visit-points: u10, difficulty-level: u1, active: true})
    (map-set destination-categories "mountain-climbing" {category-type: "mountain", visit-points: u30, difficulty-level: u5, active: true})
    (map-set destination-categories "cultural-immersion" {category-type: "cultural", visit-points: u20, difficulty-level: u3, active: true})
    (print {action: "destination-categories-initialized"})
    (ok true)
  )
)

;; Add travel destination
(define-public (add-destination (destination-name (string-ascii 64)) (country (string-ascii 32)) (city (string-ascii 32))
                               (category (string-ascii 32)) (description (string-ascii 256)) (coordinates (string-ascii 32)))
  (let (
    (destination-id (var-get next-destination-id))
    (category-info (unwrap! (map-get? destination-categories category) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len destination-name) u0) err-invalid-input)
    (asserts! (> (len country) u0) err-invalid-input)
    (asserts! (> (len city) u0) err-invalid-input)
    (asserts! (get active category-info) err-invalid-input)
    
    ;; Create destination record
    (map-set travel-destinations destination-id {
      creator: tx-sender,
      destination-name: destination-name,
      country: country,
      city: city,
      category: category,
      description: description,
      average-rating: u0,
      total-reviews: u0,
      total-visitors: u0,
      coordinates: coordinates,
      verified: false
    })
    
    ;; Update profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        reputation-score: (+ (get reputation-score profile) u10),
        last-activity: stacks-block-height
      })
    )
    
    (var-set next-destination-id (+ destination-id u1))
    (print {action: "destination-added", destination-id: destination-id, creator: tx-sender})
    (ok destination-id)
  )
)

;; Check in at destination
(define-public (checkin-destination (destination-id uint) (stay-duration uint) (travel-companions uint) (experience-rating uint) (notes (string-ascii 128)))
  (let (
    (destination (unwrap! (map-get? travel-destinations destination-id) err-not-found))
    (category (unwrap! (map-get? destination-categories (get category destination)) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> stay-duration u0) err-invalid-input)
    (asserts! (and (>= experience-rating u1) (<= experience-rating u100)) err-invalid-input)
    (asserts! (is-none (map-get? destination-checkins {destination-id: destination-id, traveler: tx-sender})) err-already-exists)
    
    ;; Record check-in
    (map-set destination-checkins {destination-id: destination-id, traveler: tx-sender} {
      checkin-date: stacks-block-height,
      stay-duration: stay-duration,
      travel-companions: travel-companions,
      experience-rating: experience-rating,
      notes: notes
    })
    
    ;; Update destination stats
    (map-set travel-destinations destination-id
      (merge destination {
        total-visitors: (+ (get total-visitors destination) u1),
        average-rating: (/ (+ (* (get average-rating destination) (get total-visitors destination)) experience-rating) 
                          (+ (get total-visitors destination) u1))
      })
    )
    
    ;; Update traveler profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        total-checkins: (+ (get total-checkins profile) u1),
        traveler-level: (+ (get traveler-level profile) (get difficulty-level category)),
        reputation-score: (+ (get reputation-score profile) u5),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award check-in tokens
    (try! (mint-tokens tx-sender reward-checkin))
    
    (print {action: "destination-checkin", destination-id: destination-id, traveler: tx-sender})
    (ok true)
  )
)

;; Share travel experience
(define-public (share-experience (destination-id uint) (experience-title (string-ascii 64)) (experience-type (string-ascii 16))
                                (content (string-ascii 512)) (rating uint) (photos-count uint))
  (let (
    (experience-id (var-get next-experience-id))
    (destination (unwrap! (map-get? travel-destinations destination-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len experience-title) u0) err-invalid-input)
    (asserts! (> (len content) u0) err-invalid-input)
    (asserts! (and (>= rating u1) (<= rating u100)) err-invalid-input)
    (asserts! (is-some (map-get? destination-checkins {destination-id: destination-id, traveler: tx-sender})) err-unauthorized)
    
    ;; Create experience record
    (map-set travel-experiences experience-id {
      traveler: tx-sender,
      destination-id: destination-id,
      experience-title: experience-title,
      experience-type: experience-type,
      content: content,
      rating: rating,
      photos-count: photos-count,
      helpful-votes: u0,
      experience-date: stacks-block-height,
      verified: false
    })
    
    ;; Update destination reviews
    (map-set travel-destinations destination-id
      (merge destination {total-reviews: (+ (get total-reviews destination) u1)})
    )
    
    ;; Update traveler profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        total-reviews: (+ (get total-reviews profile) u1),
        reputation-score: (+ (get reputation-score profile) u8),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award review tokens
    (try! (mint-tokens tx-sender reward-review))
    
    ;; Bonus for detailed reviews
    (if (> photos-count u3)
      (begin
        (try! (mint-tokens tx-sender u1000000)) ;; 1 TPJ bonus
        true
      )
      true
    )
    
    (var-set next-experience-id (+ experience-id u1))
    (print {action: "experience-shared", experience-id: experience-id, traveler: tx-sender})
    (ok experience-id)
  )
)

;; Create travel itinerary
(define-public (create-itinerary (trip-title (string-ascii 64)) (trip-description (string-ascii 256))
                                (duration-days uint) (budget-range (string-ascii 16)) (destinations-count uint) (trip-type (string-ascii 16)) (difficulty uint))
  (let (
    (trip-id (var-get next-trip-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len trip-title) u0) err-invalid-input)
    (asserts! (> duration-days u0) err-invalid-input)
    (asserts! (> destinations-count u0) err-invalid-input)
    (asserts! (and (>= difficulty u1) (<= difficulty u5)) err-invalid-input)
    (asserts! (>= (get traveler-level profile) u3) err-unauthorized)
    
    (map-set travel-itineraries trip-id {
      creator: tx-sender,
      trip-title: trip-title,
      trip-description: trip-description,
      duration-days: duration-days,
      budget-range: budget-range,
      destinations-count: destinations-count,
      trip-type: trip-type,
      difficulty: difficulty,
      bookings: u0,
      active: true
    })
    
    (var-set next-trip-id (+ trip-id u1))
    (print {action: "itinerary-created", trip-id: trip-id, creator: tx-sender})
    (ok trip-id)
  )
)

;; Book travel itinerary
(define-public (book-itinerary (trip-id uint) (travel-date uint) (group-size uint))
  (let (
    (itinerary (unwrap! (map-get? travel-itineraries trip-id) err-not-found))
  )
    (asserts! (get active itinerary) err-invalid-input)
    (asserts! (> travel-date stacks-block-height) err-invalid-input)
    (asserts! (> group-size u0) err-invalid-input)
    (asserts! (not (is-eq tx-sender (get creator itinerary))) err-unauthorized)
    (asserts! (is-none (map-get? itinerary-bookings {trip-id: trip-id, traveler: tx-sender})) err-already-exists)
    
    ;; Record booking
    (map-set itinerary-bookings {trip-id: trip-id, traveler: tx-sender} {
      booking-date: stacks-block-height,
      travel-date: travel-date,
      group-size: group-size,
      status: "booked",
      feedback-given: false
    })
    
    ;; Update itinerary bookings
    (map-set travel-itineraries trip-id
      (merge itinerary {bookings: (+ (get bookings itinerary) u1)})
    )
    
    (print {action: "itinerary-booked", trip-id: trip-id, traveler: tx-sender})
    (ok true)
  )
)

;; Offer guide services
(define-public (offer-guide-service (destination-id uint) (service-title (string-ascii 64)) (service-description (string-ascii 200))
                                   (specialties (string-ascii 128)) (hourly-rate uint) (languages (string-ascii 64)))
  (let (
    (destination (unwrap! (map-get? travel-destinations destination-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len service-title) u0) err-invalid-input)
    (asserts! (> hourly-rate u0) err-invalid-input)
    (asserts! (>= (get reputation-score profile) u150) err-unauthorized)
    (asserts! (>= (get total-checkins profile) u10) err-unauthorized)
    (asserts! (is-none (map-get? guide-services {guide: tx-sender, destination-id: destination-id})) err-already-exists)
    
    (map-set guide-services {guide: tx-sender, destination-id: destination-id} {
      service-title: service-title,
      service-description: service-description,
      specialties: specialties,
      hourly-rate: hourly-rate,
      languages: languages,
      total-bookings: u0,
      average-rating: u0,
      active: true
    })
    
    (print {action: "guide-service-offered", guide: tx-sender, destination-id: destination-id})
    (ok true)
  )
)

;; Book guide service
(define-public (book-guide-service (guide principal) (destination-id uint) (service-date uint) (duration-hours uint))
  (let (
    (service (unwrap! (map-get? guide-services {guide: guide, destination-id: destination-id}) err-not-found))
    (booking-id u1)
  )
    (asserts! (get active service) err-invalid-input)
    (asserts! (> service-date stacks-block-height) err-invalid-input)
    (asserts! (> duration-hours u0) err-invalid-input)
    (asserts! (not (is-eq tx-sender guide)) err-unauthorized)
    
    (let (
      (total-cost (* (get hourly-rate service) duration-hours))
    )
      ;; Record guide booking
      (map-set guide-bookings {guide: guide, client: tx-sender, booking-id: booking-id} {
        destination-id: destination-id,
        booking-date: stacks-block-height,
        service-date: service-date,
        duration-hours: duration-hours,
        total-cost: total-cost,
        status: "booked",
        client-rating: u0
      })
      
      ;; Update service bookings
      (map-set guide-services {guide: guide, destination-id: destination-id}
        (merge service {total-bookings: (+ (get total-bookings service) u1)})
      )
      
      (print {action: "guide-service-booked", guide: guide, client: tx-sender, cost: total-cost})
      (ok true)
    )
  )
)

;; Complete guide session
(define-public (complete-guide-session (client principal) (booking-id uint) (client-rating uint))
  (let (
    (booking (unwrap! (map-get? guide-bookings {guide: tx-sender, client: client, booking-id: booking-id}) err-not-found))
    (service (unwrap! (map-get? guide-services {guide: tx-sender, destination-id: (get destination-id booking)}) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-eq (get status booking) "booked") err-invalid-input)
    (asserts! (and (>= client-rating u1) (<= client-rating u100)) err-invalid-input)
    
    ;; Update booking status
    (map-set guide-bookings {guide: tx-sender, client: client, booking-id: booking-id}
      (merge booking {status: "completed", client-rating: client-rating})
    )
    
    ;; Update guide profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        guide-sessions: (+ (get guide-sessions profile) u1),
        reputation-score: (+ (get reputation-score profile) (/ client-rating u10)),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award guide tokens
    (let (
      (session-reward (* (get duration-hours booking) reward-guide))
    )
      (try! (mint-tokens tx-sender session-reward))
    )
    
    (print {action: "guide-session-completed", guide: tx-sender, client: client, rating: client-rating})
    (ok true)
  )
)

;; Claim travel milestone
(define-public (claim-travel-milestone (milestone (string-ascii 32)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? travel-milestones {traveler: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "world-explorer-10") (>= (get countries-visited profile) u10)
        (if (is-eq milestone "review-master-50") (>= (get total-reviews profile) u50)
        (if (is-eq milestone "travel-guru-100") (>= (get total-checkins profile) u100)
        (if (is-eq milestone "local-guide-20") (>= (get guide-sessions profile) u20)
        false)))))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set travel-milestones {traveler: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        milestone-value: (get reputation-score profile),
        reward-earned: reward-milestone
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "travel-milestone-claimed", traveler: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update profile
(define-public (update-profile (new-username (string-ascii 32)) (new-traveler-type (string-ascii 16)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (asserts! (> (len new-traveler-type) u0) err-invalid-input)
    (map-set traveler-profiles tx-sender (merge profile {username: new-username, traveler-type: new-traveler-type}))
    (print {action: "profile-updated", traveler: tx-sender, username: new-username})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-traveler-profile (traveler principal))
  (map-get? traveler-profiles traveler)
)

(define-read-only (get-destination-category (category (string-ascii 32)))
  (map-get? destination-categories category)
)

(define-read-only (get-travel-destination (destination-id uint))
  (map-get? travel-destinations destination-id)
)

(define-read-only (get-travel-experience (experience-id uint))
  (map-get? travel-experiences experience-id)
)

(define-read-only (get-destination-checkin (destination-id uint) (traveler principal))
  (map-get? destination-checkins {destination-id: destination-id, traveler: traveler})
)

(define-read-only (get-travel-itinerary (trip-id uint))
  (map-get? travel-itineraries trip-id)
)

(define-read-only (get-itinerary-booking (trip-id uint) (traveler principal))
  (map-get? itinerary-bookings {trip-id: trip-id, traveler: traveler})
)

(define-read-only (get-guide-service (guide principal) (destination-id uint))
  (map-get? guide-services {guide: guide, destination-id: destination-id})
)

(define-read-only (get-guide-booking (guide principal) (client principal) (booking-id uint))
  (map-get? guide-bookings {guide: guide, client: client, booking-id: booking-id})
)

(define-read-only (get-travel-milestone (traveler principal) (milestone (string-ascii 32)))
  (map-get? travel-milestones {traveler: traveler, milestone: milestone})
)

;; Admin functions
(define-public (verify-destination (destination-id uint))
  (let (
    (destination (unwrap! (map-get? travel-destinations destination-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set travel-destinations destination-id (merge destination {verified: true}))
    (print {action: "destination-verified", destination-id: destination-id})
    (ok true)
  )
)

(define-public (add-destination-category (category (string-ascii 32)) (category-type (string-ascii 16))
                                        (visit-points uint) (difficulty-level uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len category) u0) err-invalid-input)
    (asserts! (> visit-points u0) err-invalid-input)
    (asserts! (and (>= difficulty-level u1) (<= difficulty-level u5)) err-invalid-input)
    
    (map-set destination-categories category {
      category-type: category-type,
      visit-points: visit-points,
      difficulty-level: difficulty-level,
      active: true
    })
    
    (print {action: "destination-category-added", category: category})
    (ok true)
  )
)