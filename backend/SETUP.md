# Kurulum: Stripe + Cloudflare Worker (satın alma / lisans sistemi)

Bu klasör, uygulamanın "1 yıl erişim — 20 €" satışını yöneten küçük sunucu tarafı
servisi içerir: Stripe'tan ödeme bilgisini alır, benzersiz bir kod üretir ve
uygulamanın bu kodu doğrulamasını sağlar.

Aşağıdaki adımları **sırayla** takip edin. Hiçbiri otomatik yapılamaz çünkü
kendi Stripe/Cloudflare hesaplarınıza ve kimlik bilgilerinize ihtiyaç var.

---

## 1) Stripe tarafı

1. [stripe.com](https://stripe.com) üzerinde hesabınız yoksa oluşturun (banka/işletme
   bilgileri gerekir — ödemeleri hesabınıza aktarmak için).
2. Stripe Dashboard → **Product catalog** → **Add product**:
   - Ad: `Verkäufer Trainer – 1 Jahr Zugang`
   - Fiyat: `20,00 €`, **One time** (tekrarlayan değil).
   - Kaydedin.
3. Aynı ürün sayfasında **Create payment link** (veya Dashboard → **Payment links** →
   **New**) ile bu ürün için bir ödeme linki oluşturun.
   - **After payment** ayarında "Redirect customers to your website" seçin ve URL'yi:
     `https://<worker-adresiniz>.workers.dev/success?session_id={CHECKOUT_SESSION_ID}`
     olarak girin (worker adresini 3. adımdan sonra öğreneceksiniz — şimdilik
     placeholder bırakıp adım 3'ten sonra buraya geri dönüp güncelleyebilirsiniz).
   - Oluşturulan linki not edin (`https://buy.stripe.com/xxxxx`) — bu, uygulamadaki
     "Satın Al" butonunun gideceği adres.
4. Dashboard → **Developers** → **API keys** → **Secret key**'i kopyalayın
   (`sk_test_...` ile başlayan test anahtarıyla önce test edin, gerçek satışa
   geçince `sk_live_...` ile değiştirirsiniz).
5. Dashboard → **Developers** → **Webhooks** → **Add endpoint**:
   - Endpoint URL: `https://<worker-adresiniz>.workers.dev/webhook`
   - Event: sadece `checkout.session.completed` seçin.
   - Kaydedince gösterilen **Signing secret**'i (`whsec_...`) kopyalayın.

## 2) Cloudflare Worker'ı deploy edin

Bu makinede zaten `wrangler` CLI mevcut; siz kendi bilgisayarınızda/terminalinizde
şunları çalıştırın (önce [nodejs.org](https://nodejs.org)'dan Node.js kurulu olmalı):

```bash
cd backend
npx wrangler login          # tarayıcıda Cloudflare hesabınızla giriş yapın (ücretsiz hesap yeterli)

npx wrangler kv namespace create LICENSES
# Çıktıda görünen id değerini kopyalayın, wrangler.toml içindeki
# "REPLACE_WITH_KV_NAMESPACE_ID" yerine yapıştırın.

npx wrangler secret put STRIPE_SECRET_KEY
# İstediğinde 1. adımdaki Stripe secret key'i yapıştırın (sk_test_... veya sk_live_...)

npx wrangler secret put STRIPE_WEBHOOK_SECRET
# İstediğinde 1. adımdaki webhook signing secret'ı yapıştırın (whsec_...)

npx wrangler deploy
```

Deploy tamamlanınca terminalde şuna benzer bir adres görürsünüz:
`https://verkaeufer-trainer-license.<hesap-adınız>.workers.dev`

Bu tam adresi **not edin** — bir sonraki adımda iki yere yapıştıracaksınız.

## 3) Uygulama dosyasını (`web/ihk_verkaufer_v13.html`) güncelleyin

Dosyada **iki yeri**, az önce not ettiğiniz worker adresiyle güncelleyin —
ikisi de aynı adresi göstermeli:

1. `<head>` içindeki CSP meta etiketinde `connect-src` değeri:
   ```html
   connect-src https://verkaeufer-trainer-license.YOUR-SUBDOMAIN.workers.dev;
   ```
   `YOUR-SUBDOMAIN` kısmını gerçek Cloudflare hesap alt alan adınızla değiştirin.

2. `<script>` içinde, `LICENSE_CONFIG` sabiti:
   ```js
   const LICENSE_CONFIG={
     activateUrl:'https://verkaeufer-trainer-license.YOUR-SUBDOMAIN.workers.dev/activate',
     buyUrl:'https://buy.stripe.com/xxxxx'   // 1. adımdaki Payment Link
   };
   ```

Ardından 1. adıma dönüp Payment Link'in "after payment" yönlendirme URL'sindeki
worker adresinin de doğru olduğunu kontrol edin.

## 4) Test edin

1. Stripe'ı **test modunda** bırakıp (henüz `sk_live_...`'a geçmeden) ödeme linkine
   gidin, Stripe'ın test kart numarasıyla (`4242 4242 4242 4242`, herhangi bir
   gelecek tarih/CVC) ödeme yapın.
2. Yönlendirildiğiniz `/success` sayfasında bir kod görmelisiniz.
3. Uygulamada kilitli bir bölüme dokunup çıkan ekrana bu kodu girin — "Freigeschaltet"
   mesajını görmelisiniz.
4. Her şey çalışıyorsa Stripe'ı **canlı moda** alın: 1. adımdaki secret key'i
   `sk_live_...` ile değiştirin (`npx wrangler secret put STRIPE_SECRET_KEY`),
   yeni bir canlı webhook + canlı Payment Link oluşturup adres/secret'ları
   güncelleyin, `npx wrangler deploy` ile tekrar yayımlayın.

## Notlar

- Kod, satın alma anında **bir kez** internete bağlanır; ondan sonra 1 yıl boyunca
  internet gerekmez (bitiş tarihi cihazda saklanır).
- Kodlar tek kullanıcıya özel değildir — aynı kod başka bir cihazda da (örn. kullanıcı
  telefon değiştirirse) tekrar girilip aktifleştirilebilir, süresi dolana kadar.
- Ücretsiz demo: "Verkauf und Marketing" bölümü + günlük hedefe kadar Rechentrainer'da
  15 ücretsiz soru. Bunu değiştirmek isterseniz `web/ihk_verkaufer_v13.html` içinde
  `DEMO_FREE_CATEGORY_ID` ve `DEMO_CALC_LIMIT` sabitlerini düzenleyin.
- Cloudflare Workers ücretsiz katmanı (günde 100.000 istek) bu iş için fazlasıyla
  yeterlidir; bir maliyet beklemeyin.
