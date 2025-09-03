# Security Notes (EN)

This document summarizes the security measures in the Decentralized Social Core contracts.

## General Principles
- Meaningful error codes: Use constants for access and validation errors.
- Input validation: Length and logical checks (self follow/message/rate are disallowed).
-. Principle of least privilege: Admin-only functions are callable solely by the admin.

## Spam Prevention
- Messaging: Limit body length via `MAX-MESSAGE-LEN`, block empty messages.
- Messaging: Admin-based blocking via `blocked-senders`.
- Reputation: Rate limiting via `MIN-BLOCK-GAP`.

## Abuse Mitigation
- Admin moderation: `messaging.admin-delete`, `messaging.block-sender`, and admin transfers.
- Restrict self-actions: Disallow self-follow, self-messaging, and self-rating.

## Additional Considerations
- Address-based identity: Profiles are not mandatory; encourage client-side profile creation.
- For mainnet deployments, consider version pinning and upgrade/immutability locks.
