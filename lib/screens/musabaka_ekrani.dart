import 'package:flutter/material.dart';
import '../utils/turkce_buyuk_harf_formatter.dart';

class MusabakaBilgileri {
  String? _kurumVeBirim;
  String get kurumVeBirim =>
      _kurumVeBirim ??
      'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE';
  set kurumVeBirim(String value) => _kurumVeBirim = value;

  String? _brans;
  String get brans => _brans ?? '';
  set brans(String value) => _brans = value;

  String? _ilTemsilcisi;
  String get ilTemsilcisi => _ilTemsilcisi ?? '';
  set ilTemsilcisi(String value) => _ilTemsilcisi = value;

  String? _imzaYetkilisi;
  String get imzaYetkilisi => _imzaYetkilisi ?? 'MÜSABAKA MÜDÜRÜ';
  set imzaYetkilisi(String value) => _imzaYetkilisi = value;

  String musabakaBirimi;
  String musabakaAdi;
  String musabakaYeri;
  List<DateTime> seciliTarihler;
  String musabakaMuduru;
  String musabakaSaymani;

  MusabakaBilgileri({
    String kurumVeBirim =
        'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE',
    String brans = '',
    String ilTemsilcisi = '',
    String imzaYetkilisi = 'MÜSABAKA MÜDÜRÜ',
    this.musabakaBirimi = '',
    this.musabakaAdi = '',
    this.musabakaYeri = '',
    List<DateTime>? seciliTarihler,
    this.musabakaMuduru = '',
    this.musabakaSaymani = '',
  })
      : _kurumVeBirim = kurumVeBirim,
        _brans = brans,
        _ilTemsilcisi = ilTemsilcisi,
        _imzaYetkilisi = imzaYetkilisi,
        seciliTarihler = seciliTarihler ?? [];
}

class MusabakaEkrani extends StatefulWidget {
  final MusabakaBilgileri bilgiler;
  final VoidCallback onGuncelle;
  final Future<void> Function()? onMusabakaKaydetDosyaya;
  final Future<void> Function()? onMusabakaYukleDosyadan;

  const MusabakaEkrani({
    super.key,
    required this.bilgiler,
    required this.onGuncelle,
    this.onMusabakaKaydetDosyaya,
    this.onMusabakaYukleDosyadan,
  });

  @override
  State<MusabakaEkrani> createState() => _MusabakaEkraniState();
}

class _MusabakaEkraniState extends State<MusabakaEkrani> {
  TextEditingController? _kurumUstController;
  TextEditingController? _kurumAltController;

  void _kurumBirimSenkronizeEt() {
    final ust = turkceBuyukHarf(_kurumUstController?.text ?? '');
    final alt = turkceBuyukHarf(_kurumAltController?.text ?? '');
    widget.bilgiler.kurumVeBirim =
        alt.trim().isEmpty ? ust.trim() : '${ust.trim()}\n${alt.trim()}';
    widget.onGuncelle();
  }

  void _kurumControllerHazirla() {
    if (_kurumUstController != null && _kurumAltController != null) return;
    final ham = (widget.bilgiler.kurumVeBirim as String?) ?? '';
    final satirlar = ham.split('\n');
    final hamUst = satirlar.isNotEmpty ? satirlar[0].trim() : '';
    final ustMetin = hamUst.isEmpty
        ? 'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE'
        : turkceBuyukHarf(hamUst);
    final altMetin = turkceBuyukHarf(
        satirlar.length > 1 ? satirlar.sublist(1).join(' ').trim() : '');
    if (hamUst.isEmpty) {
      widget.bilgiler.kurumVeBirim = ustMetin;
    }
    _kurumUstController = TextEditingController(text: ustMetin);
    _kurumAltController = TextEditingController(text: altMetin);
  }
    late final FocusNode _kurumUstFocus;
  late final FocusNode _kurumAltFocus;
  late final FocusNode _birimiFocus;
  late final FocusNode _bransFocus;
  late final FocusNode _adiFocus;
  late final FocusNode _yeriFocus;
  late final FocusNode _muduruFocus;
  late final FocusNode _ilTemsilcisiFocus;
  late final FocusNode _saymaniFocus;
  late final TextEditingController _birimiController;
  TextEditingController? _bransController;
  TextEditingController get _bransCtrl => _bransController ??=
      TextEditingController(text: turkceBuyukHarf((widget.bilgiler.brans as String?) ?? ''));

  TextEditingController? _ilTemsilcisiController;
  TextEditingController get _ilTemsilcisiCtrl => _ilTemsilcisiController ??=
      TextEditingController(text: turkceBuyukHarf((widget.bilgiler.ilTemsilcisi as String?) ?? ''));

