# 💰 Dekaza - Kişisel Bütçe Takip Uygulaması

<div align="center">

![Dekaza Logo](https://img.shields.io/badge/Dekaza-Budget%20Tracker-red?style=for-the-badge&logo=flutter)
![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-2.19+-blue?style=for-the-badge&logo=dart)

**Yerel verilerle çalışan, güvenli ve kullanıcı dostu bütçe takip uygulaması**

[🚀 Özellikler](#-özellikler) • [📱 Ekran Görüntüleri](#-ekran-görüntüleri) • [⚙️ Kurulum](#️-kurulum) • [🔧 Kullanım](#-kullanım) • [🏗️ Teknik Detaylar](#️-teknik-detaylar) • [🤝 Katkıda Bulunma](#-katkıda-bulunma)

</div>

---

## 🚀 Özellikler

### 💳 Kart Yönetimi
- **Kredi/Banka Kartı Ekleme**: Kart bilgilerinizi güvenli şekilde saklayın
- **Kart Detayları**: Her kartın detaylı görünümü ve yönetimi
- **Kart Listesi**: Tüm kartlarınızı tek yerden görüntüleyin

### 💰 İşlem Takibi
- **Gelir/Gider Kayıtları**: Günlük finansal hareketlerinizi kaydedin
- **Kategori Bazlı Analiz**: Harcamalarınızı kategorilere göre analiz edin
- **Tarih Bazlı Filtreleme**: Belirli tarih aralıklarında işlemlerinizi görüntüleyin

### 📊 Analiz ve Raporlama
- **Grafiksel Analizler**: FL Chart ile görsel bütçe analizleri
- **Kategori Analizi**: Harcama kategorilerinizin detaylı analizi
- **Trend Takibi**: Zaman içindeki finansal durumunuzu takip edin

### 🎨 Kullanıcı Deneyimi
- **Modern UI/UX**: Material Design 3 ile modern arayüz
- **Responsive Tasarım**: Tüm ekran boyutlarına uyumlu
- **Türkçe Desteği**: Tam Türkçe arayüz ve tarih formatlaması
- **Karanlık/Aydınlık Tema**: Sistem temasına uyumlu

### 🔒 Veri Güvenliği
- **Yerel Veri Saklama**: Tüm veriler cihazınızda güvenli şekilde saklanır
- **SQLite Veritabanı**: Drift ORM ile güvenilir veri yönetimi
- **Çevrimdışı Çalışma**: İnternet bağlantısı gerektirmez

---

## 📱 Ekran Görüntüleri

<div align="center">

| Ana Sayfa | Kart Yönetimi | İşlem Ekleme |
|-----------|---------------|--------------|
| ![Ana Sayfa](assets/screenshots/home.png) | ![Kartlar](assets/screenshots/cards.png) | ![İşlem Ekleme](assets/screenshots/add_transaction.png) |

| Analiz Sayfası | Kategori Yönetimi | Profil |
|----------------|-------------------|--------|
| ![Analiz](assets/screenshots/analysis.png) | ![Kategoriler](assets/screenshots/categories.png) | ![Profil](assets/screenshots/profile.png) |

</div>

---

## ⚙️ Kurulum

### Gereksinimler
- Flutter SDK 3.0+
- Dart 2.19+
- Android Studio / VS Code
- Git

### Adım Adım Kurulum

1. **Projeyi Klonlayın**
```bash
git clone https://github.com/your-username/dekaza_app.git
cd dekaza_app
```

2. **Bağımlılıkları Yükleyin**
```bash
flutter pub get
```

3. **Uygulamayı Çalıştırın**
```bash
flutter run
```

### Platform Desteği
- ✅ Android (API 21+)
- ✅ iOS (iOS 11+)
- ⏳ Web (Yakında)
- ⏳ Desktop (Yakında)

---

## 🔧 Kullanım

### İlk Kurulum
1. Uygulamayı açın
2. Ana sayfada "Kart Ekle" butonuna tıklayın
3. İlk kartınızı ekleyin
4. Gelir/gider kategorilerinizi özelleştirin

### Günlük Kullanım
1. **İşlem Ekleme**: Ana sayfadan "+" butonuna tıklayarak yeni gelir/gider ekleyin
2. **Kart Yönetimi**: "Kartlar" sekmesinden kartlarınızı yönetin
3. **Analiz**: "Analiz" sekmesinden bütçe durumunuzu inceleyin
4. **Kategoriler**: Gelir/gider kategorilerinizi özelleştirin

### Özellikler
- **Hızlı İşlem**: Ana sayfadan tek tıkla işlem ekleme
- **Kategori Filtreleme**: İşlemleri kategoriye göre filtreleme
- **Tarih Seçimi**: Belirli tarihlerdeki işlemleri görüntüleme
- **Arama**: İşlemlerinizde arama yapma

---

## 🏗️ Teknik Detaylar

### Mimari
```
lib/
├── controller/
│   ├── cubit/          # State management
│   └── database/       # Local database operations
├── view/
│   ├── pages/          # Screen implementations
│   └── widget/         # Reusable widgets
└── main.dart           # App entry point
```

### Kullanılan Teknolojiler
- **Flutter**: Cross-platform UI framework
- **Dart**: Programming language
- **Drift**: SQLite ORM for local database
- **Flutter Bloc**: State management
- **FL Chart**: Chart and graph library
- **Responsive Sizer**: Responsive design
- **Intl**: Internationalization

### Veritabanı Şeması
- **Cards**: Kart bilgileri
- **Transactions**: İşlem kayıtları
- **Categories**: Kategori tanımları
- **CardTransactions**: Kart-İşlem ilişkileri

### Performans Özellikleri
- **Lazy Loading**: Büyük veri setleri için
- **Caching**: Sık kullanılan veriler için
- **Optimized Queries**: Veritabanı sorgu optimizasyonu
- **Memory Management**: Bellek yönetimi

---

## 🛠️ Geliştirme

### Proje Yapısı
```bash
dekaza_app/
├── lib/
│   ├── controller/
│   │   ├── cubit/
│   │   └── database/
│   ├── view/
│   │   ├── pages/
│   │   └── widget/
│   └── main.dart
├── assets/
├── test/
└── pubspec.yaml
```

### Geliştirme Ortamı Kurulumu
1. **IDE Kurulumu**: Android Studio veya VS Code
2. **Flutter Extension**: Flutter ve Dart eklentilerini yükleyin
3. **Emulator**: Android/iOS emülatör kurulumu
4. **Debugging**: Hot reload ve debugging araçları

### Test Etme
```bash
# Unit tests
flutter test

# Widget tests
flutter test test/widget_test.dart

# Integration tests
flutter test integration_test/
```

---

## 🤝 Katkıda Bulunma

### Katkı Süreci
1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

### Kod Standartları
- **Dart Style Guide**: Dart resmi stil rehberini takip edin
- **Flutter Best Practices**: Flutter en iyi uygulamalarını kullanın
- **Documentation**: Kod dokümantasyonu ekleyin
- **Testing**: Yeni özellikler için test yazın

### Raporlama
- **Bug Reports**: GitHub Issues kullanın
- **Feature Requests**: Enhancement etiketli issue oluşturun
- **Security Issues**: Güvenlik sorunları için özel raporlama

---

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için [LICENSE](LICENSE) dosyasına bakın.

---

## 🙏 Teşekkürler

- **Flutter Team**: Harika framework için
- **Drift Team**: SQLite ORM için
- **FL Chart Team**: Grafik kütüphanesi için
- **Tüm Katkıda Bulunanlar**: Projeye destek veren herkese

---

<div align="center">

**Dekaza ile bütçenizi kontrol altında tutun! 💰**

[⭐ Star](https://github.com/your-username/dekaza_app) • [🐛 Issues](https://github.com/your-username/dekaza_app/issues) • [📖 Wiki](https://github.com/your-username/dekaza_app/wiki)

</div>
