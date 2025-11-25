# Evidence-Based-Scholarships

Scholarships that unlock based on GPA, earned credits, and verified attendance. This project uses Clarity smart contracts to manage scholar funds and enforce academic standing rules.

## Overview
- **scholar-vault**: Manages locked scholarship balances and scheduled disbursements.
- **edu-records-oracle**: Stores verified academic records (GPA, credits, attendance flags) used by the vault.

## Architecture
- No cross-contract calls; each contract manages its own state.
- Designed for integration with off-chain indexers or frontends that coordinate updates.

## Development
- Requires Clarinet.
- Run `clarinet check` to validate contracts.

## Testing
- Add tests under the `tests` directory using the Clarinet/Vitest toolchain.
