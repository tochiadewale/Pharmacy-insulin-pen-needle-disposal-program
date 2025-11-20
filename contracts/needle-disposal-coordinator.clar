;; Needle Disposal Coordinator Contract
;; Sharps safety platform for distributing disposal containers, coordinating returns, and ensuring safe needle disposal

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_CONTAINER_FULL (err u104))
(define-constant ERR_ALREADY_RETURNED (err u105))
(define-constant ERR_NOT_ACTIVE (err u106))

;; Container status constants
(define-constant STATUS_DISTRIBUTED u1)
(define-constant STATUS_IN_USE u2)
(define-constant STATUS_RETURNED u3)
(define-constant STATUS_DISPOSED u4)

;; Container types
(define-constant TYPE_SMALL u1)
(define-constant TYPE_MEDIUM u2)
(define-constant TYPE_LARGE u3)

;; Data Variables
(define-data-var container-nonce uint u0)
(define-data-var patient-nonce uint u0)
(define-data-var education-nonce uint u0)
(define-data-var location-nonce uint u0)

;; Data Maps

;; Patients map
(define-map patients
  uint
  {
    patient-address: principal,
    registration-date: uint,
    containers-issued: uint,
    containers-returned: uint,
    education-completed: bool,
    active: bool
  }
)

;; Containers map
(define-map containers
  uint
  {
    patient-id: uint,
    container-type: uint,
    capacity: uint,
    current-fill: uint,
    distribution-date: uint,
    distribution-location: uint,
    return-date: uint,
    return-location: uint,
    status: uint,
    barcode: (string-ascii 50)
  }
)

;; Disposal Locations map
(define-map disposal-locations
  uint
  {
    location-name: (string-ascii 200),
    address: (string-ascii 300),
    contact: principal,
    containers-distributed: uint,
    containers-returned: uint,
    total-volume-disposed: uint,
    active: bool
  }
)

;; Education Sessions map
(define-map education-sessions
  uint
  {
    patient-id: uint,
    educator: principal,
    session-date: uint,
    topics-covered: (string-ascii 500),
    duration-minutes: uint,
    location-id: uint,
    completion-verified: bool
  }
)

;; Disposal Volume Tracking (by location and period)
(define-map disposal-volumes
  { location-id: uint, period: uint }
  {
    container-count: uint,
    total-needles-estimated: uint,
    total-weight-grams: uint,
    period-start: uint,
    period-end: uint
  }
)

;; Safety Incidents map
(define-map safety-incidents
  uint
  {
    incident-type: (string-ascii 100),
    location-id: uint,
    reported-date: uint,
    reported-by: principal,
    description: (string-ascii 500),
    resolved: bool
  }
)

;; Patient to address lookup
(define-map patient-addresses
  principal
  uint
)

;; Public Functions

;; Register a patient
(define-public (register-patient (patient-address principal))
  (let
    (
      (patient-id (+ (var-get patient-nonce) u1))
    )
    (asserts! (is-none (map-get? patient-addresses patient-address)) ERR_ALREADY_EXISTS)
    
    (map-set patients patient-id
      {
        patient-address: patient-address,
        registration-date: block-height,
        containers-issued: u0,
        containers-returned: u0,
        education-completed: false,
        active: true
      }
    )
    (map-set patient-addresses patient-address patient-id)
    (var-set patient-nonce patient-id)
    (ok patient-id)
  )
)

;; Register a disposal location
(define-public (register-location 
    (location-name (string-ascii 200)) 
    (address (string-ascii 300)) 
    (contact principal))
  (let
    (
      (location-id (+ (var-get location-nonce) u1))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set disposal-locations location-id
      {
        location-name: location-name,
        address: address,
        contact: contact,
        containers-distributed: u0,
        containers-returned: u0,
        total-volume-disposed: u0,
        active: true
      }
    )
    (var-set location-nonce location-id)
    (ok location-id)
  )
)

;; Distribute a container to a patient
(define-public (distribute-container 
    (patient-id uint) 
    (container-type uint) 
    (capacity uint) 
    (distribution-location uint)
    (barcode (string-ascii 50)))
  (let
    (
      (container-id (+ (var-get container-nonce) u1))
      (patient (unwrap! (map-get? patients patient-id) ERR_NOT_FOUND))
      (location (unwrap! (map-get? disposal-locations distribution-location) ERR_NOT_FOUND))
    )
    (asserts! (get active patient) ERR_NOT_ACTIVE)
    (asserts! (get active location) ERR_NOT_ACTIVE)
    (asserts! (>= container-type TYPE_SMALL) ERR_INVALID_PARAMS)
    (asserts! (<= container-type TYPE_LARGE) ERR_INVALID_PARAMS)
    
    (map-set containers container-id
      {
        patient-id: patient-id,
        container-type: container-type,
        capacity: capacity,
        current-fill: u0,
        distribution-date: block-height,
        distribution-location: distribution-location,
        return-date: u0,
        return-location: u0,
        status: STATUS_DISTRIBUTED,
        barcode: barcode
      }
    )
    
    ;; Update patient record
    (map-set patients patient-id
      (merge patient { containers-issued: (+ (get containers-issued patient) u1) })
    )
    
    ;; Update location record
    (map-set disposal-locations distribution-location
      (merge location { containers-distributed: (+ (get containers-distributed location) u1) })
    )
    
    (var-set container-nonce container-id)
    (ok container-id)
  )
)

