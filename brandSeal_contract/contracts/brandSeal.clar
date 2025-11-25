;; title: brandSeal
;; version: 1.0.0
;; summary: On-chain brand asset and trademark registry
;; description: Registers core brand assets and trademarks on-chain, securing corporate identity
;;              and enabling the verification of official synthetic brand usage.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
(define-data-var brand-id-nonce uint u0)

;; data maps
;; Main brand registry: maps brand ID to brand details
(define-map brands
    uint
    {
        owner: principal,
        name: (string-ascii 100),
        trademark-hash: (buff 32),
        logo-hash: (buff 32),
        registration-date: uint,
        verified: bool,
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Brand name to ID mapping for quick lookups
(define-map brand-name-to-id (string-ascii 100) uint)

;; Authorized verifiers who can verify brand authenticity
(define-map authorized-verifiers principal bool)

;; Synthetic usage approvals: maps brand ID to approved principals
(define-map synthetic-approvals
    { brand-id: uint, approved-principal: principal }
    { approved: bool, approval-date: uint, expiry: (optional uint) }
)

;; Brand asset registry: additional assets linked to a brand
(define-map brand-assets
    { brand-id: uint, asset-type: (string-ascii 50) }
    { asset-hash: (buff 32), description: (string-ascii 256), registered-date: uint }
)

;; public functions

;; Register a new brand
(define-public (register-brand
    (name (string-ascii 100))
    (trademark-hash (buff 32))
    (logo-hash (buff 32))
    (metadata-uri (optional (string-ascii 256)))
)
    (let
        (
            (new-brand-id (+ (var-get brand-id-nonce) u1))
        )
        ;; Check if brand name already exists
        (asserts! (is-none (map-get? brand-name-to-id name)) err-already-exists)

        ;; Create brand entry
        (map-set brands new-brand-id
            {
                owner: tx-sender,
                name: name,
                trademark-hash: trademark-hash,
                logo-hash: logo-hash,
                registration-date: stacks-block-height,
                verified: false,
                metadata-uri: metadata-uri
            }
        )

        ;; Create name to ID mapping
        (map-set brand-name-to-id name new-brand-id)

        ;; Increment nonce
        (var-set brand-id-nonce new-brand-id)

        (ok new-brand-id)
    )
)

;; Update brand metadata (owner only)
(define-public (update-brand-metadata
    (brand-id uint)
    (new-metadata-uri (string-ascii 256))
)
    (let
        (
            (brand (unwrap! (map-get? brands brand-id) err-not-found))
        )
        ;; Only brand owner can update
        (asserts! (is-eq tx-sender (get owner brand)) err-unauthorized)

        (map-set brands brand-id
            (merge brand { metadata-uri: (some new-metadata-uri) })
        )

        (ok true)
    )
)

;; Verify brand (authorized verifiers only)
(define-public (verify-brand (brand-id uint))
    (let
        (
            (brand (unwrap! (map-get? brands brand-id) err-not-found))
        )
        ;; Only authorized verifiers can verify brands
        (asserts! (default-to false (map-get? authorized-verifiers tx-sender)) err-unauthorized)

        (map-set brands brand-id
            (merge brand { verified: true })
        )

        (ok true)
    )
)

;; Add authorized verifier (contract owner only)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

;; Remove authorized verifier (contract owner only)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-delete authorized-verifiers verifier)
        (ok true)
    )
)

;; Approve synthetic brand usage
(define-public (approve-synthetic-usage
    (brand-id uint)
    (approved-principal principal)
    (expiry (optional uint))
)
    (let
        (
            (brand (unwrap! (map-get? brands brand-id) err-not-found))
        )
        ;; Only brand owner can approve synthetic usage
        (asserts! (is-eq tx-sender (get owner brand)) err-unauthorized)

        (map-set synthetic-approvals
            { brand-id: brand-id, approved-principal: approved-principal }
            { approved: true, approval-date: stacks-block-height, expiry: expiry }
        )

        (ok true)
    )
)

;; Revoke synthetic brand usage approval
(define-public (revoke-synthetic-usage
    (brand-id uint)
    (revoked-principal principal)
)
    (let
        (
            (brand (unwrap! (map-get? brands brand-id) err-not-found))
        )
        ;; Only brand owner can revoke synthetic usage
        (asserts! (is-eq tx-sender (get owner brand)) err-unauthorized)

        (map-delete synthetic-approvals
            { brand-id: brand-id, approved-principal: revoked-principal }
        )

        (ok true)
    )
)

;; Register additional brand asset
(define-public (register-brand-asset
    (brand-id uint)
    (asset-type (string-ascii 50))
    (asset-hash (buff 32))
    (description (string-ascii 256))
)
    (let
        (
            (brand (unwrap! (map-get? brands brand-id) err-not-found))
        )
        ;; Only brand owner can register assets
        (asserts! (is-eq tx-sender (get owner brand)) err-unauthorized)

        (map-set brand-assets
            { brand-id: brand-id, asset-type: asset-type }
            { asset-hash: asset-hash, description: description, registered-date: stacks-block-height }
        )

        (ok true)
    )
)

;; Transfer brand ownership
(define-public (transfer-brand-ownership
    (brand-id uint)
    (new-owner principal)
)
    (let
        (
            (brand (unwrap! (map-get? brands brand-id) err-not-found))
        )
        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender (get owner brand)) err-unauthorized)

        (map-set brands brand-id
            (merge brand { owner: new-owner })
        )

        (ok true)
    )
)

;; read only functions

;; Get brand details by ID
(define-read-only (get-brand (brand-id uint))
    (ok (map-get? brands brand-id))
)

;; Get brand ID by name
(define-read-only (get-brand-id-by-name (name (string-ascii 100)))
    (ok (map-get? brand-name-to-id name))
)

;; Check if synthetic usage is approved and valid
(define-read-only (is-synthetic-usage-approved (brand-id uint) (principal-to-check principal))
    (match (map-get? synthetic-approvals { brand-id: brand-id, approved-principal: principal-to-check })
        approval
        (if (get approved approval)
            (match (get expiry approval)
                expiry-block
                (ok (> expiry-block stacks-block-height))
                (ok true)
            )
            (ok false)
        )
        (ok false)
    )
)

;; Get brand asset
(define-read-only (get-brand-asset (brand-id uint) (asset-type (string-ascii 50)))
    (ok (map-get? brand-assets { brand-id: brand-id, asset-type: asset-type }))
)

;; Check if a principal is an authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
    (ok (default-to false (map-get? authorized-verifiers verifier)))
)

;; Get current brand ID nonce (total brands registered)
(define-read-only (get-brand-count)
    (ok (var-get brand-id-nonce))
)

;; Verify brand trademark hash
(define-read-only (verify-trademark-hash (brand-id uint) (provided-hash (buff 32)))
    (match (map-get? brands brand-id)
        brand
        (ok (is-eq (get trademark-hash brand) provided-hash))
        err-not-found
    )
)

;; Verify brand logo hash
(define-read-only (verify-logo-hash (brand-id uint) (provided-hash (buff 32)))
    (match (map-get? brands brand-id)
        brand
        (ok (is-eq (get logo-hash brand) provided-hash))
        err-not-found
    )
)

;; Check if brand is verified
(define-read-only (is-brand-verified (brand-id uint))
    (match (map-get? brands brand-id)
        brand
        (ok (get verified brand))
        err-not-found
    )
)
