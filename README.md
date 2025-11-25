# brandSeal

A Clarity smart contract for on-chain brand asset and trademark registry on the Stacks blockchain. brandSeal enables organizations to register and secure their corporate identity, manage brand assets, and control synthetic brand usage through verifiable on-chain records.

## Overview

brandSeal provides a decentralized solution for registering core brand assets and trademarks on-chain, securing corporate identity and enabling the verification of official synthetic brand usage. The contract ensures immutable proof of brand ownership, asset authenticity, and controlled usage rights.

## Features

- **Brand Registration**: Register brands with unique identifiers, including trademarks and logo hashes
- **Asset Management**: Link and manage multiple brand assets (images, documents, media) to registered brands
- **Ownership Control**: Transfer brand ownership with full audit trail
- **Verification System**: Authorized verifiers can validate brand authenticity
- **Synthetic Usage Approval**: Control and manage approved third-party usage of brand assets
- **Hash Verification**: Verify trademark and logo authenticity through cryptographic hashes
- **Metadata Storage**: Store optional metadata URIs for extended brand information
- **Name-based Lookups**: Quick brand retrieval by name or ID

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Network**: Compatible with Stacks mainnet and testnet

### Data Structures

#### Brand Registry
```clarity
{
  owner: principal,
  name: (string-ascii 100),
  trademark-hash: (buff 32),
  logo-hash: (buff 32),
  registration-date: uint,
  verified: bool,
  metadata-uri: (optional (string-ascii 256))
}
```

#### Synthetic Approvals
```clarity
{
  approved: bool,
  approval-date: uint,
  expiry: (optional uint)
}
```

#### Brand Assets
```clarity
{
  asset-hash: (buff 32),
  description: (string-ascii 256),
  registered-date: uint
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd brandSeal
```

