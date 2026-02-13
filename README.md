# MultiLevelArchitecture

A comprehensive Move-based smart contract system implementing a multi-level architecture for document management, identity verification, and ontology handling on the IOTA blockchain.

## Overview

This project consists of interconnected Move packages that work together to provide a complete solution for document lifecycle management, identity verification, and semantic ontology handling in a decentralized environment.

## Package Structure

| Nome pacchetto | Digest | Package ID |
|----------------|--------|------------|
| Utils | J9UcjkA1iyEZ5G4PwmPLTVNjMf9So6iUsyCwLko4caBu | 0x2e3aa5be8513bd2fd5f6c9c3be434f3380761711cc516ccec946b9060c9d1e32 |
| Akn_ontology | AJFbAaP9dnbb5eUmwbmB4oEFpX8K7vBTz9GPLxCZ5H5p | 0xb69298b4f8efb47c185107e1a26d06569d3951e8f02832962d394f937aa40afb |
| Intelligible_identity | 4zBiPymn91MhwbZ4u8zEAaoRmyhqaq2Lr1HH1shncPs4 | 0xef67633f6339b8ba019f1fdbf75d144d8fbd32fc796e1eb42a0bdc029eb63b57 |
| Manage_documents | GfDqmH1fXShtAQhBqM4u3WAdkKevVawijwV7jRMijr34 | 0x935b23e234836297d418c513a78fbee2daee007fcbb62ac1e33f4b3d36ea54f5 |
| convert | 6NNd4tz8Yp5nuV1R29dWf5tjKXpbuwx6XFkyqkd74WBA | 0x7590a5ddd829c3ad733df92c484f96518da7e8d6e1b487dabb0acc147485525e |
| Coordinator | 884EHQconhLyN6ifWFCx2tbyannSK3N7hBgTsoEg3GX7 | 0xee3763b9089c397b2104e0b46697e685b27a74bad5410606f83272460b40b2cf |

## Package Descriptions

### Utils
Core utility functions and shared data structures used across all packages.

### Akn_ontology
Implements the Akoma Ntoso ontology for legal and parliamentary document structures.

### Intelligible_identity
Manages digital identity verification and authentication mechanisms.

### Manage_documents
Provides document lifecycle management including creation, modification, and archival.

### Convert
Handles document format conversion and transformation between different standards.

### Coordinator
Orchestrates interactions between all packages and provides high-level coordination logic.

## Prerequisites

- Move CLI tools
- IOTA SDK
- Node.js (for testing utilities)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd MultiLevelArchitecture-move
```

2. Install dependencies:
```bash
# Install Move dependencies for each package
move build
```

## Usage

### Building All Packages
```bash
# Build all packages
move build

# Build specific package
move build --package akn_ontology
```

### Testing
```bash
# Run all tests
move test

# Run tests for specific package
move test --package utils
```

### Deployment
Each package can be deployed independently using the IOTA SDK. Refer to the package IDs in the table above for deployment configuration.

