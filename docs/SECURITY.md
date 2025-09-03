# Güvenlik Notları (TR)

Bu doküman, Decentralized Social Core sözleşmelerindeki güvenlik önlemlerini özetler.

## Genel İlkeler
- Anlamlı hata kodları: Erişim ve doğrulama hataları için sabitler.
- Girdi doğrulama: Uzunluk ve mantıksal kontroller (self follow/message/rate yasakları).
- Minimal yetki: Admin fonksiyonları sadece admin tarafından çağrılabilir.

## Spam Önleme
- Messaging: `MAX-MESSAGE-LEN` ile sınırlı gövde, boş mesaj engeli.
- Messaging: `blocked-senders` üzerinden admin bazlı engelleme.
- Reputation: `MIN-BLOCK-GAP` ile hız sınırlaması.

## Kötüye Kullanım Kontrolü
- Admin moderasyonu: `messaging.admin-delete`, `messaging.block-sender`, admin transferleri.
- Self işlemleri kısıtlama: Kendi kendini takip etme, mesaj atma ve itibar verme yasak.

## Ek Dikkat Edilecekler
- Adres bazlı kimlik: Profil zorunlu değil; istemci tarafında profil oluşturma teşvik edilmeli.
- Mainnet dağıtımlarında versiyon sabitleme ve değişiklik kilitleri göz önünde bulundurulmalı.