2. Install dependencies:
```bash
cd brandSeal_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage and cost analysis:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Registering a Brand

```clarity
(contract-call? .brandSeal register-brand
  "MyBrand"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  0xfedcba0987654321fedcba0987654321fedcba0987654321fedcba0987654321
  (some "https://mybrand.com/metadata.json")
)
```

### Verifying a Brand

Only authorized verifiers can verify brands:

```clarity
(contract-call? .brandSeal verify-brand u1)
```

### Approving Synthetic Usage

Brand owners can approve third parties to use their brand:

```clarity
(contract-call? .brandSeal approve-synthetic-usage
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  (some u1000000)  ;; expiry at block height
)
```

### Checking Synthetic Usage Approval

```clarity
(contract-call? .brandSeal is-synthetic-usage-approved
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

### Registering Additional Brand Assets

```clarity
(contract-call? .brandSeal register-brand-asset
  u1
  "social-banner"
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890
  "Official social media banner - 1200x630px"
)
```

### Retrieving Brand Information

```clarity
(contract-call? .brandSeal get-brand u1)
(contract-call? .brandSeal get-brand-id-by-name "MyBrand")
```

### Verifying Asset Hashes

```clarity
(contract-call? .brandSeal verify-trademark-hash
  u1
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)

(contract-call? .brandSeal verify-logo-hash
  u1
  0xfedcba0987654321fedcba0987654321fedcba0987654321fedcba0987654321
)
```

## Contract Functions Documentation

### Public Functions

#### `register-brand`
Registers a new brand in the registry.

**Parameters:**
- `name` (string-ascii 100): Unique brand name
- `trademark-hash` (buff 32): SHA-256 hash of trademark document
- `logo-hash` (buff 32): SHA-256 hash of logo file
- `metadata-uri` (optional string-ascii 256): URI pointing to additional metadata

**Returns:** `(response uint uint)` - Brand ID on success

**Errors:**
- `err-already-exists (u102)`: Brand name already registered

---

#### `update-brand-metadata`
Updates the metadata URI for a registered brand. Only callable by brand owner.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `new-metadata-uri` (string-ascii 256): New metadata URI

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Brand ID does not exist
- `err-unauthorized (u103)`: Caller is not the brand owner

---

#### `verify-brand`
Marks a brand as verified. Only callable by authorized verifiers.

**Parameters:**
- `brand-id` (uint): ID of the brand to verify

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Brand ID does not exist
- `err-unauthorized (u103)`: Caller is not an authorized verifier

---

#### `add-verifier`
Adds a principal as an authorized verifier. Only callable by contract owner.

**Parameters:**
- `verifier` (principal): Address to authorize as verifier

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner

---

#### `remove-verifier`
Removes a principal from authorized verifiers. Only callable by contract owner.

**Parameters:**
- `verifier` (principal): Address to remove from verifiers

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner

---

#### `approve-synthetic-usage`
Approves a principal to use the brand synthetically (e.g., AI-generated content). Only callable by brand owner.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `approved-principal` (principal): Address to approve
- `expiry` (optional uint): Block height when approval expires (none for perpetual)

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Brand ID does not exist
- `err-unauthorized (u103)`: Caller is not the brand owner

---

#### `revoke-synthetic-usage`
Revokes synthetic usage approval. Only callable by brand owner.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `revoked-principal` (principal): Address to revoke approval from

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Brand ID does not exist
- `err-unauthorized (u103)`: Caller is not the brand owner

---

#### `register-brand-asset`
Registers an additional asset linked to a brand. Only callable by brand owner.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `asset-type` (string-ascii 50): Type identifier (e.g., "banner", "icon")
- `asset-hash` (buff 32): SHA-256 hash of the asset
- `description` (string-ascii 256): Description of the asset

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Brand ID does not exist
- `err-unauthorized (u103)`: Caller is not the brand owner

---

#### `transfer-brand-ownership`
Transfers brand ownership to a new principal. Only callable by current owner.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Brand ID does not exist
- `err-unauthorized (u103)`: Caller is not the brand owner

---

### Read-Only Functions

#### `get-brand`
Retrieves complete brand information by ID.

**Parameters:**
- `brand-id` (uint): ID of the brand

**Returns:** `(response (optional {...}) uint)`

---

#### `get-brand-id-by-name`
Retrieves brand ID by brand name.

**Parameters:**
- `name` (string-ascii 100): Brand name

**Returns:** `(response (optional uint) uint)`

---

#### `is-synthetic-usage-approved`
Checks if a principal has valid approval for synthetic brand usage.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `principal-to-check` (principal): Address to check

**Returns:** `(response bool uint)` - true if approved and not expired

---

#### `get-brand-asset`
Retrieves information about a specific brand asset.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `asset-type` (string-ascii 50): Type identifier of the asset

**Returns:** `(response (optional {...}) uint)`

---

#### `is-authorized-verifier`
Checks if a principal is an authorized verifier.

**Parameters:**
- `verifier` (principal): Address to check

**Returns:** `(response bool uint)`

---

#### `get-brand-count`
Returns the total number of registered brands.

**Returns:** `(response uint uint)`

---

#### `verify-trademark-hash`
Verifies if a provided hash matches the registered trademark hash.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `provided-hash` (buff 32): Hash to verify

**Returns:** `(response bool uint)`

---

#### `verify-logo-hash`
Verifies if a provided hash matches the registered logo hash.

**Parameters:**
- `brand-id` (uint): ID of the brand
- `provided-hash` (buff 32): Hash to verify

**Returns:** `(response bool uint)`

---

#### `is-brand-verified`
Checks if a brand has been verified by an authorized verifier.

**Parameters:**
- `brand-id` (uint): ID of the brand

**Returns:** `(response bool uint)`

---

## Deployment Guide

### Local Development (Clarinet)

1. Check contract syntax:
```bash
clarinet check
```

2. Run in console mode:
```bash
clarinet console
```

3. Test the contract:
```bash
clarinet test
```

### Testnet Deployment

1. Configure your Clarinet.toml with testnet settings:
```toml
[network.testnet]
stacks_node_rpc_address = "https://stacks-node-api.testnet.stacks.co"
```

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Audit the contract for security vulnerabilities
3. Configure mainnet deployment:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify deployment on Stacks Explorer

## Security Considerations

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove authorized verifiers
- **Brand Owners**: Have exclusive rights to manage their brands, approve synthetic usage, and register assets
- **Authorized Verifiers**: Can verify brands but cannot modify brand data
- **General Users**: Can read brand information and check approvals

### Best Practices

1. **Hash Generation**: Always use SHA-256 for generating trademark and logo hashes
2. **Metadata Security**: Ensure metadata URIs point to immutable storage (IPFS, Arweave)
3. **Key Management**: Securely store private keys for brand owner accounts
4. **Verifier Management**: Only authorize trusted entities as verifiers
5. **Expiry Management**: Set reasonable expiry dates for synthetic usage approvals
6. **Unique Naming**: Brand names are unique; ensure proper naming before registration

### Known Limitations

- Brand names cannot be changed after registration
- Brand names are limited to 100 ASCII characters
- Metadata URIs are limited to 256 ASCII characters
- Asset type identifiers are limited to 50 ASCII characters
- Once a brand is registered, the name cannot be reused even if ownership is transferred

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner only |
| u101 | err-not-found | Requested brand or resource not found |
| u102 | err-already-exists | Brand name already registered |
| u103 | err-unauthorized | Caller not authorized for this action |
| u104 | err-invalid-input | Invalid input parameters provided |

## Use Cases

### Corporate Brand Protection
Register official trademarks and logos on-chain to establish immutable proof of brand ownership and creation date.

### AI-Generated Content Control
Control which entities are authorized to create synthetic (AI-generated) content using your brand through the approval system.

### Supply Chain Verification
Enable partners and distributors to verify authentic brand assets by comparing hashes against on-chain records.

### Digital Asset Management
Maintain a verifiable registry of all official brand assets including logos, banners, fonts, and color schemes.

### Trademark Disputes
Provide immutable timestamp evidence of brand registration for legal proceedings.

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the repository.
