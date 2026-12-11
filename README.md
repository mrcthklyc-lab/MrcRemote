# MrcRemote

Açık kaynak [RustDesk](https://github.com/rustdesk/rustdesk) altyapısı üzerine kurulmuş, **MrcRemote** markalı Windows uzaktan masaüstü derleme ve paketleme deposudur.

## Klasör Yapısı

- `assets/` — MrcRemote uygulama ikonları (`icon.ico`, `icon.png`, `icon_128x128.png`, `icon_32x32.png`)
- `scripts/rebrand.py` — RustDesk kaynak kodunda uygulama adı, Windows dosya bilgileri, pencere başlığı, ikonlar ve isteğe bağlı sunucu ayarlarını güncelleyen script
- `installer/mrcremote.iss` — Türkçe/İngilizce destekli Windows kurulum paketi (`MrcRemote-Setup.exe`) Inno Setup betiği
- `.github/workflows/build-windows.yml` — GitHub Actions üzerinde otomatik Windows derleme iş akışı

## GitHub Üzerinden Tek Tıkla `.exe` Derleme

1. GitHub hesabında **`MrcRemote`** adında yeni bir depo (repository) oluştur.
2. Bu klasördeki tüm dosya ve alt klasörleri (`.github/`, `assets/`, `installer/`, `scripts/`, `README.md`) yeni depona yükle.
3. *(İsteğe Bağlı — Kendi Sunucun Varsa)* Depoda **Settings → Secrets and variables → Actions → New repository secret** yolundan şu iki değeri ekle:
   - `RENDEZVOUS_SERVER` → Kendi `hbbs` sunucu IP veya alan adın
   - `RS_PUB_KEY` → Sunucunun `id_ed25519.pub` anahtarı
4. Depoda **Actions** sekmesine gir → **Build MrcRemote Windows** iş akışını seç → **Run workflow** butonuna tıkla.
5. Derleme tamamlandığında sayfanın altındaki **Artifacts** bölümünden **`MrcRemote-Windows`** paketini indir:
   - `MrcRemote-Setup.exe` — Windows kurulum sihirbazı (Türkçe/İngilizce)
   - `MrcRemote-Portable.exe` / `portable/` — Kurulumsuz taşınabilir sürüm

## Lisans Notu

Bu proje açık kaynak **RustDesk** (AGPL-3.0) altyapısını kullanır. Dağıtım yaparken AGPL-3.0 lisans koşullarına uygun şekilde kaynak kodu erişilebilir tutmayı unutmayın.
