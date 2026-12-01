import 'dart:io';
import 'package:flutter/material.dart';
import '../models/bordro_models.dart';
import '../services/belge_cikti_servisi.dart';
import '../utils/turkce_buyuk_harf_formatter.dart';
import 'musabaka_ekrani.dart';

class BelgelerEkrani extends StatefulWidget {
  final MusabakaBilgileri musabakaBilgileri;
  final List<TarifeKalemi> hakemTarifeleri;
  final List<TarifeKalemi> personelTarifeleri;
  final List<TarifeKalemi> sozlesmeliTarifeleri;
  final List<BordroKaydi> hakemKayitlari;
  final List<BordroKaydi> personelKayitlari;
  final List<BordroKaydi> sozlesmeliKayitlari;
  final double damgaOraniBinde;
  final String donemBasligi;

  const BelgelerEkrani({
    super.key,
    required this.musabakaBilgileri,
    required this.hakemTarifeleri,
    required this.personelTarifeleri,
    required this.sozlesmeliTarifeleri,
    required this.hakemKayitlari,
    required this.personelKayitlari,
    required this.sozlesmeliKayitlari,
    required this.damgaOraniBinde,
    required this.donemBasligi,
  });

  @override
  State<BelgelerEkrani> createState() => _BelgelerEkraniState();
}

class _BelgelerEkraniState extends State<BelgelerEkrani> {
  bool _islemSuruyor = false;
  DateTime? _seciliBordroGunu;

  List<DateTime> get _siraliMusabakaGunleri {
    final list = widget.musabakaBilgileri.seciliTarihler
        .map((d) => DateTime(d.year, d.month, d.day))
        .toList()
      ..sort((a, b) => a.compareTo(b));
    final unique = <DateTime>[];
    for (final d in list) {
      if (!unique.any((x) =>
          x.year == d.year && x.month == d.month && x.day == d.day)) {
        unique.add(d);
      }
    }
    return unique;
  }

  MusabakaBilgileri _bordroIcinMusabakaBilgisi() {
    if (_seciliBordroGunu == null) return widget.musabakaBilgileri;
    final m = widget.musabakaBilgileri;
    return MusabakaBilgileri(
      kurumVeBirim: m.kurumVeBirim,
      brans: m.brans,
      ilTemsilcisi: m.ilTemsilcisi,
      imzaYetkilisi: m.imzaYetkilisi,
      musabakaBirimi: m.musabakaBirimi,
      musabakaAdi: m.musabakaAdi,
      musabakaYeri: m.musabakaYeri,
      seciliTarihler: <DateTime>[_seciliBordroGunu!],
      musabakaMuduru: m.musabakaMuduru,
      musabakaSaymani: m.musabakaSaymani,
    );
  }

  void _bordroGunuDegistir(DateTime? yeniGun) {
    setState(() {
      _seciliBordroGunu = yeniGun;
      _duzenlenmisHakemBordro = null;
      _duzenlenmisPersonelBordro = null;
      _duzenlenmisSozlesmeliBordro = null;
    });
  }
  final Map<BelgeTuru, List<List<String>>> _duzenlenmisBelgeler = {};
  IlTemsilcisiDilekceVerisi? _duzenlenmisDilekce;
  BordroIcmaliVerisi? _duzenlenmisIcmal;
  PersonelHakemTopluIcmalVerisi? _duzenlenmisTopluIcmal;
  SozlesmeliBordroVerisi? _duzenlenmisSozlesmeliBordro;
  PersonelBordroVerisi? _duzenlenmisPersonelBordro;
  HakemBordroVerisi? _duzenlenmisHakemBordro;
  BilgilerBelgesiVerisi? _duzenlenmisBilgiler;

  BilgilerBelgesiVerisi _aktifBilgilerVerisiniAl() {
    final taze = BelgeCiktiServisi.varsayilanBilgilerBelgesiOlustur(
      musabakaBilgileri: widget.musabakaBilgileri,
      hakemTarifeleri: widget.hakemTarifeleri,
      personelTarifeleri: widget.personelTarifeleri,
      sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
      hakemKayitlari: widget.hakemKayitlari,
      personelKayitlari: widget.personelKayitlari,
      sozlesmeliKayitlari: widget.sozlesmeliKayitlari,
    );
    if (_duzenlenmisBilgiler != null) {
      final kayitli = _duzenlenmisBilgiler!.kopyala();
      kayitli.ustBaslik = taze.ustBaslik;
      kayitli.solImzaAd = taze.solImzaAd;
      kayitli.solImzaUnvan = taze.solImzaUnvan;
      kayitli.sagImzaAd = taze.sagImzaAd;
      kayitli.sagImzaUnvan = taze.sagImzaUnvan;
      return kayitli;
    }
    return taze;
  }