  late final TextEditingController _adiController;
  late final TextEditingController _yeriController;
  late final TextEditingController _muduruController;
  late final TextEditingController _saymaniController;

  static const List<String> _aylar = [
    'OCAK',
    'ŞUBAT',
    'MART',
    'NİSAN',
    'MAYIS',
    'HAZİRAN',
    'TEMMUZ',
    'AĞUSTOS',
    'EYLÜL',
    'EKİM',
    'KASIM',
    'ARALIK',
  ];

  static const List<String> _gunKisaltmalari = [
    'PZT',
    'SAL',
    'ÇAR',
    'PER',
    'CUM',
    'CMT',
    'PAZ',
  ];

  @override
  void initState() {
    super.initState();
    _kurumUstFocus = FocusNode();
    _kurumAltFocus = FocusNode();
    _birimiFocus = FocusNode();
    _bransFocus = FocusNode();
    _adiFocus = FocusNode();
    _yeriFocus = FocusNode();
    _muduruFocus = FocusNode();
    _ilTemsilcisiFocus = FocusNode();
    _saymaniFocus = FocusNode();
    _kurumControllerHazirla();
    _birimiController =
        TextEditingController(text: turkceBuyukHarf(widget.bilgiler.musabakaBirimi));
    _bransController = TextEditingController(text: turkceBuyukHarf((widget.bilgiler.brans as String?) ?? ''));
    _ilTemsilcisiController = TextEditingController(text: turkceBuyukHarf((widget.bilgiler.ilTemsilcisi as String?) ?? ''));
    _adiController = TextEditingController(text: turkceBuyukHarf(widget.bilgiler.musabakaAdi));
    _yeriController = TextEditingController(text: turkceBuyukHarf(widget.bilgiler.musabakaYeri));
    _muduruController =
        TextEditingController(text: turkceBuyukHarf(widget.bilgiler.musabakaMuduru));
    _saymaniController =
        TextEditingController(text: turkceBuyukHarf(widget.bilgiler.musabakaSaymani));
  }

  @override
  void didUpdateWidget(covariant MusabakaEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ham = (widget.bilgiler.kurumVeBirim as String?) ?? '';
    final satirlar = ham.split('\n');
    final ustMetin =
        turkceBuyukHarf(satirlar.isNotEmpty ? satirlar[0].trim() : '');
    final altMetin = turkceBuyukHarf(
        satirlar.length > 1 ? satirlar.sublist(1).join(' ').trim() : '');
    if (_kurumUstController != null &&
        turkceBuyukHarf(_kurumUstController!.text).trim() != ustMetin) {
      _kurumUstController!.text = ustMetin;
    }
    if (_kurumAltController != null &&
        turkceBuyukHarf(_kurumAltController!.text).trim() != altMetin) {
      _kurumAltController!.text = altMetin;
    }
    final birim = turkceBuyukHarf(widget.bilgiler.musabakaBirimi);
    if (_birimiController.text != birim) _birimiController.text = birim;
    final brans = turkceBuyukHarf((widget.bilgiler.brans as String?) ?? '');
    if (_bransController != null && _bransController!.text != brans) {
      _bransController!.text = brans;
    }
    final ilTem =
        turkceBuyukHarf((widget.bilgiler.ilTemsilcisi as String?) ?? '');
    if (_ilTemsilcisiController != null &&
        _ilTemsilcisiController!.text != ilTem) {
      _ilTemsilcisiController!.text = ilTem;
    }
    final adi = turkceBuyukHarf(widget.bilgiler.musabakaAdi);
    if (_adiController.text != adi) _adiController.text = adi;
    final yeri = turkceBuyukHarf(widget.bilgiler.musabakaYeri);
    if (_yeriController.text != yeri) _yeriController.text = yeri;
    final muduru = turkceBuyukHarf(widget.bilgiler.musabakaMuduru);
    if (_muduruController.text != muduru) _muduruController.text = muduru;
    final saymani = turkceBuyukHarf(widget.bilgiler.musabakaSaymani);
    if (_saymaniController.text != saymani) _saymaniController.text = saymani;
  }

  @override
  void dispose() {
    _kurumUstFocus.dispose();
    _kurumAltFocus.dispose();
    _birimiFocus.dispose();
    _bransFocus.dispose();
    _adiFocus.dispose();
    _yeriFocus.dispose();
    _muduruFocus.dispose();
    _ilTemsilcisiFocus.dispose();
    _saymaniFocus.dispose();
    _kurumUstController?.dispose();
    _kurumAltController?.dispose();
    _birimiController.dispose();
    _bransController?.dispose();
    _ilTemsilcisiController?.dispose();
    _adiController.dispose();
    _yeriController.dispose();
    _muduruController.dispose();
    _saymaniController.dispose();
    super.dispose();
  }

