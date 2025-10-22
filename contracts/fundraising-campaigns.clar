;; School Fundraising Services Platform
;; Campaign planning, product sales, donation collection, and reporting

(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-campaign-ended (err u102))

(define-map fundraising-campaigns
    { campaign-id: (string-ascii 64) }
    {
        school: (string-ascii 100),
        campaign-type: (string-ascii 50),
        goal-amount: uint,
        raised-amount: uint,
        start-date: uint,
        end-date: uint,
        organizer: principal,
        status: (string-ascii 20)
    }
)

(define-map product-sales
    { sale-id: (string-ascii 64) }
    {
        campaign-id: (string-ascii 64),
        product-name: (string-ascii 100),
        unit-price: uint,
        quantity-sold: uint,
        buyer: principal,
        sale-date: uint
    }
)

(define-map donations
    { donation-id: (string-ascii 64) }
    {
        campaign-id: (string-ascii 64),
        donor: principal,
        amount: uint,
        donation-date: uint,
        anonymous: bool
    }
)

(define-data-var campaign-counter uint u0)
(define-data-var total-raised uint u0)

(define-public (create-campaign
    (campaign-id (string-ascii 64))
    (school-name (string-ascii 100))
    (campaign-type (string-ascii 50))
    (goal uint)
    (start uint)
    (end uint))
    (begin
        (map-set fundraising-campaigns
            { campaign-id: campaign-id }
            {
                school: school-name,
                campaign-type: campaign-type,
                goal-amount: goal,
                raised-amount: u0,
                start-date: start,
                end-date: end,
                organizer: tx-sender,
                status: "active"
            }
        )
        (var-set campaign-counter (+ (var-get campaign-counter) u1))
        (ok true)
    )
)

(define-public (record-product-sale
    (sale-id (string-ascii 64))
    (campaign-id (string-ascii 64))
    (product (string-ascii 100))
    (price uint)
    (quantity uint))
    (let
        (
            (campaign (unwrap! (map-get? fundraising-campaigns { campaign-id: campaign-id }) err-not-found))
            (sale-total (* price quantity))
        )
        (asserts! (is-eq (get status campaign) "active") err-campaign-ended)
        (map-set product-sales
            { sale-id: sale-id }
            {
                campaign-id: campaign-id,
                product-name: product,
                unit-price: price,
                quantity-sold: quantity,
                buyer: tx-sender,
                sale-date: stacks-block-height
            }
        )
        (map-set fundraising-campaigns
            { campaign-id: campaign-id }
            (merge campaign { raised-amount: (+ (get raised-amount campaign) sale-total) })
        )
        (var-set total-raised (+ (var-get total-raised) sale-total))
        (ok true)
    )
)

(define-public (record-donation
    (donation-id (string-ascii 64))
    (campaign-id (string-ascii 64))
    (amount uint)
    (is-anonymous bool))
    (let
        ((campaign (unwrap! (map-get? fundraising-campaigns { campaign-id: campaign-id }) err-not-found)))
        (asserts! (is-eq (get status campaign) "active") err-campaign-ended)
        (map-set donations
            { donation-id: donation-id }
            {
                campaign-id: campaign-id,
                donor: tx-sender,
                amount: amount,
                donation-date: stacks-block-height,
                anonymous: is-anonymous
            }
        )
        (map-set fundraising-campaigns
            { campaign-id: campaign-id }
            (merge campaign { raised-amount: (+ (get raised-amount campaign) amount) })
        )
        (var-set total-raised (+ (var-get total-raised) amount))
        (ok true)
    )
)

(define-public (close-campaign (campaign-id (string-ascii 64)))
    (let
        ((campaign (unwrap! (map-get? fundraising-campaigns { campaign-id: campaign-id }) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
        (ok (map-set fundraising-campaigns
            { campaign-id: campaign-id }
            (merge campaign { status: "closed" })
        ))
    )
)

(define-read-only (get-campaign (campaign-id (string-ascii 64)))
    (ok (map-get? fundraising-campaigns { campaign-id: campaign-id }))
)

(define-read-only (get-sale (sale-id (string-ascii 64)))
    (ok (map-get? product-sales { sale-id: sale-id }))
)

(define-read-only (get-donation (donation-id (string-ascii 64)))
    (ok (map-get? donations { donation-id: donation-id }))
)

(define-read-only (get-total-campaigns)
    (ok (var-get campaign-counter))
)

(define-read-only (get-platform-total-raised)
    (ok (var-get total-raised))
)


;; title: fundraising-campaigns
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

