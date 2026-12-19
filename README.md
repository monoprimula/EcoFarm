# EcoFarm

Tarım ürünleri için geliştirilmiş, alıcı ve satıcıyı bir araya getiren bir **Flutter e-ticaret uygulaması**. Tohum, gübre, tarım aletleri, sulama ekipmanları ve bitki koruma ürünleri kategorilerinde alışveriş yapılabilir. Satıcılar kendi ürünlerini yönetebilir.

## Özellikler

### Müşteri
- Kayıt ve giriş (müşteri veya satıcı rolüyle)
- Kategorilere göre ürün listeleme, arama ve ürün detay sayfası
- Favoriler
- Sepet: ürün ekleme, adet güncelleme, çıkarma
- Sipariş verme, sipariş takibi, sipariş geçmişi ve sipariş iptali
- Profil: kişisel bilgiler, teslimat adresleri, ödeme yöntemleri
- Uygulama ayarları: karanlık tema, dil, bildirimler, konum

### Satıcı
- Satıcı paneli
- Ürün ekleme (kameradan veya galeriden tekli ya da çoklu fotoğrafla)
- Ürünlerim listesi ve düzenleme
- Gelen siparişleri görüntüleme ve sipariş durumunu güncelleme
- Satış istatistikleri

## Kullanılan teknolojiler

- Flutter / Dart
- `http`: REST API ile iletişim
- `shared_preferences`: oturum ve kullanıcı bilgisinin saklanması
- `flutter_dotenv`: ortam değişkenleri
- `image_picker`: ürün fotoğrafları
- `carousel_slider`, `google_fonts`, `flutter_rating_bar`: arayüz bileşenleri

## Proje yapısı

```
lib/
├── main.dart
├── config/api_config.dart   # API adresi ve uç noktalar
├── services/user_service.dart
├── screens/                 # Giriş, ana sayfa, kategori, sepet, sipariş, profil, satıcı ekranları
└── widgets/
```

## Kurulum

1. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```
2. Proje kök dizinindeki `.env` dosyasında backend adresini ayarlayın:
   ```env
   BASE_URL=https://sunucu-adresiniz/api
   API_TIMEOUT=30000
   DEBUG_MODE=false
   ```
   `BASE_URL` verilmezse uygulama varsayılan olarak `https://e-ticaret-backend.onrender.com/api` adresini kullanır.
3. Uygulamayı çalıştırın:
   ```bash
   flutter run
   ```

Uygulama; kimlik doğrulama, ürün, sepet, kullanıcı ve sipariş işlemleri için `/auth`, `/products`, `/cart`, `/user` ve `/orders` uç noktalarını sunan bir REST API bekler.
