import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../data/varsayilan_veriler.dart';
import '../models/bordro_models.dart';
import '../services/belge_cikti_servisi.dart';
import '../utils/turkce_buyuk_harf_formatter.dart';

class TarifeEkrani extends StatefulWidget {
  final List<TarifeKalemi> tarifeKalemleri;
  final String donemBasligi;
  final double katsayi;
  final double damgaOraniBinde;
  final void Function(double yeniKatsayi) onKatsayiDegisti;
  final void Function(double yeniOran) onDamgaOraniDegisti;
  final void Function(String yeniDonemBasligi, double yeniKatsayi)
      onGuncelTabloEkle;
  final void Function(
    String yeniDonemBasligi,
    double yeniKatsayi,
    List<TarifeKalemi> yeniKalemler,
  ) onExceldenTabloYuklendi;
  final VoidCallback onListeyiSil;
  final VoidCallback onGuncelle;

  const TarifeEkrani({
    super.key,
    required this.tarifeKalemleri,
    required this.donemBasligi,
    required this.katsayi,
    required this.damgaOraniBinde,
    required this.onKatsayiDegisti,
    required this.onDamgaOraniDegisti,
    required this.onGuncelTabloEkle,
    required this.onExceldenTabloYuklendi,
    required this.onListeyiSil,
    required this.onGuncelle,
  });

  @override
  State<TarifeEkrani> createState() => _TarifeEkraniState();
}

class _TarifeEkraniState extends State<TarifeEkrani> {
  late final TextEditingController _katsayiController;
  late final TextEditingController _damgaController;
  final Map<String, bool> _acikGruplar = <String, bool>{};
  int _seciliKategoriFiltre = 0;
  String? _yuklenenExcelYolu; // 0: Tumu (3 Sayili Tablo En Ustte), 1: Gorevli Personel, 2: Hakem Tarifeleri

  @override
  void initState() {
    super.initState();
    _katsayiController = TextEditingController(
      text: widget.katsayi.toStringAsFixed(6).replaceAll('.', ','),
    );
    _damgaController = TextEditingController(
      text: widget.damgaOraniBinde.toStringAsFixed(2).replaceAll('.', ','),
    );
  }

