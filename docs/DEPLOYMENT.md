# Deployment Guide (EN)

## Prerequisites
- Node.js and Clarinet must be installed.
- Contract names are defined in `Clarinet.toml`.

## Devnet
1. Run locally with `clarinet console`.
2. Run tests: `clarinet test`.

## Testnet / Mainnet
1. Immutability check: freeze and review contract code.
2. Publish using Stacks CLI or stacks.js:
   - Contract names: `profile-registry`, `follow-system`, `messaging`, `reputation-system`.
3. Set admins if needed:
   - `profile-registry.set-admin(principal)`
   - `messaging.set-admin(principal)`
   - `reputation-system.set-admin(principal)` (if an explicit admin setting is required)
4. For messaging, configure block lists: `block-sender(principal, bool)`.

## Initialization
- Recommended order: profile-registry -> messaging -> reputation-system -> follow-system.
- Profile creation is left to users.

## Notes
- On testnet, publish and test incrementally.
- On mainnet, pre-validate addresses and function calls.
