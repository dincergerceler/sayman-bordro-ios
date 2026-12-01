import 'dart:convert';
import 'dart:io';
import '../models/bordro_models.dart';

class ExcelTarifeSonucu {
  final bool basarili;
  final bool iptalEdildi;
  final String? hataMesaji;
  final String donemBasligi;
  final double katsayi;
  final List<TarifeKalemi> kalemler;

  const ExcelTarifeSonucu({
    required this.basarili,
    this.iptalEdildi = false,
    this.hataMesaji,
    this.donemBasligi = '',
    this.katsayi = 0,
    this.kalemler = const [],
  });
}

class ExcelIceAktarServisi {
  /// PowerShell betigini UTF-16LE Base64 (-EncodedCommand) olarak calistirir.
  /// Turkce karakter ve tirnak sorunlarini tamamen ortadan kaldirir.
  static Future<ProcessResult> _powershellCalistir(
    String script, {
    bool sta = false,
  }) async {
    final List<int> utf16leBytes = <int>[];
    for (final int unit in script.codeUnits) {
      utf16leBytes.add(unit & 0xFF);
      utf16leBytes.add((unit >> 8) & 0xFF);
    }
    final String encoded = base64Encode(utf16leBytes);

    final List<String> args = [
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      if (sta) '-STA',
      '-EncodedCommand',
      encoded,
    ];

    return Process.run(
      'powershell',
      args,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
  }

  /// Windows dosya secici ile .xls veya .xlsx secer ve Excel COM ile okuyup
  /// GSB tarife listesine donusturur.
  static Future<ExcelTarifeSonucu> exceldenTarifeYukle() async {
    if (!Platform.isWindows) {
      return const ExcelTarifeSonucu(
        basarili: false,
        hataMesaji: 'Excel içe aktarma özelliği yalnızca Windows üzerinde çalışır.',
      );
    }

    try {
      final String? dosyaYolu = await _windowsDosyaSec();
      if (dosyaYolu == null || dosyaYolu.trim().isEmpty) {
        return const ExcelTarifeSonucu(basarili: false, iptalEdildi: true);
      }

      final List<List<String>> satirlar = await _excelSatirlariniOku(dosyaYolu);
      if (satirlar.isEmpty) {
        return const ExcelTarifeSonucu(
          basarili: false,
          hataMesaji:
              'Excel dosyası açıldı ancak içinde okunabilir satır bulunamadı.',
        );
      }

      return _gsbTablosunuAyristir(satirlar, dosyaYolu);
    } catch (e) {
      return ExcelTarifeSonucu(
        basarili: false,
        hataMesaji: 'Excel okunurken hata oluştu: $e',
      );
    }
  }

  static Future<String?> _windowsDosyaSec() async {
    final String tempSecimYolu =
        '${Directory.systemTemp.path}${Platform.pathSeparator}gsb_secim_${DateTime.now().microsecondsSinceEpoch}.txt';
    final String guvenliOut = tempSecimYolu.replaceAll("'", "''");

    final String psScript = '''
Add-Type -AssemblyName System.Windows.Forms
\$dialog = New-Object System.Windows.Forms.OpenFileDialog
\$dialog.Title = "GSB Ücret Tablosu Excel Dosyasını Seçin"
\$dialog.Filter = "Excel Dosyaları (*.xls;*.xlsx)|*.xls;*.xlsx|Tüm Dosyalar (*.*)|*.*"
\$dialog.Multiselect = \$false
if (\$dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
    [System.IO.File]::WriteAllText('$guvenliOut', \$dialog.FileName, [System.Text.Encoding]::UTF8)
}
''';

    final ProcessResult sonuc = await _powershellCalistir(psScript, sta: true);
    if (sonuc.exitCode != 0) {
      throw Exception(sonuc.stderr.toString().trim());
    }

    final File outFile = File(tempSecimYolu);
    if (!await outFile.exists()) return null;

    try {
      final String yol = (await outFile.readAsString(encoding: utf8)).trim();
      return yol.isEmpty ? null : yol;
    } finally {
      if (await outFile.exists()) {
        await outFile.delete();
      }
    }
  }

  static Future<List<List<String>>> _excelSatirlariniOku(
      String dosyaYolu) async {
    final String zaman = DateTime.now().microsecondsSinceEpoch.toString();
    final String uzanti =
        dosyaYolu.toLowerCase().endsWith('.xlsx') ? '.xlsx' : '.xls';
    final String tempExcelYolu =
        '${Directory.systemTemp.path}${Platform.pathSeparator}gsb_src_$zaman$uzanti';
    final String tempJsonYolu =
        '${Directory.systemTemp.path}${Platform.pathSeparator}gsb_out_$zaman.json';

    // Dosyayi gecici klasore kopyala (Korunan Gorunum / kilitli dosya sorununu asmak icin)
    await File(dosyaYolu).copy(tempExcelYolu);

    final String guvenliExcel = tempExcelYolu.replaceAll("'", "''");
    final String guvenliJson = tempJsonYolu.replaceAll("'", "''");

    final String psScript = '''
\$ErrorActionPreference = 'Stop'
Unblock-File -Path '$guvenliExcel' -ErrorAction SilentlyContinue
\$excel = \$null
\$wb = \$null
try {
    \$excel = New-Object -ComObject Excel.Application
    \$excel.Visible = \$false
    \$excel.DisplayAlerts = \$false
    \$wb = \$excel.Workbooks.Open('$guvenliExcel', 0, \$true)
    \$ws = \$wb.Worksheets.Item(1)
    \$used = \$ws.UsedRange
    \$startRow = \$used.Row
    \$startCol = \$used.Column
    \$rowCount = \$used.Rows.Count
    \$colCount = [Math]::Min(\$used.Columns.Count, 8)
    \$rows = New-Object System.Collections.ArrayList
    for (\$r = 0; \$r -lt \$rowCount; \$r++) {
        \$rowVals = @()
        for (\$c = 0; \$c -lt \$colCount; \$c++) {
            \$val = \$ws.Cells.Item(\$startRow + \$r, \$startCol + \$c).Value2
            if (\$null -eq \$val) {
                \$rowVals += ""
            } else {
                \$rowVals += [string]\$val
            }
        }
        [void]\$rows.Add(\$rowVals)
    }
    \$json = ConvertTo-Json -InputObject \$rows -Depth 4 -Compress
    [System.IO.File]::WriteAllText('$guvenliJson', \$json, [System.Text.Encoding]::UTF8)
} finally {
    if (\$null -ne \$wb) { \$wb.Close(\$false) | Out-Null }
    if (\$null -ne \$excel) { \$excel.Quit() | Out-Null }
    if (\$null -ne \$excel) { [System.Runtime.Interopservices.Marshal]::ReleaseComObject(\$excel) | Out-Null }
}
''';

    try {
      final ProcessResult sonuc = await _powershellCalistir(psScript);
      if (sonuc.exitCode != 0) {
        final String err = sonuc.stderr.toString().trim();
        throw Exception(
          err.isEmpty
              ? 'Excel başlatılamadı. Bilgisayarınızda Microsoft Excel yüklü olmalıdır.'
              : err,
        );
      }

      final File jsonFile = File(tempJsonYolu);
      if (!await jsonFile.exists()) {
        throw Exception('Excel verisi geçici dosyaya aktarılamadı.');
      }

      final String cikti = (await jsonFile.readAsString(encoding: utf8)).trim();
      if (cikti.isEmpty) return [];

      final dynamic decoded = jsonDecode(cikti);
      if (decoded is! List) return [];

      final List<List<String>> satirlar = [];
      for (final item in decoded) {
        if (item is List) {
          satirlar.add(item.map((e) => (e ?? '').toString().trim()).toList());
        }
      }
      return satirlar;
    } finally {
      final f1 = File(tempExcelYolu);
      if (await f1.exists()) {
        try {
          await f1.delete();
        } catch (_) {}
      }
      final f2 = File(tempJsonYolu);
      if (await f2.exists()) {
        try {
          await f2.delete();
        } catch (_) {}
      }
    }
  }

  static double? _sayiOku(String metin) {
    if (metin.trim().isEmpty) return null;
    final String temiz = metin.trim().replaceAll(',', '.');
    return double.tryParse(temiz);
  }

  static int? _tamSayiOku(String metin) {
    final double? d = _sayiOku(metin);
    if (d == null) return null;
    return d.round();
  }

  static String _trBuyuk(String s) {
    return s
        .replaceAll('i', 'İ')
        .replaceAll('ı', 'I')
        .replaceAll('ğ', 'Ğ')
        .replaceAll('ü', 'Ü')
        .replaceAll('ş', 'Ş')
        .replaceAll('ö', 'Ö')
        .replaceAll('ç', 'Ç')
        .toUpperCase();
  }

  static String _unvanDuzenle(String ham) {
    final String b = _trBuyuk(ham.trim());
    if (b == 'ULUSLARARASI HAKEM') return 'Uluslararası Hakem';
    if (b == 'ULUSAL HAKEM') return 'Ulusal Hakem';
    if (b == 'İL HAKEMİ' || b == 'IL HAKEMI') return 'İl Hakemi';
    if (b == 'ADAY HAKEM') return 'Aday Hakem';
    return ham.trim();
  }

  static ExcelTarifeSonucu _gsbTablosunuAyristir(
    List<List<String>> satirlar,
    String dosyaYolu,
  ) {
    String donemBasligi = '';
    double bulunanKatsayi = 0.0;

    // 1. Donem tarihini bul (dd.MM.yyyy)
    final RegExp tarihRegex = RegExp(r'\b\d{2}\.\d{2}\.\d{4}\b');
    for (int i = 0; i < satirlar.length && i < 6; i++) {
      final String birlesik = satirlar[i].join(' ');
      final Match? eslesme = tarihRegex.firstMatch(birlesik);
      if (eslesme != null) {
        donemBasligi = '${eslesme.group(0)} ÜCRET TABLOSU';
        break;
      }
    }
    if (donemBasligi.isEmpty) {
      final String dosyaAdi = dosyaYolu.split(Platform.pathSeparator).last;
      donemBasligi = dosyaAdi
          .replaceAll(RegExp(r'\.(xls|xlsx)$', caseSensitive: false), '')
          .toUpperCase();
    }

    // 2. Satirlari gezerek GSB ve Kurum Disi kayitlarini eslestir
    bool gsbModu = true;
    BordroKategorisi aktifKategori = BordroKategorisi.personel;
    String aktifGrup = '3 Sayılı Tablo - Müsabaka Görevlileri';

    final Map<String, TarifeKalemi> harita = {};
    final List<String> siraAnahtarlari = [];

    for (final satir in satirlar) {
      if (satir.isEmpty) continue;
      final String col0 = satir[0].trim();
      if (col0.isEmpty) continue;

      final String upper0 = _trBuyuk(col0.replaceAll(RegExp(r'\s+'), ' '));

      if (upper0.contains('KURUM DIŞI') || upper0.contains('KURUM DISI')) {
        gsbModu = false;
        if (upper0.contains('HAKEM')) {
          aktifKategori = BordroKategorisi.hakem;
        } else {
          aktifKategori = BordroKategorisi.personel;
          aktifGrup = '3 Sayılı Tablo - Müsabaka Görevlileri';
        }
        continue;
      }

      if (upper0.contains('GENÇLİK VE SPOR') ||
          upper0.contains('GENCLIK VE SPOR')) {
        gsbModu = true;
        if (upper0.contains('HAKEM') ||
            upper0.contains('FEDERASYON') ||
            upper0.contains('OKUL SPORLARI')) {
          aktifKategori = BordroKategorisi.hakem;
        } else {
          aktifKategori = BordroKategorisi.personel;
          aktifGrup = '3 Sayılı Tablo - Müsabaka Görevlileri';
        }
        continue;
      }

      if (upper0.startsWith('FEDERASYON VE OKUL SPORLARI')) {
        gsbModu = false;
        aktifKategori = BordroKategorisi.hakem;
        continue;
      }

      if (upper0.contains('3 SAYILI TABLO')) {
        aktifKategori = BordroKategorisi.personel;
        aktifGrup = '3 Sayılı Tablo - Müsabaka Görevlileri';
        continue;
      }

      if (upper0.contains('4 SAYILI TABLO')) {
        aktifKategori = BordroKategorisi.hakem;
        if (upper0.contains('BAŞ HAKEM') || upper0.contains('BAS HAKEM')) {
          aktifGrup = 'Yerel Lig (4 Sayılı Tablo) - Takım Sporları Baş Hakem';
        } else if (upper0.contains('YARDIMCI') || upper0.contains('MASA')) {
          aktifGrup =
              'Yerel Lig (4 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi';
        } else {
          aktifGrup = 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi';
        }
        continue;
      }

      if (upper0.contains('5 SAYILI TABLO') ||
          upper0.contains('5 SAYLI TABLO')) {
        aktifKategori = BordroKategorisi.hakem;
        if (upper0.contains('BAŞ HAKEM') || upper0.contains('BAS HAKEM')) {
          aktifGrup =
              'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Baş Hakem';
        } else if (upper0.contains('YARDIMCI') || upper0.contains('MASA')) {
          aktifGrup =
              'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi';
        } else {
          aktifGrup =
              'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Ferdi Sporlar';
        }
        continue;
      }

      if (upper0.contains('6 SAYILI TABLO')) {
        aktifKategori = BordroKategorisi.hakem;
        if (upper0.contains('BAŞ HAKEM') || upper0.contains('BAS HAKEM')) {
          aktifGrup = 'Halk Oyunları (6 Sayılı Tablo) - Baş Hakem Yarışmaları';
        } else {
          aktifGrup =
              'Halk Oyunları (6 Sayılı Tablo) - Değerlendirme, Süre, Yazı ve Yardımcı Hakem';
        }
        continue;
      }

      if (upper0.contains('GÖSTERGE') ||
          upper0.contains('G Ö R E V') ||
          upper0.contains('YEREL LİG')) {
        continue;
      }

      if (col0 == '0.2' || col0 == '0,2' || col0 == '0.27' || col0 == '0,27') {
        continue;
      }

      if (satir.length < 4) continue;
      final int? gosterge = _tamSayiOku(satir[1]);
      final double? katsayi = _sayiOku(satir[2]);
      final double? brut = _sayiOku(satir[3]);

      if (gosterge == null || katsayi == null || brut == null) continue;

      if (bulunanKatsayi == 0.0 && katsayi > 0) {
        bulunanKatsayi = katsayi;
      }

      final String unvan = _unvanDuzenle(col0);
      final String anahtar = '${aktifKategori.name}|$aktifGrup|$unvan';

      if (!harita.containsKey(anahtar)) {
        siraAnahtarlari.add(anahtar);
        harita[anahtar] = TarifeKalemi(
          id: 'xl_${siraAnahtarlari.length}',
          kategori: aktifKategori,
          grupBasligi: aktifGrup,
          unvan: unvan,
          gsbGosterge: gsbModu ? gosterge : 0,
          kurumDisiGosterge: gsbModu ? 0 : gosterge,
          gsbBrut: gsbModu ? yuvarlaKurus(brut) : 0.0,
          kurumDisiBrut: gsbModu ? 0.0 : yuvarlaKurus(brut),
        );
      } else {
        final mevcut = harita[anahtar]!;
        if (gsbModu) {
          mevcut.gsbGosterge = gosterge;
          mevcut.gsbBrut = yuvarlaKurus(brut);
        } else {
          mevcut.kurumDisiGosterge = gosterge;
          mevcut.kurumDisiBrut = yuvarlaKurus(brut);
        }
      }
    }

    final List<TarifeKalemi> sonucListe =
        siraAnahtarlari.map((k) => harita[k]!).toList();

    if (sonucListe.isEmpty) {
      return const ExcelTarifeSonucu(
        basarili: false,
        hataMesaji:
            'Excel dosyasında GSB ücret tablosu formatına uygun satır bulunamadı.',
      );
    }

    return ExcelTarifeSonucu(
      basarili: true,
      donemBasligi: donemBasligi,
      katsayi: bulunanKatsayi > 0 ? bulunanKatsayi : 1.575512,
      kalemler: sonucListe,
    );
  }
}