  @override
  void didUpdateWidget(covariant TarifeEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.katsayi != widget.katsayi) {
      _katsayiController.text =
          widget.katsayi.toStringAsFixed(6).replaceAll('.', ',');
    }
    if (oldWidget.damgaOraniBinde != widget.damgaOraniBinde) {
      _damgaController.text =
          widget.damgaOraniBinde.toStringAsFixed(2).replaceAll('.', ',');
    }
  }

  @override
  void dispose() {
    _katsayiController.dispose();
    _damgaController.dispose();
    super.dispose();
  }

  double _sayiCoz(String ham) {
    final temiz = ham.trim().replaceAll(' ', '');
    if (temiz.isEmpty) return 0;
    if (temiz.contains(',') && temiz.contains('.')) {
      return double.tryParse(temiz.replaceAll('.', '').replaceAll(',', '.')) ??
          0;
    }
    return double.tryParse(temiz.replaceAll(',', '.')) ?? 0;
  }

  int _grupOncelik(String grupBasligi) {
    final g = grupBasligi.toLowerCase();
    if (g.contains('3 sayılı') || g.contains('3 sayili') || g.contains('müsabaka görevlileri')) {
      return 0; // Gorevli Personel (3 Sayili Tablo) EN USTTE
    }
    if (g.contains('1 sayılı') || g.contains('1 sayili')) return 1;
    if (g.contains('2 sayılı') || g.contains('2 sayili')) return 2;
    if (g.contains('4 sayılı') || g.contains('4 sayili')) return 3;
    return 4;
  }

  List<TarifeKalemi> _siraliGorunurKalemler() {
    final base = widget.tarifeKalemleri
        .where((t) => t.kategori != BordroKategorisi.sozlesmeli)
        .where((t) {
      if (_seciliKategoriFiltre == 1) {
        return t.kategori == BordroKategorisi.personel;
      }
      if (_seciliKategoriFiltre == 2) {
        return t.kategori == BordroKategorisi.hakem;
      }
      return true;
    }).toList();

    base.sort((a, b) {
      final pa = _grupOncelik(a.grupBasligi);
      final pb = _grupOncelik(b.grupBasligi);
      if (pa != pb) return pa.compareTo(pb);
      return 0;
    });
    return base;
  }

  Future<void> _listeSilOnayDialogAc() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F2942).withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF7A0C24), Color(0xFFC8102E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.delete_sweep_rounded,
                        color: Colors.white, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Ücret Tarifesi Listesini Sil',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Mevcut ücret tarifesi listesinin tamamı silinecek. Dilerseniz ardından "Yeni Liste Yükle" veya "Yeni Dönem / Katsayı" butonlarıyla yeni liste oluşturabilirsiniz. Devam edilsin mi?',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Vazgeç'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC8102E),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        widget.onListeyiSil();
                      },
                      icon: const Icon(Icons.delete_forever_rounded, size: 18),
                      label: const Text('Listeyi Sil',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _yeniDonemDialogAc() async {
    final donemCtrl = TextEditingController(text: widget.donemBasligi);
    final katsayiCtrl = TextEditingController(
      text: widget.katsayi.toStringAsFixed(6).replaceAll('.', ','),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F2942).withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F2942), Color(0xFF7A0C24)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.auto_graph_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Güncel Katsayı / Dönem Tablosu Oluştur',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon:
                          const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: donemCtrl,
                        inputFormatters: const [TurkceBuyukHarfFormatter()],
                        decoration: InputDecoration(
                          labelText: 'Dönem Başlığı',
                          hintText: 'ÖRN: 01.07.2026 ÜCRET TABLOSU',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          prefixIcon: const Icon(Icons.calendar_month_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: katsayiCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Memur Maaş Katsayısı',
                          hintText: 'Örn: 1,575516',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          prefixIcon: const Icon(Icons.calculate_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Vazgeç'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC8102E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        final yeniBaslik = donemCtrl.text.trim().isEmpty
                            ? widget.donemBasligi
                            : donemCtrl.text.trim();
                        final yeniKat = _sayiCoz(katsayiCtrl.text);
                        if (yeniKat > 0) {
                          widget.onGuncelTabloEkle(yeniBaslik, yeniKat);
                        }
                        Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Tabloyu Güncelle',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _normTr(String s) {
    return s
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> _yeniListeYukle() async {
    if (!Platform.isWindows) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'iPhone üzerinde Excel (.xls/.xlsx) liste yükleme için file_picker ve saf Dart excel paketi ile uyarlama gerekir.'),
          ),
        );
      }
      return;
    }
    final d = String.fromCharCode(36);
    final psFile = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}_gsb_tarife_import.ps1');
    final psLines = <String>[
      '[Console]::OutputEncoding = [System.Text.Encoding]::UTF8',
      'Add-Type -AssemblyName System.Windows.Forms',
      '${d}ofd = New-Object System.Windows.Forms.OpenFileDialog',
      '${d}ofd.Title = "Yeni Ücret Tarifesi Listesi Seçin (Excel .xls / .xlsx veya .csv)"',
      '${d}ofd.Filter = "Excel ve Liste Dosyalari (*.xls;*.xlsx;*.csv;*.txt)|*.xls;*.xlsx;*.csv;*.txt|Tum Dosyalar (*.*)|*.*"',
      'if (${d}ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
      '  [Console]::Out.WriteLine(${d}ofd.FileName)',
      '}',
    ];
    await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
    final res = await Process.run(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
      runInShell: true,
    );
    try {
      if (psFile.existsSync()) psFile.deleteSync();
    } catch (_) {}
    final yol = (res.stdout ?? '').toString().trim().split('\n').last.trim();
    if (yol.isEmpty || !mounted) return;

    final altYolSecili = yol.toLowerCase();
    if (altYolSecili.endsWith('.xls') || altYolSecili.endsWith('.xlsx')) {
      try {
        final onizlemeDir = Directory(
            '${BelgeCiktiServisi.ciktiKlasoruGetir().path}${Platform.pathSeparator}onizleme');
        if (!onizlemeDir.existsSync()) onizlemeDir.createSync(recursive: true);
        final uzanti = altYolSecili.endsWith('.xlsx') ? 'xlsx' : 'xls';
        final kopyaYol =
            '${onizlemeDir.path}${Platform.pathSeparator}yuklenen_ucret_tablosu.$uzanti';
        await File(yol).copy(kopyaYol);
        _yuklenenExcelYolu = kopyaYol;
      } catch (_) {
        _yuklenenExcelYolu = yol;
      }
    }

    bool yuklemeBitti = false;
    String durumBasligi = 'BEKLİYOR...';
    String durumMesaji =
        'Excel ücret tablosu okunuyor ve katsayı/brüt/net hesaplamaları güncelleniyor...';
    bool hataliMi = false;

    void Function(void Function())? dialogSetState;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dCtx, setDState) {
          dialogSetState = setDState;
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 460),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F2942).withValues(alpha: 0.28),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: hataliMi
                            ? [const Color(0xFF7A0C24), const Color(0xFFC8102E)]
                            : (yuklemeBitti
                                ? [const Color(0xFF14532D), const Color(0xFF1B5E20)]
                                : [const Color(0xFF0F2942), const Color(0xFF7A0C24)]),
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Row(
                      children: [
                        if (!yuklemeBitti && !hataliMi)
                          const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.6,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        else
                          Icon(
                            hataliMi
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            durumBasligi,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                    child: Text(
                      durumMesaji,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  if (yuklemeBitti || hataliMi)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        border:
                            Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: hataliMi
                                  ? const Color(0xFFC8102E)
                                  : const Color(0xFF1B5E20),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(dCtx).pop(),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text(
                              'TAMAM',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 120));

    try {
      final altYol = yol.toLowerCase();
      final List<List<String>> tabloSatirlari = <List<String>>[];

      if (altYol.endsWith('.xls') || altYol.endsWith('.xlsx')) {
        final outTxt = File(
            '${Directory.systemTemp.path}${Platform.pathSeparator}_gsb_excel_rows.txt');
        if (outTxt.existsSync()) outTxt.deleteSync();
        final psExcel = File(
            '${Directory.systemTemp.path}${Platform.pathSeparator}_gsb_read_excel.ps1');
        final escapedPath = yol.replaceAll('"', '""');
        final escapedOut = outTxt.path.replaceAll('"', '""');
        final excelScript = <String>[
          '${d}excel = New-Object -ComObject Excel.Application',
          '${d}excel.Visible = ${d}false',
          '${d}excel.DisplayAlerts = ${d}false',
          'try {',
          '  ${d}wb = ${d}excel.Workbooks.Open("$escapedPath")',
          '  ${d}ws = ${d}wb.Worksheets.Item(1)',
          '  ${d}used = ${d}ws.UsedRange',
          '  ${d}rows = ${d}used.Rows.Count',
          '  ${d}cols = ${d}used.Columns.Count',
          '  ${d}sb = New-Object System.Text.StringBuilder',
          '  for (${d}r = 1; ${d}r -le ${d}rows; ${d}r++) {',
          '    ${d}cells = @()',
          '    for (${d}c = 1; ${d}c -le ${d}cols; ${d}c++) {',
          '      ${d}v = [string]${d}used.Cells.Item(${d}r, ${d}c).Text',
          '      ${d}v = ${d}v.Replace("`r", " ").Replace("`n", " ").Replace("|", " ").Trim()',
          '      ${d}cells += ${d}v',
          '    }',
          '    [void]${d}sb.AppendLine((${d}cells -join "|"))',
          '  }',
          '  [System.IO.File]::WriteAllText("$escapedOut", ${d}sb.ToString(), [System.Text.Encoding]::UTF8)',
          '  ${d}wb.Close(${d}false)',
          '} finally {',
          '  ${d}excel.Quit()',
          '  [System.Runtime.Interopservices.Marshal]::ReleaseComObject(${d}excel) | Out-Null',
          '}',
        ];
        await psExcel.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(excelScript.join('\r\n'))], flush: true);
        await Process.run(
          'powershell',
          ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psExcel.path],
          runInShell: true,
        );
        try {
          if (psExcel.existsSync()) psExcel.deleteSync();
        } catch (_) {}

        if (outTxt.existsSync()) {
          final rawLines = await outTxt.readAsLines(encoding: utf8);
          for (final rl in rawLines) {
            tabloSatirlari.add(rl.split('|'));
          }
          try {
            outTxt.deleteSync();
          } catch (_) {}
        }
      } else {
        final rawLines = await File(yol).readAsLines(encoding: utf8);
        for (final rl in rawLines) {
          tabloSatirlari.add(rl.contains(';') ? rl.split(';') : rl.split(','));
        }
      }

      if (tabloSatirlari.isEmpty) {
        if (mounted && dialogSetState != null) {
          dialogSetState!(() {
            hataliMi = true;
            yuklemeBitti = true;
            durumBasligi = 'YÜKLENEMEDİ';
            durumMesaji =
                'Seçilen Excel dosyası okunamadı. Bilgisayarda Excel yüklü olduğundan emin olun.';
          });
        }
        return;
      }

      double tespitEdilenKatsayi = widget.katsayi;
      String tespitEdilenDonem = widget.donemBasligi;

      final tarihRegex = RegExp(r'\b(\d{2}\.\d{2}\.\d{4})\b');
      for (final row in tabloSatirlari) {
        final satirMetni = row.join(' ');
        final tm = tarihRegex.firstMatch(satirMetni);
        if (tm != null) {
          tespitEdilenDonem = '${tm.group(1)} ÜCRET TABLOSU';
        }
        if (row.length >= 3) {
          final kAday = _sayiCoz(row[2]);
          if (kAday > 0.5 && kAday < 20.0 && row[2].contains(RegExp(r'[.,]'))) {
            tespitEdilenKatsayi = kAday;
          }
        }
      }

      final List<TarifeKalemi> guncel =
          katsayiyaGoreTarifeOlustur(katsayi: tespitEdilenKatsayi);

      bool kurumDisiBolumu = false;
      String aktifTabloTipi = '';
      int guncellenen = 0;

      for (final row in tabloSatirlari) {
        final birlesik = _normTr(row.join(' '));
        if (birlesik.isEmpty) continue;

        if (birlesik.contains('kurum dışı') || birlesik.contains('kurum disi')) {
          kurumDisiBolumu = true;
        } else if (birlesik.contains('il müdürlüğü personeline') ||
            birlesik.contains('il mudurlugu personeline')) {
          kurumDisiBolumu = false;
        }

        if (birlesik.contains('3 sayılı tablo') ||
            birlesik.contains('3 sayili tablo')) {
          aktifTabloTipi = '3';
          continue;
        }
        if (birlesik.contains('4 sayılı tablo') ||
            birlesik.contains('4 sayili tablo')) {
          if (birlesik.contains('yardımcı') ||
              birlesik.contains('yardimci') ||
              birlesik.contains('masa')) {
            aktifTabloTipi = '4_yardimci';
          } else if (birlesik.contains('ferdi')) {
            aktifTabloTipi = '4_ferdi';
          } else {
            aktifTabloTipi = '4_bas';
          }
          continue;
        }
        if (birlesik.contains('5 sayılı tablo') ||
            birlesik.contains('5 sayili tablo') ||
            birlesik.contains('6 sayılı tablo') ||
            birlesik.contains('6 sayili tablo')) {
          aktifTabloTipi = 'diger';
          continue;
        }

        if (aktifTabloTipi == 'diger') continue;

        final col0 = row.isNotEmpty ? row[0].trim() : '';
        final col0Norm = _normTr(col0);
        if (col0Norm.isEmpty ||
            col0Norm == '0.2' ||
            col0Norm == '0.27' ||
            col0Norm.contains('g ö r e v')) {
          continue;
        }

        final double gost = row.length > 1 ? _sayiCoz(row[1]) : 0;
        final double brut = row.length > 3 ? _sayiCoz(row[3]) : 0;
        if (gost <= 0 && brut <= 0) continue;

        if (!altYol.endsWith('.xls') && !altYol.endsWith('.xlsx')) {
          final kdG = row.length > 2 ? _sayiCoz(row[2]) : 0;
          for (final k in guncel) {
            if (_normTr(k.unvan) == col0Norm && gost > 0) {
              k.gsbGosterge = gost.round();
              k.gsbBrut = yuvarlaKurus(k.gsbGosterge * tespitEdilenKatsayi);
              if (kdG > 0) {
                k.kurumDisiGosterge = kdG.round();
                k.kurumDisiBrut =
                    yuvarlaKurus(k.kurumDisiGosterge * tespitEdilenKatsayi);
              }
              guncellenen++;
            }
          }
          continue;
        }

        for (final k in guncel) {
          final kUnvan = _normTr(k.unvan);
          final kGrup = _normTr(k.grupBasligi);

          bool grupEslesir = false;
          if (aktifTabloTipi == '3' && kGrup.contains('3 sayılı')) {
            grupEslesir = true;
          } else if (aktifTabloTipi == '4_yardimci' &&
              kGrup.contains('4 sayılı') &&
              (kGrup.contains('yardımcı') || kGrup.contains('masa'))) {
            grupEslesir = true;
          } else if (aktifTabloTipi == '4_ferdi' &&
              kGrup.contains('4 sayılı') &&
              kGrup.contains('ferdi')) {
            grupEslesir = true;
          } else if (aktifTabloTipi == '4_bas' &&
              kGrup.contains('4 sayılı') &&
              (kGrup.contains('baş hakem') || kGrup.contains('takım'))) {
            grupEslesir = true;
          }

          if (!grupEslesir) continue;

          bool unvanEslesir = kUnvan == col0Norm ||
              (col0Norm.contains('il hakem') && kUnvan.contains('il hakem')) ||
              (col0Norm.contains('ulusal') && kUnvan.contains('ulusal')) ||
              (col0Norm.contains('uluslararası') &&
                  kUnvan.contains('uluslararası')) ||
              (col0Norm.contains('aday') && kUnvan.contains('aday'));

          if (unvanEslesir) {
            final int gInt = gost.round();
            final double bVal = brut > 0
                ? yuvarlaKurus(brut)
                : yuvarlaKurus(gInt * tespitEdilenKatsayi);
            if (kurumDisiBolumu) {
              if (gInt > 0) k.kurumDisiGosterge = gInt;
              if (bVal > 0) k.kurumDisiBrut = bVal;
            } else {
              if (gInt > 0) k.gsbGosterge = gInt;
              if (bVal > 0) k.gsbBrut = bVal;
            }
            guncellenen++;
          }
        }
      }

      _katsayiController.text =
          tespitEdilenKatsayi.toStringAsFixed(6).replaceAll('.', ',');
      widget.onExceldenTabloYuklendi(
          tespitEdilenDonem, tespitEdilenKatsayi, guncel);

      if (mounted && dialogSetState != null) {
        dialogSetState!(() {
          yuklemeBitti = true;
          hataliMi = false;
          durumBasligi = 'YENİ LİSTE YÜKLENDİ';
          durumMesaji =
              'Dönem: $tespitEdilenDonem\nKatsayı: ${tespitEdilenKatsayi.toStringAsFixed(6).replaceAll('.', ',')}\nİşlenen Satır: $guncellenen kalem güncellendi.';
        });
      }
    } catch (e) {
      if (mounted && dialogSetState != null) {
        dialogSetState!(() {
          hataliMi = true;
          yuklemeBitti = true;
          durumBasligi = 'YÜKLEME HATASI';
          durumMesaji = 'Liste yüklenirken bir hata oluştu:\n$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _siraliGorunurKalemler();

    final Map<String, List<TarifeKalemi>> gruplar =
        <String, List<TarifeKalemi>>{};
    for (final kalem in filtered) {
      gruplar.putIfAbsent(kalem.grupBasligi, () => <TarifeKalemi>[]).add(kalem);
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F2942), Color(0xFF7A0C24)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.tune_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ÜCRET TARİFESİ VE KATSAYI YÖNETİMİ',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F2942),
                        ),
                      ),
                      Text(
                        widget.donemBasligi,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7A0C24),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [

                  ElevatedButton.icon(
                    onPressed: _yeniDonemDialogAc,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F2942),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add_chart_rounded, size: 18),
                    label: const Text('Yeni Dönem / Katsayı',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: _yeniListeYukle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.upload_file_rounded, size: 18),
                    label: const Text('Yeni Liste Yükle',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  OutlinedButton.icon(
                    onPressed: widget.tarifeKalemleri.isEmpty
                        ? null
                        : _listeSilOnayDialogAc,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC8102E),
                      side: const BorderSide(color: Color(0xFFC8102E), width: 1.3),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Listeyi Sil',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: const Color(0xFFF1F5F9),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F2942)
                                  .withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          runAlignment: WrapAlignment.center,
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _filtreButonu(0, 'Tümü'),
                                _filtreButonu(1, 'Görevli Personel'),
                                _filtreButonu(2, 'Hakem Tarifeleri'),
                              ],
                            ),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: 195,
                                  child: TextField(
                                    controller: _katsayiController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    onSubmitted: (v) {
                                      final k = _sayiCoz(v);
                                      if (k > 0) widget.onKatsayiDegisti(k);
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'Katsayı',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: 'Katsayıyı Uygula',
                                        icon: const Icon(Icons.check_circle,
                                            color: Color(0xFF1B5E20), size: 20),
                                        onPressed: () {
                                          final k = _sayiCoz(
                                              _katsayiController.text);
                                          if (k > 0) widget.onKatsayiDegisti(k);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 185,
                                  child: TextField(
                                    controller: _damgaController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    onSubmitted: (v) {
                                      final d = _sayiCoz(v);
                                      if (d >= 0) widget.onDamgaOraniDegisti(d);
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'Damga V. (Binde)',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: 'Damga Oranını Uygula',
                                        icon: const Icon(Icons.check_circle,
                                            color: Color(0xFF0F2942), size: 20),
                                        onPressed: () {
                                          final d =
                                              _sayiCoz(_damgaController.text);
                                          if (d >= 0) {
                                            widget.onDamgaOraniDegisti(d);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (gruplar.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.playlist_remove_rounded,
                                  size: 46, color: Color(0xFF94A3B8)),
                              const SizedBox(height: 10),
                              const Text(
                                'Ücret tarifesi listesi şu anda boş.',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: Color(0xFF0F2942),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Yukarıdaki "Yeni Liste Yükle" veya "Yeni Dönem / Katsayı" butonlarını kullanarak tarifeyi yeniden oluşturabilirsiniz.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F2942),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => widget.onGuncelTabloEkle(
                                    widget.donemBasligi, widget.katsayi),
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: const Text('Varsayılan Tabloyu Geri Yükle'),
                              ),
                            ],
                          ),
                        ),
                      ...gruplar.entries.map((entry) {
                        final grupBaslik = entry.key;
                        final kalemler = entry.value;
                        final bool acik = _acikGruplar[grupBaslik] ?? false;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F2942)
                                    .withValues(alpha: 0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    _acikGruplar[grupBaslik] = !acik;
                                  });
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 13),
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF0F2942),
                                        Color(0xFF1E3A5F),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    border: Border(
                                      bottom: BorderSide(
                                          color: Color(0xFF7A0C24), width: 2),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        acik
                                            ? Icons.keyboard_arrow_down_rounded
                                            : Icons
                                                .keyboard_arrow_right_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          grupBaslik,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          acik ? 'Kapat' : 'Aç',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (acik) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 10),
                                  color: const Color(0xFFF8FAFC),
                                  child: const Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Text(
                                          'Unvan / Görev',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 115,
                                        child: Text(
                                          'GSB Göst.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      SizedBox(
                                        width: 145,
                                        child: Text(
                                          'GSB Brüt (₺)',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      SizedBox(
                                        width: 125,
                                        child: Text(
                                          'Kurum Dışı Göst.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      SizedBox(
                                        width: 145,
                                        child: Text(
                                          'Kurum Dışı Brüt (₺)',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(
                                    height: 1, color: Color(0xFFE2E8F0)),
                                ...List.generate(kalemler.length, (idx) {
                                  final k = kalemler[idx];
                                  return _TarifeSatirWidget(
                                    key: ValueKey('tarife_${k.id}'),
                                    kalem: k,
                                    katsayi: widget.katsayi,
                                    ciftSatir: idx.isEven,
                                    onDegisti: widget.onGuncelle,
                                  );
                                }),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _filtreButonu(int index, String etiket) {
    final bool secili = _seciliKategoriFiltre == index;
    return InkWell(
      onTap: () => setState(() => _seciliKategoriFiltre = index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: secili ? const Color(0xFF0F2942) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                secili ? const Color(0xFF0F2942) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          etiket,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: secili ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}

class _TarifeSatirWidget extends StatefulWidget {
  final TarifeKalemi kalem;
  final double katsayi;
  final bool ciftSatir;
  final VoidCallback onDegisti;

  const _TarifeSatirWidget({
    super.key,
    required this.kalem,
    required this.katsayi,
    required this.ciftSatir,
    required this.onDegisti,
  });

  @override
  State<_TarifeSatirWidget> createState() => _TarifeSatirWidgetState();
}

class _TarifeSatirWidgetState extends State<_TarifeSatirWidget> {
  late final TextEditingController _gsbGostCtrl;
  late final TextEditingController _gsbBrutCtrl;
  late final TextEditingController _kdGostCtrl;
  late final TextEditingController _kdBrutCtrl;

  String _gostergeStr(int val) {
    return val.toString();
  }

  @override
  void initState() {
    super.initState();
    _gsbGostCtrl =
        TextEditingController(text: _gostergeStr(widget.kalem.gsbGosterge));
    _gsbBrutCtrl =
        TextEditingController(text: widget.kalem.gsbBrut.toStringAsFixed(2));
    _kdGostCtrl = TextEditingController(
        text: _gostergeStr(widget.kalem.kurumDisiGosterge));
    _kdBrutCtrl = TextEditingController(
        text: widget.kalem.kurumDisiBrut.toStringAsFixed(2));
  }

  @override
  void didUpdateWidget(covariant _TarifeSatirWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final yeniGsbBrut = widget.kalem.gsbBrut.toStringAsFixed(2);
    if (_gsbBrutCtrl.text != yeniGsbBrut) {
      _gsbBrutCtrl.text = yeniGsbBrut;
    }
    final yeniKdBrut = widget.kalem.kurumDisiBrut.toStringAsFixed(2);
    if (_kdBrutCtrl.text != yeniKdBrut) {
      _kdBrutCtrl.text = yeniKdBrut;
    }
  }

  @override
  void dispose() {
    _gsbGostCtrl.dispose();
    _gsbBrutCtrl.dispose();
    _kdGostCtrl.dispose();
    _kdBrutCtrl.dispose();
    super.dispose();
  }

  InputDecoration _kutuDekor({String? suffix}) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      suffixText: suffix,
      suffixStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        color: Color(0xFF64748B),
        fontSize: 12,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF7A0C24), width: 1.7),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: widget.ciftSatir ? Colors.white : const Color(0xFFFAFCFF),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              widget.kalem.unvan,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF0F2942),
              ),
            ),
          ),
          SizedBox(
            width: 115,
            child: TextField(
              controller: _gsbGostCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              decoration: _kutuDekor(),
              onChanged: (v) {
                final int g = int.tryParse(v.trim()) ??
                    (double.tryParse(v.replaceAll(',', '.'))?.round() ?? 0);
                widget.kalem.gsbGosterge = g;
                widget.kalem.gsbBrut = yuvarlaKurus(g * widget.katsayi);
                _gsbBrutCtrl.text = widget.kalem.gsbBrut.toStringAsFixed(2);
                widget.onDegisti();
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 145,
            child: TextField(
              controller: _gsbBrutCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F2942),
              ),
              decoration: _kutuDekor(suffix: '₺'),
              onChanged: (v) {
                final b = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                widget.kalem.gsbBrut = b;
                widget.onDegisti();
              },
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 125,
            child: TextField(
              controller: _kdGostCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              decoration: _kutuDekor(),
              onChanged: (v) {
                final int g = int.tryParse(v.trim()) ??
                    (double.tryParse(v.replaceAll(',', '.'))?.round() ?? 0);
                widget.kalem.kurumDisiGosterge = g;
                widget.kalem.kurumDisiBrut = yuvarlaKurus(g * widget.katsayi);
                _kdBrutCtrl.text =
                    widget.kalem.kurumDisiBrut.toStringAsFixed(2);
                widget.onDegisti();
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 145,
            child: TextField(
              controller: _kdBrutCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F2942),
              ),
              decoration: _kutuDekor(suffix: '₺'),
              onChanged: (v) {
                final b = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                widget.kalem.kurumDisiBrut = b;
                widget.onDegisti();
              },
            ),
          ),
        ],
      ),
    );
  }
}