;; Record container return
(define-public (record-return (container-id uint) (return-location uint) (fill-level uint))
  (let
    (
      (container (unwrap! (map-get? containers container-id) ERR_NOT_FOUND))
      (location (unwrap! (map-get? disposal-locations return-location) ERR_NOT_FOUND))
      (patient (unwrap! (map-get? patients (get patient-id container)) ERR_NOT_FOUND))
    )
    (asserts! (is-eq (get status container) STATUS_DISTRIBUTED) ERR_ALREADY_RETURNED)
    (asserts! (get active location) ERR_NOT_ACTIVE)
    (asserts! (<= fill-level (get capacity container)) ERR_CONTAINER_FULL)
    
    (map-set containers container-id
      (merge container 
        { 
          return-date: block-height,
          return-location: return-location,
          current-fill: fill-level,
          status: STATUS_RETURNED
        }
      )
    )
    
    ;; Update patient record
    (map-set patients (get patient-id container)
      (merge patient { containers-returned: (+ (get containers-returned patient) u1) })
    )
    
    ;; Update location record
    (map-set disposal-locations return-location
      (merge location 
        { 
          containers-returned: (+ (get containers-returned location) u1),
          total-volume-disposed: (+ (get total-volume-disposed location) fill-level)
        }
      )
    )
    (ok true)
  )
)

;; Log education session
(define-public (log-education-session 
    (patient-id uint) 
    (topics-covered (string-ascii 500)) 
    (duration-minutes uint)
    (location-id uint))
  (let
    (
      (session-id (+ (var-get education-nonce) u1))
      (patient (unwrap! (map-get? patients patient-id) ERR_NOT_FOUND))
    )
    (asserts! (get active patient) ERR_NOT_ACTIVE)
    
    (map-set education-sessions session-id
      {
        patient-id: patient-id,
        educator: tx-sender,
        session-date: block-height,
        topics-covered: topics-covered,
        duration-minutes: duration-minutes,
        location-id: location-id,
        completion-verified: true
      }
    )
    
    ;; Mark patient as education completed
    (map-set patients patient-id
      (merge patient { education-completed: true })
    )
    
    (var-set education-nonce session-id)
    (ok session-id)
  )
)

;; Update disposal volume for period
(define-public (update-disposal-volume 
    (location-id uint) 
    (period uint) 
    (container-count uint)
    (total-needles-estimated uint)
    (total-weight-grams uint)
    (period-start uint)
    (period-end uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? disposal-locations location-id)) ERR_NOT_FOUND)
    
    (map-set disposal-volumes { location-id: location-id, period: period }
      {
        container-count: container-count,
        total-needles-estimated: total-needles-estimated,
        total-weight-grams: total-weight-grams,
        period-start: period-start,
        period-end: period-end
      }
    )
    (ok true)
  )
)

;; Report safety incident
(define-public (report-incident 
    (incident-id uint)
    (incident-type (string-ascii 100)) 
    (location-id uint) 
    (description (string-ascii 500)))
  (begin
    (asserts! (is-some (map-get? disposal-locations location-id)) ERR_NOT_FOUND)
    
    (map-set safety-incidents incident-id
      {
        incident-type: incident-type,
        location-id: location-id,
        reported-date: block-height,
        reported-by: tx-sender,
        description: description,
        resolved: false
      }
    )
    (ok true)
  )
)

;; Mark incident as resolved
(define-public (resolve-incident (incident-id uint))
  (let
    (
      (incident (unwrap! (map-get? safety-incidents incident-id) ERR_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set safety-incidents incident-id
      (merge incident { resolved: true })
    )
    (ok true)
  )
)

;; Update container status
(define-public (update-container-status (container-id uint) (new-status uint))
  (let
    (
      (container (unwrap! (map-get? containers container-id) ERR_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (>= new-status STATUS_DISTRIBUTED) ERR_INVALID_PARAMS)
    (asserts! (<= new-status STATUS_DISPOSED) ERR_INVALID_PARAMS)
    
    (map-set containers container-id
      (merge container { status: new-status })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get patient details
(define-read-only (get-patient (patient-id uint))
  (ok (map-get? patients patient-id))
)

;; Get patient by address
(define-read-only (get-patient-by-address (patient-address principal))
  (match (map-get? patient-addresses patient-address)
    patient-id (ok (map-get? patients patient-id))
    (ok none)
  )
)

;; Get container details
(define-read-only (get-container (container-id uint))
  (ok (map-get? containers container-id))
)

;; Get disposal location details
(define-read-only (get-location (location-id uint))
  (ok (map-get? disposal-locations location-id))
)

;; Get education session details
(define-read-only (get-education-session (session-id uint))
  (ok (map-get? education-sessions session-id))
)

;; Get disposal volume for period
(define-read-only (get-disposal-volume (location-id uint) (period uint))
  (ok (map-get? disposal-volumes { location-id: location-id, period: period }))
)

;; Get safety incident details
(define-read-only (get-incident (incident-id uint))
  (ok (map-get? safety-incidents incident-id))
)

;; Get current nonce values
(define-read-only (get-container-nonce)
  (ok (var-get container-nonce))
)

(define-read-only (get-patient-nonce)
  (ok (var-get patient-nonce))
)

(define-read-only (get-education-nonce)
  (ok (var-get education-nonce))
)

(define-read-only (get-location-nonce)
  (ok (var-get location-nonce))
)

