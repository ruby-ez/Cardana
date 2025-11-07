;; Card Trading Game Contract

;; Constants
(define-constant protocol-admin tx-sender)
(define-constant error-admin-only (err u100))
(define-constant error-not-card-owner (err u101))
(define-constant error-invalid-card (err u102))
(define-constant error-card-exists (err u103))
(define-constant error-insufficient-funds (err u104))

;; Define the NFT for cards
(define-non-fungible-token trading-card uint)

;; Data Maps
(define-map card-registry
   uint    ;; card-id
   {
       title: (string-utf8 50),
       attack-power: uint,
       defense-shield: uint,
       card-tier: uint,
       card-type: (string-utf8 20)
   })

(define-map marketplace-listings
   uint    ;; card-id
   {
       sale-price: uint,
       seller: principal
   })

;; Variables
(define-data-var next-card-id uint u1)

;; Admin Functions
(define-public (create-card (card-title (string-utf8 50)) 
                         (attack-power uint) 
                         (defense-shield uint) 
                         (card-tier uint)
                         (card-type (string-utf8 20)))
   (let ((card-id (var-get next-card-id)))
       (begin
           (asserts! (is-eq tx-sender protocol-admin) error-admin-only)
           (try! (nft-mint? trading-card card-id protocol-admin))
           (map-set card-registry card-id
               {
                   title: card-title,
                   attack-power: attack-power,
                   defense-shield: defense-shield,
                   card-tier: card-tier,
                   card-type: card-type
               })
           (var-set next-card-id (+ card-id u1))
           (ok card-id))))

;; Trading Functions
(define-public (list-card (card-id uint) (listing-price uint))
   (begin
       (asserts! (is-eq (unwrap! (nft-get-owner? trading-card card-id) error-invalid-card) tx-sender) 
                error-not-card-owner)
       (try! (nft-transfer? trading-card card-id tx-sender (as-contract tx-sender)))
       (map-set marketplace-listings card-id {sale-price: listing-price, seller: tx-sender})
       (ok true)))

(define-public (unlist-card (card-id uint))
   (let ((market-listing (unwrap! (map-get? marketplace-listings card-id) error-invalid-card)))
       (begin
           (asserts! (is-eq (get seller market-listing) tx-sender) error-not-card-owner)
           (try! (as-contract (nft-transfer? trading-card card-id (as-contract tx-sender) tx-sender)))
           (map-delete marketplace-listings card-id)
           (ok true))))

(define-public (buy-card (card-id uint))
   (let ((market-listing (unwrap! (map-get? marketplace-listings card-id) error-invalid-card))
         (listing-sale-price (get sale-price market-listing))
         (listing-seller (get seller market-listing)))
       (begin
           (try! (stx-transfer? listing-sale-price tx-sender listing-seller))
           (try! (as-contract (nft-transfer? trading-card card-id (as-contract tx-sender) tx-sender)))
           (map-delete marketplace-listings card-id)
           (ok true))))

;; Direct Trading Between Players
(define-public (trade-cards (offered-card-id uint) (requested-card-id uint) (trading-partner principal))
   (begin
       (asserts! (is-eq (unwrap! (nft-get-owner? trading-card offered-card-id) error-invalid-card) tx-sender)
                error-not-card-owner)
       (asserts! (is-eq (unwrap! (nft-get-owner? trading-card requested-card-id) error-invalid-card) trading-partner)
                error-not-card-owner)
       (try! (nft-transfer? trading-card offered-card-id tx-sender trading-partner))
       (try! (nft-transfer? trading-card requested-card-id trading-partner tx-sender))
       (ok true)))

;; Read-Only Functions
(define-read-only (get-card-details (card-id uint))
   (map-get? card-registry card-id))

(define-read-only (get-market-listing (card-id uint))
   (map-get? marketplace-listings card-id))

(define-read-only (get-card-owner (card-id uint))
   (nft-get-owner? trading-card card-id))