# Contract Guide (TR)

Bu doküman, Decentralized Social Core kapsamındaki akıllı sözleşmeleri ve fonksiyonlarını açıklar.

## profile-registry.clar
- Amaç: Kullanıcı profilleri oluşturma/güncelleme.
- Veri: `profiles` haritası (name?, bio?, avatar-url?, created-at, updated-at?).
- Fonksiyonlar:
  - `set-admin(new-admin: principal) -> (ok true) | (err u100)`: Yalnızca mevcut admin.
  - `register(name?, bio?, avatar-url?) -> (ok true) | (err u101 | u103)`: Uzunluk kontrolleri vardır.
  - `update(name?, bio?, avatar-url?) -> (ok true) | (err u102 | u103)`: Kısmi güncelleme.
  - `get-profile(user: principal) -> (some tuple) | none`
  - `is-registered(user: principal) -> bool`

## follow-system.clar
- Amaç: Takip et/bırak ve sayaçlar.
- Veri: `following` (follower, followee, since), `user-stats` (followers, following).
- Fonksiyonlar:
  - `follow(target: principal) -> (ok true) | (err u200 | u201)`
  - `unfollow(target: principal) -> (ok true) | (err u202)`
  - `is-following(follower, followee) -> bool`
  - `get-user-stats(user) -> (some {followers, following}) | none`

## messaging.clar
- Amaç: Zaman damgalı on-chain mesajlar; spam ve moderasyon.
- Veri: `messages` (id, from, to, body, timestamp, deleted), `blocked-senders`, `last-received`.
- Fonksiyonlar:
  - `set-admin(new-admin) -> (ok true) | (err u303)`
  - `block-sender(sender, flag) -> (ok true) | (err u303)`
  - `admin-delete(id) -> (ok true) | (err u303 | u304)`
  - `send(to, body) -> (ok id:uint) | (err u301 | u300 | u302)`
  - `get-message(id) -> (some tuple) | none`
  - `get-last-received-id(user) -> {last-id:uint}`

## reputation-system.clar
- Amaç: Basit itibar; hız sınırı ve self-rate engeli.
- Veri: `reputations` (positive, negative), `last-rated` (rater, ratee, height).
- Fonksiyonlar:
  - `add-positive(user) -> (ok true) | (err u400 | u401)`
  - `add-negative(user) -> (ok true) | (err u400 | u401)`
  - `admin-set(user, positive, negative) -> (ok true) | (err u402)`

## Sözleşmeler Arası Etkileşim
- Kullanıcı önce `profile-registry` ile profil oluşturur.
- Takip işlemleri `follow-system` ile yapılır.
- Mesaj gönderen ve alanlar profil sahibi olmalıdır (uygulama seviyesinde teşvik edilir; zincir tarafında adres bazlıdır).
- İtibar, etkileşimlerden sonra `reputation-system` ile güncellenebilir.
