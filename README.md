# Decentralized Social Core (Stacks / Clarity)

Basit bir zincir üstü sosyal etkileşim çekirdeği: profil, takip, mesaj ve itibar.

## Özellikler
- Profil kayıt/güncelleme
- Takip/Unfollow ve sayaçlar
- Zaman damgalı mesajlaşma, spam sınırlamaları ve moderasyon
- Basit itibar sistemi (pozitif/negatif), hız sınırlaması ve self engeli

## Kurulum
- Clarinet kurun ve testleri çalıştırın:
```
clarinet test
```

## Yapı
- `contracts/`: Clarity sözleşmeleri
- `tests/`: Birim ve entegrasyon testleri
- `scripts/`: Dağıtım ve başlatma örnekleri
- `docs/`: Fonksiyon, güvenlik ve dağıtım dokümanları

Detaylar için `docs/CONTRACT_GUIDE.md`, `docs/SECURITY.md` ve `docs/DEPLOYMENT.md` dosyalarına bakın.


## Sözleşmeler Arası Etkileşim
- Kullanıcı `profile-registry` ile profil oluşturur/günceller.
- `follow-system` ile takip/çıkarma ve sayaçlar yönetilir.
- `messaging` ile kullanıcılar birbirlerine mesaj yollar; spam önleme ve admin moderasyon desteklenir.
- `reputation-system` ile kullanıcılar birbirlerinin itibarına pozitif/negatif oy verebilir; hız sınırlaması suistimali engeller.
