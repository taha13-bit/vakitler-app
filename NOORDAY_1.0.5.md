# Noorday 1.0.8 — sade reklam (19 Aralık 2026)

1.0.7 onaylandı (14 Aralık). Taha'nın kararı (19 Aralık): açılış (app open) reklamı tamamen kaldırıldı; ana sayfa reklam kartı küçültüldü (Medium 320 px → Small 120 px, banner gibi). Banner ve seyrek geçiş reklamı aynen.
- [x] APP_OPEN_ID boş (kimlik yorum satırında duruyor); kart template 'small', yükseklik 120 px
- [x] Sürüm 1.0.8 (index.html 4 yer + pbxproj)
- [ ] Push, TestFlight'ta bak, 1.0.8 incelemeye
- [ ] Ocak ortası: 1.0.9 ile Ramazan ekran görüntüleri + tanıtım metni + In-App Event

---

# Noorday 1.0.7 — reklam kuralları (14 Aralık 2026)

1.0.6 onaylandı (14 Aralık).

IslamHouse (QuranEnc / HadeethEnc) izni, 14 Aralık 2026, Abdullah Radman: reklam olabilir, şartıyla: reklamlar düzgün olacak, Kur'an sayfalarından, dini içerikten ve seslerden uzak duracak, onların metin ve kayıtlarının yanında görünmeyecek. İçerik kullanıcıya ücretsiz kalacak. Bu şartlar bundan sonra her sürümde geçerli.

