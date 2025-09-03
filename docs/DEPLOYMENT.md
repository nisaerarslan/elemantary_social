# Dağıtım Kılavuzu (TR)

## Ön Koşullar
- Node.js, Clarinet kurulu olmalıdır.
- Kontrat isimleri `Clarinet.toml` içinde tanımlıdır.

## Devnet
1. `clarinet console` ile yerelde çalıştırın.
2. Testleri çalıştırın: `clarinet test`.

## Testnet / Mainnet
1. Değişmezlik kontrolü: Kontrat kodlarını dondurun ve gözden geçirin.
2. Stacks CLI veya stacks.js ile yayın (publish) edin:
   - Kontrat adı: `profile-registry`, `follow-system`, `messaging`, `reputation-system`.
3. Gerekirse adminleri ayarlayın:
   - `profile-registry.set-admin(principal)`
   - `messaging.set-admin(principal)`
   - `reputation-system.set-admin(principal)` (admin-set yerine admin ayarı gerekiyorsa)
4. Messaging için engel listeleri oluşturun: `block-sender(principal, bool)`.

## Başlatma (initialize)
- Önerilen sıralama: profile-registry -> messaging -> reputation-system -> follow-system.
- Profil oluşturma kullanıcıya bırakılır.

## Notlar
- Testnet için küçük adımlarla yayınlayın ve test edin.
- Mainnet için adresleri ve fonksiyon çağrılarınızı önceden doğrulayın.
