# Receipts to PDF

A small macOS app: put receipt `.zip` files (or `.html` files) in a folder, double-click the app, and get PDFs in a `PDFs` folder next to them.

## Download

Get **`dist/Receipts to PDF.zip`** (works on Intel and Apple Silicon Macs).

## Use

1. Unzip, and put **Receipts to PDF.app** in a folder (e.g. `receipts` on the Desktop).
2. Put your downloaded receipt zips in the same folder.
3. Double-click the app. PDFs appear in `PDFs/`, named after the HTML file inside each zip.

Files that already have a PDF are skipped; originals are never changed.

### First launch

The app is not signed with a paid Apple developer account, so macOS warns about it.
Right-click the app > Open > Open. On newer macOS (Sequoia): System Settings > Privacy & Security > "Open Anyway" (needs the Mac's administrator password).

### Türkçe

1. Zip'i aç, **Receipts to PDF** uygulamasını bir klasöre (ör. Masaüstünde `faturalar`) taşı.
2. Fatura zip dosyalarını aynı klasöre koy.
3. Uygulamaya çift tıkla. PDF'ler `PDFs` klasöründe çıkar.

İlk açılışta: sağ tık > **Aç** > **Aç**. Olmazsa Sistem Ayarları > Gizlilik ve Güvenlik > **Yine de Aç** (yönetici parolası gerekir).

## Build from source

```
swiftc -O html2pdf.swift -o html2pdf        # WebKit-based HTML -> PDF helper
osacompile -o "Receipts to PDF.app" app.applescript
cp convert.sh html2pdf "Receipts to PDF.app/Contents/Resources/"
cp AppIcon.icns "Receipts to PDF.app/Contents/Resources/applet.icns"
codesign --force --deep -s - "Receipts to PDF.app"
```

`convert.sh` does the zip handling, `html2pdf.swift` renders with WebKit (the engine Safari uses).