  String _tarihFormat(DateTime d) {
    final String gun = d.day.toString().padLeft(2, '0');
    final String ay = d.month.toString().padLeft(2, '0');
    return '$gun.$ay.${d.year}';
  }

  bool _ayniGunMu(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _seciliTarihlerOzeti(List<DateTime> tarihler) {
    if (tarihler.isEmpty) return 'TARİH SEÇMEK İÇİN TIKLAYINIZ';
    final List<DateTime> sirali = List<DateTime>.from(tarihler)
      ..sort((a, b) => a.compareTo(b));

    final Map<String, List<String>> gruplar = {};
    for (final d in sirali) {
      final String ay = d.month.toString().padLeft(2, '0');
      final String anahtar = '$ay / ${d.year}';
      final String gun = d.day.toString().padLeft(2, '0');
      gruplar.putIfAbsent(anahtar, () => []).add(gun);
    }

    return gruplar.entries
        .map((e) => '${e.value.join('-')} / ${e.key}')
        .join(', ');
  }

  Future<void> _cokluTakvimAc() async {
    final List<DateTime> geciciSecim = widget.bilgiler.seciliTarihler
        .map((d) => DateTime(d.year, d.month, d.day))
        .toList();
    DateTime gorunenAy = geciciSecim.isNotEmpty
        ? DateTime(geciciSecim.first.year, geciciSecim.first.month, 1)
        : DateTime(DateTime.now().year, DateTime.now().month, 1);

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final int ayinGunSayisi =
                DateTime(gorunenAy.year, gorunenAy.month + 1, 0).day;
            final int ilkGunHafta =
                DateTime(gorunenAy.year, gorunenAy.month, 1).weekday; // 1=Pzt

            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                width: 430,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F2942).withValues(alpha: 0.24),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 13),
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
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.calendar_month_rounded,
                                color: Colors.white, size: 19),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'MÜSABAKA TARİHLERİNİ SEÇİN',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                                color: Colors.white,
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F2942),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              setDialogState(() {
                                gorunenAy = DateTime(
                                    gorunenAy.year, gorunenAy.month - 1, 1);
                              });
                            },
                            icon: const Icon(Icons.chevron_left,
                                color: Colors.white),
                            tooltip: 'Önceki Ay',
                          ),
                          Text(
                            '${_aylar[gorunenAy.month - 1]} ${gorunenAy.year}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setDialogState(() {
                                gorunenAy = DateTime(
                                    gorunenAy.year, gorunenAy.month + 1, 1);
                              });
                            },
                            icon: const Icon(Icons.chevron_right,
                                color: Colors.white),
                            tooltip: 'Sonraki Ay',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _gunKisaltmalari
                          .map(
                            (g) => Expanded(
                              child: Center(
                                child: Text(
                                  g,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 6),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                      ),
                      itemCount: (ilkGunHafta - 1) + ayinGunSayisi,
                      itemBuilder: (context, index) {
                        if (index < ilkGunHafta - 1) {
                          return const SizedBox.shrink();
                        }
                        final int gunNo = index - (ilkGunHafta - 1) + 1;
                        final DateTime gun = DateTime(
                            gorunenAy.year, gorunenAy.month, gunNo);
                        final bool secili =
                            geciciSecim.any((d) => _ayniGunMu(d, gun));
                        final bool bugun = _ayniGunMu(gun, DateTime.now());

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            setDialogState(() {
                              if (secili) {
                                geciciSecim
                                    .removeWhere((d) => _ayniGunMu(d, gun));
                              } else {
                                geciciSecim.add(gun);
                                geciciSecim.sort((a, b) => a.compareTo(b));
                              }
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: secili
                                  ? const Color(0xFF7A0C24)
                                  : (bugun
                                      ? const Color(0xFFFFEBEE)
                                      : Colors.grey.shade100),
                              borderRadius: BorderRadius.circular(8),
                              border: bugun && !secili
                                  ? Border.all(
                                      color: const Color(0xFF7A0C24),
                                      width: 1.4)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                '$gunNo',
                                style: TextStyle(
                                  fontWeight: secili || bugun
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: secili
                                      ? Colors.white
                                      : const Color(0xFF0F2942),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        geciciSecim.isEmpty
                            ? 'BİRDEN FAZLA GÜN SEÇMEK İÇİN GÜNLERE TEK TEK TIKLAYINIZ.'
                            : 'SEÇİLİ: ${_seciliTarihlerOzeti(geciciSecim)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F2942),
                        ),
                      ),
                    ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        border:
                            Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (geciciSecim.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                setDialogState(() => geciciSecim.clear());
                              },
                              child: Text(
                                'TEMİZLE',
                                style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text(
                              'VAZGEÇ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC8102E),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                widget.bilgiler.seciliTarihler = geciciSecim;
                              });
                              widget.onGuncelle();
                              Navigator.of(ctx).pop();
                            },
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text(
                              'TARİHLERİ KAYDET',
                              style: TextStyle(fontWeight: FontWeight.bold),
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
        );
      },
    );
  }

  void _kaydet() {
    _kurumBirimSenkronizeEt();
    widget.bilgiler.musabakaBirimi =
        turkceBuyukHarf(_birimiController.text.trim());
    widget.bilgiler.brans = turkceBuyukHarf(_bransCtrl.text.trim());
    widget.bilgiler.ilTemsilcisi = turkceBuyukHarf(_ilTemsilcisiCtrl.text.trim());
    widget.bilgiler.musabakaAdi = turkceBuyukHarf(_adiController.text.trim());
    widget.bilgiler.musabakaYeri = turkceBuyukHarf(_yeriController.text.trim());
    widget.bilgiler.musabakaMuduru =
        turkceBuyukHarf(_muduruController.text.trim());
    widget.bilgiler.musabakaSaymani =
        turkceBuyukHarf(_saymaniController.text.trim());
    widget.onGuncelle();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF00695C),
        content: Text(
          'MÜSABAKA BİLGİLERİ KAYDEDİLDİ.',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<DateTime> siraliTarihler =
        List<DateTime>.from(widget.bilgiler.seciliTarihler)
          ..sort((a, b) => a.compareTo(b));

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
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events, color: Color(0xFF7A0C24), size: 24),
                  SizedBox(width: 10),
                  Text(
                    'MÜSABAKA BİLGİLERİ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F2942),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: widget.onMusabakaYukleDosyadan,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F2942),
                      side: const BorderSide(
                          color: Color(0xFF0F2942), width: 1.4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.folder_open_rounded, size: 18),
                    label: const Text(
                      'MÜSABAKA YÜKLE',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      _kaydet();
                      if (widget.onMusabakaKaydetDosyaya != null) {
                        await widget.onMusabakaKaydetDosyaya!();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.save_as_rounded, size: 18),
                    label: const Text(
                      'MÜSABAKA KAYDET',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0F2942), Color(0xFF7A0C24)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F2942)
                                  .withValues(alpha: 0.20),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.28)),
                              ),
                              child: const Icon(
                                Icons.emoji_events_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'MÜSABAKA BİLGİLERİ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  Text(
                                    'Dilekçe, bordro, icmal ve görevli belgelerinin başlık/imza verileri buradan beslenir',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(18),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'KURUM VE MÜSABAKA DETAYLARI',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: Color(0xFF0F2942),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Builder(
                              builder: (context) {
                                _kurumControllerHazirla();
                                return Column(
                                  children: [
                                    TextField(
                                      controller: _kurumUstController,
                                      focusNode: _kurumUstFocus,
                                      textInputAction: TextInputAction.next,
                                      onSubmitted: (_) =>
                                          _kurumAltFocus.requestFocus(),
                                      inputFormatters: const [
                                        TurkceBuyukHarfFormatter()
                                      ],
                                      onChanged: (_) =>
                                          _kurumBirimSenkronizeEt(),
                                      decoration: InputDecoration(
                                        labelText:
                                            'İL MÜDÜRLÜĞÜ (DİLEKÇE 1. SATIR)',
                                        hintText:
                                            'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE',
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        prefixIcon: const Icon(
                                            Icons.account_balance_outlined),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFCBD5E1)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFCBD5E1)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          borderSide: const BorderSide(
                                              color: Color(0xFF7A0C24),
                                              width: 1.8),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    TextField(
                                      controller: _kurumAltController,
                                      focusNode: _kurumAltFocus,
                                      maxLines: 1,
                                      inputFormatters: const [
                                        TurkceBuyukHarfFormatter()
                                      ],
                                      textInputAction: TextInputAction.next,
                                      onSubmitted: (_) =>
                                          _birimiFocus.requestFocus(),
                                      onChanged: (_) =>
                                          _kurumBirimSenkronizeEt(),
                                      decoration: InputDecoration(
                                        labelText:
                                            'BAĞLI BİRİM / ŞUBE MÜDÜRLÜĞÜ (DİLEKÇE 2. SATIR — İSTEĞE BAĞLI)',
                                        hintText:
                                            'ÖRNEK: OKUL SPORLARI ŞUBE BİRİMİ',
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        prefixIcon: const Icon(
                                            Icons.subdirectory_arrow_right_rounded),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFCBD5E1)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFCBD5E1)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          borderSide: const BorderSide(
                                              color: Color(0xFF7A0C24),
                                              width: 1.8),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _birimiController,
                                    focusNode: _birimiFocus,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        _bransFocus.requestFocus(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.musabakaBirimi = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'MÜSABAKA BİRİMİ',
                                      hintText:
                                          'ÖRNEK: OKUL SPORLARI',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon:
                                          const Icon(Icons.apartment_outlined),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _bransCtrl,
                                    focusNode: _bransFocus,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        _adiFocus.requestFocus(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.brans = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'BRANŞ (ÖRNEĞİN: BADMİNTON)',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon: const Icon(Icons.sports),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _adiController,
                                    focusNode: _adiFocus,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        _yeriFocus.requestFocus(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.musabakaAdi = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'MÜSABAKA ADI',
                                      hintText:
                                          'ÖRNEK: YILDIZLAR KIZ ERKEK İL BİRİNCİLİĞİ',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon: const Icon(
                                          Icons.emoji_events_outlined),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _yeriController,
                                    focusNode: _yeriFocus,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        _muduruFocus.requestFocus(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.musabakaYeri = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'MÜSABAKA YERİ',
                                      hintText:
                                          'ÖRNEK: NİLÜFER GENÇLİK MERKEZİNDE',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon:
                                          const Icon(Icons.location_on_outlined),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            InkWell(
                              onTap: _cokluTakvimAc,
                              borderRadius: BorderRadius.circular(11),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText:
                                      'MÜSABAKA TARİHİ (BİRDEN FAZLA GÜN SEÇİLEBİLİR)',
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  prefixIcon:
                                      const Icon(Icons.calendar_month_outlined),
                                  suffixIcon: const Icon(Icons.edit_calendar,
                                      color: Color(0xFF7A0C24)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(11),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFCBD5E1)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(11),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFCBD5E1)),
                                  ),
                                ),
                                child: Text(
                                  _seciliTarihlerOzeti(siraliTarihler),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: siraliTarihler.isNotEmpty
                                        ? FontWeight.w700
                                        : FontWeight.normal,
                                    color: siraliTarihler.isNotEmpty
                                        ? const Color(0xFF0F2942)
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                            if (siraliTarihler.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: siraliTarihler.map((tarih) {
                                  return Chip(
                                    backgroundColor: const Color(0xFFFFEBEE),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    label: Text(
                                      _tarihFormat(tarih),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF7A0C24),
                                        fontSize: 12,
                                      ),
                                    ),
                                    deleteIcon: const Icon(Icons.close,
                                        size: 16, color: Color(0xFF7A0C24)),
                                    onDeleted: () {
                                      setState(() {
                                        widget.bilgiler.seciliTarihler
                                            .removeWhere(
                                                (d) => _ayniGunMu(d, tarih));
                                      });
                                      widget.onGuncelle();
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(18),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'YETKİLİ VE İMZA BİLGİLERİ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: Color(0xFF0F2942),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _muduruController,
                                    focusNode: _muduruFocus,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        _ilTemsilcisiFocus.requestFocus(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.musabakaMuduru = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'MÜSABAKA MÜDÜRÜ',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon:
                                          const Icon(Icons.person_outline),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _ilTemsilcisiCtrl,
                                    focusNode: _ilTemsilcisiFocus,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) =>
                                        _saymaniFocus.requestFocus(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.ilTemsilcisi = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'İL TEMSİLCİSİ',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon:
                                          const Icon(Icons.badge_outlined),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _saymaniController,
                                    focusNode: _saymaniFocus,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _kaydet(),
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    onChanged: (v) {
                                      widget.bilgiler.musabakaSaymani = v;
                                      widget.onGuncelle();
                                    },
                                    decoration: InputDecoration(
                                      labelText: 'MÜSABAKA SAYMANI',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      prefixIcon: const Icon(
                                          Icons.account_balance_wallet_outlined),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(11),
                                        borderSide: const BorderSide(
                                            color: Color(0xFF7A0C24),
                                            width: 1.8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: _kaydet,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC8102E),
                            foregroundColor: Colors.white,
                            elevation: 3,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 26, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.save_rounded, size: 20),
                          label: const Text(
                            'BİLGİLERİ KAYDET',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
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
      ],
    );
  }
}
