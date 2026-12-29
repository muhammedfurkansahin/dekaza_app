# Dekaza

Kart, abonelik ve bütçe takibi. Bütün veriler yalnızca telefonda saklanır; hesap açmak ya da internet gerekmez.

| Özet | Grafikler | Plan | Kartlar |
|---|---|---|---|
| ![Özet](docs/screenshots/ozet.png) | ![Grafikler](docs/screenshots/grafikler.png) | ![Bütçe](docs/screenshots/butce.png) | ![Kartlar](docs/screenshots/kartlar.png) |

## İndir

Android APK'sı [Releases](https://github.com/muhammedfurkansahin/dekaza_app/releases/latest) sayfasında.

## Neler yapar

- **Hızlı kayıt:** Tuş takımıyla tutarı gir, kategori seç, kaydet. İşlemler düzenlenebilir; sola kaydırınca silinir ve geri alınabilir.
- **Ana ekran widget'ı (Android, iOS 17+):** Uygulamayı açmadan tutar seç, `− Gider` ya da `+ Gelir`'e dokun. Son kayıt widget'tan geri alınabilir.
- **Kartlar ve hesaplar:** Kart, banka hesabı ve nakit. Kart numarasının yalnızca son 4 hanesi istenir, CVV hiç sorulmaz.
- **Abonelikler:** Haftalık, aylık, yıllık ödemeler günü gelince gider olarak işlenir.
- **Bütçe:** Toplam ve kategori sınırları, günlük harcanabilir pay.
- **Grafikler (hafta, ay, yıl):** Harcama temposu, kategori dağılımı, bütçe ve gerçekleşen, harcama takvimi, gelir ve gider, elde kalan, haftanın günleri, bakiye seyri, hesaplara göre gider.
- **Yedek:** JSON dosyası olarak dışa ve içe aktarma. Açık ve koyu tema.

## Geliştirme

```bash
flutter pub get
flutter run
flutter test
dart run build_runner build                          # veritabanı şeması değişince
SHOTS=/tmp/shots flutter test --update-goldens test/app_test.dart   # ekran görüntüleri
```

```
lib/
├── app/          tema, sayı ve tarih biçimleri
├── controller/   veritabanı (Drift), rapor hesapları, abonelik takvimi, widget köprüsü
└── view/         ekranlar, grafikler, formlar
android/app/src/main/kotlin/.../QuickEntryWidget.kt   Android widget'ı
ios/QuickEntryWidget/                                 iOS widget'ı (WidgetKit)
```

Widget kayıtları ortak alandaki bir kuyruğa yazılır, uygulama açıldığında veritabanına aktarılır.

## Yayınlama

`main` dalına gönderim testleri çalıştırır, APK'yı ve iOS uygulamasını derler. `pubspec.yaml` içindeki sürüm henüz yayınlanmadıysa GitHub Release oluşturur.

**İmza anahtarı:** Aşağıdaki iki gizli anahtar tanımlı değilse APK, her derlemede değişen geçici bir anahtarla imzalanır ve yeni sürüm eskisinin üstüne kurulamaz. Depo ayarlarında *Secrets and variables → Actions* altına ekleyin:

- `ANDROID_KEYSTORE_BASE64`: `dekaza` takma adlı `.jks` dosyasının base64 hali
- `ANDROID_KEYSTORE_PASSWORD`: anahtar deposunun parolası

**iOS:** Cihaza kurmak için Xcode'da `Runner` ve `QuickEntryWidget` hedeflerine kendi ekibinizi seçin; ikisinde de `group.com.example.dekazaApp` App Group'u açık olmalı.
