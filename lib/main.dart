import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/gsb_logo_data.dart';
import 'data/varsayilan_veriler.dart';
import 'models/bordro_models.dart';
import 'screens/bordro_ekrani.dart';
import 'screens/musabaka_ekrani.dart';
import 'screens/belgeler_ekrani.dart';
import 'screens/tarife_ekrani.dart';
import 'services/belge_cikti_servisi.dart';

void main() {
  runApp(const GsbSaymanlikApp());
}

class GsbSaymanlikApp extends StatelessWidget {
  const GsbSaymanlikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAYMAN BORDRO YÖNETİM SİSTEMİ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F2942),
          primary: const Color(0xFF0F2942),
          secondary: const Color(0xFF7A0C24),
          surface: Colors.white,
          surfaceTint: Colors.transparent,
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const GsbGirisEkrani(),
    );
  }
}

/// Bordo arka fon tonunda sabit GSB amblemi, 6 saniyelik giris suresi,
/// dolan yuklenme cubugu ve kurumsal basliklari iceren giris ekrani
class GsbGirisEkrani extends StatefulWidget {
  const GsbGirisEkrani({super.key});

  @override
  State<GsbGirisEkrani> createState() => _GsbGirisEkraniState();
}

class _GsbGirisEkraniState extends State<GsbGirisEkrani>
    with TickerProviderStateMixin {
  late final AnimationController _barController;
  late final Animation<double> _barProgress;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;
  Timer? _otomatikGecisTimer;
  bool _gecisYapildi = false;

  @override
  void initState() {
    super.initState();

    // 6 saniye boyunca dolan yuklenme cubugu animasyonu
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..forward();

    _barProgress = CurvedAnimation(
      parent: _barController,
      curve: Curves.linear,
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _fadeIn = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );

    // Intro suresi 6 saniye
    _otomatikGecisTimer = Timer(const Duration(seconds: 6), _anaEkranaGit);
  }

  void _anaEkranaGit() {
    if (_gecisYapildi || !mounted) return;
    _gecisYapildi = true;
    _otomatikGecisTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const AnaIskelet(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _otomatikGecisTimer?.cancel();
    _barController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF4A0414),
              Color(0xFF7A0C24),
              Color(0xFF590719),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideUp,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Sabit, orijinal T.C. Genclik ve Spor Bakanligi Logosu
                    Container(
                      width: 230,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 24,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Image.memory(
                        gsbResmiLogoBytes,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'SAYMAN BORDRO YÖNETİM SİSTEMİ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified,
                            size: 18,
                            color: Color(0xFFFFD54F),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Geliştirici: Dinçer GERÇELER',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    // 6 saniyede dolan yuklenme cubugu
                    SizedBox(
                      width: 320,
                      child: Column(
                        children: [
                          AnimatedBuilder(
                            animation: _barProgress,
                            builder: (context, _) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  height: 8,
                                  width: double.infinity,
                                  color: Colors.white.withValues(alpha: 0.20),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor:
                                          _barProgress.value.clamp(0.0, 1.0),
                                      child: Container(
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFFFFD54F),
                                              Colors.white,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: _anaEkranaGit,
                      icon: const Icon(Icons.login),
                      label: const Text(
                        'Sisteme Giriş Yap',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF7A0C24),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key});

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> {
  int _seciliSayfa = 0;
  bool _koyuMod = false;
  bool _tamEkran = false;

  Future<void> _tamEkranAyarla(bool aktif) async {
    if (!Platform.isWindows) {
      setState(() => _tamEkran = aktif);
      return;
    }
    final d = String.fromCharCode(36);
    final psPath =
        '${Directory.systemTemp.path}${Platform.pathSeparator}_gsb_win_fs.ps1';
    final psFile = File(psPath);
    final csLines = <String>[
      'using System;',
      'using System.Runtime.InteropServices;',
      'public class WinFs {',
      '  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();',
      '  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr hWnd, int nIndex);',
      '  [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);',
      '  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);',
      '  [DllImport("user32.dll")] public static extern int GetSystemMetrics(int nIndex);',
      '}',
    ];
    final psLines = <String>[
      'param([bool]${d}full)',
      '${d}cs = @"',
      csLines.join('\r\n'),
      '"@',
      'Add-Type -TypeDefinition ${d}cs -PassThru | Out-Null',
      '${d}h = [WinFs]::GetForegroundWindow()',
      '${d}style = [WinFs]::GetWindowLong(${d}h, -16)',
      'if (${d}full) {',
      '  ${d}newStyle = (${d}style -band (-bnot 0x00C00000) -band (-bnot 0x00040000))',
      '  [WinFs]::SetWindowLong(${d}h, -16, ${d}newStyle) | Out-Null',
      '  ${d}sw = [WinFs]::GetSystemMetrics(0)',
      '  ${d}sh = [WinFs]::GetSystemMetrics(1)',
      '  [WinFs]::SetWindowPos(${d}h, [IntPtr]::Zero, 0, 0, ${d}sw, ${d}sh, 0x0040) | Out-Null',
      '} else {',
      '  ${d}newStyle = (${d}style -bor 0x00C00000 -bor 0x00040000)',
      '  [WinFs]::SetWindowLong(${d}h, -16, ${d}newStyle) | Out-Null',
      '  [WinFs]::SetWindowPos(${d}h, [IntPtr]::Zero, 40, 40, 1280, 760, 0x0040) | Out-Null',
      '}',
    ];
    await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
    await Process.run(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psPath, aktif ? '1' : '0'],
      runInShell: true,
    );
    try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
    if (mounted) {
      setState(() => _tamEkran = aktif);
    }
  }
  String _donemBasligi = varsayilanDonemBasligi;
  double _katsayi = varsayilanKatsayi;
  double _damgaOraniBinde = varsayilanDamgaOraniBinde;

  List<TarifeKalemi> _tarifeKalemleri =
      katsayiyaGoreTarifeOlustur(katsayi: varsayilanKatsayi);

  final List<BordroKaydi> _hakemKayitlari = [];
  final List<BordroKaydi> _personelKayitlari = [];
  final List<BordroKaydi> _sozlesmeliKayitlari = [];
  final MusabakaBilgileri _musabakaBilgileri = MusabakaBilgileri();

  @override
  void initState() {
    super.initState();
    _musabakaBilgileri.kurumVeBirim = 'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE';
    _musabakaBilgileri.brans = '';
    _musabakaBilgileri.ilTemsilcisi = '';
    _musabakaBilgileri.musabakaBirimi = '';
    _musabakaBilgileri.musabakaAdi = '';
    _musabakaBilgileri.musabakaYeri = '';
    _musabakaBilgileri.seciliTarihler = [];
    _musabakaBilgileri.musabakaMuduru = '';
    _musabakaBilgileri.musabakaSaymani = '';
  }

  File _otomatikKayitDosyasi() {
    final dir = BelgeCiktiServisi.ciktiKlasoruGetir();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return File('${dir.path}${Platform.pathSeparator}gsb_son_musabaka_otomatik.json');
  }

  Map<String, dynamic> _tumDurumuHaritayaCevir() {
    Map<String, dynamic> kayitToMap(BordroKaydi k) => <String, dynamic>{
          'id': k.id,
          'adSoyad': k.adSoyad,
          'tcKimlikNo': k.tcKimlikNo,
          'telefon': k.telefon,
          'iban': k.iban,
          'statusu': k.statusu.name,
          'tarifeId': k.tarifeId,
          'seciliGorevAdi': k.seciliGorevAdi,
          'seansSayisi': k.seansSayisi,
          'gelirVergisiDilimi': k.gelirVergisiDilimi,
        };

    Map<String, dynamic> tarifeToMap(TarifeKalemi t) => <String, dynamic>{
          'id': t.id,
          'kategori': t.kategori.name,
          'grupBasligi': t.grupBasligi,
          'unvan': t.unvan,
          'gsbGosterge': t.gsbGosterge,
          'gsbBrut': t.gsbBrut,
          'kurumDisiGosterge': t.kurumDisiGosterge,
          'kurumDisiBrut': t.kurumDisiBrut,
        };

    final m = _musabakaBilgileri;
    return <String, dynamic>{
      'surum': 1,
      'kayitZamani': DateTime.now().toIso8601String(),
      'donemBasligi': _donemBasligi,
      'katsayi': _katsayi,
      'damgaOraniBinde': _damgaOraniBinde,
      'musabaka': <String, dynamic>{
        'kurumVeBirim': m.kurumVeBirim,
        'brans': m.brans,
        'ilTemsilcisi': m.ilTemsilcisi,
        'imzaYetkilisi': m.imzaYetkilisi,
        'musabakaBirimi': m.musabakaBirimi,
        'musabakaAdi': m.musabakaAdi,
        'musabakaYeri': m.musabakaYeri,
        'seciliTarihler':
            m.seciliTarihler.map((d) => d.toIso8601String()).toList(),
        'musabakaMuduru': m.musabakaMuduru,
        'musabakaSaymani': m.musabakaSaymani,
      },
      'hakemKayitlari': _hakemKayitlari.map(kayitToMap).toList(),
      'personelKayitlari': _personelKayitlari.map(kayitToMap).toList(),
      'sozlesmeliKayitlari': _sozlesmeliKayitlari.map(kayitToMap).toList(),
      'tarifeKalemleri': _tarifeKalemleri.map(tarifeToMap).toList(),
      'ekVeriler': BelgeCiktiServisi.ekVerileriHaritayaCevir(),
    };
  }

  void _tumDurumuHaritadanYukle(Map<String, dynamic> data) {
    BordroKaydi mapToKayit(Map<String, dynamic> m) => BordroKaydi(
          id: (m['id'] ?? DateTime.now().microsecondsSinceEpoch.toString())
              .toString(),
          adSoyad: (m['adSoyad'] ?? '').toString(),
          tcKimlikNo: (m['tcKimlikNo'] ?? '').toString(),
          telefon: (m['telefon'] ?? '').toString(),
          iban: (m['iban'] ?? '').toString(),
          statusu: (m['statusu'] ?? '') == PersonelStatusu.kurumDisi.name
              ? PersonelStatusu.kurumDisi
              : PersonelStatusu.gsbPersoneli,
          tarifeId: (m['tarifeId'] ?? '').toString(),
          seciliGorevAdi: m['seciliGorevAdi']?.toString(),
          seansSayisi: (m['seansSayisi'] is num)
              ? (m['seansSayisi'] as num).toInt()
              : (int.tryParse((m['seansSayisi'] ?? '1').toString()) ?? 1),
          gelirVergisiDilimi: (m['gelirVergisiDilimi'] is num)
              ? (m['gelirVergisiDilimi'] as num).toDouble()
              : (double.tryParse((m['gelirVergisiDilimi'] ?? '15').toString()) ??
                  15.0),
        );

    if (data['donemBasligi'] != null) {
      _donemBasligi = data['donemBasligi'].toString();
    }
    if (data['katsayi'] is num) {
      _katsayi = (data['katsayi'] as num).toDouble();
    }
    if (data['damgaOraniBinde'] is num) {
      _damgaOraniBinde = (data['damgaOraniBinde'] as num).toDouble();
    }

    final mus = data['musabaka'];
    if (mus is Map) {
      _musabakaBilgileri.kurumVeBirim =
          (mus['kurumVeBirim'] ?? _musabakaBilgileri.kurumVeBirim).toString();
      _musabakaBilgileri.brans = (mus['brans'] ?? '').toString();
      _musabakaBilgileri.ilTemsilcisi =
          (mus['ilTemsilcisi'] ?? '').toString();
      _musabakaBilgileri.imzaYetkilisi =
          (mus['imzaYetkilisi'] ?? 'MÜSABAKA MÜDÜRÜ').toString();
      _musabakaBilgileri.musabakaBirimi =
          (mus['musabakaBirimi'] ?? '').toString();
      _musabakaBilgileri.musabakaAdi = (mus['musabakaAdi'] ?? '').toString();
      _musabakaBilgileri.musabakaYeri =
          (mus['musabakaYeri'] ?? '').toString();
      _musabakaBilgileri.musabakaMuduru =
          (mus['musabakaMuduru'] ?? '').toString();
      _musabakaBilgileri.musabakaSaymani =
          (mus['musabakaSaymani'] ?? '').toString();
      final tarihlerRaw = mus['seciliTarihler'];
      if (tarihlerRaw is List) {
        _musabakaBilgileri.seciliTarihler = tarihlerRaw
            .map((e) => DateTime.tryParse(e.toString()))
            .whereType<DateTime>()
            .toList();
      }
    }

    _hakemKayitlari.clear();
    final hk = data['hakemKayitlari'];
    if (hk is List) {
      for (final item in hk) {
        if (item is Map<String, dynamic>) {
          _hakemKayitlari.add(mapToKayit(item));
        } else if (item is Map) {
          _hakemKayitlari.add(mapToKayit(Map<String, dynamic>.from(item)));
        }
      }
    }

    _personelKayitlari.clear();
    final pk = data['personelKayitlari'];
    if (pk is List) {
      for (final item in pk) {
        if (item is Map<String, dynamic>) {
          _personelKayitlari.add(mapToKayit(item));
        } else if (item is Map) {
          _personelKayitlari.add(mapToKayit(Map<String, dynamic>.from(item)));
        }
      }
    }

    _sozlesmeliKayitlari.clear();
    final sk = data['sozlesmeliKayitlari'];
    if (sk is List) {
      for (final item in sk) {
        if (item is Map<String, dynamic>) {
          _sozlesmeliKayitlari.add(mapToKayit(item));
        } else if (item is Map) {
          _sozlesmeliKayitlari.add(mapToKayit(Map<String, dynamic>.from(item)));
        }
      }
    }

    final tk = data['tarifeKalemleri'];
    if (tk is List && tk.isNotEmpty) {
      final mevcut = katsayiyaGoreTarifeOlustur(katsayi: _katsayi);
      final Map<String, Map<String, dynamic>> kayitliMap = {};
      for (final item in tk) {
        if (item is Map && item['id'] != null) {
          kayitliMap[item['id'].toString()] = Map<String, dynamic>.from(item);
        }
      }
      for (final t in mevcut) {
        final m = kayitliMap[t.id];
        if (m != null) {
          if (m['gsbGosterge'] is num) {
            t.gsbGosterge = (m['gsbGosterge'] as num).toInt();
          }
          if (m['gsbBrut'] is num) {
            t.gsbBrut = (m['gsbBrut'] as num).toDouble();
          }
          if (m['kurumDisiGosterge'] is num) {
            t.kurumDisiGosterge = (m['kurumDisiGosterge'] as num).toInt();
          }
          if (m['kurumDisiBrut'] is num) {
            t.kurumDisiBrut = (m['kurumDisiBrut'] as num).toDouble();
          }
        }
      }
      _tarifeKalemleri = mevcut;
    }

    final ek = data['ekVeriler'];
    if (ek is Map) {
      BelgeCiktiServisi.ekVerileriHaritadanYukle(
          Map<String, dynamic>.from(ek));
    }
  }

  void _otomatikYerelKaydet() {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ')
          .convert(_tumDurumuHaritayaCevir());
      _otomatikKayitDosyasi().writeAsStringSync(jsonStr, flush: true);
    } catch (_) {}
  }

  void _otomatikYerelYukle() {
    try {
      final f = _otomatikKayitDosyasi();
      if (!f.existsSync()) return;
      final decoded = jsonDecode(f.readAsStringSync());
      if (decoded is Map<String, dynamic>) {
        _tumDurumuHaritadanYukle(decoded);
      }
    } catch (_) {}
  }

  String _dosyaAdiGuvenli(String ad) {
    final mapTr = ad
        .replaceAll('İ', 'I')
        .replaceAll('ı', 'i')
        .replaceAll('Ğ', 'G')
        .replaceAll('ğ', 'g')
        .replaceAll('Ü', 'U')
        .replaceAll('ü', 'u')
        .replaceAll('Ş', 'S')
        .replaceAll('ş', 's')
        .replaceAll('Ö', 'O')
        .replaceAll('ö', 'o')
        .replaceAll('Ç', 'C')
        .replaceAll('ç', 'c');
    return mapTr
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_');
  }

  Future<void> _musabakaDosyayaKaydet() async {
    _otomatikYerelKaydet();
    if (!Platform.isWindows) return;
    final String? userProfile = Platform.environment['USERPROFILE'];
    final String masaustuYolu = (userProfile != null && userProfile.isNotEmpty)
        ? '$userProfile${Platform.pathSeparator}Desktop'
        : BelgeCiktiServisi.ciktiKlasoruGetir().path;
    final defaultDir = Directory(masaustuYolu).existsSync()
        ? masaustuYolu
        : BelgeCiktiServisi.ciktiKlasoruGetir().path;
    final hamAd = _musabakaBilgileri.musabakaAdi.trim().isEmpty
        ? 'Musabaka_Kaydi'
        : _musabakaBilgileri.musabakaAdi.trim();
    final guvenliAd = _dosyaAdiGuvenli(hamAd);
    final d = String.fromCharCode(36);
    final psFile = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}_gsb_musabaka_save.ps1');
    final psLines = <String>[
      '[Console]::OutputEncoding = [System.Text.Encoding]::UTF8',
      'Add-Type -AssemblyName System.Windows.Forms',
      '${d}sfd = New-Object System.Windows.Forms.SaveFileDialog',
      '${d}sfd.Title = "Müsabaka Verilerini Kaydet"',
      '${d}sfd.InitialDirectory = "$defaultDir"',
      '${d}sfd.FileName = "$guvenliAd.json"',
      '${d}sfd.Filter = "GSB Müsabaka Dosyası (*.json)|*.json|Tüm Dosyalar (*.*)|*.*"',
      'if (${d}sfd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
      '  ${d}b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes(${d}sfd.FileName))',
      '  [Console]::Out.WriteLine(${d}b64)',
      '}',
    ];
    await psFile.writeAsBytes(
        <int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))],
        flush: true);
    final res = await Process.run(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
      runInShell: true,
    );
    try {
      if (psFile.existsSync()) psFile.deleteSync();
    } catch (_) {}
    final b64Out = (res.stdout ?? '').toString().trim().split('\n').last.trim();
    if (b64Out.isEmpty) return;

    String yol = '';
    try {
      yol = utf8.decode(base64Decode(b64Out)).trim();
    } catch (_) {
      yol = b64Out;
    }
    if (yol.isEmpty) return;

    final jsonStr =
        const JsonEncoder.withIndent('  ').convert(_tumDurumuHaritayaCevir());
    await File(yol).writeAsString(jsonStr, encoding: utf8, flush: true);
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1B5E20),
          content: Text('Müsabaka dosyaya kaydedildi: $yol'),
        ),
      );
    }
  }

  Future<void> _musabakaDosyadanYukle() async {
    if (!Platform.isWindows) return;
    final defaultDir = BelgeCiktiServisi.ciktiKlasoruGetir().path;
    final d = String.fromCharCode(36);
    final psFile = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}_gsb_musabaka_load.ps1');
    final psLines = <String>[
      '[Console]::OutputEncoding = [System.Text.Encoding]::UTF8',
      'Add-Type -AssemblyName System.Windows.Forms',
      '${d}ofd = New-Object System.Windows.Forms.OpenFileDialog',
      '${d}ofd.Title = "Kayıtlı Müsabaka Dosyasını Seçin"',
      '${d}ofd.InitialDirectory = "$defaultDir"',
      '${d}ofd.Filter = "GSB Müsabaka Dosyası (*.json)|*.json|Tüm Dosyalar (*.*)|*.*"',
      'if (${d}ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
      '  ${d}b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes(${d}ofd.FileName))',
      '  [Console]::Out.WriteLine(${d}b64)',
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
    final b64Load = (res.stdout ?? '').toString().trim().split('\n').last.trim();
    if (b64Load.isEmpty) return;
    String yol = '';
    try {
      yol = utf8.decode(base64Decode(b64Load)).trim();
    } catch (_) {
      yol = b64Load;
    }
    if (yol.isEmpty) return;

    try {
      final raw = await File(yol).readAsString(encoding: utf8);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        setState(() {
          _tumDurumuHaritadanYukle(decoded);
        });
        _otomatikYerelKaydet();
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF0F2942),
              content: Text(
                  'Müsabaka başarıyla yüklendi (${_musabakaBilgileri.musabakaAdi.isEmpty ? yol : _musabakaBilgileri.musabakaAdi}).'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Müsabaka dosyası okunamadı: $e'),
          ),
        );
      }
    }
  }

  void _katsayiIleBrutleriYenile(double yeniKatsayi) {
    setState(() {
      _katsayi = yeniKatsayi;
      for (final kalem in _tarifeKalemleri) {
        kalem.gsbBrut = yuvarlaKurus(kalem.gsbGosterge * yeniKatsayi);
        kalem.kurumDisiBrut =
            yuvarlaKurus(kalem.kurumDisiGosterge * yeniKatsayi);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hakemTarifeleri = _tarifeKalemleri
        .where((t) => t.kategori == BordroKategorisi.hakem)
        .toList();
    final personelTarifeleri = _tarifeKalemleri
        .where((t) => t.kategori == BordroKategorisi.personel)
        .toList();
    final sozlesmeliTarifeleri = personelTarifeleri;

    final Color ustBarZemin =
        _koyuMod ? const Color(0xFF0A1929) : Colors.white;
    final Color ustBarCizgi =
        _koyuMod ? const Color(0xFF1E3A5F) : const Color(0xFFE2E8F0);
    final Color anaZemin =
        _koyuMod ? const Color(0xFF101824) : const Color(0xFFF4F6F9);
    final Color ikonRenk =
        _koyuMod ? const Color(0xFFE2E8F0) : const Color(0xFF0F2942);

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape &&
            _tamEkran) {
          _tamEkranAyarla(false);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: anaZemin,
        body: Row(
        children: [
          NavigationRail(
            extended: true,
            minExtendedWidth: 220,
            backgroundColor: const Color(0xFF0F2942),
            selectedIconTheme: const IconThemeData(color: Colors.white),
            unselectedIconTheme: IconThemeData(color: Colors.grey.shade400),
            selectedLabelTextStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelTextStyle: TextStyle(color: Colors.grey.shade400),
            indicatorColor: const Color(0xFF7A0C24),
            leading: Padding(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 112,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.memory(
                      gsbResmiLogoBytes,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      gaplessPlayback: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const SizedBox(
                    width: 184,
                    child: Text(
                      'SAYMAN BORDRO\nYÖNETİM SİSTEMİ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            selectedIndex: _seciliSayfa,
            onDestinationSelected: (index) {
              setState(() => _seciliSayfa = index);
            },
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events),
                label: Text('Müsabaka'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate),
                label: Text('Bordro ve Hesaplama'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.folder_copy_outlined),
                selectedIcon: Icon(Icons.folder_copy),
                label: Text('Belgeler'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune),
                label: Text('Ücret Tarifesi'),
              ),
            ],
            trailing: const Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 12, 12, 18),
                  child: _GelistiriciKarti(),
                ),
              ),
            ),
          ),
          Expanded(
            child: RepaintBoundary(
              child: KeyedSubtree(
                key: ValueKey<int>(_seciliSayfa),
                child: _seciliSayfa == 0
                    ? MusabakaEkrani(
                  bilgiler: _musabakaBilgileri,
                  onGuncelle: () {
                    setState(() {});
                    _otomatikYerelKaydet();
                  },
                  onMusabakaKaydetDosyaya: _musabakaDosyayaKaydet,
                  onMusabakaYukleDosyadan: _musabakaDosyadanYukle,
                )
                    : (_seciliSayfa == 1
                        ? BordroEkrani(
                  musabakaBilgileri: _musabakaBilgileri,
                  musabakaTarihleri: _musabakaBilgileri.seciliTarihler,
                  hakemTarifeleri: hakemTarifeleri,
                  personelTarifeleri: personelTarifeleri,
                  sozlesmeliTarifeleri: sozlesmeliTarifeleri,
                  hakemKayitlari: _hakemKayitlari,
                  personelKayitlari: _personelKayitlari,
                  sozlesmeliKayitlari: _sozlesmeliKayitlari,
                  donemBasligi: _donemBasligi,
                  damgaOraniBinde: _damgaOraniBinde,
                  onHakemEkle: (yeni) {
                    setState(() => _hakemKayitlari.add(yeni)); _otomatikYerelKaydet();
                  },
                  onHakemSil: (id) {
                    setState(() =>
                        _hakemKayitlari.removeWhere((k) => k.id == id));
                  },
                  onHakemSirala: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = _hakemKayitlari.removeAt(oldIndex);
                      _hakemKayitlari.insert(newIndex, item);
                    });
                  },
                  onHakemTemizle: () {
                    setState(() => _hakemKayitlari.clear());
                  },
                  onPersonelEkle: (yeni) {
                    setState(() => _personelKayitlari.add(yeni)); _otomatikYerelKaydet();
                  },
                  onPersonelSil: (id) {
                    setState(() =>
                        _personelKayitlari.removeWhere((k) => k.id == id));
                  },
                  onPersonelSirala: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = _personelKayitlari.removeAt(oldIndex);
                      _personelKayitlari.insert(newIndex, item);
                    });
                  },
                  onPersonelTemizle: () {
                    setState(() => _personelKayitlari.clear());
                  },
                  onSozlesmeliEkle: (yeni) {
                    setState(() => _sozlesmeliKayitlari.add(yeni)); _otomatikYerelKaydet();
                  },
                  onSozlesmeliSil: (id) {
                    setState(() =>
                        _sozlesmeliKayitlari.removeWhere((k) => k.id == id));
                  },
                  onSozlesmeliSirala: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = _sozlesmeliKayitlari.removeAt(oldIndex);
                      _sozlesmeliKayitlari.insert(newIndex, item);
                    });
                  },
                  onSozlesmeliTemizle: () {
                    setState(() => _sozlesmeliKayitlari.clear());
                  },
                  onGuncelle: () { setState(() {}); _otomatikYerelKaydet(); },
                )
                        : (_seciliSayfa == 2
                            ? BelgelerEkrani(
                  musabakaBilgileri: _musabakaBilgileri,
                  hakemTarifeleri: hakemTarifeleri,
                  personelTarifeleri: personelTarifeleri,
                  sozlesmeliTarifeleri: sozlesmeliTarifeleri,
                  hakemKayitlari: _hakemKayitlari,
                  personelKayitlari: _personelKayitlari,
                  sozlesmeliKayitlari: _sozlesmeliKayitlari,
                  damgaOraniBinde: _damgaOraniBinde,
                  donemBasligi: _donemBasligi,
                )
                            : TarifeEkrani(
                  tarifeKalemleri: _tarifeKalemleri,
                  donemBasligi: _donemBasligi,
                  katsayi: _katsayi,
                  damgaOraniBinde: _damgaOraniBinde,
                  onKatsayiDegisti: _katsayiIleBrutleriYenile,
                  onDamgaOraniDegisti: (yeniOran) {
                    setState(() => _damgaOraniBinde = yeniOran);
                  },
                  onGuncelTabloEkle: (yeniDonemBasligi, yeniKatsayi) {
                    setState(() {
                      _donemBasligi = yeniDonemBasligi;
                      _katsayi = yeniKatsayi;
                      _tarifeKalemleri =
                          katsayiyaGoreTarifeOlustur(katsayi: yeniKatsayi);
                    });
                  },
                  onExceldenTabloYuklendi:
                      (yeniDonemBasligi, yeniKatsayi, yeniKalemler) {
                    setState(() {
                      _donemBasligi = yeniDonemBasligi;
                      _katsayi = yeniKatsayi;
                      _tarifeKalemleri = yeniKalemler;
                    });
                  },
                  onListeyiSil: () {
                    setState(() {
                      _tarifeKalemleri = [];
                    });
                  },
                  onGuncelle: () { setState(() {}); _otomatikYerelKaydet(); },
                ))),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}

