# EcKi Fotoğraf — web sitesi taslağı

Düğün, nişan, kına, özel gün ve etkinlik çekimleri için tek sayfalık web sitesi taslağı.

## Çalıştırma

`index.html`'i tarayıcıda açmanız yeterli. `hero.jpg`, `hero-sm.jpg`, `config.js` ve simge dosyaları aynı klasörde durmalı.

Site iki modda çalışır:

- **Deneme modu:** `config.js` boşken bu mod çalışır. Randevular, yorumlar ve fotoğraflar yalnızca o tarayıcıda saklanır. Panel şifresi `1234`, deneme yorum kodu `ECK-DEMO`'dur.
- **Supabase modu:** `config.js` doldurulunca bu mod çalışır. Üyelik, ortak veritabanı ve fotoğraf depolama açılır; panel yönetici hesabıyla açılır.

## Supabase kurulumu (ücretsiz)

1. https://supabase.com adresinde ücretsiz hesap açın ve **New project** ile bir proje oluşturun. Bölge olarak Avrupa'yı seçin, örneğin Frankfurt.
2. Sol menüden **SQL Editor > New query** açın. [`supabase/schema.sql`](supabase/schema.sql) dosyasının tamamını yapıştırıp **Run** deyin. Betik tabloları, güvenlik kurallarını ve `arsiv` fotoğraf klasörünü oluşturur.
3. **Authentication > Sign In / Providers > Email** ayarında e-posta girişi açık olmalı. Test sırasında doğrulama e-postasıyla uğraşmamak için **Confirm email** seçeneğini kapatabilirsiniz.
4. **Authentication > URL Configuration** ayarında **Site URL** alanına sitenizin adresini yazın, örneğin `https://ruickof.github.io/ECK-_Web/`.
5. **Project Settings > API** sayfasından **Project URL** ve **anon public** anahtarını kopyalayıp `config.js` içine yazın. `service_role` anahtarını asla yazmayın.
6. Sitede kendi e-postanızla **Giriş Yap / Üye Ol** menüsünden üye olun. Sonra SQL Editor'da şunu çalıştırarak kendinizi yönetici yapın:

   ```sql
   update public.profiles set role = 'admin'
     where id = (select id from auth.users where email = 'sizin@e-postaniz.com');
   ```

7. Sayfanın sonundaki **Yönetim paneli** linkinden aynı e-posta ve şifreyle giriş yapın.

## Sayfada neler var

- **Üst bölüm:** Animasyonlu EcKi logosu, hamburger menü ve "Randevu Al" butonu.
- **Hizmetlerimiz:** Mumlu, balonlu masa görselinin üzerinde beş hizmet kartı.
- **Arşiv:** Kategoriye göre süzülebilen galeri.
- **Randevu formu:**
  - İl ve ilçe seçimi (81 il, 973 ilçe).
  - Saatlik dilimlerden saat aralığı seçimi.
  - Geçmiş tarih ve 2 yıldan ileri tarih engeli.
- **Müşteri yorumları:** Yorum yazmak, etkinlikten sonra verilen yorum koduyla açılır.
- **Üyelik (isteğe bağlı):** E-posta ve şifreyle üye olunur. Üyeler "Hesabım" bölümünde randevularını, durumlarını ve yorum kodlarını görür.
- **İletişim** bölümü ve **yönetim paneli**: randevular, yorum onayı ve arşive fotoğraf ekleme.

## Taslağa özel notlar

Bunlar yayına almadan önce değiştirilmelidir.

- **Deneme modu:** Panel şifresi `1234` ve deneme kodu `ECK-DEMO` yalnızca deneme modunda geçerlidir. Supabase modunda ikisi de kapalıdır.
- **Kodlar:** Randevu kodu (`RND-XXXX`) ile yorum kodu (`ECK-XXXX`) birbirinden ayrıdır. Yorum kodu, panelde çekim "Tamamlandı" yapılınca oluşur. Supabase modunda bu kontroller sunucuda yapılır.
- **Kod denemeleri:** Yorum kodu denemeleri şu an yalnızca tarayıcıda sınırlandırılıyor (5 yanlışta 60 saniye). Gerçek kullanımda sunucu tarafında da bir sınır eklenmelidir.
- **Örnek içerik:** İletişim bilgileri örnektir. Arşivdeki görseller örnek çizimlerdir.
- **Ana görsel:** Ana ekran görseli (`hero.jpg`) bilgisayarda oluşturulmuş bir sahnedir, gerçek bir fotoğraf değildir.

## Üçüncü taraf içerik

- **Yazı tipleri:** Barlow, Cinzel, Cormorant Garamond, Playfair Display ve Carlito, Google Fonts üzerinden yüklenir. Hepsi SIL Open Font License altındadır. Logodaki "EcKi" yazısı, Playfair Display Italic harf şekilleri üzerinden düzenlenmiş bir çizimdir.
- **Supabase istemcisi:** `@supabase/supabase-js` 2.119.2 (MIT lisanslı), yalnızca Supabase modunda jsDelivr üzerinden yüklenir.
- **İl/ilçe listesi:** [turkey-neighbourhoods](https://www.npmjs.com/package/turkey-neighbourhoods) paketinden (v4.0.3) alınmıştır. Lisans metni aşağıdadır:

```
MIT License

Copyright (c) 2020 Murat Gözel

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
