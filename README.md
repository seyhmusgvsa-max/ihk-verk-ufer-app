# IHK Verkäufer Prüfung - MVP

**IHK Verkäufer sınavına hazırlık uygulaması** — Seviye testi, antrenman, hata defteri ile sınava tam hazırlık.

---

## 🎯 Özellikler (MVP)

✅ **Seviye Testi** (Placement Test)
- 20 soruluk dengeli test
- ELO-benzeri rating sistemi
- Konu bazlı performans analizi
- Zayıf/güçlü konuları tespit

✅ **Antrenman Modu**
- Zayıf soruları çalış
- Bugün tekrar edilecek sorular
- Karışık sorular (20 adet)
- Konu seçerek çalış

✅ **Hata Defteri**
- En çok yanlış yapılan 50 soru
- Konu bazlı filtreleme
- Detaylı açıklamalar
- Hataları tekrar çözme

✅ **3 Motor Sistemi**
1. **Soru Motoru**: 50 gerçek format soru (tek/çoklu seçmeli)
2. **Seviye Motoru**: ELO rating + konu bazlı analiz
3. **Tekrar Motoru**: Spaced repetition (3 kova: zayıf/orta/güçlü)

---

## 📂 Proje Yapısı

```
ihk_app/
├── lib/
│   ├── main.dart                    # Ana giriş
│   ├── models/                      # Veri modelleri
│   │   ├── question.dart            # Soru modeli
│   │   ├── attempt.dart             # Cevap kaydı
│   │   ├── skill_rating.dart        # Seviye bilgisi
│   │   └── review_schedule.dart     # Tekrar zamanlaması
│   ├── services/                    # İş mantığı
│   │   ├── question_service.dart    # Soru yönetimi (50 demo soru içinde)
│   │   ├── level_engine.dart        # Seviye hesaplama
│   │   ├── review_engine.dart       # Tekrar sistemi
│   │   └── data_service.dart        # Lokal veri
│   └── screens/                     # UI ekranları
│       ├── home_screen.dart         # Ana ekran
│       ├── placement_test_screen.dart      # Seviye testi
│       ├── placement_result_screen.dart    # Test sonucu
│       ├── training_screen.dart            # Antrenman menüsü
│       ├── question_session_screen.dart    # Soru çözme
│       └── error_notebook_screen.dart      # Hata defteri
└── pubspec.yaml                     # Bağımlılıklar
```

---

## 🚀 Kurulum ve Çalıştırma

### 1. Flutter Yükle (yoksa)
```bash
# macOS/Linux
brew install --cask flutter  # veya https://flutter.dev/docs/get-started/install

# Windows
# https://flutter.dev/docs/get-started/install/windows
```

### 2. Projeyi Çalıştır
```bash
cd ihk_app

# Bağımlılıkları yükle
flutter pub get

# Cihaz bağlı mı kontrol et
flutter devices

# Çalıştır (iOS Simulator / Android Emulator / Fiziksel cihaz)
flutter run
```

### 3. Platform Bazlı Notlar

**iOS:**
```bash
cd ios
pod install
cd ..
flutter run
```

**Android:**
- Android Studio'dan emulator başlat veya fiziksel cihaz bağla
- `flutter run`

**Web (test için):**
```bash
flutter run -d chrome
```

---

## 📊 Veri Modeli

### Question (Soru)
```dart
{
  "id": "v001",
  "text": "Soru metni",
  "options": ["A", "B", "C", "D"],
  "correct_answers": [1],  // Multi-select için [0,2,3]
  "explanation": "Açıklama",
  "tags": ["Verkauf", "Kundenkommunikation"],
  "difficulty": 1-5,
  "type": "singleChoice | multiChoice | trueFalse",
  "trap_tag": "Yüzde hesap hatası"  // Opsiyonel
}
```

### Attempt (Cevap Kaydı)
```dart
{
  "id": "timestamp",
  "question_id": "v001",
  "is_correct": true,
  "time_ms": 15000,
  "timestamp": "2025-02-14T...",
  "confidence": "sure | unsure"  // Opsiyonel
}
```

### SkillRating (Seviye)
```dart
{
  "overall_rating": 7.2,  // 1-10
  "rating_by_tag": {
    "Verkauf": 8.1,
    "Kalkulation": 5.3,
    ...
  },
  "updated_at": "2025-02-14T..."
}
```

### ReviewSchedule (Tekrar)
```dart
{
  "question_id": "v001",
  "bucket": "weak | medium | strong",
  "next_review_at": "2025-02-15T...",
  "interval_days": 3
}
```

---

## 🎓 Soru Formatları (50 Adet Hazır)

**Konular:**
- **Verkauf** (Satış): 10 soru — müşteri iletişimi, satış teknikleri, itiraz yönetimi
- **Warenkunde** (Ürün Bilgisi): 10 soru — ürün özellikleri, etiketler, kalite
- **Kalkulation** (Hesaplama): 10 soru — fiyat hesaplama, zuschlag, mwst, spanne
- **Recht** (Hukuk): 10 soru — kaufvertrag, widerrufsrecht, gewährleistung, datenschutz
- **WISO** (Ekonomi/Sosyal): 10 soru — BIP, sosyal sigorta, sendika, mindestlohn

**Zorluk Dağılımı:**
- Level 1-2 (Kolay): 15 soru
- Level 3 (Orta): 20 soru
- Level 4-5 (Zor): 15 soru

---

## 🔧 Sonraki Adımlar

