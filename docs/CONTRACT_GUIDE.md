# Contract Guide (EN)

This document explains the smart contracts within the Decentralized Social Core and their functions.

## profile-registry.clar
- Purpose: Create and update user profiles.
- Data: `profiles` map (name?, bio?, avatar-url?, created-at, updated-at?).
- Functions:
  - `set-admin(new-admin: principal) -> (ok true) | (err u100)`: Only callable by the current admin.
  - `register(name?, bio?, avatar-url?) -> (ok true) | (err u101 | u103)`: Includes length validations.
  - `update(name?, bio?, avatar-url?) -> (ok true) | (err u102 | u103)`: Partial update supported.
  - `get-profile(user: principal) -> (some tuple) | none`
  - `is-registered(user: principal) -> bool`

## follow-system.clar
- Purpose: Follow/unfollow mechanics and counters.
- Data: `following` (follower, followee, since), `user-stats` (followers, following).
- Functions:
  - `follow(target: principal) -> (ok true) | (err u200 | u201)`
  - `unfollow(target: principal) -> (ok true) | (err u202)`
  - `is-following(follower, followee) -> bool`
  - `get-user-stats(user) -> (some {followers, following}) | none`

## messaging.clar
- Purpose: On-chain, timestamped messages; spam control and moderation.
- Data: `messages` (id, from, to, body, timestamp, deleted), `blocked-senders`, `last-received`.
- Functions:
  - `set-admin(new-admin) -> (ok true) | (err u303)`
  - `block-sender(sender, flag) -> (ok true) | (err u303)`
  - `admin-delete(id) -> (ok true) | (err u303 | u304)`
  - `send(to, body) -> (ok id:uint) | (err u301 | u300 | u302)`
  - `get-message(id) -> (some tuple) | none`
  - `get-last-received-id(user) -> {last-id:uint}`

## reputation-system.clar
- Purpose: Simple reputation; includes rate limiting and self-rating prevention.
- Data: `reputations` (positive, negative), `last-rated` (rater, ratee, height).
- Functions:
  - `add-positive(user) -> (ok true) | (err u400 | u401)`
  - `add-negative(user) -> (ok true) | (err u400 | u401)`
  - `admin-set(user, positive, negative) -> (ok true) | (err u402)`

## Cross-Contract Interaction
- Users first create a profile via `profile-registry`.
- Follow actions are handled by `follow-system`.
- Senders and receivers of messages should have profiles (encouraged at the application layer; on-chain is address-based).
- Reputation can be updated via `reputation-system` after interactions.