1.0.7'de yapılanlar:
- [x] Hadis Ansiklopedisi (HadeethEnc, henc_ sayfaları), Ezber ekranı ve Halka da reklamsız ekranlara eklendi
- [x] Kur'an sesi (okuma, liste, ezber) çalarken hiçbir reklam yok: banner gizli, ana sayfa kartı duruyor, geçiş ve açılış reklamı çıkmıyor
- [x] Ana sayfada Günün ayeti / hadisi / duası banner'ın hemen üstüne gelince banner kenara çekiliyor
- [x] Ana sayfa reklam kartı "Bugünün hedefleri"nin üstüne taşındı (ayetle arasında hedefler kartı var)
- [x] Reklam 10 sn içinde gelmezse boş kart kapanıyor, geç gelirse okunan yer kaymadan açılıyor, 3 dk sonra yeniden deneniyor
- [x] Kart her ne olursa olsun banner'ı engelleyemez (try/catch)
- [x] TestFlight reklam günlüğü (Hakkında'da sürüm yazısına 5 dokunuş): kod doğru, Google o cihaza "No ad to show" diyordu. Banner'ın 2 sn'de bir istek atma hatası bulundu ve düzeltildi (20 sn → 2 dk bekleme)
- [x] 1.0.7 (build 32) incelemeye gönderildi: 14 Aralık 2026, 10:38. İnceleme sürerken push yok.

---

# Noorday 1.0.6 — yapılacaklar listesi (13 Aralık 2026)

1.0.5 onaylandı ve yayında (13 Aralık).

## Kodda hazır (TestFlight'ta denenecek)
- [x] Sürüm 1.0.6 (index.html 4 yer + pbxproj)
- [x] Ana sayfada akış içi reklam: "Bugünün hedefleri" kartının altında, kartlar gibi kayan yerel (native) reklam. AdMob eklentisinin kendi NativeAdFeed özelliği (8.4.2), Swift kodu yok. Sayfa/pencere/menü açıkken veya üstü kapanınca gizlenir. Reklam gelmezse kart kapanır, 3 dk sonra tekrar dener. Tema değişince renkleri yenilenir.
  - www/js/capacitor-core.js ve www/js/admob-native.js: @capacitor/core 8.5.0 ve @capacitor-community/admob 8.4.2'nin tarayıcı paketleri. AdMob eklentisi güncellenirse admob-native.js de aynı sürümden yeniden kopyalanmalı.
  - [x] AdMob'da "Noorday Akis" yerel gelişmiş birimi açıldı (13 Aralık), kimliği NATIVE_ID'de
  - [x] TestFlight'ta denendi (13 Aralık, build 28): Google'ın denetleyicisi sorun bulmadı. Gerçek reklama geçildi (NATIVE_TESTING: false)
  - [x] 1.0.6 (build 29) incelemeye gönderildi: 13 Aralık 2026, 16:39.
  - [x] 13 Aralık 17:16: build 29'da gerçek reklam henüz gelmeyince yerinde boş beyaz kart kaldı. Düzeltme: reklam 10 sn içinde gelmezse kart kapanıyor, geç gelirse okunan yeri kaydırmadan açılıyor, 3 dk sonra yeniden deneniyor. Build 29 geri çekilip düzeltmeli build ile yeniden gönderilecek.
  - [ ] Ocak ortası: 1.0.8 ile Ramazan ekran görüntüleri + tanıtım metni + In-App Event (25 Ocak'ta görünür)
- [x] Ramazan boyunca iftar/sahur sayacı ana sayfada vakitlerin hemen altında (Ramazan dışında eski yerinde)
- [x] Oruç serisi: bugün henüz işaretlenmediyse dünkü seriyi sıfır göstermiyor

## Ramazan mağaza malzemeleri (hazır, Ocak ortasında girilecek)
- [x] Tanıtım metni 5 dil (170 karakter içinde)
- [x] In-App Event: ad, kısa ve uzun açıklama 5 dil + kart (1920x1080) ve detay (1080x1920) görselleri. Tarih: 8 Şubat – 9 Mart 2027
- [x] Ramazan ekran görüntüleri 1320x2868, 5 dil x 6 (1.0.6 ile yüklenecek)

---

# Noorday 1.0.5 — yapılacaklar listesi

## Kodda hazır (TestFlight'ta denenecek)
- [x] Ezber bölümü: aralık, ayet başına tekrar, "sıra sende" arası, tümünü tekrar, metni gizle/ipucu, "ezberledim", 1-3-7-14-30-60 gün tekrar takvimi, Namaz Sureleri ve Amme Cüzü ilerlemesi
- [x] Ayet menüsü (⋯): favori, not, buradan ezberle, okuma listesine ekle, kopyala
- [x] Kayıtlı sekmesi: okuma listesi (sırayla dinleme), favori ayetler, notlar, yer imleri
- [x] Kilit ekranında okuma: arka planda çalma, kilit ekranında sure/ayet + ileri/geri/durdur  ← GERÇEK iPHONE'DA MUTLAKA DENE
- [x] Bildirimler: vakit başına melodi, ön hatırlatma sesi, 30/45/60 dk, Güneş hatırlatması
- [x] Canlı kıble: yaklaşma halkası, yön oku ve derece, kıbleye dönünce yeşil + "Kıbledesin"
- [x] Puan isteme (Apple penceresi, güzel anlarda, 60 günde en fazla bir)
- [x] Silip yükleyince dil ekranının görünüp kaybolması düzeltildi (iCloud yedeği aranırken kısa açılış ekranı)
- [x] Karşılama: konum bulununca ilçe + bugünkü 6 vakit + hesaplama yöntemi kartı, ardından vakit vakit bildirim ayarı ve "vakitten önce hatırlat"
- [x] Sürüm 1.0.5

## Kullanıcıdan bekleniyor
- [x] Tebrik fotoğrafları: 112 fotoğraftan 89'u seçildi (yazı, yüz, kilise, Kur'an sayfası olanlar elendi). Toplam: Cuma 22, Kandil 23, Ramazan 22, Kadir 15, Ramazan Bayramı 11, Kurban Bayramı 28, Hicri 13
- [x] Cuma'ya 86 fotoğraf daha eklendi (11 Aralık, 2 parti: 8 + 78). Cuma toplam 108. Elenenler: 6 tekrar, 6 hat/yazı/tabela
- [~] Esselâtü sesi: VAZGEÇİLDİ (11 Aralık). Ücretsiz temiz kayıt yok; ileride istenirse Fiverr'dan stüdyo kaydı sipariş edilebilir.

## Ertelendi (uzun vadeli, unutulmayacak)
- [x] (1.0.6'da yapıldı) Ana sayfada akış içi ikinci reklam (rakipteki gibi kartların arasında): ekranlar kendi içinde kaydığı için native reklam akıcı kaymıyor. Çözüm fikri: WKWebView'ın içteki kaydırma görünümüne (WKChildScrollView) reklamı eklemek; gerçek telefonda birkaç deneme gerekir. 1.0.5 sonrası ayrı bir güncellemede.

## Mağaza
- [x] 1.0.5 (build 26) incelemeye gönderildi: 11 Aralık 2026, 12:12. What's New 5 dil + U.K., inceleme notu kısaltıldı (4000 karakter sınırı)
- [x] 11 Aralık 14:44: build 26 geri çekildi, build 27 (108 Cuma fotoğrafı) 1.0.5 olarak yeniden incelemeye gönderildi. Waiting for Review
- [x] What's New 5 dilde (Ezber, kilit ekranı, bildirimler, kıble)
- [ ] Ramazan tanıtım metni (onaysız değişir, yeni build gerekmez): Ocak ortası
- [ ] Ramazan ekran görüntüleri: Ocak ortasında, bir sonraki sürümle (ekran görüntüleri sadece yeni sürüm gönderilirken değişir)
- [x] App Privacy değişmiyor (yeni veri toplanmıyor; her şey cihazda / iCloud'da)
- [x] 1.0.4 yayına çıkmadan 1.0.5 incelemeye gönderilmez

## Takvim / hatırlatmalar
- [x] 1.0.5 onayı (13 Aralık)
- [ ] DSA doğrulaması: 18 Aralık'a kadar sonuç yoksa Apple'a yaz
- [ ] Ramazan tanıtım metni: Ocak ortası (Ramazan ~8 Şubat 2027)
- [ ] Ramazan In-App Event (Uygulama İçi Etkinlik, "Ramazan 2027" kartı): Ocak ortası, sürümden bağımsız gönderilir
- [ ] Ramazan ekran görüntüleri + küçük 1.0.6: Ocak ortası
- [ ] Çin uyumluluğu: 31 Ocak 2027 (en kolayı Çin'i satış ülkelerinden çıkarmak)