### Faza 2: Veri Kalıcılığı
```bash
# pubspec.yaml'a ekle:
dependencies:
  shared_preferences: ^2.2.2  # Basit key-value
  # VEYA
  sqflite: ^2.3.0            # SQLite (daha güçlü)
```

**Ne değişir:**
- `DataService` → gerçek lokal DB
- Uygulama kapanınca veriler silinmez
- Daha hızlı sorgular (indexed)

### Faza 3: Reklam Entegrasyonu
```bash
dependencies:
  google_mobile_ads: ^4.0.0
```

**Reklam Noktaları:**
1. **Rewarded Ad** (ödüllü):
   - "1 simülasyon daha aç" → reklam izle
   - "Zayıf soruları anında çalış" → reklam izle
2. **Interstitial** (geçiş):
   - Her 15 soruda 1 (oturum sonunda)
   - Asla soru ortasında değil

### Faza 4: Uygulama İçi Satın Alma
```bash
dependencies:
  purchases_flutter: ^6.0.0  # RevenueCat
```

**IAP Paketleri:**
- **Reklamsız**: 4.99€ (tek seferlik)
- **Pro Analiz**: 2.99€/ay — detaylı grafikler, hız analizi
- **Gizlilik Modu**: 1.99€ (tek seferlik) — seviye takipsiz, lokal

### Faza 5: Sınav Simülasyonu
- Gerçek sınav formatı (60 dakika, 50 soru)
- Süreli mod
- Detaylı analiz raporu
- PDF sonuç çıktısı

### Faza 6: Soru Bankası Genişletme
- Toplam 500+ soru
- Güncel sınavlara göre güncelleme
- Admin panel (soru ekleme/düzenleme)

---

## 🐛 Bilinen Sınırlamalar (MVP)

- ❌ Veri kalıcı değil (uygulama kapanınca sıfırlanır)
- ❌ Backend yok (tüm veriler lokal)
- ❌ Sınav simülasyonu yok
- ❌ Reklam/IAP entegrasyonu yok
- ❌ Kullanıcı hesabı/senkronizasyon yok

**Bunlar bilinçli tercih** — MVP odaklanması için. Faza 2-6'da eklenecek.

---

## 💡 Mimari Kararlar

### Neden ELO benzeri rating?
- Sadece doğru/yanlış değil, **zorluk ve hız** da hesaba katılır
- Gerçekçi seviye tespiti
- "Kolay soruyu hızlı çözmek < Zor soruyu yavaş çözmek"

### Neden 3 kova (weak/medium/strong)?
- Spaced repetition bilimsel olarak kanıtlı
- Basit ama etkili
- Zayıf soruları sık tekrar, güçlüleri seyrek

### Neden lokal veri (şimdilik)?
- Hız: backend gecikme yok
- Gizlilik: veriler kullanıcıda
- Basitlik: MVP için yeterli
- Backend: Faza 2'de eklenebilir

---

## 🎨 UI Prensipleri

1. **Minimal**: Gereksiz bilgi yok, sadece önemli olan
2. **Açık**: Her buton ne yapacağını söylüyor
3. **Motivasyon**: Level sistemi, progress bar, streak (gelecek)
4. **Hata yok**: Boş state'ler, loading, error handling

---

## 📝 Geliştirici Notları

### Yeni Soru Ekleme
1. `lib/services/question_service.dart` → `_getDemoQuestions()` içine
2. Format:
```dart
Question(
  id: 'v011',
  text: 'Soru?',
  options: ['A', 'B', 'C', 'D'],
  correctAnswers: [0],  // veya [0,2] multi-select için
  explanation: 'Açıklama',
  tags: ['Verkauf'],
  difficulty: 3,
  type: QuestionType.singleChoice,
),
```

### Rating Sistemi Ayarlama
`level_engine.dart` → `updateRating()` içinde:
- `K = 32.0`: Öğrenme hızı (daha yüksek = daha hızlı değişim)
- `_calculateSpeedFactor()`: Hız bonusu/cezası

### Tekrar Aralıkları Değiştirme
`review_engine.dart` → `updateSchedule()` içinde:
- Weak: 1 → 3 → 7 gün
- Medium: 3 → 7 → 14 gün
- Strong: 7 → 14 → 30 gün

---

## 🤝 Katkıda Bulunma

1. Yeni soru ekle (yukarıdaki formatta)
2. Bug report: hata bulursan not et
3. UI iyileştirmesi: tasarım önerileri
4. Yeni özellik fikri: önce tartışalım

---

## 📄 Lisans

Bu MVP sadece development/test amaçlı. Production kullanımı için:
- Soru içerikleri telif hakkı kontrolü
- App Store/Play Store politikaları
- Reklam/IAP entegrasyonu yasal gereklilikler

---

## ✅ Checklist (Sonraki Deployment İçin)

- [ ] SharedPreferences/SQLite entegre et
- [ ] 500+ soru bankası hazırla
- [ ] AdMob hesap + entegrasyon
- [ ] RevenueCat hesap + IAP kurulum
- [ ] iOS: App Store Connect hazırlık
- [ ] Android: Play Console hazırlık
- [ ] Privacy Policy + Terms of Service
- [ ] App icon + splash screen
- [ ] TestFlight/Internal Testing
- [ ] Production release

---

**Not:** Bu MVP **çalışan, test edilebilir bir prototip**. Gerçek kullanıcıya sunmadan önce Faza 2-3 tamamlanmalı (veri kalıcılığı + reklam).
