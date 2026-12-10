# Noorday — yapılanlar ve durum (8 Aralık 2026)

## Sürümler
- 1.0, 1.0.1, 1.0.2 yayında. 1.0.2 = iCloud yedek, güncelleme mesajı, Kur'an okuma iyileştirmeleri.
- 1.0.3 (build 23): 9 Aralık'ta onaylandı ve yayında.
- 1.0.4 (hazırlanıyor): Zikirmatik Sonraki/Bitir, okuma hızı + tekrar + gece modu düğmesi, Medine Mushafı sayfa görünümü (KFGQPC Hafs v22 fontu ve sayfa düzeni), Halka (iCloud ortak veritabanı, noorday:// link), banner boşluğu 16px.
  - Web Audio ile kesintisiz tilavet, önceki/sonraki ayet düğmeleri
  - Yeni banner kimliği, tam ekran reklam kuralları gevşetildi
  - Açılış reklamı eklendi
  - 50 reklam ağı (SKAdNetwork) eklendi, izin mesajları 5 dilde
- Xcode: 26.6 (codemagic.yaml). Beta Xcode kullanma.
- Sürüm numarası: project.pbxproj içinde MARKETING_VERSION (4 yer) ve index.html'de APP_VERSION.

## Reklam kimlikleri (AdMob)
- Uygulama: ca-app-pub-5985830125381013~1352528856
- Banner: ca-app-pub-5985830125381013/5554949009
- Tam ekran (geçiş): ca-app-pub-5985830125381013/3783251077
- Açılış (Noorday Acilis): ca-app-pub-5985830125381013/4782204643

## Reklam kuralları
- Banner: altta, Kur'an ve ibadet ekranlarında gizli. Reklam gelmezse 20 sn sonra tekrar istenir.
- Tam ekran: Menü'den açılan her 2. sayfada bir.
  - Açılıştan sonraki ilk 1 dk'da çıkmaz, iki reklam arası en az 3 dk.
  - Vakitten 15 dk önce ve sonra çıkmaz.
  - İbadet sayfaları, Ayarlar ve Alarmlar hariç.
- Açılış: uygulama açılınca ya da arka plandan dönünce gösterilir. İki açılış reklamı arası en az 30 dk.
  - Bildirimden açılınca, vakitten 15 dk önce ve sonra, ibadet ekranlarında ve ilk kurulumda çıkmaz.

## AdMob ayarları
- app-ads.txt: taha13-bit.github.io/app-ads.txt (doğrulandı)
- GDPR (Avrupa) mesajı: yayında, Noorday, 7 dil
- Engelleme kontrolleri: kumar, alkol, flört, din, cinsellik, siyaset vb. engelli
- Ödeme eşiği: 200 TL

## Bekleyenler
- DSA tüccar doğrulaması: incelemede (4 Aralık'tan beri). 18 Aralık'a kadar sonuç gelmezse Apple destek.
- 10 Aralık: AdMob → Raporlar → Biçim ile banner doluluğuna bak.
- Kendi reklamlarına asla tıklama (8 Aralık'ta 2 tıklama göründü).
- Çin uyarıları (App Compliance): son tarih 31 Ocak 2027, sadece Çin'de yayın için.

## Halka kurulumu (1.0.4)
- iCloud konteyneri: iCloud.com.vakitler.app (CloudKit, public database)
- Kayıt türleri: Halka (title, kind, total, owner, ownerUid) ve HalkaPart (halka, part, name, uid, done)
- Kayıt adları: h_KOD ve p_KOD_N (sorgu/indeks gerekmez)
- Paylaşım linki: https://taha13-bit.github.io/halka/?c=KOD → noorday://halka/KOD
- App Store alt başlık önerileri: EN "Azan, Quran, Ramadan & Duas", TR "Ezan Vakti, Kuran ve İmsakiye", DE "Gebetszeiten, Koran & Qibla", FR "Adhan, Coran, Ramadan & Duas", AR "الأذان والقرآن وإمساكية رمضان"
