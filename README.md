# EcKi Fotoğraf — web sitesi taslağı

Düğün, nişan, kına, özel gün ve etkinlik çekimleri için tek sayfalık web sitesi taslağı.

## Çalıştırma

Kurulum gerekmez. `index.html` dosyasını tarayıcıda açmanız yeterli. `hero.jpg` ve `hero-sm.jpg` aynı klasörde durmalı.

## Sayfada neler var

- **Üst bölüm:** Animasyonlu EcKi logosu, hamburger menü ve "Randevu Al" butonu.
- **Hizmetlerimiz:** Mumlu, balonlu masa görselinin üzerinde beş hizmet kartı.
- **Arşiv:** Kategoriye göre süzülebilen galeri.
- **Randevu formu:**
  - İl ve ilçe seçimi (81 il, 973 ilçe).
  - Saatlik dilimlerden saat aralığı seçimi.
  - Geçmiş tarih ve 2 yıldan ileri tarih engeli.
- **Müşteri yorumları:** Yorum yazmak, etkinlikten sonra verilen yorum koduyla açılır.
- **İletişim** bölümü ve **yönetim paneli**: randevular, yorum onayı ve arşive fotoğraf ekleme.

## Taslağa özel notlar

Bunlar yayına almadan önce değiştirilmelidir.

- **Veri saklama:** Randevular, yorumlar ve yüklenen fotoğraflar yalnızca tarayıcının yerel depolamasında (localStorage) tutulur. Başka bir cihazdan görünmezler. Gerçek kullanım için bir sunucu ve veritabanı gerekir.
- **Yönetim paneli:** Panel şifresi `1234`'tür. Yayından önce gerçek bir kullanıcı girişiyle değiştirilmelidir.
- **Deneme kodu:** `ECK-DEMO`, yorum akışını denemek için eklenmiş bir koddur. Yayından önce kaldırılmalıdır.
- **Kodların kontrolü:** Randevu kodu (`RND-XXXX`) ile yorum kodu (`ECK-XXXX`) birbirinden ayrıdır. Yorum kodu, panelde çekim "Tamamlandı" yapılınca oluşur. Bu kontrol şu an tarayıcıda yapılıyor; yayında sunucuda yapılmalıdır.
- **Örnek içerik:** İletişim bilgileri örnektir. Arşivdeki görseller örnek çizimlerdir.
- **Ana görsel:** Ana ekran görseli (`hero.jpg`) bilgisayarda oluşturulmuş bir sahnedir, gerçek bir fotoğraf değildir.

## Üçüncü taraf içerik

- **Yazı tipleri:** Barlow, Cinzel, Cormorant Garamond, Playfair Display ve Carlito, Google Fonts üzerinden yüklenir. Hepsi SIL Open Font License altındadır. Logodaki "EcKi" yazısı, Playfair Display Italic harf şekilleri üzerinden düzenlenmiş bir çizimdir.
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
