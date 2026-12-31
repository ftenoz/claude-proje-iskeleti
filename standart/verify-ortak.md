# Doğrulamanın ortak kuralları

Bu dosya `ftenoz/claude-proje-iskeleti` reposundan kopyalanır; burada değiştirme, CI farkı yakalar. Uygulamayı açma, roller, senaryo ve rapor şablonu bu klasördeki `SKILL.md` içindedir. İkisi çelişirse `SKILL.md` geçerlidir.

Testlerin yeşil olması yetmez: değişikliği yerelde açılan uygulamada kullanıcı gibi dene, bozmaya çalış, kanıtıyla raporla. Yalnız yerelde ve kurgusal veriyle çalış; canlıya gitme.

## Denemeden önce

- `git diff origin/main...HEAD` ve commit'lenmemiş değişikliklerle neyin değiştiğini oku.
- Değişen her alanı kullanan diğer yerleri `grep` ile bul; onları da senaryoya kat.
- Beklenen davranışı `docs/superpowers/specs/` ve `docs/DECISIONS.md` içinden al. Değişiklik yazılı kurala aykırıysa raporda söyle.

## Her değişiklikte dene

1. **Asıl akış:** değişikliğin vaat ettiği şey, baştan sona, arayüzden.
2. **Kalıcılık:** kaydettikten sonra sayfayı yenile; değer duruyor mu?
3. **Akışın devamı:** işlemden sonra kaydı sonuca kadar götür.
4. **Zorlamalar:** `SKILL.md` tablosunda değişikliğe uyan satırların bütün maddeleri.
   - Form değiştiyse: boş, sınır, en uzun metin, Türkçe karakter (İ/ı/ş), çift tıklama.
   - Yetki ya da yeni uç nokta varsa: yetkisiz rolle hem sayfa hem doğrudan API isteği.
   - Hata düzeltmesiyse: hatayı önce eski kodda (`origin/main`, ayrı çalışma ağacı) üret, sonra düzeldiğini gör.
5. **Görünüm:** ekran değiştiyse masaüstü ve telefonda çalıştır, her görüntüyü açıp bak.
6. **Sessiz hatalar:** tarayıcı ve sunucu günlüğündeki hata satırlarını açıkla.

## Raporlarken

- Sonuç `GEÇTİ`, `KALDI` ya da `DENENEMEDİ` olur. `KALDI` ise hatayı üreten en kısa adımları yaz; PR birleştirilmez.
- Şablonun hiçbir satırını atlama. Yapılmayanı "yapılmadı: <neden>" diye yaz.
- Kalıcı değeri olan senaryoyu otomatik teste çevir.
- Bu doğrulama otomatik testlerin ve CI'ın yerine geçmez.