  HakemBordroVerisi _aktifHakemBordroAl() {
    final gunBilgisi = _bordroIcinMusabakaBilgisi();
    final gunKayitlari = BelgeCiktiServisi.guneGoreFiltrele(
      widget.hakemKayitlari,
      _seciliBordroGunu,
    );
    final taze = BelgeCiktiServisi.varsayilanHakemBordroOlustur(
      musabakaBilgileri: gunBilgisi,
      hakemTarifeleri: widget.hakemTarifeleri,
      hakemKayitlari: gunKayitlari,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    if (_duzenlenmisHakemBordro != null) {
      final kayitli = _duzenlenmisHakemBordro!.kopyala();
      kayitli.ustBaslik = taze.ustBaslik;
      kayitli.solImzaAd = taze.solImzaAd;
      kayitli.solImzaUnvan = taze.solImzaUnvan;
      kayitli.sagImzaAd = taze.sagImzaAd;
      kayitli.sagImzaUnvan = taze.sagImzaUnvan;
      return kayitli;
    }
    return taze;
  }

  PersonelBordroVerisi _aktifPersonelBordroAl() {
    final gunBilgisi = _bordroIcinMusabakaBilgisi();
    final gunKayitlari = BelgeCiktiServisi.guneGoreFiltrele(
      widget.personelKayitlari,
      _seciliBordroGunu,
    );
    final taze = BelgeCiktiServisi.varsayilanPersonelBordroOlustur(
      musabakaBilgileri: gunBilgisi,
      personelTarifeleri: widget.personelTarifeleri,
      personelKayitlari: gunKayitlari,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    if (_duzenlenmisPersonelBordro != null) {
      final kayitli = _duzenlenmisPersonelBordro!.kopyala();
      kayitli.ustBaslik = taze.ustBaslik;
      kayitli.solImzaAd = taze.solImzaAd;
      kayitli.solImzaUnvan = taze.solImzaUnvan;
      kayitli.sagImzaAd = taze.sagImzaAd;
      kayitli.sagImzaUnvan = taze.sagImzaUnvan;
      return kayitli;
    }
    return taze;
  }

  SozlesmeliBordroVerisi _aktifSozlesmeliBordroAl() {
    final gunBilgisi = _bordroIcinMusabakaBilgisi();
    final gunKayitlari = BelgeCiktiServisi.guneGoreFiltrele(
      widget.sozlesmeliKayitlari,
      _seciliBordroGunu,
    );
    final taze = BelgeCiktiServisi.varsayilanSozlesmeliBordroOlustur(
      musabakaBilgileri: gunBilgisi,
      sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
      sozlesmeliKayitlari: gunKayitlari,
    );
    if (_duzenlenmisSozlesmeliBordro != null) {
      final kayitli = _duzenlenmisSozlesmeliBordro!.kopyala();
      kayitli.ustBaslik = taze.ustBaslik;
      kayitli.solImzaAd = taze.solImzaAd;
      kayitli.solImzaUnvan = taze.solImzaUnvan;
      kayitli.sagImzaAd = taze.sagImzaAd;
      kayitli.sagImzaUnvan = taze.sagImzaUnvan;
      final String guncelTarih =
          BelgeCiktiServisi.tarihOzeti(gunBilgisi.seciliTarihler);
      if (guncelTarih.isNotEmpty) {
        for (final s in kayitli.satirlar) {
          s.gorevYaptigiTarih = guncelTarih;
        }
      }
      return kayitli;
    }
    return taze;
  }

  PersonelHakemTopluIcmalVerisi _aktifTopluIcmalVerisiniAl() {
    final taze = BelgeCiktiServisi.varsayilanTopluIcmalOlustur(
      musabakaBilgileri: widget.musabakaBilgileri,
      hakemTarifeleri: widget.hakemTarifeleri,
      personelTarifeleri: widget.personelTarifeleri,
      hakemKayitlari: widget.hakemKayitlari,
      personelKayitlari: widget.personelKayitlari,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    if (_duzenlenmisTopluIcmal != null) {
      final kayitli = _duzenlenmisTopluIcmal!.kopyala();
      kayitli.ustBaslik = taze.ustBaslik;
      kayitli.musabakaTarihi = taze.musabakaTarihi;
      if (taze.saymanAdi.isNotEmpty) {
        kayitli.saymanAdi = taze.saymanAdi;
      }
      return kayitli;
    }
    return taze;
  }

  BordroIcmaliVerisi _aktifIcmalVerisiniAl() {
    final taze = BelgeCiktiServisi.varsayilanBordroIcmaliOlustur(
      musabakaBilgileri: widget.musabakaBilgileri,
      hakemTarifeleri: widget.hakemTarifeleri,
      personelTarifeleri: widget.personelTarifeleri,
      hakemKayitlari: widget.hakemKayitlari,
      personelKayitlari: widget.personelKayitlari,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    if (_duzenlenmisIcmal != null) {
      final kayitli = _duzenlenmisIcmal!.kopyala();
      kayitli.kirmiziBaslikKismi = taze.kirmiziBaslikKismi;
      kayitli.musabakaTarihi = taze.musabakaTarihi;
      if (taze.saymanAdi.isNotEmpty) {
        kayitli.saymanAdi = taze.saymanAdi;
      }
      return kayitli;
    }
    return taze;
  }

  IlTemsilcisiDilekceVerisi _aktifDilekceVerisiniAl() {
    if (_duzenlenmisDilekce != null) {
      return _duzenlenmisDilekce!.kopyala();
    }
    return BelgeCiktiServisi.varsayilanDilekceOlustur(widget.musabakaBilgileri);
  }

  List<List<String>> _belgeSatirlariniAl(BelgeTuru tur) {
    if (_duzenlenmisBelgeler.containsKey(tur)) {
      return _duzenlenmisBelgeler[tur]!
          .map((r) => List<String>.from(r))
          .toList();
    }
    return BelgeCiktiServisi.metinSatirlariniGetir(
      tur: tur,
      musabakaBilgileri: widget.musabakaBilgileri,
      hakemTarifeleri: widget.hakemTarifeleri,
      personelTarifeleri: widget.personelTarifeleri,
      sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
      hakemKayitlari: widget.hakemKayitlari,
      personelKayitlari: widget.personelKayitlari,
      sozlesmeliKayitlari: widget.sozlesmeliKayitlari,
      damgaOraniBinde: widget.damgaOraniBinde,
      donemBasligi: widget.donemBasligi,
    );
  }

  IconData _belgeIkonu(BelgeTuru tur) {
    switch (tur) {
      case BelgeTuru.ilTemsilcisiDilekcesi:
        return Icons.description_outlined;
      case BelgeTuru.bordroIcmali:
        return Icons.summarize_outlined;
      case BelgeTuru.personelHakemTopluIcmal:
        return Icons.groups_outlined;
      case BelgeTuru.sozlesmeliPersonelBordrosu:
        return Icons.assignment_ind_outlined;
      case BelgeTuru.personelBordrosu:
        return Icons.badge_outlined;
      case BelgeTuru.hakemBordrosu:
        return Icons.sports_handball_outlined;
      case BelgeTuru.bilgiler:
        return Icons.info_outline;
    }
  }

  Future<void> _resmiEvrakDilekceOnizleAc(BelgeBilgiModeli belge) async {
    final m = widget.musabakaBilgileri;
    String seciliImzaTuru =
        ((m.imzaYetkilisi as String?) ?? 'MÜSABAKA MÜDÜRÜ');

    String yetkiliAdiGetir(String tur) {
      final ham = tur == 'İL TEMSİLCİSİ'
          ? (((m.ilTemsilcisi as String?) ?? '').trim())
          : m.musabakaMuduru.trim();
      return turkceBuyukHarf(ham);
    }

    IlTemsilcisiDilekceVerisi musabakaBilgilerindenTazeOlustur() {
      return BelgeCiktiServisi.varsayilanDilekceOlustur(m);
    }

    IlTemsilcisiDilekceVerisi baslangicVerisi =
        musabakaBilgilerindenTazeOlustur();
    if (_duzenlenmisDilekce != null) {
      final taze = musabakaBilgilerindenTazeOlustur();
      final aktifIsim = yetkiliAdiGetir(seciliImzaTuru);
      baslangicVerisi = IlTemsilcisiDilekceVerisi(
        makamBasligi: taze.makamBasligi,
        dilekceMetni: taze.dilekceMetni,
        mudurUnvani: seciliImzaTuru == 'İL TEMSİLCİSİ'
            ? 'İL TEMSİLCİSİ'
            : 'MÜSABAKA MÜDÜRÜ',
        mudurAdi: aktifIsim.isNotEmpty
            ? aktifIsim
            : turkceBuyukHarf(_duzenlenmisDilekce!.mudurAdi),
        gunSatirlari: _duzenlenmisDilekce!.gunSatirlari
            .map((g) => g.kopyala())
            .toList(),
      );
    }

    final makamCtrl = TextEditingController(text: baslangicVerisi.makamBasligi);
    final metinCtrl = TextEditingController(text: baslangicVerisi.dilekceMetni);
    final mudurCtrl = TextEditingController(text: baslangicVerisi.mudurAdi);

    List<Map<String, TextEditingController>> satirKontrolleriOlustur(
        List<DilekceGunSatiri> kaynak) {
      return kaynak
          .map((g) => {
                'tarih': TextEditingController(text: g.tarih),
                'baslama': TextEditingController(text: g.baslamaSaati),
                'bitis': TextEditingController(text: g.bitisSaati),
              })
          .toList();
    }

    final List<Map<String, TextEditingController>> saatSatirlari =
        satirKontrolleriOlustur(baslangicVerisi.gunSatirlari);

    void satirlariTemizle(List<Map<String, TextEditingController>> liste) {
      for (final s in liste) {
        s['tarih']!.dispose();
        s['baslama']!.dispose();
        s['bitis']!.dispose();
      }
      liste.clear();
    }

    IlTemsilcisiDilekceVerisi guncelVeriyiTopla() {
      return IlTemsilcisiDilekceVerisi(
        makamBasligi: makamCtrl.text.trim(),
        dilekceMetni: metinCtrl.text,
        mudurUnvani: seciliImzaTuru == 'İL TEMSİLCİSİ'
            ? 'İL TEMSİLCİSİ'
            : 'MÜSABAKA MÜDÜRÜ',
        mudurAdi: turkceBuyukHarf(mudurCtrl.text.trim()),
        gunSatirlari: saatSatirlari
            .map((s) => DilekceGunSatiri(
                  tarih: s['tarih']!.text.trim(),
                  baslamaSaati: s['baslama']!.text.trim(),
                  bitisSaati: s['bitis']!.text.trim(),
                ))
            .toList(),
      );
    }

    void degisiklikleriKaydet(IlTemsilcisiDilekceVerisi veri) {
      m.kurumVeBirim = veri.makamBasligi.split('\n').first.trim();
      m.imzaYetkilisi = seciliImzaTuru;
      if (seciliImzaTuru == 'İL TEMSİLCİSİ') {
        m.ilTemsilcisi = veri.mudurAdi;
      } else {
        m.musabakaMuduru = veri.mudurAdi;
      }
      setState(() {
        _duzenlenmisDilekce = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void altinaBosGunSatiriEkle(int index) {
              final yeniKontrol = {
                'tarih': TextEditingController(text: ''),
                'baslama': TextEditingController(text: ''),
                'bitis': TextEditingController(text: ''),
              };
              setDialogState(() {
                final insertPos =
                    (index + 1).clamp(0, saatSatirlari.length);
                saatSatirlari.insert(insertPos, yeniKontrol);
              });
            }

            void gunSatiriniSil(int index) {
              if (saatSatirlari.length <= 1) return;
              final silinen = saatSatirlari[index];
              setDialogState(() {
                saatSatirlari.removeAt(index);
              });
              silinen['tarih']!.dispose();
              silinen['baslama']!.dispose();
              silinen['bitis']!.dispose();
            }

            void imzaYetkilisiDegistir(String yeniTur) {
              m.imzaYetkilisi = yeniTur;
              setDialogState(() {
                seciliImzaTuru = yeniTur;
                mudurCtrl.text = yetkiliAdiGetir(yeniTur);
              });
            }

            void musabakaBilgilerindenYenile() {
              final taze = musabakaBilgilerindenTazeOlustur();
              setDialogState(() {
                makamCtrl.text = taze.makamBasligi;
                metinCtrl.text = taze.dilekceMetni;
                mudurCtrl.text = yetkiliAdiGetir(seciliImzaTuru);
                satirlariTemizle(saatSatirlari);
                saatSatirlari
                    .addAll(satirKontrolleriOlustur(taze.gunSatirlari));
              });
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.article_outlined, color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: musabakaBilgilerindenYenile,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'MÜSABAKA BİLGİLERİNDEN GÜNCELLE',
                      style: TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 860,
                height: 580,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 42, vertical: 34),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: makamCtrl,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          inputFormatters: const [TurkceBuyukHarfFormatter()],
                          style: const TextStyle(
                            fontFamily: 'Times New Roman',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.4,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: metinCtrl,
                          maxLines: null,
                          style: const TextStyle(
                            fontFamily: 'Times New Roman',
                            fontSize: 16,
                            color: Colors.black,
                            height: 1.55,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            width: 280,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  seciliImzaTuru == 'İL TEMSİLCİSİ'
                                      ? 'İL TEMSİLCİSİ'
                                      : 'MÜSABAKA MÜDÜRÜ',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Times New Roman',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ChoiceChip(
                                      label: const Text(
                                        'MÜSABAKA MÜDÜRÜ',
                                        style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      selected:
                                          seciliImzaTuru == 'MÜSABAKA MÜDÜRÜ',
                                      onSelected: (_) => imzaYetkilisiDegistir(
                                          'MÜSABAKA MÜDÜRÜ'),
                                    ),
                                    const SizedBox(width: 6),
                                    ChoiceChip(
                                      label: const Text(
                                        'İL TEMSİLCİSİ',
                                        style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      selected:
                                          seciliImzaTuru == 'İL TEMSİLCİSİ',
                                      onSelected: (_) => imzaYetkilisiDegistir(
                                          'İL TEMSİLCİSİ'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: mudurCtrl,
                                  textAlign: TextAlign.center,
                                  inputFormatters: const [
                                    TurkceBuyukHarfFormatter()
                                  ],
                                  style: const TextStyle(
                                    fontFamily: 'Times New Roman',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              flex: 12,
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text(
                                  'M Ü S A B A K A N I N',
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontFamily: 'Times New Roman',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.8,
                                    height: 1.0,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                            const Expanded(flex: 10, child: SizedBox.shrink()),
                            const Expanded(flex: 10, child: SizedBox.shrink()),
                            const SizedBox(width: 62),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1.2),
                            1: FlexColumnWidth(1.0),
                            2: FlexColumnWidth(1.0),
                            3: FixedColumnWidth(62),
                          },
                          border: TableBorder(
                            top: const BorderSide(
                                color: Colors.black87, width: 0.9),
                            bottom: const BorderSide(
                                color: Colors.black87, width: 0.9),
                            left: const BorderSide(
                                color: Colors.black87, width: 0.9),
                            right: BorderSide.none,
                            horizontalInside: const BorderSide(
                                color: Colors.black87, width: 0.9),
                            verticalInside: const BorderSide(
                                color: Colors.black87, width: 0.9),
                          ),
                          children: [
                            TableRow(
                              decoration:
                                  const BoxDecoration(color: Color(0xFFF3F4F6)),
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 6),
                                  child: Text(
                                    'TARİH',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontFamily: 'Times New Roman',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 6),
                                  child: Text(
                                    'BAŞLAMA SAATİ',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontFamily: 'Times New Roman',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 6),
                                  child: Text(
                                    'BİTİŞ SAATİ',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontFamily: 'Times New Roman',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ),
                                Container(
                                  color: Colors.white,
                                  child: const SizedBox(height: 28),
                                ),
                              ],
                            ),
                            ...List.generate(saatSatirlari.length, (idx) {
                              final s = saatSatirlari[idx];
                              return TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    child: TextField(
                                      controller: s['tarih'],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontFamily: 'Times New Roman',
                                          fontSize: 16),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding:
                                            EdgeInsets.symmetric(vertical: 4),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    child: TextField(
                                      controller: s['baslama'],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontFamily: 'Times New Roman',
                                          fontSize: 16),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding:
                                            EdgeInsets.symmetric(vertical: 4),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    child: TextField(
                                      controller: s['bitis'],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontFamily: 'Times New Roman',
                                          fontSize: 16),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding:
                                            EdgeInsets.symmetric(vertical: 4),
                                      ),
                                    ),
                                  ),
                                  // Hayali / silik + ve - butonlari
                                  Container(
                                    color: Colors.white,
                                    alignment: Alignment.center,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Tooltip(
                                          message:
                                              'Altına yeni boş gün satırı ekle',
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            onTap: () =>
                                                altinaBosGunSatiriEkle(idx),
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.grey.shade400
                                                      .withValues(alpha: 0.65),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Icon(
                                                Icons.add,
                                                size: 14,
                                                color: Colors.grey.shade500
                                                    .withValues(alpha: 0.75),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Tooltip(
                                          message: 'Bu gün satırını sil',
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            onTap: saatSatirlari.length > 1
                                                ? () => gunSatiriniSil(idx)
                                                : null,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.grey.shade400
                                                      .withValues(alpha: 0.65),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Icon(
                                                Icons.remove,
                                                size: 14,
                                                color: Colors.grey.shade500
                                                    .withValues(alpha: 0.75),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisDilekce = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    degisiklikleriKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    degisiklikleriKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelVeriyiTopla();
                    degisiklikleriKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content: Text(
                            'İl Temsilcisi Dilekçesi düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    makamCtrl.dispose();
    metinCtrl.dispose();
    mudurCtrl.dispose();
    satirlariTemizle(saatSatirlari);
  }

  Future<void> _bordroIcmaliOnizleAc(BelgeBilgiModeli belge) async {
    BordroIcmaliVerisi tazeIcmalOlustur() {
      return BelgeCiktiServisi.varsayilanBordroIcmaliOlustur(
        musabakaBilgileri: widget.musabakaBilgileri,
        hakemTarifeleri: widget.hakemTarifeleri,
        personelTarifeleri: widget.personelTarifeleri,
        hakemKayitlari: widget.hakemKayitlari,
        personelKayitlari: widget.personelKayitlari,
        damgaOraniBinde: widget.damgaOraniBinde,
      );
    }

    final aktif = _aktifIcmalVerisiniAl();

    final kirmiziBaslikCtrl =
        TextEditingController(text: aktif.kirmiziBaslikKismi);
    final siyahBaslikCtrl = TextEditingController(text: aktif.siyahBaslikKismi);
    final tarihCtrl = TextEditingController(text: aktif.musabakaTarihi);

    final pBrutCtrl = TextEditingController(text: aktif.personelBrut);
    final pGvCtrl = TextEditingController(text: aktif.personelGelirVergisi);
    final pDvCtrl = TextEditingController(text: aktif.personelDamgaVergisi);
    final pNetCtrl = TextEditingController(text: aktif.personelNetOdenen);

    final hBrutCtrl = TextEditingController(text: aktif.hakemBrut);
    final hGvCtrl = TextEditingController(text: aktif.hakemGelirVergisi);
    final hDvCtrl = TextEditingController(text: aktif.hakemDamgaVergisi);
    final hNetCtrl = TextEditingController(text: aktif.hakemNetOdenen);

    final tBrutCtrl = TextEditingController(text: aktif.toplamBrut);
    final tGvCtrl = TextEditingController(text: aktif.toplamGelirVergisi);
    final tDvCtrl = TextEditingController(text: aktif.toplamDamgaVergisi);
    final tNetCtrl = TextEditingController(text: aktif.toplamNetOdenen);
    final saymanAdiCtrl = TextEditingController(text: aktif.saymanAdi);
    final saymanUnvanCtrl = TextEditingController(text: aktif.saymanUnvani);

    void toplamlariYenidenHesapla() {
      final pB = BelgeCiktiServisi.paraCozTr(pBrutCtrl.text);
      final hB = BelgeCiktiServisi.paraCozTr(hBrutCtrl.text);
      final pG = BelgeCiktiServisi.paraCozTr(pGvCtrl.text);
      final hG = BelgeCiktiServisi.paraCozTr(hGvCtrl.text);
      final pD = BelgeCiktiServisi.paraCozTr(pDvCtrl.text);
      final hD = BelgeCiktiServisi.paraCozTr(hDvCtrl.text);
      final pN = BelgeCiktiServisi.paraCozTr(pNetCtrl.text);
      final hN = BelgeCiktiServisi.paraCozTr(hNetCtrl.text);

      tBrutCtrl.text = BelgeCiktiServisi.paraFormatTr(pB + hB);
      final topG = pG + hG;
      tGvCtrl.text = topG == 0 ? '' : BelgeCiktiServisi.paraFormatTr(topG);
      tDvCtrl.text = BelgeCiktiServisi.paraFormatTr(pD + hD);
      tNetCtrl.text = BelgeCiktiServisi.paraFormatTr(pN + hN);
    }

    BordroIcmaliVerisi guncelIcmalTopla() {
      return BordroIcmaliVerisi(
        kirmiziBaslikKismi: kirmiziBaslikCtrl.text.trim(),
        siyahBaslikKismi: siyahBaslikCtrl.text.trim(),
        musabakaTarihi: tarihCtrl.text.trim(),
        personelBrut: pBrutCtrl.text.trim(),
        personelGelirVergisi: pGvCtrl.text.trim(),
        personelDamgaVergisi: pDvCtrl.text.trim(),
        personelNetOdenen: pNetCtrl.text.trim(),
        hakemBrut: hBrutCtrl.text.trim(),
        hakemGelirVergisi: hGvCtrl.text.trim(),
        hakemDamgaVergisi: hDvCtrl.text.trim(),
        hakemNetOdenen: hNetCtrl.text.trim(),
        toplamBrut: tBrutCtrl.text.trim(),
        toplamGelirVergisi: tGvCtrl.text.trim(),
        toplamDamgaVergisi: tDvCtrl.text.trim(),
        toplamNetOdenen: tNetCtrl.text.trim(),
        saymanAdi: turkceBuyukHarf(saymanAdiCtrl.text.trim()),
        saymanUnvani: saymanUnvanCtrl.text.trim().isNotEmpty
            ? saymanUnvanCtrl.text.trim()
            : 'Müsabaka Saymanı',
      );
    }

    void icmalKaydet(BordroIcmaliVerisi veri) {
      widget.musabakaBilgileri.musabakaSaymani = veri.saymanAdi;
      setState(() {
        _duzenlenmisIcmal = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void bordrolardanGuncelle() {
              final taze = tazeIcmalOlustur();
              setDialogState(() {
                kirmiziBaslikCtrl.text = taze.kirmiziBaslikKismi;
                siyahBaslikCtrl.text = taze.siyahBaslikKismi;
                tarihCtrl.text = taze.musabakaTarihi;
                pBrutCtrl.text = taze.personelBrut;
                pGvCtrl.text = taze.personelGelirVergisi;
                pDvCtrl.text = taze.personelDamgaVergisi;
                pNetCtrl.text = taze.personelNetOdenen;
                hBrutCtrl.text = taze.hakemBrut;
                hGvCtrl.text = taze.hakemGelirVergisi;
                hDvCtrl.text = taze.hakemDamgaVergisi;
                hNetCtrl.text = taze.hakemNetOdenen;
                tBrutCtrl.text = taze.toplamBrut;
                tGvCtrl.text = taze.toplamGelirVergisi;
                tDvCtrl.text = taze.toplamDamgaVergisi;
                tNetCtrl.text = taze.toplamNetOdenen;
                saymanAdiCtrl.text = taze.saymanAdi;
                saymanUnvanCtrl.text = taze.saymanUnvani;
              });
            }

            Widget sayiHucre(TextEditingController c, {bool kalin = false}) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: TextField(
                  controller: c,
                  textAlign: TextAlign.right,
                  onChanged: (_) {
                    setDialogState(() {
                      toplamlariYenidenHesapla();
                    });
                  },
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: kalin ? FontWeight.bold : FontWeight.normal,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              );
            }

            Widget baslikHucre(String metin) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                child: Text(
                  metin,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              );
            }

            Widget neviHucre(String metin) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                child: Text(
                  metin,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Colors.black,
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.summarize_outlined, color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'BORDRO İCMALİ — ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: bordrolardanGuncelle,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'BORDROLARDAN GÜNCELLE',
                      style: TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 940,
                height: 510,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Ust cerceveli baslik kutusu (Tamamen siyah)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1.8),
                          ),
                          child: Column(
                            children: [
                              TextField(
                                controller: kirmiziBaslikCtrl,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                inputFormatters: const [
                                  TurkceBuyukHarfFormatter()
                                ],
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  height: 1.4,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              const SizedBox(height: 2),
                              TextField(
                                controller: siyahBaslikCtrl,
                                textAlign: TextAlign.center,
                                inputFormatters: const [
                                  TurkceBuyukHarfFormatter()
                                ],
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Tek parca kesintisiz cizgili Bordro Icmal Tablosu
                        Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1.9),
                            1: FlexColumnWidth(2.1),
                            2: FlexColumnWidth(1.5),
                            3: FlexColumnWidth(1.5),
                            4: FlexColumnWidth(1.5),
                            5: FlexColumnWidth(1.5),
                          },
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1.5,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            TableRow(
                              children: [
                                baslikHucre('Görevin Nevi'),
                                baslikHucre('Müsabaka Tarihi'),
                                baslikHucre('Brüt Toplam'),
                                baslikHucre('Gelir Vergisi'),
                                baslikHucre('Damga Vergisi'),
                                baslikHucre('Net Ödenen'),
                              ],
                            ),
                            TableRow(
                              children: [
                                neviHucre('Personel Ücreti'),
                                TableCell(
                                  verticalAlignment:
                                      TableCellVerticalAlignment.middle,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 16),
                                    child: TextField(
                                      controller: tarihCtrl,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: Colors.black,
                                      ),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                ),
                                sayiHucre(pBrutCtrl),
                                sayiHucre(pGvCtrl),
                                sayiHucre(pDvCtrl),
                                sayiHucre(pNetCtrl, kalin: true),
                              ],
                            ),
                            TableRow(
                              children: [
                                neviHucre('Hakem Tazminatı'),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 16),
                                  child: Text(
                                    tarihCtrl.text,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                sayiHucre(hBrutCtrl),
                                sayiHucre(hGvCtrl),
                                sayiHucre(hDvCtrl),
                                sayiHucre(hNetCtrl),
                              ],
                            ),
                            TableRow(
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAFAFA),
                              ),
                              children: [
                                const SizedBox.shrink(),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  child: const Text(
                                    'TOPLAM',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                sayiHucre(tBrutCtrl, kalin: true),
                                sayiHucre(tGvCtrl, kalin: true),
                                sayiHucre(tDvCtrl, kalin: true),
                                sayiHucre(tNetCtrl, kalin: true),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            width: 260,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                TextField(
                                  controller: saymanAdiCtrl,
                                  textAlign: TextAlign.center,
                                  inputFormatters: const [
                                    TurkceBuyukHarfFormatter()
                                  ],
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                TextField(
                                  controller: saymanUnvanCtrl,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisIcmal = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelIcmalTopla();
                    icmalKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelIcmalTopla();
                    icmalKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelIcmalTopla();
                    icmalKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content:
                            Text('Bordro İcmali düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    kirmiziBaslikCtrl.dispose();
    siyahBaslikCtrl.dispose();
    tarihCtrl.dispose();
    pBrutCtrl.dispose();
    pGvCtrl.dispose();
    pDvCtrl.dispose();
    pNetCtrl.dispose();
    hBrutCtrl.dispose();
    hGvCtrl.dispose();
    hDvCtrl.dispose();
    hNetCtrl.dispose();
    tBrutCtrl.dispose();
    tGvCtrl.dispose();
    tDvCtrl.dispose();
    tNetCtrl.dispose();
    saymanAdiCtrl.dispose();
    saymanUnvanCtrl.dispose();
  }

  Future<void> _topluIcmalOnizleAc(BelgeBilgiModeli belge) async {
    PersonelHakemTopluIcmalVerisi tazeTopluOlustur() {
      return BelgeCiktiServisi.varsayilanTopluIcmalOlustur(
        musabakaBilgileri: widget.musabakaBilgileri,
        hakemTarifeleri: widget.hakemTarifeleri,
        personelTarifeleri: widget.personelTarifeleri,
        hakemKayitlari: widget.hakemKayitlari,
        personelKayitlari: widget.personelKayitlari,
        damgaOraniBinde: widget.damgaOraniBinde,
      );
    }

    final aktif = _aktifTopluIcmalVerisiniAl();

    final baslikCtrl = TextEditingController(text: aktif.ustBaslik);
    final tarihCtrl = TextEditingController(text: aktif.musabakaTarihi);
    final top1Ctrl = TextEditingController(text: aktif.toplamTutar1);
    final top2Ctrl = TextEditingController(text: aktif.toplamTutar2);
    final saymanAdiCtrl = TextEditingController(text: aktif.saymanAdi);
    final saymanUnvanCtrl = TextEditingController(text: aktif.saymanUnvani);

    List<Map<String, TextEditingController>> satirKontrolleriOlustur(
        List<TopluIcmalSatiri> liste) {
      return liste
          .map((s) => {
                'sira': TextEditingController(text: s.siraNo),
                'ad': TextEditingController(text: s.adSoyad),
                'gorev': TextEditingController(text: s.gorevi),
                't1': TextEditingController(text: s.tutar1),
                't2': TextEditingController(text: s.tutar2),
              })
          .toList();
    }

    final List<Map<String, TextEditingController>> satirCtrls =
        satirKontrolleriOlustur(aktif.satirlar);

    void satirlariTemizle(List<Map<String, TextEditingController>> liste) {
      for (final s in liste) {
        s['sira']!.dispose();
        s['ad']!.dispose();
        s['gorev']!.dispose();
        s['t1']!.dispose();
        s['t2']!.dispose();
      }
      liste.clear();
    }

    void toplamiYenidenHesapla() {
      double s1 = 0.0;
      double s2 = 0.0;
      for (final s in satirCtrls) {
        s1 += BelgeCiktiServisi.paraCozTr(s['t1']!.text);
        s2 += BelgeCiktiServisi.paraCozTr(s['t2']!.text);
      }
      top1Ctrl.text = BelgeCiktiServisi.paraFormatTr(s1);
      top2Ctrl.text = BelgeCiktiServisi.paraFormatTr(s2);
    }

    PersonelHakemTopluIcmalVerisi guncelVeriyiTopla() {
      return PersonelHakemTopluIcmalVerisi(
        ustBaslik: turkceBuyukHarf(baslikCtrl.text.trim()),
        musabakaTarihi: tarihCtrl.text.trim(),
        satirlar: satirCtrls
            .map((s) => TopluIcmalSatiri(
                  siraNo: s['sira']!.text.trim(),
                  adSoyad: turkceBuyukHarf(s['ad']!.text.trim()),
                  gorevi: turkceBuyukHarf(s['gorev']!.text.trim()),
                  tutar1: s['t1']!.text.trim(),
                  tutar2: s['t2']!.text.trim(),
                ))
            .toList(),
        toplamTutar1: top1Ctrl.text.trim(),
        toplamTutar2: top2Ctrl.text.trim(),
        saymanAdi: turkceBuyukHarf(saymanAdiCtrl.text.trim()),
        saymanUnvani: saymanUnvanCtrl.text.trim().isNotEmpty
            ? turkceBuyukHarf(saymanUnvanCtrl.text.trim())
            : 'MÜSABAKA SAYMANI',
      );
    }

    void topluKaydet(PersonelHakemTopluIcmalVerisi veri) {
      widget.musabakaBilgileri.musabakaSaymani = veri.saymanAdi;
      setState(() {
        _duzenlenmisTopluIcmal = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void bordrolardanGuncelle() {
              final taze = tazeTopluOlustur();
              setDialogState(() {
                baslikCtrl.text = taze.ustBaslik;
                tarihCtrl.text = taze.musabakaTarihi;
                satirlariTemizle(satirCtrls);
                satirCtrls.addAll(satirKontrolleriOlustur(taze.satirlar));
                top1Ctrl.text = taze.toplamTutar1;
                top2Ctrl.text = taze.toplamTutar2;
                saymanAdiCtrl.text = taze.saymanAdi;
                saymanUnvanCtrl.text = taze.saymanUnvani;
              });
            }

            Widget hucresi(TextEditingController c,
                {TextAlign hiza = TextAlign.center,
                bool buyukHarf = false,
                bool tutarMi = false,
                double fontBoyut = 13}) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: TextField(
                  controller: c,
                  textAlign: hiza,
                  inputFormatters: buyukHarf
                      ? const [TurkceBuyukHarfFormatter()]
                      : null,
                  onChanged: tutarMi
                      ? (_) {
                          setDialogState(() {
                            toplamiYenidenHesapla();
                          });
                        }
                      : null,
                  style: TextStyle(
                    fontSize: fontBoyut,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.groups_outlined, color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'PERSONEL-HAKEM TOPLU İCMAL — ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: bordrolardanGuncelle,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'BORDROLARDAN GÜNCELLE',
                      style:
                          TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 820,
                height: 600,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Ust cerceveli baslik kutusu
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1.8),
                          ),
                          child: TextField(
                            controller: baslikCtrl,
                            maxLines: 3,
                            textAlign: TextAlign.center,
                            inputFormatters: const [
                              TurkceBuyukHarfFormatter()
                            ],
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              height: 1.4,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Ana Toplu Icmal Tablosu
                        Table(
                          columnWidths: const {
                            0: FixedColumnWidth(46),
                            1: FlexColumnWidth(3.5),
                            2: FlexColumnWidth(1.9),
                            3: FlexColumnWidth(1.9),
                            4: FlexColumnWidth(1.9),
                          },
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1.5,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            // Tablo Baslik Satiri
                            TableRow(
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 10),
                                  child: RotatedBox(
                                    quarterTurns: 3,
                                    child: Text(
                                      'Sıra\nNo',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 12),
                                  child: Text(
                                    'AD SOYAD',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 12),
                                  child: Text(
                                    'GÖREVİ',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                // TARIH + altinda Musabaka Tarihi
                                Column(
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                              color: Colors.black, width: 1.3),
                                        ),
                                      ),
                                      child: const Text(
                                        'TARİH',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4, vertical: 3),
                                      child: TextField(
                                        controller: tarihCtrl,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  child: Text(
                                    'TOPLAM\nTUTAR',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // Personel ve Hakem Satirlari
                            ...satirCtrls.map((s) {
                              return TableRow(
                                children: [
                                  hucresi(s['sira']!,
                                      hiza: TextAlign.center, fontBoyut: 12),
                                  hucresi(s['ad']!,
                                      hiza: TextAlign.left,
                                      buyukHarf: true,
                                      fontBoyut: 13),
                                  hucresi(s['gorev']!,
                                      hiza: TextAlign.center,
                                      buyukHarf: true,
                                      fontBoyut: 12.5),
                                  hucresi(s['t1']!,
                                      hiza: TextAlign.right,
                                      tutarMi: true,
                                      fontBoyut: 14),
                                  hucresi(s['t2']!,
                                      hiza: TextAlign.right,
                                      tutarMi: true,
                                      fontBoyut: 14),
                                ],
                              );
                            }),
                            // TOPLAM Satiri
                            TableRow(
                              children: [
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 10),
                                  child: Text(
                                    'TOPLAM',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                hucresi(top1Ctrl,
                                    hiza: TextAlign.right, fontBoyut: 14),
                                hucresi(top2Ctrl,
                                    hiza: TextAlign.right, fontBoyut: 14),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Sag altta Musabaka Saymani Imza Alani
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            width: 280,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                TextField(
                                  controller: saymanAdiCtrl,
                                  textAlign: TextAlign.center,
                                  inputFormatters: const [
                                    TurkceBuyukHarfFormatter()
                                  ],
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                                TextField(
                                  controller: saymanUnvanCtrl,
                                  textAlign: TextAlign.center,
                                  inputFormatters: const [
                                    TurkceBuyukHarfFormatter()
                                  ],
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisTopluIcmal = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    topluKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    topluKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelVeriyiTopla();
                    topluKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content: Text(
                            'Personel-Hakem Toplu İcmal düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    baslikCtrl.dispose();
    tarihCtrl.dispose();
    top1Ctrl.dispose();
    top2Ctrl.dispose();
    saymanAdiCtrl.dispose();
    saymanUnvanCtrl.dispose();
    satirlariTemizle(satirCtrls);
  }

  Future<void> _sozlesmeliBordroOnizleAc(BelgeBilgiModeli belge) async {
    SozlesmeliBordroVerisi tazeSozlesmeliOlustur() {
      return BelgeCiktiServisi.varsayilanSozlesmeliBordroOlustur(
        musabakaBilgileri: widget.musabakaBilgileri,
        sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
        sozlesmeliKayitlari: widget.sozlesmeliKayitlari,
      );
    }

    final aktif = _aktifSozlesmeliBordroAl();

    final ustBaslikCtrl = TextEditingController(text: aktif.ustBaslik);
    final altBaslikCtrl = TextEditingController(text: aktif.altBaslik);
    final topSeansCtrl = TextEditingController(text: aktif.toplamSeans);
    final topBrutCtrl = TextEditingController(text: aktif.toplamBrutUcret);
    final onayCtrl = TextEditingController(text: aktif.onayMetni);
    final solAdCtrl = TextEditingController(text: aktif.solImzaAd);
    final solUnvanCtrl = TextEditingController(text: aktif.solImzaUnvan);
    final sagAdCtrl = TextEditingController(text: aktif.sagImzaAd);
    final sagUnvanCtrl = TextEditingController(text: aktif.sagImzaUnvan);

    List<Map<String, TextEditingController>> satirKontrolleriOlustur(
        List<SozlesmeliBordroSatiri> liste) {
      return liste
          .map((s) => {
                'sira': TextEditingController(text: s.siraNo),
                'ad': TextEditingController(text: s.adiSoyadi),
                'tc': TextEditingController(text: s.tcKimlikNo),
                'tarih': TextEditingController(text: s.gorevYaptigiTarih),
                'unvan': TextEditingController(text: s.unvani),
                'gorev': TextEditingController(text: s.gorevi),
                'seans': TextEditingController(text: s.seans),
                'brut': TextEditingController(text: s.brutUcret),
                'imza': TextEditingController(text: s.imza),
              })
          .toList();
    }

    final List<Map<String, TextEditingController>> satirCtrls =
        satirKontrolleriOlustur(aktif.satirlar);

    void satirlariTemizle(List<Map<String, TextEditingController>> liste) {
      for (final s in liste) {
        for (final ctrl in s.values) {
          ctrl.dispose();
        }
      }
      liste.clear();
    }

    void toplamlariHesapla() {
      int seansTop = 0;
      double brutTop = 0.0;
      for (final s in satirCtrls) {
        seansTop += int.tryParse(s['seans']!.text.trim()) ?? 0;
        brutTop += BelgeCiktiServisi.paraCozTr(s['brut']!.text);
      }
      topSeansCtrl.text = '$seansTop';
      topBrutCtrl.text = BelgeCiktiServisi.paraFormatTr(brutTop);
    }

    SozlesmeliBordroVerisi guncelVeriyiTopla() {
      return SozlesmeliBordroVerisi(
        ustBaslik: turkceBuyukHarf(ustBaslikCtrl.text.trim()),
        altBaslik: turkceBuyukHarf(altBaslikCtrl.text.trim()),
        satirlar: satirCtrls
            .map((s) => SozlesmeliBordroSatiri(
                  siraNo: s['sira']!.text.trim(),
                  adiSoyadi: turkceBuyukHarf(s['ad']!.text.trim()),
                  tcKimlikNo: s['tc']!.text.trim(),
                  gorevYaptigiTarih: s['tarih']!.text.trim(),
                  unvani: turkceBuyukHarf(s['unvan']!.text.trim()),
                  gorevi: turkceBuyukHarf(s['gorev']!.text.trim()),
                  seans: s['seans']!.text.trim(),
                  brutUcret: s['brut']!.text.trim(),
                  imza: s['imza']!.text.trim(),
                ))
            .toList(),
        toplamSeans: topSeansCtrl.text.trim(),
        toplamBrutUcret: topBrutCtrl.text.trim(),
        onayMetni: onayCtrl.text.trim(),
        solImzaAd: turkceBuyukHarf(solAdCtrl.text.trim()),
        solImzaUnvan: solUnvanCtrl.text.trim(),
        sagImzaAd: turkceBuyukHarf(sagAdCtrl.text.trim()),
        sagImzaUnvan: sagUnvanCtrl.text.trim(),
      );
    }

    void sozlesmeliKaydet(SozlesmeliBordroVerisi veri) {
      widget.musabakaBilgileri.musabakaSaymani = veri.solImzaAd;
      for (final s in veri.satirlar) {
        BelgeCiktiServisi.kayitUnvaniAyarla(
          kayitId: '',
          adSoyad: s.adiSoyadi,
          unvan: s.unvani,
        );
      }
      setState(() {
        _duzenlenmisSozlesmeliBordro = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void musabakadanGuncelle() {
              final taze = tazeSozlesmeliOlustur();
              setDialogState(() {
                ustBaslikCtrl.text = taze.ustBaslik;
                altBaslikCtrl.text = taze.altBaslik;
                satirlariTemizle(satirCtrls);
                satirCtrls.addAll(satirKontrolleriOlustur(taze.satirlar));
                topSeansCtrl.text = taze.toplamSeans;
                topBrutCtrl.text = taze.toplamBrutUcret;
                onayCtrl.text = taze.onayMetni;
                solAdCtrl.text = taze.solImzaAd;
                solUnvanCtrl.text = taze.solImzaUnvan;
                sagAdCtrl.text = taze.sagImzaAd;
                sagUnvanCtrl.text = taze.sagImzaUnvan;
              });
            }

            Widget hucreInput(TextEditingController c,
                {TextAlign hiza = TextAlign.center,
                bool buyukHarf = false,
                bool hesapTetikle = false,
                Color renk = Colors.black}) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: TextField(
                  controller: c,
                  textAlign: hiza,
                  inputFormatters: buyukHarf
                      ? const [TurkceBuyukHarfFormatter()]
                      : null,
                  onChanged: hesapTetikle
                      ? (_) {
                          setDialogState(() {
                            toplamlariHesapla();
                          });
                        }
                      : null,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: renk,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              );
            }

            Widget baslikHucre(String metin, {Color renk = Colors.black}) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                child: Text(
                  metin,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: renk,
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.assignment_ind_outlined,
                      color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'SÖZLEŞMELİ PERSONEL GÖREVLENDİRME BORDROSU — ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: musabakadanGuncelle,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'MÜSABAKADAN GÜNCELLE',
                      style:
                          TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 1040,
                height: 580,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: ustBaslikCtrl,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.4,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: altBaslikCtrl,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Table(
                          columnWidths: const {
                            0: FixedColumnWidth(54),
                            1: FlexColumnWidth(2.2),
                            2: FlexColumnWidth(1.6),
                            3: FlexColumnWidth(1.8),
                            4: FlexColumnWidth(1.9),
                            5: FlexColumnWidth(1.5),
                            6: FixedColumnWidth(62),
                            7: FlexColumnWidth(1.3),
                            8: FlexColumnWidth(1.1),
                          },
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1.5,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            TableRow(
                              children: [
                                baslikHucre('SIRA\nNO'),
                                baslikHucre('ADI SOYADI'),
                                baslikHucre('T.C.KİMLİK NO',
                                    renk: Colors.black),
                                baslikHucre('GÖREV YAPTIĞI TARİH'),
                                baslikHucre('UNVAN'),
                                baslikHucre('GÖREVİ'),
                                baslikHucre('SEANS'),
                                baslikHucre('BRÜT ÜCRET'),
                                baslikHucre('İMZA'),
                              ],
                            ),
                            ...satirCtrls.map((s) {
                              return TableRow(
                                children: [
                                  hucreInput(s['sira']!),
                                  hucreInput(s['ad']!, buyukHarf: true),
                                  hucreInput(s['tc']!),
                                  hucreInput(s['tarih']!),
                                  hucreInput(s['unvan']!, buyukHarf: true),
                                  hucreInput(s['gorev']!, buyukHarf: true),
                                  hucreInput(s['seans']!, hesapTetikle: true),
                                  hucreInput(s['brut']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['imza']!),
                                ],
                              );
                            }),
                            TableRow(
                              children: [
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 8),
                                  child: Text(
                                    'TOPLAM',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 6),
                                  child: TextField(
                                    controller: topSeansCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 6),
                                  child: TextField(
                                    controller: topBrutCtrl,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox.shrink(),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: onayCtrl,
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.35,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 240,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: solAdCtrl,
                                    textAlign: TextAlign.center,
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                  TextField(
                                    controller: solUnvanCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 240,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: sagAdCtrl,
                                    textAlign: TextAlign.center,
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                  TextField(
                                    controller: sagUnvanCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisSozlesmeliBordro = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    sozlesmeliKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    sozlesmeliKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelVeriyiTopla();
                    sozlesmeliKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content: Text(
                            'Sözleşmeli Personel Bordrosu düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    ustBaslikCtrl.dispose();
    altBaslikCtrl.dispose();
    topSeansCtrl.dispose();
    topBrutCtrl.dispose();
    onayCtrl.dispose();
    solAdCtrl.dispose();
    solUnvanCtrl.dispose();
    sagAdCtrl.dispose();
    sagUnvanCtrl.dispose();
    satirlariTemizle(satirCtrls);
  }

  Future<void> _personelBordroOnizleAc(BelgeBilgiModeli belge) async {
    PersonelBordroVerisi tazePersonelOlustur() {
      return BelgeCiktiServisi.varsayilanPersonelBordroOlustur(
        musabakaBilgileri: widget.musabakaBilgileri,
        personelTarifeleri: widget.personelTarifeleri,
        personelKayitlari: widget.personelKayitlari,
        damgaOraniBinde: widget.damgaOraniBinde,
      );
    }

    final aktif = _aktifPersonelBordroAl();

    final ustBaslikCtrl = TextEditingController(text: aktif.ustBaslik);
    final altBaslikCtrl = TextEditingController(text: aktif.altBaslik);

    final topBrutUcretCtrl = TextEditingController(text: aktif.toplamBrutUcret);
    final topYuzde50Ctrl = TextEditingController(text: aktif.toplamYuzdeElli);
    final topYolCtrl = TextEditingController(text: aktif.toplamYolUcreti);
    final topBrutTopCtrl = TextEditingController(text: aktif.toplamBrutToplam);
    final topGvCtrl = TextEditingController(text: aktif.toplamGelirVergisi);
    final topDvCtrl = TextEditingController(text: aktif.toplamDamgaVergisi);
    final topNetCtrl = TextEditingController(text: aktif.toplamEleGecen);

    final onayCtrl = TextEditingController(text: aktif.onayMetni);
    final solAdCtrl = TextEditingController(text: aktif.solImzaAd);
    final solUnvanCtrl = TextEditingController(text: aktif.solImzaUnvan);
    final sagAdCtrl = TextEditingController(text: aktif.sagImzaAd);
    final sagUnvanCtrl = TextEditingController(text: aktif.sagImzaUnvan);

    List<Map<String, TextEditingController>> satirKontrolleriOlustur(
        List<PersonelBordroSatiri> liste) {
      return liste
          .map((s) => {
                'sira': TextEditingController(text: s.siraNo),
                'ad': TextEditingController(text: s.adiSoyadi),
                'tc': TextEditingController(text: s.tcKimlikNo),
                'gorev': TextEditingController(text: s.gorevi),
                'gsb': TextEditingController(text: s.gsbPersoneli),
                'seans': TextEditingController(text: s.seans),
                'brutUcret': TextEditingController(text: s.brutUcret),
                'yuzde50': TextEditingController(text: s.yuzdeElli),
                'yol': TextEditingController(text: s.yolUcreti),
                'brutTop': TextEditingController(text: s.brutToplam),
                'gv': TextEditingController(text: s.gelirVergisi),
                'dv': TextEditingController(text: s.damgaVergisi),
                'net': TextEditingController(text: s.eleGecen),
                'imza': TextEditingController(text: s.imza),
              })
          .toList();
    }

    final List<Map<String, TextEditingController>> satirCtrls =
        satirKontrolleriOlustur(aktif.satirlar);

    void satirlariTemizle(List<Map<String, TextEditingController>> liste) {
      for (final s in liste) {
        for (final ctrl in s.values) {
          ctrl.dispose();
        }
      }
      liste.clear();
    }

    void toplamlariHesapla() {
      double sBu = 0, s50 = 0, sYol = 0, sBt = 0, sGv = 0, sDv = 0, sNet = 0;
      for (final s in satirCtrls) {
        sBu += BelgeCiktiServisi.paraCozTr(s['brutUcret']!.text);
        s50 += BelgeCiktiServisi.paraCozTr(s['yuzde50']!.text);
        sYol += BelgeCiktiServisi.paraCozTr(s['yol']!.text);
        sBt += BelgeCiktiServisi.paraCozTr(s['brutTop']!.text);
        sGv += BelgeCiktiServisi.paraCozTr(s['gv']!.text);
        sDv += BelgeCiktiServisi.paraCozTr(s['dv']!.text);
        sNet += BelgeCiktiServisi.paraCozTr(s['net']!.text);
      }
      topBrutUcretCtrl.text = BelgeCiktiServisi.paraFormatTr(sBu);
      topYuzde50Ctrl.text = s50 == 0 ? '' : BelgeCiktiServisi.paraFormatTr(s50);
      topYolCtrl.text = sYol == 0 ? '' : BelgeCiktiServisi.paraFormatTr(sYol);
      topBrutTopCtrl.text = BelgeCiktiServisi.paraFormatTr(sBt);
      topGvCtrl.text = BelgeCiktiServisi.paraFormatTr(sGv);
      topDvCtrl.text = BelgeCiktiServisi.paraFormatTr(sDv);
      topNetCtrl.text = BelgeCiktiServisi.paraFormatTr(sNet);
    }

    PersonelBordroVerisi guncelVeriyiTopla() {
      return PersonelBordroVerisi(
        ustBaslik: turkceBuyukHarf(ustBaslikCtrl.text.trim()),
        altBaslik: turkceBuyukHarf(altBaslikCtrl.text.trim()),
        satirlar: satirCtrls
            .map((s) => PersonelBordroSatiri(
                  siraNo: s['sira']!.text.trim(),
                  adiSoyadi: turkceBuyukHarf(s['ad']!.text.trim()),
                  tcKimlikNo: s['tc']!.text.trim(),
                  gorevi: turkceBuyukHarf(s['gorev']!.text.trim()),
                  gsbPersoneli: turkceBuyukHarf(s['gsb']!.text.trim()),
                  seans: s['seans']!.text.trim(),
                  brutUcret: s['brutUcret']!.text.trim(),
                  yuzdeElli: s['yuzde50']!.text.trim(),
                  yolUcreti: s['yol']!.text.trim(),
                  brutToplam: s['brutTop']!.text.trim(),
                  gelirVergisi: s['gv']!.text.trim(),
                  damgaVergisi: s['dv']!.text.trim(),
                  eleGecen: s['net']!.text.trim(),
                  imza: s['imza']!.text.trim(),
                ))
            .toList(),
        toplamBrutUcret: topBrutUcretCtrl.text.trim(),
        toplamYuzdeElli: topYuzde50Ctrl.text.trim(),
        toplamYolUcreti: topYolCtrl.text.trim(),
        toplamBrutToplam: topBrutTopCtrl.text.trim(),
        toplamGelirVergisi: topGvCtrl.text.trim(),
        toplamDamgaVergisi: topDvCtrl.text.trim(),
        toplamEleGecen: topNetCtrl.text.trim(),
        onayMetni: onayCtrl.text.trim(),
        solImzaAd: turkceBuyukHarf(solAdCtrl.text.trim()),
        solImzaUnvan: solUnvanCtrl.text.trim(),
        sagImzaAd: turkceBuyukHarf(sagAdCtrl.text.trim()),
        sagImzaUnvan: sagUnvanCtrl.text.trim(),
      );
    }

    void personelKaydet(PersonelBordroVerisi veri) {
      widget.musabakaBilgileri.musabakaSaymani = veri.solImzaAd;
      setState(() {
        _duzenlenmisPersonelBordro = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void musabakadanGuncelle() {
              final taze = tazePersonelOlustur();
              setDialogState(() {
                ustBaslikCtrl.text = taze.ustBaslik;
                altBaslikCtrl.text = taze.altBaslik;
                satirlariTemizle(satirCtrls);
                satirCtrls.addAll(satirKontrolleriOlustur(taze.satirlar));
                topBrutUcretCtrl.text = taze.toplamBrutUcret;
                topYuzde50Ctrl.text = taze.toplamYuzdeElli;
                topYolCtrl.text = taze.toplamYolUcreti;
                topBrutTopCtrl.text = taze.toplamBrutToplam;
                topGvCtrl.text = taze.toplamGelirVergisi;
                topDvCtrl.text = taze.toplamDamgaVergisi;
                topNetCtrl.text = taze.toplamEleGecen;
                onayCtrl.text = taze.onayMetni;
                solAdCtrl.text = taze.solImzaAd;
                solUnvanCtrl.text = taze.solImzaUnvan;
                sagAdCtrl.text = taze.sagImzaAd;
                sagUnvanCtrl.text = taze.sagImzaUnvan;
              });
            }

            Widget hucreInput(TextEditingController c,
                {TextAlign hiza = TextAlign.center,
                bool buyukHarf = false,
                bool hesapTetikle = false,
                bool kalin = false}) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
                child: TextField(
                  controller: c,
                  textAlign: hiza,
                  inputFormatters: buyukHarf
                      ? const [TurkceBuyukHarfFormatter()]
                      : null,
                  onChanged: hesapTetikle
                      ? (_) {
                          setDialogState(() {
                            toplamlariHesapla();
                          });
                        }
                      : null,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: kalin ? FontWeight.bold : FontWeight.normal,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 3),
                  ),
                ),
              );
            }

            Widget baslikHucre(String metin) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                child: Text(
                  metin,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.badge_outlined, color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'GÖREV YAPAN PERSONEL ÜCRET BORDROSU — ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: musabakadanGuncelle,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'MÜSABAKADAN GÜNCELLE',
                      style:
                          TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 1120,
                height: 600,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: ustBaslikCtrl,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.4,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: altBaslikCtrl,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Table(
                          columnWidths: const {
                            0: FixedColumnWidth(44),
                            1: FlexColumnWidth(2.0),
                            2: FlexColumnWidth(1.35),
                            3: FlexColumnWidth(1.35),
                            4: FlexColumnWidth(1.2),
                            5: FixedColumnWidth(50),
                            6: FlexColumnWidth(1.05),
                            7: FlexColumnWidth(0.9),
                            8: FlexColumnWidth(0.95),
                            9: FlexColumnWidth(1.1),
                            10: FlexColumnWidth(1.05),
                            11: FlexColumnWidth(1.05),
                            12: FlexColumnWidth(1.1),
                            13: FlexColumnWidth(1.15),
                            14: FixedColumnWidth(44),
                          },
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1.4,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            TableRow(
                              children: [
                                baslikHucre('No'),
                                baslikHucre('Adı Soyadı'),
                                baslikHucre('T.C. KİMLİK NO'),
                                baslikHucre('Görevi'),
                                baslikHucre('GSB PERSONELİ\nEVET/HAYIR'),
                                baslikHucre('Seans'),
                                baslikHucre('Brüt\nÜcret'),
                                baslikHucre('%50'),
                                baslikHucre('Yol\nÜcreti'),
                                baslikHucre('Brüt\nToplam'),
                                baslikHucre('Gelir\nVergisi'),
                                baslikHucre('Damga\nVergisi'),
                                baslikHucre('Ele\nGeçen'),
                                baslikHucre('Alacaklının\nİmzası'),
                                baslikHucre('No'),
                              ],
                            ),
                            ...satirCtrls.map((s) {
                              return TableRow(
                                children: [
                                  hucreInput(s['sira']!),
                                  hucreInput(s['ad']!,
                                      hiza: TextAlign.left, buyukHarf: true),
                                  hucreInput(s['tc']!),
                                  hucreInput(s['gorev']!, buyukHarf: true),
                                  hucreInput(s['gsb']!, buyukHarf: true),
                                  hucreInput(s['seans']!),
                                  hucreInput(s['brutUcret']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['yuzde50']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['yol']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['brutTop']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['gv']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['dv']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['net']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['imza']!),
                                  hucreInput(s['sira']!),
                                ],
                              );
                            }),
                            TableRow(
                              children: [
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 8),
                                  child: Text(
                                    'TOPLAM',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                hucreInput(topBrutUcretCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topYuzde50Ctrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topYolCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topBrutTopCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topGvCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topDvCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topNetCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: onayCtrl,
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.35,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 250,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: solAdCtrl,
                                    textAlign: TextAlign.center,
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                  TextField(
                                    controller: solUnvanCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 250,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: sagAdCtrl,
                                    textAlign: TextAlign.center,
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                  TextField(
                                    controller: sagUnvanCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisPersonelBordro = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    personelKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    personelKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelVeriyiTopla();
                    personelKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content: Text(
                            'Personel Bordrosu düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    ustBaslikCtrl.dispose();
    altBaslikCtrl.dispose();
    topBrutUcretCtrl.dispose();
    topYuzde50Ctrl.dispose();
    topYolCtrl.dispose();
    topBrutTopCtrl.dispose();
    topGvCtrl.dispose();
    topDvCtrl.dispose();
    topNetCtrl.dispose();
    onayCtrl.dispose();
    solAdCtrl.dispose();
    solUnvanCtrl.dispose();
    sagAdCtrl.dispose();
    sagUnvanCtrl.dispose();
    satirlariTemizle(satirCtrls);
  }

  Future<void> _hakemBordroOnizleAc(BelgeBilgiModeli belge) async {
    HakemBordroVerisi tazeHakemOlustur() {
      return BelgeCiktiServisi.varsayilanHakemBordroOlustur(
        musabakaBilgileri: widget.musabakaBilgileri,
        hakemTarifeleri: widget.hakemTarifeleri,
        hakemKayitlari: widget.hakemKayitlari,
        damgaOraniBinde: widget.damgaOraniBinde,
      );
    }

    final aktif = _aktifHakemBordroAl();

    final ustBaslikCtrl = TextEditingController(text: aktif.ustBaslik);
    final altBaslikCtrl = TextEditingController(text: aktif.altBaslik);

    final topBrutUcretCtrl = TextEditingController(text: aktif.toplamBrutUcret);
    final topYuzde50Ctrl = TextEditingController(text: aktif.toplamYuzdeElli);
    final topYolCtrl = TextEditingController(text: aktif.toplamYolUcreti);
    final topBrutTopCtrl = TextEditingController(text: aktif.toplamBrutToplam);
    final topDvCtrl = TextEditingController(text: aktif.toplamDamgaVergisi);
    final topNetCtrl = TextEditingController(text: aktif.toplamEleGecen);

    final onayCtrl = TextEditingController(text: aktif.onayMetni);
    final solAdCtrl = TextEditingController(text: aktif.solImzaAd);
    final solUnvanCtrl = TextEditingController(text: aktif.solImzaUnvan);
    final sagAdCtrl = TextEditingController(text: aktif.sagImzaAd);
    final sagUnvanCtrl = TextEditingController(text: aktif.sagImzaUnvan);

    List<Map<String, TextEditingController>> satirKontrolleriOlustur(
        List<HakemBordroSatiri> liste) {
      return liste
          .map((s) => {
                'sira': TextEditingController(text: s.siraNo),
                'ad': TextEditingController(text: s.adiSoyadi),
                'tc': TextEditingController(text: s.tcKimlikNo),
                'iban': TextEditingController(text: s.iban),
                'gorev': TextEditingController(text: s.gorevi),
                'gsb': TextEditingController(text: s.gsbPersoneli),
                'seans': TextEditingController(text: s.seans),
                'brutUcret': TextEditingController(text: s.brutUcret),
                'yuzde50': TextEditingController(text: s.yuzdeElli),
                'yol': TextEditingController(text: s.yolUcreti),
                'brutTop': TextEditingController(text: s.brutToplam),
                'dv': TextEditingController(text: s.damgaVergisi),
                'net': TextEditingController(text: s.eleGecen),
                'imza': TextEditingController(text: s.imza),
              })
          .toList();
    }

    final List<Map<String, TextEditingController>> satirCtrls =
        satirKontrolleriOlustur(aktif.satirlar);

    void satirlariTemizle(List<Map<String, TextEditingController>> liste) {
      for (final s in liste) {
        for (final ctrl in s.values) {
          ctrl.dispose();
        }
      }
      liste.clear();
    }

    void toplamlariHesapla() {
      double sBu = 0, s50 = 0, sYol = 0, sBt = 0, sDv = 0, sNet = 0;
      for (final s in satirCtrls) {
        sBu += BelgeCiktiServisi.paraCozTr(s['brutUcret']!.text);
        s50 += BelgeCiktiServisi.paraCozTr(s['yuzde50']!.text);
        sYol += BelgeCiktiServisi.paraCozTr(s['yol']!.text);
        sBt += BelgeCiktiServisi.paraCozTr(s['brutTop']!.text);
        sDv += BelgeCiktiServisi.paraCozTr(s['dv']!.text);
        sNet += BelgeCiktiServisi.paraCozTr(s['net']!.text);
      }
      topBrutUcretCtrl.text = BelgeCiktiServisi.paraFormatTr(sBu);
      topYuzde50Ctrl.text = s50 == 0 ? '' : BelgeCiktiServisi.paraFormatTr(s50);
      topYolCtrl.text = sYol == 0 ? '' : BelgeCiktiServisi.paraFormatTr(sYol);
      topBrutTopCtrl.text = BelgeCiktiServisi.paraFormatTr(sBt);
      topDvCtrl.text = BelgeCiktiServisi.paraFormatTr(sDv);
      topNetCtrl.text = BelgeCiktiServisi.paraFormatTr(sNet);
    }

    HakemBordroVerisi guncelVeriyiTopla() {
      return HakemBordroVerisi(
        ustBaslik: turkceBuyukHarf(ustBaslikCtrl.text.trim()),
        altBaslik: turkceBuyukHarf(altBaslikCtrl.text.trim()),
        satirlar: satirCtrls
            .map((s) => HakemBordroSatiri(
                  siraNo: s['sira']!.text.trim(),
                  adiSoyadi: turkceBuyukHarf(s['ad']!.text.trim()),
                  tcKimlikNo: s['tc']!.text.trim(),
                  iban: s['iban']!.text.trim().toUpperCase(),
                  gorevi: turkceBuyukHarf(s['gorev']!.text.trim()),
                  gsbPersoneli: turkceBuyukHarf(s['gsb']!.text.trim()),
                  seans: s['seans']!.text.trim(),
                  brutUcret: s['brutUcret']!.text.trim(),
                  yuzdeElli: s['yuzde50']!.text.trim(),
                  yolUcreti: s['yol']!.text.trim(),
                  brutToplam: s['brutTop']!.text.trim(),
                  damgaVergisi: s['dv']!.text.trim(),
                  eleGecen: s['net']!.text.trim(),
                  imza: s['imza']!.text.trim(),
                ))
            .toList(),
        toplamBrutUcret: topBrutUcretCtrl.text.trim(),
        toplamYuzdeElli: topYuzde50Ctrl.text.trim(),
        toplamYolUcreti: topYolCtrl.text.trim(),
        toplamBrutToplam: topBrutTopCtrl.text.trim(),
        toplamDamgaVergisi: topDvCtrl.text.trim(),
        toplamEleGecen: topNetCtrl.text.trim(),
        onayMetni: onayCtrl.text.trim(),
        solImzaAd: turkceBuyukHarf(solAdCtrl.text.trim()),
        solImzaUnvan: solUnvanCtrl.text.trim(),
        sagImzaAd: turkceBuyukHarf(sagAdCtrl.text.trim()),
        sagImzaUnvan: sagUnvanCtrl.text.trim(),
      );
    }

    void hakemKaydet(HakemBordroVerisi veri) {
      widget.musabakaBilgileri.musabakaSaymani = veri.solImzaAd;
      setState(() {
        _duzenlenmisHakemBordro = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void musabakadanGuncelle() {
              final taze = tazeHakemOlustur();
              setDialogState(() {
                ustBaslikCtrl.text = taze.ustBaslik;
                altBaslikCtrl.text = taze.altBaslik;
                satirlariTemizle(satirCtrls);
                satirCtrls.addAll(satirKontrolleriOlustur(taze.satirlar));
                topBrutUcretCtrl.text = taze.toplamBrutUcret;
                topYuzde50Ctrl.text = taze.toplamYuzdeElli;
                topYolCtrl.text = taze.toplamYolUcreti;
                topBrutTopCtrl.text = taze.toplamBrutToplam;
                topDvCtrl.text = taze.toplamDamgaVergisi;
                topNetCtrl.text = taze.toplamEleGecen;
                onayCtrl.text = taze.onayMetni;
                solAdCtrl.text = taze.solImzaAd;
                solUnvanCtrl.text = taze.solImzaUnvan;
                sagAdCtrl.text = taze.sagImzaAd;
                sagUnvanCtrl.text = taze.sagImzaUnvan;
              });
            }

            Widget hucreInput(TextEditingController c,
                {TextAlign hiza = TextAlign.center,
                bool buyukHarf = false,
                bool hesapTetikle = false,
                bool kalin = false}) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
                child: TextField(
                  controller: c,
                  textAlign: hiza,
                  inputFormatters: buyukHarf
                      ? const [TurkceBuyukHarfFormatter()]
                      : null,
                  onChanged: hesapTetikle
                      ? (_) {
                          setDialogState(() {
                            toplamlariHesapla();
                          });
                        }
                      : null,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: kalin ? FontWeight.bold : FontWeight.normal,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 3),
                  ),
                ),
              );
            }

            Widget baslikHucre(String metin) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Text(
                  metin,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.sports_handball_outlined,
                      color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'GÖREV YAPAN HAKEM ÜCRET BORDROSU — ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: musabakadanGuncelle,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'MÜSABAKADAN GÜNCELLE',
                      style:
                          TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 1160,
                height: 610,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: ustBaslikCtrl,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.4,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: altBaslikCtrl,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Table(
                          columnWidths: const {
                            0: FixedColumnWidth(42),
                            1: FlexColumnWidth(1.95),
                            2: FlexColumnWidth(1.25),
                            3: FlexColumnWidth(1.75),
                            4: FlexColumnWidth(1.15),
                            5: FlexColumnWidth(1.15),
                            6: FixedColumnWidth(48),
                            7: FlexColumnWidth(1.0),
                            8: FlexColumnWidth(0.85),
                            9: FlexColumnWidth(1.0),
                            10: FlexColumnWidth(1.05),
                            11: FlexColumnWidth(1.0),
                            12: FlexColumnWidth(1.05),
                            13: FlexColumnWidth(1.05),
                            14: FixedColumnWidth(42),
                          },
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1.4,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            TableRow(
                              children: [
                                baslikHucre('No'),
                                baslikHucre('Adı Soyadı'),
                                baslikHucre('T.C. KİMLİK NO'),
                                baslikHucre('IBAN'),
                                baslikHucre('Görevi'),
                                baslikHucre('GSB PERSONELİ\nEVET/HAYIR'),
                                baslikHucre('Seans'),
                                baslikHucre('Brüt\nÜcret'),
                                baslikHucre('%50'),
                                baslikHucre('Yol\nÜcreti'),
                                baslikHucre('Brüt\nToplam'),
                                baslikHucre('Damga\nVergisi'),
                                baslikHucre('Ele\nGeçen'),
                                baslikHucre('Alacaklının\nİmzası'),
                                baslikHucre('No'),
                              ],
                            ),
                            ...satirCtrls.map((s) {
                              return TableRow(
                                children: [
                                  hucreInput(s['sira']!),
                                  hucreInput(s['ad']!,
                                      hiza: TextAlign.left, buyukHarf: true),
                                  hucreInput(s['tc']!),
                                  hucreInput(s['iban']!),
                                  hucreInput(s['gorev']!, buyukHarf: true),
                                  hucreInput(s['gsb']!, buyukHarf: true),
                                  hucreInput(s['seans']!),
                                  hucreInput(s['brutUcret']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['yuzde50']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['yol']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['brutTop']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['dv']!,
                                      hiza: TextAlign.right, hesapTetikle: true),
                                  hucreInput(s['net']!,
                                      hiza: TextAlign.right,
                                      hesapTetikle: true,
                                      kalin: true),
                                  hucreInput(s['imza']!),
                                  hucreInput(s['sira']!),
                                ],
                              );
                            }),
                            TableRow(
                              children: [
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 8),
                                  child: Text(
                                    'TOPLAM',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                hucreInput(topBrutUcretCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topYuzde50Ctrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topYolCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topBrutTopCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topDvCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                hucreInput(topNetCtrl,
                                    hiza: TextAlign.right, kalin: true),
                                const SizedBox.shrink(),
                                const SizedBox.shrink(),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: onayCtrl,
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.35,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 250,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: solAdCtrl,
                                    textAlign: TextAlign.center,
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                  TextField(
                                    controller: solUnvanCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 250,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: sagAdCtrl,
                                    textAlign: TextAlign.center,
                                    inputFormatters: const [
                                      TurkceBuyukHarfFormatter()
                                    ],
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                  TextField(
                                    controller: sagUnvanCtrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisHakemBordro = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    hakemKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    hakemKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelVeriyiTopla();
                    hakemKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content:
                            Text('Hakem Bordrosu düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    ustBaslikCtrl.dispose();
    altBaslikCtrl.dispose();
    topBrutUcretCtrl.dispose();
    topYuzde50Ctrl.dispose();
    topYolCtrl.dispose();
    topBrutTopCtrl.dispose();
    topDvCtrl.dispose();
    topNetCtrl.dispose();
    onayCtrl.dispose();
    solAdCtrl.dispose();
    solUnvanCtrl.dispose();
    sagAdCtrl.dispose();
    sagUnvanCtrl.dispose();
    satirlariTemizle(satirCtrls);
  }

  Future<void> _bilgilerOnizleAc(BelgeBilgiModeli belge) async {
    BilgilerBelgesiVerisi tazeBilgilerOlustur() {
      return BelgeCiktiServisi.varsayilanBilgilerBelgesiOlustur(
        musabakaBilgileri: widget.musabakaBilgileri,
        hakemTarifeleri: widget.hakemTarifeleri,
        personelTarifeleri: widget.personelTarifeleri,
        sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
        hakemKayitlari: widget.hakemKayitlari,
        personelKayitlari: widget.personelKayitlari,
        sozlesmeliKayitlari: widget.sozlesmeliKayitlari,
      );
    }

    final aktif = _aktifBilgilerVerisiniAl();

    final ustBaslikCtrl = TextEditingController(text: aktif.ustBaslik);
    final altBaslikCtrl = TextEditingController(text: aktif.altBaslik);
    final solAdCtrl = TextEditingController(text: aktif.solImzaAd);
    final solUnvanCtrl = TextEditingController(text: aktif.solImzaUnvan);
    final sagAdCtrl = TextEditingController(text: aktif.sagImzaAd);
    final sagUnvanCtrl = TextEditingController(text: aktif.sagImzaUnvan);

    List<Map<String, TextEditingController>> satirKontrolleriOlustur(
        List<BilgiListeSatiri> liste) {
      return liste
          .map((s) => {
                'sira': TextEditingController(text: s.siraNo),
                'ad': TextEditingController(text: s.adSoyad),
                'tel': TextEditingController(text: s.telefonNumarasi),
                'tc': TextEditingController(text: s.tcKimlikNo),
                'iban': TextEditingController(text: s.ibanNo),
                'unvan': TextEditingController(text: s.unvani),
              })
          .toList();
    }

    final List<Map<String, TextEditingController>> satirCtrls =
        satirKontrolleriOlustur(aktif.satirlar);

    void satirlariTemizle(List<Map<String, TextEditingController>> liste) {
      for (final s in liste) {
        for (final ctrl in s.values) {
          ctrl.dispose();
        }
      }
      liste.clear();
    }

    BilgilerBelgesiVerisi guncelVeriyiTopla() {
      return BilgilerBelgesiVerisi(
        ustBaslik: turkceBuyukHarf(ustBaslikCtrl.text.trim()),
        altBaslik: turkceBuyukHarf(altBaslikCtrl.text.trim()),
        satirlar: satirCtrls
            .map((s) => BilgiListeSatiri(
                  siraNo: s['sira']!.text.trim(),
                  adSoyad: turkceBuyukHarf(s['ad']!.text.trim()),
                  telefonNumarasi: s['tel']!.text.trim(),
                  tcKimlikNo: s['tc']!.text.trim(),
                  ibanNo: s['iban']!.text.trim().toUpperCase(),
                  unvani: turkceBuyukHarf(s['unvan']!.text.trim()),
                ))
            .toList(),
        solImzaAd: turkceBuyukHarf(solAdCtrl.text.trim()),
        solImzaUnvan: solUnvanCtrl.text.trim(),
        sagImzaAd: turkceBuyukHarf(sagAdCtrl.text.trim()),
        sagImzaUnvan: sagUnvanCtrl.text.trim(),
      );
    }

    void bilgilerKaydet(BilgilerBelgesiVerisi veri) {
      widget.musabakaBilgileri.musabakaSaymani = veri.solImzaAd;
      for (final s in veri.satirlar) {
        BelgeCiktiServisi.kayitUnvaniAyarla(
          kayitId: '',
          adSoyad: s.adSoyad,
          unvan: s.unvani,
        );
      }
      setState(() {
        _duzenlenmisBilgiler = veri.kopyala();
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            void musabakadanGuncelle() {
              final taze = tazeBilgilerOlustur();
              setDialogState(() {
                ustBaslikCtrl.text = taze.ustBaslik;
                altBaslikCtrl.text = taze.altBaslik;
                satirlariTemizle(satirCtrls);
                satirCtrls.addAll(satirKontrolleriOlustur(taze.satirlar));
                solAdCtrl.text = taze.solImzaAd;
                solUnvanCtrl.text = taze.solImzaUnvan;
                sagAdCtrl.text = taze.sagImzaAd;
                sagUnvanCtrl.text = taze.sagImzaUnvan;
              });
            }

            Widget hucreInput(TextEditingController c,
                {TextAlign hiza = TextAlign.center, bool buyukHarf = false}) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                child: TextField(
                  controller: c,
                  textAlign: hiza,
                  inputFormatters: buyukHarf
                      ? const [TurkceBuyukHarfFormatter()]
                      : null,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 3),
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFECEFF4),
              title: Row(
                children: [
                  const Icon(Icons.list_alt_outlined, color: Color(0xFF7A0C24)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'BİLGİLER — ÖNİZLEME VE DÜZENLEME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: musabakadanGuncelle,
                    icon: const Icon(Icons.sync, size: 17),
                    label: const Text(
                      'MÜSABAKADAN GÜNCELLE',
                      style:
                          TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 980,
                height: 590,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: ustBaslikCtrl,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            height: 1.4,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: altBaslikCtrl,
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            TurkceBuyukHarfFormatter()
                          ],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Table(
                          columnWidths: const {
                            0: FixedColumnWidth(44),
                            1: FlexColumnWidth(2.4),
                            2: FlexColumnWidth(1.5),
                            3: FlexColumnWidth(1.4),
                            4: FlexColumnWidth(2.0),
                            5: FlexColumnWidth(1.8),
                          },
                          border: TableBorder.all(
                            color: Colors.black,
                            width: 1.5,
                          ),
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            TableRow(
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 3, vertical: 8),
                                  child: RotatedBox(
                                    quarterTurns: 3,
                                    child: Text(
                                      'Sıra No',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  child: Text(
                                    'AD SOYAD',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  child: Text(
                                    'TELEFON NUMARASI',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  child: Text(
                                    'T.C. KİMLİK NO',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  child: Text(
                                    'IBAN NO',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  child: Text(
                                    'UNVAN',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ...satirCtrls.map((s) {
                              return TableRow(
                                children: [
                                  hucreInput(s['sira']!),
                                  hucreInput(s['ad']!,
                                      hiza: TextAlign.left, buyukHarf: true),
                                  hucreInput(s['tel']!),
                                  hucreInput(s['tc']!),
                                  hucreInput(s['iban']!),
                                  hucreInput(s['unvan']!, buyukHarf: true),
                                ],
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            width: 240,
                            child: Column(
                              children: [
                                TextField(
                                  controller: sagAdCtrl,
                                  textAlign: TextAlign.center,
                                  inputFormatters: const [
                                    TurkceBuyukHarfFormatter()
                                  ],
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                                TextField(
                                  controller: sagUnvanCtrl,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.symmetric(vertical: 2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _duzenlenmisBilgiler = null;
                      _duzenlenmisBelgeler.remove(belge.tur);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('VARSAYILANA DÖN'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    bilgilerKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _yazdirSecenekleriAc(belge);
                  },
                  icon: const Icon(Icons.print, size: 17),
                  label: const Text('YAZDIR'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                  ),
                  onPressed: () async {
                    final veri = guncelVeriyiTopla();
                    bilgilerKaydet(veri);
                    Navigator.of(ctx).pop();
                    await _tekExcelIndir(belge);
                  },
                  icon: const Icon(Icons.download, size: 17),
                  label: const Text('EXCEL İNDİR'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('KAPAT'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C24),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final veri = guncelVeriyiTopla();
                    bilgilerKaydet(veri);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF1B5E20),
                        content:
                            Text('Bilgiler evrakı düzenlemeleri kaydedildi.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('EVRAĞI KAYDET'),
                ),
              ],
            );
          },
        );
      },
    );

    ustBaslikCtrl.dispose();
    altBaslikCtrl.dispose();
    solAdCtrl.dispose();
    solUnvanCtrl.dispose();
    sagAdCtrl.dispose();
    sagUnvanCtrl.dispose();
    satirlariTemizle(satirCtrls);
  }

  Future<void> _onizleVeDuzenleAc(BelgeBilgiModeli belge) async {
    if (belge.tur == BelgeTuru.ilTemsilcisiDilekcesi) {
      await _resmiEvrakDilekceOnizleAc(belge);
      return;
    }
    if (belge.tur == BelgeTuru.bordroIcmali) {
      await _bordroIcmaliOnizleAc(belge);
      return;
    }
    if (belge.tur == BelgeTuru.personelHakemTopluIcmal) {
      await _topluIcmalOnizleAc(belge);
      return;
    }
    if (belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu) {
      await _sozlesmeliBordroOnizleAc(belge);
      return;
    }
    if (belge.tur == BelgeTuru.personelBordrosu) {
      await _personelBordroOnizleAc(belge);
      return;
    }
    if (belge.tur == BelgeTuru.hakemBordrosu) {
      await _hakemBordroOnizleAc(belge);
      return;
    }
    if (belge.tur == BelgeTuru.bilgiler) {
      await _bilgilerOnizleAc(belge);
      return;
    }
    final rows = _belgeSatirlariniAl(belge.tur);
    final int colCount =
        rows.fold<int>(1, (maxC, r) => r.length > maxC ? r.length : maxC);

    final List<List<TextEditingController>> controllers = rows.map((r) {
      return List.generate(colCount, (c) {
        final val = c < r.length ? r[c] : '';
        return TextEditingController(text: val);
      });
    }).toList();

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(_belgeIkonu(belge.tur), color: const Color(0xFF7A0C24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${belge.baslik} — ÖNİZLEME VE DÜZENLEME',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF0F2942),
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 980,
            height: 520,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'İstediğiniz hücreye tıklayarak doğrudan metin veya sayı düzeltmesi yapabilirsiniz. Değişiklikler önizlemeye, Excel çıktısına ve yazdırmaya yansır.',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: Table(
                        defaultColumnWidth: const FixedColumnWidth(175),
                        border: TableBorder.all(color: Colors.grey.shade300),
                        children: List.generate(controllers.length, (rIdx) {
                          final rowCtrls = controllers[rIdx];
                          final bool bosSatir =
                              rowCtrls.every((c) => c.text.trim().isEmpty);
                          if (bosSatir) {
                            return TableRow(
                              children: List.generate(
                                colCount,
                                (_) => const SizedBox(height: 10),
                              ),
                            );
                          }
                          return TableRow(
                            decoration: BoxDecoration(
                              color: rIdx == 0
                                  ? const Color(0xFFE8EEF5)
                                  : Colors.white,
                            ),
                            children: List.generate(colCount, (cIdx) {
                              return Padding(
                                padding: const EdgeInsets.all(4),
                                child: TextField(
                                  controller: rowCtrls[cIdx],
                                  maxLines: null,
                                  inputFormatters: const [
                                    TurkceBuyukHarfFormatter(),
                                  ],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: rIdx == 0
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 4),
                                  ),
                                ),
                              );
                            }),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _duzenlenmisBelgeler.remove(belge.tur);
                });
                Navigator.of(ctx).pop();
              },
              child: const Text('VARSAYILANA DÖN'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('KAPAT'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7A0C24),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final guncel = controllers
                    .map((r) => r.map((c) => c.text).toList())
                    .toList();
                setState(() {
                  _duzenlenmisBelgeler[belge.tur] = guncel;
                });
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF1B5E20),
                    content: Text('${belge.baslik} düzeltmeleri kaydedildi.'),
                  ),
                );
              },
              icon: const Icon(Icons.check, size: 18),
              label: const Text('DÜZELTMEYİ KAYDET'),
            ),
          ],
        );
      },
    );

    for (final r in controllers) {
      for (final c in r) {
        c.dispose();
      }
    }
  }

  Future<void> _yazdirSecenekleriAc(BelgeBilgiModeli belge) async {
    final satirlar = _belgeSatirlariniAl(belge.tur);
    final ustBaslik = BelgeCiktiServisi.ustBaslikMetni(
        widget.musabakaBilgileri, belge.baslik);

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.print_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${belge.baslik} — YAZDIRMA MODU SEÇİN',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Belgeyi tarayıcı üzerinden (Chrome) yazdırma önizlemesiyle mi açmak istersiniz, yoksa doğrudan yazıcı seçerek mi göndermek istersiniz?',
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: Color(0xFF334155),
                      ),
                    ),
                    if (belge.tur == BelgeTuru.hakemBordrosu ||
                        belge.tur == BelgeTuru.personelBordrosu ||
                        belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.note_add_outlined,
                                color: Color(0xFF7A0C24), size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${BelgeCiktiServisi.bosBordroVarsayilanSatir(belge.tur)} Satırlık Boş Bordro Yazdır',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                      color: Color(0xFF0F2942),
                                    ),
                                  ),
                                  Text(
                                    'El ile doldurulabilir ${BelgeCiktiServisi.bosBordroVarsayilanSatir(belge.tur)} boş satır + altta Müsabaka Saymanı ve Müsabaka Müdürü isimleri hazır.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7A0C24),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 9),
                              ),
                              onPressed: () async {
                                Navigator.of(ctx).pop();
                                await BelgeCiktiServisi
                                    .bosBordroTarayicidaYazdirAc(
                                  tur: belge.tur,
                                  musabakaBilgileri:
                                      _bordroIcinMusabakaBilgisi(),
                                  satirSayisi: BelgeCiktiServisi
                                      .bosBordroVarsayilanSatir(belge.tur),
                                );
                              },
                              icon: const Icon(Icons.print_outlined, size: 16),
                              label: Text(
                                'BOŞ BORDRO (${BelgeCiktiServisi.bosBordroVarsayilanSatir(belge.tur)})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İPTAL'),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await BelgeCiktiServisi.tarayicidaYazdirAc(
                belge: belge,
                satirlar: satirlar,
                ustBaslik: ustBaslik,
                dilekceVerisi: belge.tur == BelgeTuru.ilTemsilcisiDilekcesi
                    ? _aktifDilekceVerisiniAl()
                    : null,
                icmalVerisi: belge.tur == BelgeTuru.bordroIcmali
                    ? _aktifIcmalVerisiniAl()
                    : null,
                topluIcmalVerisi:
                    belge.tur == BelgeTuru.personelHakemTopluIcmal
                        ? _aktifTopluIcmalVerisiniAl()
                        : null,
                sozlesmeliBordroVerisi:
                    belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu
                        ? _aktifSozlesmeliBordroAl()
                        : null,
                personelBordroVerisi: belge.tur == BelgeTuru.personelBordrosu
                    ? _aktifPersonelBordroAl()
                    : null,
                hakemBordroVerisi: belge.tur == BelgeTuru.hakemBordrosu
                    ? _aktifHakemBordroAl()
                    : null,
                bilgilerVerisi: belge.tur == BelgeTuru.bilgiler
                    ? _aktifBilgilerVerisiniAl()
                    : null,
              );
            },
            icon: const Icon(Icons.open_in_browser),
            label: const Text('CHROME / TARAYICI İLE YAZDIR'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F2942),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await BelgeCiktiServisi.yaziciSecVeYazdir(
                belge: belge,
                satirlar: satirlar,
                ustBaslik: ustBaslik,
                dilekceVerisi: belge.tur == BelgeTuru.ilTemsilcisiDilekcesi
                    ? _aktifDilekceVerisiniAl()
                    : null,
                icmalVerisi: belge.tur == BelgeTuru.bordroIcmali
                    ? _aktifIcmalVerisiniAl()
                    : null,
                topluIcmalVerisi:
                    belge.tur == BelgeTuru.personelHakemTopluIcmal
                        ? _aktifTopluIcmalVerisiniAl()
                        : null,
                sozlesmeliBordroVerisi:
                    belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu
                        ? _aktifSozlesmeliBordroAl()
                        : null,
                personelBordroVerisi: belge.tur == BelgeTuru.personelBordrosu
                    ? _aktifPersonelBordroAl()
                    : null,
                hakemBordroVerisi: belge.tur == BelgeTuru.hakemBordrosu
                    ? _aktifHakemBordroAl()
                    : null,
                bilgilerVerisi: belge.tur == BelgeTuru.bilgiler
                    ? _aktifBilgilerVerisiniAl()
                    : null,
              );
            },
            icon: const Icon(Icons.print),
            label: const Text('YAZICI SEÇ VE GÖNDER'),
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

  Future<void> _tekExcelIndir(BelgeBilgiModeli belge) async {
    if (_islemSuruyor) return;
    setState(() => _islemSuruyor = true);
    try {
      final ozelSatirlar = _duzenlenmisBelgeler[belge.tur];
      final File? saved = await BelgeCiktiServisi.excelKaydetPenceresiIle(
        tur: belge.tur,
        musabakaBilgileri: widget.musabakaBilgileri,
        hakemTarifeleri: widget.hakemTarifeleri,
        personelTarifeleri: widget.personelTarifeleri,
        sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
        hakemKayitlari: widget.hakemKayitlari,
        personelKayitlari: widget.personelKayitlari,
        sozlesmeliKayitlari: widget.sozlesmeliKayitlari,
        damgaOraniBinde: widget.damgaOraniBinde,
        donemBasligi: widget.donemBasligi,
        ozelSatirlar: ozelSatirlar,
        dilekceVerisi: belge.tur == BelgeTuru.ilTemsilcisiDilekcesi
            ? _aktifDilekceVerisiniAl()
            : null,
        icmalVerisi: belge.tur == BelgeTuru.bordroIcmali
            ? _aktifIcmalVerisiniAl()
            : null,
        topluIcmalVerisi: belge.tur == BelgeTuru.personelHakemTopluIcmal
            ? _aktifTopluIcmalVerisiniAl()
            : null,
        sozlesmeliBordroVerisi: belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu
            ? _aktifSozlesmeliBordroAl()
            : null,
        personelBordroVerisi: belge.tur == BelgeTuru.personelBordrosu
            ? _aktifPersonelBordroAl()
            : null,
        hakemBordroVerisi: belge.tur == BelgeTuru.hakemBordrosu
            ? _aktifHakemBordroAl()
            : null,
        bilgilerVerisi: belge.tur == BelgeTuru.bilgiler
            ? _aktifBilgilerVerisiniAl()
            : null,
      );
      if (!mounted) return;
      if (saved == null) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Excel kaydetme işlemi iptal edildi.')),
        );
        return;
      }
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1B5E20),
          content: Text('${belge.baslik} kaydedildi: ${saved.path}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Excel oluşturma hatası: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _islemSuruyor = false);
    }
  }

  Future<void> _tumunuExcelIndir() async {
    if (_islemSuruyor) return;
    setState(() => _islemSuruyor = true);
    try {
      final List<File> kaydedilenler =
          await BelgeCiktiServisi.tumBelgeleriKlasoreExcelKaydet(
        musabakaBilgileri: widget.musabakaBilgileri,
        hakemTarifeleri: widget.hakemTarifeleri,
        personelTarifeleri: widget.personelTarifeleri,
        sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
        hakemKayitlari: widget.hakemKayitlari,
        personelKayitlari: widget.personelKayitlari,
        sozlesmeliKayitlari: widget.sozlesmeliKayitlari,
        damgaOraniBinde: widget.damgaOraniBinde,
        donemBasligi: widget.donemBasligi,
        ozelSatirlarHaritasi: _duzenlenmisBelgeler,
        dilekceVerisi: _aktifDilekceVerisiniAl(),
        icmalVerisi: _aktifIcmalVerisiniAl(),
        topluIcmalVerisi: _aktifTopluIcmalVerisiniAl(),
        sozlesmeliBordroVerisi: _aktifSozlesmeliBordroAl(),
        personelBordroVerisi: _aktifPersonelBordroAl(),
        hakemBordroVerisi: _aktifHakemBordroAl(),
        bilgilerVerisi: _aktifBilgilerVerisiniAl(),
      );
      if (!mounted) return;
      if (kaydedilenler.isEmpty) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1B5E20),
          content: Text(
              '7 resmi Excel belgesinin tamamı tek seferde kaydedildi: ${kaydedilenler.first.parent.path}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Toplu Excel hatası: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _islemSuruyor = false);
    }
  }

  Future<void> _tumBelgeleriYazdir() async {
    if (_islemSuruyor) return;
    setState(() => _islemSuruyor = true);
    try {
      await BelgeCiktiServisi.tumBelgeleriTekSeferdeYazdir(
        dilekceVerisi: _aktifDilekceVerisiniAl(),
        icmalVerisi: _aktifIcmalVerisiniAl(),
        topluIcmalVerisi: _aktifTopluIcmalVerisiniAl(),
        sozlesmeliBordroVerisi: _aktifSozlesmeliBordroAl(),
        personelBordroVerisi: _aktifPersonelBordroAl(),
        hakemBordroVerisi: _aktifHakemBordroAl(),
        bilgilerVerisi: _aktifBilgilerVerisiniAl(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF7A0C24),
          content: Text('7 resmi belgenin tamamı tek yazdırma penceresinde açıldı.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Toplu yazdırma hatası: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _islemSuruyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int tumGorevliSayisi =
        widget.hakemKayitlari.length + widget.personelKayitlari.length;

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
                  const Icon(Icons.folder_copy_outlined,
                      color: Color(0xFF7A0C24), size: 24),
                  const SizedBox(width: 10),
                  const Text(
                    'BELGELER',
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
                  ElevatedButton.icon(
                    onPressed: _islemSuruyor ? null : _tumBelgeleriYazdir,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F2942),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text(
                      'TÜM BELGELERİ YAZDIR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _islemSuruyor ? null : _tumunuExcelIndir,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.table_view_outlined, size: 18),
                    label: const Text(
                      'TÜMÜNÜ EXCEL İNDİR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight.isFinite
                        ? (constraints.maxHeight - 20).clamp(0.0, double.infinity)
                        : 0,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1480),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 11),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0F2942), Color(0xFF1E3A5F)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0F2942)
                                      .withValues(alpha: 0.14),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runAlignment: WrapAlignment.center,
                              spacing: 12,
                              runSpacing: 6,
                              children: [
                                Text(
                                  'MÜSABAKA: ${widget.musabakaBilgileri.musabakaAdi.isEmpty ? "-" : widget.musabakaBilgileri.musabakaAdi}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'HAKEM: ${widget.hakemKayitlari.length}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: Color(0xFFFCA5A5),
                                      ),
                                    ),
                                    Text(
                                      'PERSONEL: ${widget.personelKayitlari.length}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: Color(0xFFBAE6FD),
                                      ),
                                    ),
                                    Text(
                                      'SÖZLEŞMELİ: ${widget.sozlesmeliKayitlari.length}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: Color(0xFFFDE68A),
                                      ),
                                    ),
                                    Text(
                                      'TOPLAM: ${widget.hakemKayitlari.length + widget.personelKayitlari.length + widget.sozlesmeliKayitlari.length}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        color: Color(0xFF6EE7B7),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (_siraliMusabakaGunleri.isNotEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(11),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                runAlignment: WrapAlignment.center,
                                spacing: 10,
                                runSpacing: 6,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      const Text(
                                        'Bordro Çıktı Günü:',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0F2942),
                                        ),
                                      ),
                                      ChoiceChip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(
                                          'Tüm Günler (Toplu)',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: _seciliBordroGunu == null
                                                ? Colors.white
                                                : const Color(0xFF0F2942),
                                          ),
                                        ),
                                        selected: _seciliBordroGunu == null,
                                        selectedColor: const Color(0xFF0F2942),
                                        onSelected: (_) =>
                                            _bordroGunuDegistir(null),
                                      ),
                                      ...List.generate(
                                          _siraliMusabakaGunleri.length, (i) {
                                        final g = _siraliMusabakaGunleri[i];
                                        final secili =
                                            _seciliBordroGunu != null &&
                                                BelgeCiktiServisi.tarihAnahtari(
                                                        _seciliBordroGunu!) ==
                                                    BelgeCiktiServisi
                                                        .tarihAnahtari(g);
                                        return ChoiceChip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            '${i + 1}. Gün (${BelgeCiktiServisi.tarihKisaEtiket(g)})',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: secili
                                                  ? Colors.white
                                                  : const Color(0xFF0F2942),
                                            ),
                                          ),
                                          selected: secili,
                                          selectedColor:
                                              const Color(0xFF7A0C24),
                                          onSelected: (_) =>
                                              _bordroGunuDegistir(g),
                                        );
                                      }),
                                    ],
                                  ),
                                  const Text(
                                    'Not: Dilekçe ve İcmaller her zaman tüm günlerin toplamını gösterir.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ...tumBelgeModelleri.map((belge) {
                            final bool duzenlendi =
                                _duzenlenmisBelgeler.containsKey(belge.tur) ||
                                    (belge.tur ==
                                            BelgeTuru.ilTemsilcisiDilekcesi &&
                                        _duzenlenmisDilekce != null) ||
                                    (belge.tur == BelgeTuru.bordroIcmali &&
                                        _duzenlenmisIcmal != null) ||
                                    (belge.tur ==
                                            BelgeTuru.personelHakemTopluIcmal &&
                                        _duzenlenmisTopluIcmal != null) ||
                                    (belge.tur ==
                                            BelgeTuru
                                                .sozlesmeliPersonelBordrosu &&
                                        _duzenlenmisSozlesmeliBordro != null) ||
                                    (belge.tur == BelgeTuru.personelBordrosu &&
                                        _duzenlenmisPersonelBordro != null) ||
                                    (belge.tur == BelgeTuru.hakemBordrosu &&
                                        _duzenlenmisHakemBordro != null) ||
                                    (belge.tur == BelgeTuru.bilgiler &&
                                        _duzenlenmisBilgiler != null);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: duzenlendi
                                      ? const Color(0xFFD97706)
                                      : const Color(0xFFE2E8F0),
                                  width: duzenlendi ? 1.4 : 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0F2942)
                                        .withValues(alpha: 0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _onizleVeDuzenleAc(belge),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF0F2942),
                                              Color(0xFF7A0C24),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(9),
                                        ),
                                        child: Icon(
                                          _belgeIkonu(belge.tur),
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    belge.baslik,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w800,
                                                      fontSize: 13.5,
                                                      color: Color(0xFF0F2942),
                                                    ),
                                                  ),
                                                ),
                                                if (duzenlendi) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                            horizontal: 6,
                                                            vertical: 1),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.amber.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      'DÜZENLENDİ',
                                                      style: TextStyle(
                                                        fontSize: 9.5,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors
                                                            .amber.shade900,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 1),
                                            Text(
                                              belge.aciklama,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      OutlinedButton.icon(
                                        onPressed: _islemSuruyor
                                            ? null
                                            : () => _onizleVeDuzenleAc(belge),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              const Color(0xFF7A0C24),
                                          side: const BorderSide(
                                              color: Color(0xFF7A0C24)),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 13, vertical: 11),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                        ),
                                        icon: const Icon(
                                            Icons.visibility_outlined,
                                            size: 17),
                                        label: const Text(
                                          'ÖNİZLE / DÜZENLE',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      if (belge.tur ==
                                              BelgeTuru.hakemBordrosu ||
                                          belge.tur ==
                                              BelgeTuru.personelBordrosu ||
                                          belge.tur ==
                                              BelgeTuru
                                                  .sozlesmeliPersonelBordrosu) ...[
                                        OutlinedButton.icon(
                                          onPressed: _islemSuruyor
                                              ? null
                                              : () => BelgeCiktiServisi
                                                      .bosBordroTarayicidaYazdirAc(
                                                    tur: belge.tur,
                                                    musabakaBilgileri:
                                                        _bordroIcinMusabakaBilgisi(),
                                                    satirSayisi: BelgeCiktiServisi
                                                        .bosBordroVarsayilanSatir(
                                                            belge.tur),
                                                  ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                const Color(0xFF475569),
                                            side: const BorderSide(
                                                color: Color(0xFF94A3B8)),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 11),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                          ),
                                          icon: const Icon(
                                              Icons.note_add_outlined,
                                              size: 16),
                                          label: Text(
                                            'BOŞ (${BelgeCiktiServisi.bosBordroVarsayilanSatir(belge.tur)})',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      OutlinedButton.icon(
                                        onPressed: _islemSuruyor
                                            ? null
                                            : () =>
                                                _yazdirSecenekleriAc(belge),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              const Color(0xFF0F2942),
                                          side: const BorderSide(
                                              color: Color(0xFF0F2942)),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 13, vertical: 11),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                        ),
                                        icon:
                                            const Icon(Icons.print, size: 17),
                                        label: const Text(
                                          'YAZDIR',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      ElevatedButton.icon(
                                        onPressed: _islemSuruyor
                                            ? null
                                            : () => _tekExcelIndir(belge),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF1B5E20),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 13, vertical: 11),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                        ),
                                        icon: const Icon(Icons.download,
                                            size: 17),
                                        label: const Text(
                                          'EXCEL İNDİR',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