class _GelistiriciKarti extends StatefulWidget {
  const _GelistiriciKarti();

  @override
  State<_GelistiriciKarti> createState() => _GelistiriciKartiState();
}

class _GelistiriciKartiState extends State<_GelistiriciKarti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  bool _uzerinde = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _scaleAnim = Tween<double>(begin: 0.94, end: 1.07).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _gelistiriciDialogAc() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
        content: SizedBox(
          width: 390,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF00695C).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified,
                  color: Color(0xFF00695C),
                  size: 32,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'GELİŞTİRİCİ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: Color(0xFF00695C),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Dinçer GERÇELER',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F2942),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Column(
                  children: [
                    Text(
                      'Gençlik ve Spor Bakanlığı',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Müsabaka Saymanlığı ve Bordro Sistemi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    SelectableText(
                      'dincer.gerceler@gsb.gov.tr',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC8102E),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Sürüm 1.6 • Bursa',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F2942),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Kapat'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _uzerinde = true),
      onExit: (_) => setState(() => _uzerinde = false),
      child: GestureDetector(
        onTap: _gelistiriciDialogAc,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 118,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: _uzerinde ? Colors.white : const Color(0xFFF2F7F6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _uzerinde
                  ? const Color(0xFF00695C)
                  : const Color(0xFFB2DFDB),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _uzerinde ? 0.22 : 0.10),
                blurRadius: _uzerinde ? 7 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00695C).withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: Color(0xFF00695C),
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'GELİŞTİRİCİ',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: Color(0xFF546E7A),
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'Dinçer GERÇELER',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
