# Decentralized Social Core (Stacks / Clarity)

A simple on-chain social interaction core: profile, follow, messaging, and reputation.

## Features
- Profile registration/update
- Follow/Unfollow and counters
- Timestamped messaging, spam limits, and moderation
- Simple reputation (positive/negative), rate limiting, and self-action prevention

## Setup
- Install Clarinet and run tests:
```
clarinet test
```

## Structure
- `contracts/`: Clarity smart contracts
- `tests/`: Unit and integration tests
- `scripts/`: Deployment and initialization examples
- `docs/`: Functionality, security, and deployment docs

See `docs/CONTRACT_GUIDE.md`, `docs/SECURITY.md`, and `docs/DEPLOYMENT.md` for details.


## Cross-Contract Interaction
- Users create/update profiles via `profile-registry`.
- Follow/unfollow and counters are managed by `follow-system`.
- Users send messages via `messaging`; spam prevention and admin moderation are supported.
- Users can give positive/negative reputation via `reputation-system`; rate limiting prevents abuse.
