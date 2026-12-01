import 'package:flutter/material.dart';
import '../data/varsayilan_veriler.dart';
import '../models/bordro_models.dart';
import '../services/belge_cikti_servisi.dart';
import 'musabaka_ekrani.dart';
import '../utils/turkce_buyuk_harf_formatter.dart';

class BordroEkrani extends StatefulWidget {
  final MusabakaBilgileri? musabakaBilgileri;
  final List<DateTime> musabakaTarihleri;
  final List<TarifeKalemi> hakemTarifeleri;
  final List<TarifeKalemi> personelTarifeleri;
  final List<TarifeKalemi> sozlesmeliTarifeleri;
  final List<BordroKaydi> hakemKayitlari;
  final List<BordroKaydi> personelKayitlari;
  final List<BordroKaydi> sozlesmeliKayitlari;
  final String donemBasligi;
  final double damgaOraniBinde;
  final void Function(BordroKaydi yeniKayit) onHakemEkle;
  final void Function(String kayitId) onHakemSil;
  final void Function(int oldIndex, int newIndex) onHakemSirala;
  final VoidCallback onHakemTemizle;
  final void Function(BordroKaydi yeniKayit) onPersonelEkle;
  final void Function(String kayitId) onPersonelSil;
  final void Function(int oldIndex, int newIndex) onPersonelSirala;
  final VoidCallback onPersonelTemizle;
  final void Function(BordroKaydi yeniKayit) onSozlesmeliEkle;
  final void Function(String kayitId) onSozlesmeliSil;
  final void Function(int oldIndex, int newIndex) onSozlesmeliSirala;
  final VoidCallback onSozlesmeliTemizle;
  final VoidCallback onGuncelle;

  const BordroEkrani({
    super.key,
    this.musabakaBilgileri,
    this.musabakaTarihleri = const [],
    required this.hakemTarifeleri,
    required this.personelTarifeleri,
    required this.sozlesmeliTarifeleri,
    required this.hakemKayitlari,
    required this.personelKayitlari,
    required this.sozlesmeliKayitlari,
    required this.donemBasligi,
    required this.damgaOraniBinde,
    required this.onHakemEkle,
    required this.onHakemSil,
    required this.onHakemSirala,
    required this.onHakemTemizle,
    required this.onPersonelEkle,
    required this.onPersonelSil,
    required this.onPersonelSirala,
    required this.onPersonelTemizle,
    required this.onSozlesmeliEkle,
    required this.onSozlesmeliSil,
    required this.onSozlesmeliSirala,
    required this.onSozlesmeliTemizle,
    required this.onGuncelle,
  });

  @override
  State<BordroEkrani> createState() => _BordroEkraniState();
}

class _HareketliModernLogo extends StatelessWidget {
  final IconData ikon;
  final List<Color> renkler;
  final double boyut;
  final bool aktifMi;

  const _HareketliModernLogo({
    required this.ikon,
    required this.renkler,
    this.boyut = 22,
    this.aktifMi = false,
  });

  @override
  Widget build(BuildContext context) {
    final double kutuBoyut = boyut + 12;
    return Container(
      width: kutuBoyut,
      height: kutuBoyut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: aktifMi
              ? renkler
              : renkler.map((c) => c.withValues(alpha: 0.45)).toList(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: aktifMi
              ? const Color(0xFF0F2942)
              : Colors.black.withValues(alpha: 0.12),
          width: aktifMi ? 2.4 : 1.0,
        ),
        boxShadow: aktifMi
            ? [
                BoxShadow(
                  color: renkler.last.withValues(alpha: 0.48),
                  blurRadius: 10,
                  spreadRadius: 1.5,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Icon(
        ikon,
        size: boyut * 0.72,
        color: aktifMi ? Colors.white : Colors.white.withValues(alpha: 0.85),
      ),
    );
  }
}

class _BordroEkraniState extends State<BordroEkrani>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime? _seciliGun;

  List<DateTime> get _siraliGunler {
    final list = widget.musabakaTarihleri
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

  List<BordroKaydi> get _aktifHakemler =>
      BelgeCiktiServisi.guneGoreFiltrele(widget.hakemKayitlari, _seciliGun);

  List<BordroKaydi> get _aktifPersoneller =>
      BelgeCiktiServisi.guneGoreFiltrele(widget.personelKayitlari, _seciliGun);

  List<BordroKaydi> get _aktifSozlesmeliler =>
      BelgeCiktiServisi.guneGoreFiltrele(widget.sozlesmeliKayitlari, _seciliGun);

  void _oncekiGunuKopyala() {
    final gunler = _siraliGunler;
    if (_seciliGun == null || gunler.length < 2) return;
    final curKey = BelgeCiktiServisi.tarihAnahtari(_seciliGun!);
    final idx = gunler
        .indexWhere((d) => BelgeCiktiServisi.tarihAnahtari(d) == curKey);
    if (idx <= 0) return;
    final prevGun = gunler[idx - 1];
    final prevHakem =
        BelgeCiktiServisi.guneGoreFiltrele(widget.hakemKayitlari, prevGun);
    final prevPers =
        BelgeCiktiServisi.guneGoreFiltrele(widget.personelKayitlari, prevGun);
    final prevSoz =
        BelgeCiktiServisi.guneGoreFiltrele(widget.sozlesmeliKayitlari, prevGun);

    int kopyalanan = 0;
    int sayac = 0;

    void kopyalaListe(
      List<BordroKaydi> kaynak,
      void Function(BordroKaydi) ekleFn,
    ) {
      for (final k in kaynak) {
        sayac++;
        final yeniId = '${DateTime.now().microsecondsSinceEpoch}_$sayac';
        final yeni = BordroKaydi(
          id: yeniId,
          adSoyad: k.adSoyad,
          tcKimlikNo: k.tcKimlikNo,
          telefon: k.telefon,
          iban: k.iban,
          statusu: k.statusu,
          tarifeId: k.tarifeId,
          seciliGorevAdi: k.seciliGorevAdi,
          seansSayisi: k.seansSayisi,
          gelirVergisiDilimi: k.gelirVergisiDilimi,
        );
        BelgeCiktiServisi.kayitGunuAyarla(
          kayitId: yeniId,
          gunAnahtari: curKey,
        );
        final unvan = BelgeCiktiServisi.kayitUnvaniGetir(
          kayitId: k.id,
          adSoyad: k.adSoyad,
        );
        if (unvan.isNotEmpty) {
          BelgeCiktiServisi.kayitUnvaniAyarla(
            kayitId: yeniId,
            adSoyad: k.adSoyad,
            unvan: unvan,
          );
        }
        final yol = BelgeCiktiServisi.hakemYolBilgisiGetir(
          kayitId: k.id,
          adSoyad: k.adSoyad,
        );
        if (yol != null) {
          BelgeCiktiServisi.hakemYolBilgisiAyarla(
            kayitId: yeniId,
            adSoyad: k.adSoyad,
            yolBilgisi: HakemYolBilgisi(
              ilce: yol.ilce,
              tekYonRayic: yol.tekYonRayic,
              gunSayisi: 1,
            ),
          );
        }
        ekleFn(yeni);
        kopyalanan++;
      }
    }

    kopyalaListe(prevHakem, widget.onHakemEkle);
    kopyalaListe(prevPers, widget.onPersonelEkle);
    kopyalaListe(prevSoz, widget.onSozlesmeliEkle);

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF0F2942),
          content: Text(
            kopyalanan > 0
                ? '${idx}. günden $kopyalanan görevli ${idx + 1}. güne kopyalandı.'
                : 'Önceki günde kopyalanacak kayıt bulunamadı.',
          ),
        ),
      );
    }
  }

  MusabakaBilgileri _aktifGunMusabakaBilgisi() {
    final m = widget.musabakaBilgileri ?? MusabakaBilgileri();
    if (_seciliGun == null) return m;
    return MusabakaBilgileri(
      kurumVeBirim: m.kurumVeBirim,
      brans: m.brans,
      ilTemsilcisi: m.ilTemsilcisi,
      imzaYetkilisi: m.imzaYetkilisi,
      musabakaBirimi: m.musabakaBirimi,
      musabakaAdi: m.musabakaAdi,
      musabakaYeri: m.musabakaYeri,
      seciliTarihler: <DateTime>[_seciliGun!],
      musabakaMuduru: m.musabakaMuduru,
      musabakaSaymani: m.musabakaSaymani,
    );
  }

  Future<void> _bordroEkraniYazdirDialogAc() async {
    final int aktifSekme = _tabController.index;
    final String gunEtiketi = _seciliGun == null
        ? 'Tüm Günler (Toplu)'
        : BelgeCiktiServisi.tarihKisaEtiket(_seciliGun!);
    final MusabakaBilgileri mGun = _aktifGunMusabakaBilgisi();

    final String sekmeBaslik = aktifSekme == 0
        ? 'Hakem Bordrosu'
        : (aktifSekme == 1
            ? 'Personel Bordrosu'
            : (aktifSekme == 2
                ? 'Sözleşmeli Personel Bordrosu'
                : 'Tüm Görevli Bordroları'));

    final BelgeTuru aktifTur = aktifSekme == 0
        ? BelgeTuru.hakemBordrosu
        : (aktifSekme == 1
            ? BelgeTuru.personelBordrosu
            : (aktifSekme == 2
                ? BelgeTuru.sozlesmeliPersonelBordrosu
                : BelgeTuru.hakemBordrosu));

    BelgeBilgiModeli modelBul(BelgeTuru tur) => tumBelgeModelleri.firstWhere(
          (b) => b.tur == tur,
          orElse: () => tumBelgeModelleri.first,
        );

    final hakemVeri = BelgeCiktiServisi.varsayilanHakemBordroOlustur(
      musabakaBilgileri: mGun,
      hakemTarifeleri: widget.hakemTarifeleri,
      hakemKayitlari: _aktifHakemler,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    final personelVeri = BelgeCiktiServisi.varsayilanPersonelBordroOlustur(
      musabakaBilgileri: mGun,
      personelTarifeleri: widget.personelTarifeleri,
      personelKayitlari: _aktifPersoneller,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    final sozlesmeliVeri = BelgeCiktiServisi.varsayilanSozlesmeliBordroOlustur(
      musabakaBilgileri: mGun,
      sozlesmeliTarifeleri: widget.sozlesmeliTarifeleri,
      sozlesmeliKayitlari: _aktifSozlesmeliler,
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 620),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$sekmeBaslik — YAZDIR',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Seçili Tarih: $gunEtiketi',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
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
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'DOLU BORDRO YAZDIRMA',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (aktifSekme < 3)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F2942),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              Navigator.of(ctx).pop();
                              final model = modelBul(aktifTur);
                              await BelgeCiktiServisi.tarayicidaYazdirAc(
                                belge: model,
                                satirlar: const [],
                                ustBaslik: BelgeCiktiServisi.ustBaslikMetni(
                                    mGun, model.baslik),
                                hakemBordroVerisi:
                                    aktifSekme == 0 ? hakemVeri : null,
                                personelBordroVerisi:
                                    aktifSekme == 1 ? personelVeri : null,
                                sozlesmeliBordroVerisi:
                                    aktifSekme == 2 ? sozlesmeliVeri : null,
                              );
                            },
                            icon: const Icon(Icons.open_in_browser, size: 18),
                            label: Text('$sekmeBaslik Yazdır ($gunEtiketi)'),
                          ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7A0C24),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            await BelgeCiktiServisi
                                .gununBordrolariniTekSeferdeYazdir(
                              hakemBordroVerisi: hakemVeri,
                              personelBordroVerisi: personelVeri,
                              sozlesmeliBordroVerisi: sozlesmeliVeri,
                            );
                          },
                          icon: const Icon(Icons.layers_rounded, size: 18),
                          label: Text(
                              'Günün Tüm Bordrolarını Yazdır (Hakem + Personel)'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.note_add_outlined,
                                  size: 17, color: Color(0xFF7A0C24)),
                              SizedBox(width: 6),
                              Text(
                                'BOŞ BORDRO YAZDIRMA (EL İLE DOLDURMA)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F2942),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Hakem 25, Personel 15, Sözleşmeli 5 boş satır alanı; müsabaka başlığı ve altta Müsabaka Saymanı / Müsabaka Müdürü isimleriyle hazır çıktı alır.',
                            style: TextStyle(
                                fontSize: 11.5, color: Color(0xFF475569)),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF0F2942),
                                  side: const BorderSide(
                                      color: Color(0xFF0F2942)),
                                ),
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await BelgeCiktiServisi
                                      .bosBordroTarayicidaYazdirAc(
                                    tur: BelgeTuru.hakemBordrosu,
                                    musabakaBilgileri: mGun,
                                    satirSayisi: 25,
                                  );
                                },
                                icon: const Icon(Icons.print_outlined, size: 16),
                                label: const Text('Boş Hakem Bordrosu (25)'),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF0F2942),
                                  side: const BorderSide(
                                      color: Color(0xFF0F2942)),
                                ),
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await BelgeCiktiServisi
                                      .bosBordroTarayicidaYazdirAc(
                                    tur: BelgeTuru.personelBordrosu,
                                    musabakaBilgileri: mGun,
                                    satirSayisi: 15,
                                  );
                                },
                                icon: const Icon(Icons.print_outlined, size: 16),
                                label: const Text('Boş Personel Bordrosu (15)'),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF0F2942),
                                  side: const BorderSide(
                                      color: Color(0xFF0F2942)),
                                ),
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await BelgeCiktiServisi
                                      .bosBordroTarayicidaYazdirAc(
                                    tur: BelgeTuru.sozlesmeliPersonelBordrosu,
                                    musabakaBilgileri: mGun,
                                    satirSayisi: 5,
                                  );
                                },
                                icon: const Icon(Icons.print_outlined, size: 16),
                                label:
                                    const Text('Boş Sözleşmeli Bordrosu (5)'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('KAPAT',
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

  Widget _gunSecimCubugu() {
    final gunler = _siraliGunler;
    // Gun secili olmasa bile Yazdir / Bos Bordro butonu her zaman gorunur.
    final curKey =
        _seciliGun == null ? null : BelgeCiktiServisi.tarihAnahtari(_seciliGun!);
    final int curIdx = curKey == null
        ? -1
        : gunler
            .indexWhere((d) => BelgeCiktiServisi.tarihAnahtari(d) == curKey);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded,
                      size: 16, color: Color(0xFF7A0C24)),
                  SizedBox(width: 6),
                  Text(
                    'Müsabaka Günü:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F2942),
                    ),
                  ),
                ],
              ),
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  'Tüm Günler (Toplu)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _seciliGun == null
                        ? Colors.white
                        : const Color(0xFF0F2942),
                  ),
                ),
                selected: _seciliGun == null,
                selectedColor: const Color(0xFF0F2942),
                onSelected: (_) => setState(() => _seciliGun = null),
              ),
              ...List.generate(gunler.length, (i) {
                final g = gunler[i];
                final secili = curKey == BelgeCiktiServisi.tarihAnahtari(g);
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    '${i + 1}. Gün (${BelgeCiktiServisi.tarihKisaEtiket(g)})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color:
                          secili ? Colors.white : const Color(0xFF0F2942),
                    ),
                  ),
                  selected: secili,
                  selectedColor: const Color(0xFF7A0C24),
                  onSelected: (_) => setState(() => _seciliGun = g),
                );
              }),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (curIdx > 0)
                OutlinedButton.icon(
                  onPressed: _oncekiGunuKopyala,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F2942),
                    side: const BorderSide(color: Color(0xFF0F2942), width: 1.3),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.copy_all_rounded, size: 17),
                  label: Text(
                    '${curIdx}. Günü Kopyala',
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: _bordroEkraniYazdirDialogAc,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F2942),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.print_rounded, size: 17),
                label: Text(
                  _seciliGun == null
                      ? 'Yazdır / Boş Bordro'
                      : '${BelgeCiktiServisi.tarihKisaEtiket(_seciliGun!)} Yazdır',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  SatirHesaplama _hakemYolIleHesapla({
    required BordroKaydi kayit,
    required TarifeKalemi tarife,
  }) {
    final SatirHesaplama temel = hakemSatirHesapla(
      kayit: kayit,
      tarife: tarife,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    final HakemYolBilgisi? yol = BelgeCiktiServisi.hakemYolBilgisiGetir(
      kayitId: kayit.id,
      adSoyad: kayit.adSoyad,
    );
    if (yol == null || yol.toplamYolUcreti <= 0) {
      return temel;
    }
    final double yuzde50 = yol.yuzdeElliTutari(temel.birimBrut);
    final double yeniBrut =
        yuvarlaKurus(temel.toplamBrut + yuzde50 + yol.toplamYolUcreti);
    final double yeniDamga =
        yuvarlaKurus(yeniBrut * (widget.damgaOraniBinde / 1000.0));
    final double yeniNet = yuvarlaKurus(yeniBrut - yeniDamga);
    return SatirHesaplama(
      gosterge: temel.gosterge,
      birimBrut: temel.birimBrut,
      toplamBrut: yeniBrut,
      damgaVergisi: yeniDamga,
      netEleGecen: yeniNet,
    );
  }

  SatirHesaplama _personelYolIleHesapla({
    required BordroKaydi kayit,
    required TarifeKalemi tarife,
  }) {
    final SatirHesaplama temel = personelSatirHesapla(
      kayit: kayit,
      tarife: tarife,
      damgaOraniBinde: widget.damgaOraniBinde,
    );
    final HakemYolBilgisi? yol = BelgeCiktiServisi.hakemYolBilgisiGetir(
      kayitId: kayit.id,
      adSoyad: kayit.adSoyad,
    );
    if (yol == null || yol.toplamYolUcreti <= 0) {
      return temel;
    }
    final double yuzde50 = yol.yuzdeElliTutari(temel.birimBrut);
    final double yeniBrut =
        yuvarlaKurus(temel.toplamBrut + yuzde50 + yol.toplamYolUcreti);
    final double yeniGelir =
        yuvarlaKurus(yeniBrut * (kayit.gelirVergisiDilimi / 100.0));
    final double yeniDamga =
        yuvarlaKurus(yeniBrut * (widget.damgaOraniBinde / 1000.0));
    final double yeniNet = yuvarlaKurus(yeniBrut - yeniGelir - yeniDamga);
    return SatirHesaplama(
      gosterge: temel.gosterge,
      birimBrut: temel.birimBrut,
      toplamBrut: yeniBrut,
      gelirVergisi: yeniGelir,
      damgaVergisi: yeniDamga,
      netEleGecen: yeniNet,
    );
  }

  String _trKucuk(String s) {
    return s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase().trim();
  }

  String? _tcDogrula(String ham) {
    final String temiz = ham.replaceAll(RegExp(r'\s+'), '');
    if (temiz.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(temiz)) {
      return 'Sadece rakam girilmelidir.';
    }
    if (temiz.length != 11) {
      return 'T.C. Kimlik No 11 hane olmalıdır (${temiz.length}/11).';
    }
    return null;
  }

  String? _telefonDogrula(String ham) {
    final String temiz = ham.trim();
    if (temiz.isEmpty) return null;
    if (RegExp(r'[^\d\s\-\(\)\+]').hasMatch(temiz)) {
      return 'Telefon numarasında geçersiz karakter var.';
    }
    final String rakamlar = temiz.replaceAll(RegExp(r'\D'), '');
    if (rakamlar.length < 10) {
      return 'Eksik telefon numarası (${rakamlar.length}/11 hane).';
    }
    if (rakamlar.length > 11) {
      return 'Fazla hane girildi (${rakamlar.length} hane).';
    }
    if (rakamlar.length == 11 && !rakamlar.startsWith('0')) {
      return '11 haneli numara 0 ile başlamalıdır.';
    }
    return null;
  }

  String? _ibanDogrula(String ham) {
    final String temiz = ham.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (temiz.isEmpty || temiz == 'TR') return null;
    if (!temiz.startsWith('TR')) {
      return 'IBAN "TR" ile başlamalıdır.';
    }
    final String rakamKismi = temiz.substring(2);
    if (!RegExp(r'^\d+$').hasMatch(rakamKismi)) {
      return 'TR sonrası sadece rakam olmalıdır.';
    }
    if (temiz.length != 26) {
      return 'Eksik veya hatalı IBAN (${temiz.length}/26 karakter).';
    }
    return null;
  }

  /// Secili "Gorevi" ile "Gorev Ucret Tarifesi" uyusmuyorsa true doner.
  bool _gorevTarifeUyusmazMi({
    required String? seciliGorevAdi,
    required TarifeKalemi tarife,
    required List<GorevSecenegi> gorevSecenekleri,
    required bool hakemMi,
  }) {
    final String gorev = (seciliGorevAdi ?? '').trim();
    if (gorev.isEmpty) return false;

    final String gorevNorm = _trKucuk(gorev);
    final String unvanNorm = _trKucuk(tarife.unvan);

    if (hakemMi) {
      return gorevNorm != unvanNorm;
    }

    final GorevSecenegi? eslesen = gorevSecenekleri
        .cast<GorevSecenegi?>()
        .firstWhere(
          (g) => _trKucuk(g?.gorevAdi ?? '') == gorevNorm,
          orElse: () => null,
        );
    if (eslesen != null && eslesen.tarifeId == tarife.id) {
      return false;
    }

    if (unvanNorm.contains(gorevNorm) || gorevNorm.contains(unvanNorm)) {
      return false;
    }

    const Map<String, List<String>> anahtarKelimeler = {
      'bakanlık temsilcisi': ['bakanlık', 'temsilci'],
      'genel müdürlük temsilcisi': ['genel müdürlük', 'temsilci'],
      'gözlemci': ['gözlemci'],
      'müsabaka gözlemcisi': ['gözlemci'],
      'doktor': ['doktor'],
      'müsabaka müdürü': ['müsabaka müdürü', 'müdür'],
      'sayman': ['sayman'],
      'tesis amiri': ['tesis amiri', 'tesis'],
      'saha tanzim': ['saha tanzim', 'tanzim'],
      'saha komiseri': ['saha kom'],
      'sağlık personeli': ['sağlık pers', 'sağlık'],
      'il temsilcisi': ['il tems'],
      'soyunma odası bakıcısı': ['soy.oda', 'soyunma'],
      'kapı kontrol görevlisi': ['kapı kontrol', 'kapı'],
      'şoför': ['şoför'],
      'gişe memuru': ['gişe'],
      'sayı sayıcı': ['sayı sayıcı'],
      'top toplayıcı': ['top toplayıcı'],
      'anons / skorbord görevlisi': ['soy.oda', 'kapı kontrol'],
      'güvenlik / salon görevlisi': ['soy.oda', 'kapı kontrol'],
      'teknik / bilgi işlem görevlisi': ['sayman', 'tesis amiri'],
    };

    final List<String>? kelimeler = anahtarKelimeler[gorevNorm];
    if (kelimeler != null) {
      for (final k in kelimeler) {
        if (unvanNorm.contains(k)) return false;
      }
    }

    return true;
  }

  void _uyusmazlikSnackBarGoster({
    required String adSoyad,
    required String gorevAdi,
    required String tarifeUnvan,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.orange.shade900,
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Uyarı: "$adSoyad" için seçilen Görevi ($gorevAdi) ile Görev Ücret Tarifesi ($tarifeUnvan) farklı!',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _listeTemizleOnayDialogAc({
    required String baslik,
    required VoidCallback onOnaylandi,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.red.shade700, size: 28),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Tüm Listeyi Silme Onayı',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          '"$baslik" listesindeki tüm kayıtlar silinecektir.\n\nBu işlem geri alınamaz. Tüm listeyi silmek istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.delete_forever, size: 18),
            label: const Text('Evet, Tüm Listeyi Sil'),
            onPressed: () {
              Navigator.of(ctx).pop();
              onOnaylandi();
            },
          ),
        ],
      ),
    );
  }

  List<TarifeKalemi> _siraliHakemTarifeleri() {
    final List<TarifeKalemi> liste = List<TarifeKalemi>.from(widget.hakemTarifeleri);
    liste.sort((a, b) {
      int oncelik(TarifeKalemi t) {
        final g = t.grupBasligi.toLowerCase();
        if (g.contains('4 sayılı') && g.contains('ferdi')) return 0;
        if (g.contains('ferdi')) return 1;
        return 2;
      }
      return oncelik(a).compareTo(oncelik(b));
    });
    return liste;
  }

  /// sekmeIndex: 0 = Hakem, 1 = Görevli Personel, 2 = Görevli Sözleşmeli Personel
  void _kayitDialogAc({
    required int sekmeIndex,
    BordroKaydi? duzenlenecek,
  }) {
    final bool vergiDilimliMi = sekmeIndex == 1;
    final List<TarifeKalemi> tarifeler = sekmeIndex == 0
        ? _siraliHakemTarifeleri()
        : (sekmeIndex == 1
            ? widget.personelTarifeleri
            : widget.sozlesmeliTarifeleri);

    if (tarifeler.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Ücret tarifesi listesi boş! Önce Ücret Tarifesi ekranından güncel tablo ekleyin.'),
        ),
      );
      return;
    }

    final adController =
        TextEditingController(text: duzenlenecek?.adSoyad ?? '');
    final tcController =
        TextEditingController(text: duzenlenecek?.tcKimlikNo ?? '');
    final telController =
        TextEditingController(text: duzenlenecek?.telefon ?? '');
    final ibanController = TextEditingController(
      text: (duzenlenecek != null && duzenlenecek.iban.trim().isNotEmpty)
          ? duzenlenecek.iban
          : 'TR',
    );
    final unvanController = TextEditingController(
      text: BelgeCiktiServisi.kayitUnvaniGetir(
        kayitId: duzenlenecek?.id ?? '',
        adSoyad: duzenlenecek?.adSoyad ?? '',
      ),
    );
    final HakemYolBilgisi? mevcutYol = (sekmeIndex == 0 || sekmeIndex == 1)
        ? BelgeCiktiServisi.hakemYolBilgisiGetir(
            kayitId: duzenlenecek?.id ?? '',
            adSoyad: duzenlenecek?.adSoyad ?? '',
          )
        : null;
    bool ilcedenGeliyor = mevcutYol != null && mevcutYol.tekYonRayic > 0;
    String seciliIlce = (mevcutYol != null &&
            BelgeCiktiServisi.bursaIlceleri.contains(mevcutYol.ilce))
        ? mevcutYol.ilce
        : BelgeCiktiServisi.bursaIlceleri.first;
    final tekYonRayicController = TextEditingController(
      text: mevcutYol != null && mevcutYol.tekYonRayic > 0
          ? (mevcutYol.tekYonRayic == mevcutYol.tekYonRayic.roundToDouble()
              ? mevcutYol.tekYonRayic.toInt().toString()
              : mevcutYol.tekYonRayic.toStringAsFixed(2).replaceAll('.', ','))
          : '',
    );
    int yolGunSayisi = mevcutYol?.gunSayisi ?? 1;

    final adFocus = FocusNode();
    final tcFocus = FocusNode();
    final telFocus = FocusNode();
    final ibanFocus = FocusNode();

    PersonelStatusu seciliStatusu =
        duzenlenecek?.statusu ?? PersonelStatusu.gsbPersoneli;
    String seciliTarifeId = (duzenlenecek != null &&
            tarifeler.any((t) => t.id == duzenlenecek.tarifeId))
        ? duzenlenecek.tarifeId
        : tarifeler.first.id;
    String? seciliGorevAdi = duzenlenecek?.seciliGorevAdi;
    int seans = duzenlenecek?.seansSayisi ?? 1;
    double seciliGelirDilimi = duzenlenecek?.gelirVergisiDilimi ?? 15.0;
    String? tcHata;
    String? telHata;
    String? ibanHata;

    final String baslikMetni = duzenlenecek != null
        ? (sekmeIndex == 0
            ? 'Hakem Bilgilerini Düzenle'
            : (sekmeIndex == 1
                ? 'Görevli Personel Bilgilerini Düzenle'
                : 'Görevli Sözleşmeli Personel Bilgilerini Düzenle'))
        : (sekmeIndex == 0
            ? 'Yeni Hakem Ekle'
            : (sekmeIndex == 1
                ? 'Yeni Görevli Personel Ekle'
                : 'Yeni Görevli Sözleşmeli Personel Ekle'));

    showDialog<void>(
      context: context,
      builder: (ctx) {
        void kaydiTamamla() {
          final String ad = adController.text.trim();
          final String ibanTemiz =
              ibanController.text.replaceAll(RegExp(r'\s+'), '').toUpperCase();
          final String sonIban =
              (ibanTemiz.isEmpty || ibanTemiz == 'TR') ? '' : ibanTemiz;

          if (duzenlenecek != null) {
            duzenlenecek.adSoyad = ad;
            duzenlenecek.tcKimlikNo = tcController.text.trim();
            duzenlenecek.telefon = telController.text.trim();
            duzenlenecek.iban = sonIban;
            duzenlenecek.statusu = seciliStatusu;
            duzenlenecek.tarifeId = seciliTarifeId;
            duzenlenecek.seciliGorevAdi = seciliGorevAdi;
            duzenlenecek.seansSayisi = seans;
            if (vergiDilimliMi) {
              duzenlenecek.gelirVergisiDilimi = seciliGelirDilimi;
            }
            widget.onGuncelle();
          } else {
            final yeni = BordroKaydi(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              adSoyad: ad,
              tcKimlikNo: tcController.text.trim(),
              telefon: telController.text.trim(),
              iban: sonIban,
              statusu: seciliStatusu,
              tarifeId: seciliTarifeId,
              seciliGorevAdi: seciliGorevAdi,
              seansSayisi: seans,
              gelirVergisiDilimi: vergiDilimliMi ? seciliGelirDilimi : 0.0,
            );
            if (_seciliGun != null) {
              BelgeCiktiServisi.kayitGunuAyarla(
                kayitId: yeni.id,
                gunAnahtari: BelgeCiktiServisi.tarihAnahtari(_seciliGun!),
              );
            }
            if (sekmeIndex == 0) {
              widget.onHakemEkle(yeni);
            } else if (sekmeIndex == 1) {
              widget.onPersonelEkle(yeni);
            } else {
              widget.onSozlesmeliEkle(yeni);
            }
            BelgeCiktiServisi.kayitUnvaniAyarla(
              kayitId: yeni.id,
              adSoyad: ad,
              unvan: unvanController.text,
            );
            if (sekmeIndex == 0 || sekmeIndex == 1) {
              final double tekYon =
                  BelgeCiktiServisi.paraCozTr(tekYonRayicController.text);
              BelgeCiktiServisi.hakemYolBilgisiAyarla(
                kayitId: yeni.id,
                adSoyad: ad,
                yolBilgisi: (ilcedenGeliyor && tekYon > 0)
                    ? HakemYolBilgisi(
                        ilce: seciliIlce,
                        tekYonRayic: tekYon,
                        gunSayisi: yolGunSayisi,
                      )
                    : null,
              );
            }
          }
          if (duzenlenecek != null) {
            BelgeCiktiServisi.kayitUnvaniAyarla(
              kayitId: duzenlenecek.id,
              adSoyad: ad,
              unvan: unvanController.text,
            );
            if (sekmeIndex == 0 || sekmeIndex == 1) {
              final double tekYon =
                  BelgeCiktiServisi.paraCozTr(tekYonRayicController.text);
              BelgeCiktiServisi.hakemYolBilgisiAyarla(
                kayitId: duzenlenecek.id,
                adSoyad: ad,
                yolBilgisi: (ilcedenGeliyor && tekYon > 0)
                    ? HakemYolBilgisi(
                        ilce: seciliIlce,
                        tekYonRayic: tekYon,
                        gunSayisi: yolGunSayisi,
                      )
                    : null,
              );
            }
          }
          Navigator.of(ctx).pop();
        }

        void formuKaydet(void Function(VoidCallback fn) setDialogState) {
          final String ad = adController.text.trim();
          if (ad.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Lütfen İsim Soyisim alanını doldurun.')),
            );
            adFocus.requestFocus();
            return;
          }

          final String? yeniTcHata = _tcDogrula(tcController.text);
          final String? yeniTelHata = _telefonDogrula(telController.text);
          final String? yeniIbanHata = _ibanDogrula(ibanController.text);

          setDialogState(() {
            tcHata = yeniTcHata;
            telHata = yeniTelHata;
            ibanHata = yeniIbanHata;
          });

          if (yeniTcHata != null) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red.shade700,
                content: Text('T.C. Kimlik No hatası: $yeniTcHata'),
              ),
            );
            tcFocus.requestFocus();
            return;
          }

          if (yeniTelHata != null) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red.shade700,
                content: Text('Telefon hatası: $yeniTelHata'),
              ),
            );
            telFocus.requestFocus();
            return;
          }

          if (yeniIbanHata != null) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red.shade700,
                content: Text('IBAN hatası: $yeniIbanHata'),
              ),
            );
            ibanFocus.requestFocus();
            return;
          }

          final List<GorevSecenegi> gorevListesi = sekmeIndex == 0
              ? tumHakemGorevleri
              : (sekmeIndex == 1
                  ? tumPersonelGorevleri
                  : tumSozlesmeliGorevleri);
          final TarifeKalemi seciliTarife = tarifeler.firstWhere(
            (t) => t.id == seciliTarifeId,
            orElse: () => tarifeler.first,
          );
          final bool uyusmaz = _gorevTarifeUyusmazMi(
            seciliGorevAdi: seciliGorevAdi,
            tarife: seciliTarife,
            gorevSecenekleri: gorevListesi,
            hakemMi: sekmeIndex == 0,
          );

          if (uyusmaz) {
            showDialog<void>(
              context: ctx,
              builder: (uyariCtx) => AlertDialog(
                title: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.orange.shade800, size: 28),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Görev ve Ücret Tarifesi Farklı!',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  'Seçilen Görevi ("$seciliGorevAdi") ile seçilen Görev Ücret Tarifesi ("${seciliTarife.tamEtiket()}") birbiriyle uyuşmuyor.\n\nYanlış ücret hesaplanmaması için kontrol etmeniz önerilir. Yine de bu şekilde kaydetmek istiyor musunuz?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(uyariCtx).pop(),
                    child: const Text('Geri Dön ve Düzelt'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade800,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(uyariCtx).pop();
                      kaydiTamamla();
                    },
                    child: const Text('Yine de Kaydet'),
                  ),
                ],
              ),
            );
            return;
          }

          kaydiTamamla();
        }

        return StatefulBuilder(
          builder: (context, setDialogState) {
            final Color temaAna = sekmeIndex == 0
                ? const Color(0xFF1D4ED8)
                : (sekmeIndex == 1
                    ? const Color(0xFF7A0C24)
                    : const Color(0xFF0F766E));

            final TarifeKalemi aktifTarifeObj = tarifeler.firstWhere(
              (t) => t.id == seciliTarifeId,
              orElse: () => tarifeler.first,
            );
            final double aktifBirimBrut =
                seciliStatusu == PersonelStatusu.gsbPersoneli
                    ? aktifTarifeObj.gsbBrut
                    : aktifTarifeObj.kurumDisiBrut;

            InputDecoration modernInput({
              required String label,
              String? hint,
              String? errorText,
              String? counterText,
              Widget? prefixIcon,
              Color fillColor = const Color(0xFFF8FAFC),
            }) {
              return InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(fontSize: 12),
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 12),
                errorText: errorText,
                counterText: counterText,
                prefixIcon: prefixIcon,
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
                filled: true,
                fillColor: fillColor,
                isDense: true,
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
                  borderSide: BorderSide(color: temaAna, width: 1.7),
                ),
              );
            }

            Widget bolumBasligi(IconData ikon, String baslik) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: temaAna.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(ikon, size: 13.5, color: temaAna),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      baslik,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 0.25,
                        color: Color(0xFF0F2942),
                      ),
                    ),
                  ],
                ),
              );
            }

            Future<void> modernTarifeSeciciAc() async {
              String arama = '';
              final String? secilenId = await showDialog<String>(
                context: ctx,
                builder: (tCtx) {
                  return StatefulBuilder(
                    builder: (tContext, setTarifeState) {
                      final q = _trKucuk(arama);
                      final filtreli = q.isEmpty
                          ? tarifeler
                          : tarifeler.where((t) {
                              return _trKucuk(t.grupBasligi).contains(q) ||
                                  _trKucuk(t.unvan).contains(q);
                            }).toList();

                      final Map<String, List<TarifeKalemi>> gruplar =
                          <String, List<TarifeKalemi>>{};
                      for (final t in filtreli) {
                        gruplar
                            .putIfAbsent(t.grupBasligi, () => <TarifeKalemi>[])
                            .add(t);
                      }

                      return Dialog(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        insetPadding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 24),
                        child: Container(
                          constraints: const BoxConstraints(
                              maxWidth: 740, maxHeight: 560),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F2942)
                                    .withValues(alpha: 0.26),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF0F2942),
                                      Color(0xFF7A0C24),
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.payments_rounded,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Text(
                                        'Görev Ücret Tarifesi Seçin',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          Navigator.of(tCtx).pop(),
                                      icon: const Icon(Icons.close_rounded,
                                          color: Colors.white, size: 20),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    14, 10, 14, 6),
                                child: TextField(
                                  autofocus: true,
                                  onChanged: (v) =>
                                      setTarifeState(() => arama = v),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Tarife veya unvan ara (örn. Ulusal Hakem, Masa Hakemi...)',
                                    hintStyle: const TextStyle(fontSize: 12.5),
                                    prefixIcon: const Icon(Icons.search_rounded,
                                        size: 19),
                                    filled: true,
                                    fillColor: Colors.white,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: Color(0xFFCBD5E1)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: Color(0xFFCBD5E1)),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                      14, 4, 14, 12),
                                  children: gruplar.entries.map((entry) {
                                    return Container(
                                      margin:
                                          const EdgeInsets.only(bottom: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        border: Border.all(
                                            color: const Color(0xFFE2E8F0)),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 7),
                                            color: const Color(0xFF0F2942),
                                            child: Text(
                                              entry.key,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ),
                                          ...entry.value.map((t) {
                                            final bool secili =
                                                t.id == seciliTarifeId;
                                            return InkWell(
                                              onTap: () =>
                                                  Navigator.of(tCtx).pop(t.id),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 9),
                                                decoration: BoxDecoration(
                                                  color: secili
                                                      ? temaAna.withValues(
                                                          alpha: 0.08)
                                                      : Colors.white,
                                                  border: const Border(
                                                    bottom: BorderSide(
                                                        color:
                                                            Color(0xFFF1F5F9)),
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      secili
                                                          ? Icons
                                                              .radio_button_checked_rounded
                                                          : Icons
                                                              .radio_button_off_rounded,
                                                      size: 18,
                                                      color: secili
                                                          ? temaAna
                                                          : const Color(
                                                              0xFF94A3B8),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        t.unvan,
                                                        style: TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight: secili
                                                              ? FontWeight.w800
                                                              : FontWeight.w600,
                                                          color: const Color(
                                                              0xFF0F2942),
                                                        ),
                                                      ),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 8,
                                                          vertical: 3),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFDCFCE7),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Text(
                                                        'GSB: ${tlFormat(t.gsbBrut)}',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Color(
                                                              0xFF166534),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 8,
                                                          vertical: 3),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFFEF3C7),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Text(
                                                        'Dışı: ${tlFormat(t.kurumDisiBrut)}',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Color(
                                                              0xFF92400E),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    );
                                  }).toList(),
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
              if (secilenId != null) {
                setDialogState(() {
                  seciliTarifeId = secilenId;
                });
              }
            }

            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: 880,
                  maxHeight: MediaQuery.of(context).size.height * 0.94,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.9)),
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
                          horizontal: 18, vertical: 11),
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
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28)),
                            ),
                            child: Icon(
                              sekmeIndex == 0
                                  ? Icons.sports_handball_rounded
                                  : (sekmeIndex == 1
                                      ? Icons.badge_rounded
                                      : Icons.assignment_ind_rounded),
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  baslikMetni,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15.5,
                                  ),
                                ),
                                Text(
                                  sekmeIndex == 0
                                      ? 'Hakem kimlik, görev, tarife, seans ve ilçe yol bilgilerini yönetin'
                                      : (sekmeIndex == 1
                                          ? 'Görevli personel kimlik, görev, tarife ve vergi dilimini yönetin'
                                          : 'Sözleşmeli personel kimlik, unvan, görev ve tarife bilgilerini yönetin'),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white, size: 20),
                            tooltip: 'Kapat',
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                    color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  bolumBasligi(Icons.person_pin_rounded,
                                      'Kimlik ve İletişim Bilgileri'),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: TextField(
                                          controller: adController,
                                          focusNode: adFocus,
                                          autofocus: true,
                                          style: const TextStyle(fontSize: 13),
                                          textInputAction: TextInputAction.next,
                                          onSubmitted: (_) =>
                                              tcFocus.requestFocus(),
                                          decoration: modernInput(
                                            label: 'İsim Soyisim *',
                                            prefixIcon: const Icon(
                                                Icons.person_outline,
                                                size: 18),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        flex: 3,
                                        child: TextField(
                                          controller: tcController,
                                          focusNode: tcFocus,
                                          style: const TextStyle(fontSize: 13),
                                          keyboardType: TextInputType.number,
                                          maxLength: 11,
                                          textInputAction: TextInputAction.next,
                                          onChanged: (v) {
                                            if (tcHata != null) {
                                              setDialogState(() =>
                                                  tcHata = _tcDogrula(v));
                                            }
                                          },
                                          onSubmitted: (_) =>
                                              telFocus.requestFocus(),
                                          decoration: modernInput(
                                            label: 'T.C. Kimlik No',
                                            counterText: '',
                                            errorText: tcHata,
                                            prefixIcon: const Icon(
                                                Icons.credit_card,
                                                size: 18),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        flex: 3,
                                        child: TextField(
                                          controller: telController,
                                          focusNode: telFocus,
                                          style: const TextStyle(fontSize: 13),
                                          keyboardType: TextInputType.phone,
                                          textInputAction: TextInputAction.next,
                                          onChanged: (v) {
                                            if (telHata != null) {
                                              setDialogState(() => telHata =
                                                  _telefonDogrula(v));
                                            }
                                          },
                                          onSubmitted: (_) =>
                                              ibanFocus.requestFocus(),
                                          decoration: modernInput(
                                            label: 'Telefon',
                                            hint: '05XX XXX XX XX',
                                            errorText: telHata,
                                            prefixIcon: const Icon(
                                                Icons.phone_outlined,
                                                size: 18),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 9),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: TextField(
                                          controller: ibanController,
                                          focusNode: ibanFocus,
                                          style: const TextStyle(fontSize: 13),
                                          textInputAction: TextInputAction.done,
                                          onChanged: (v) {
                                            if (ibanHata != null) {
                                              setDialogState(() =>
                                                  ibanHata = _ibanDogrula(v));
                                            }
                                          },
                                          onSubmitted: (_) =>
                                              formuKaydet(setDialogState),
                                          decoration: modernInput(
                                            label: 'IBAN (İsteğe Bağlı)',
                                            hint:
                                                'TR00 0000 0000 0000 0000 0000 00',
                                            errorText: ibanHata,
                                            prefixIcon: const Icon(
                                                Icons.account_balance_outlined,
                                                size: 18),
                                          ),
                                        ),
                                      ),
                                      if (sekmeIndex == 2) ...[
                                        const SizedBox(width: 10),
                                        Expanded(
                                          flex: 4,
                                          child: TextField(
                                            controller: unvanController,
                                            style:
                                                const TextStyle(fontSize: 13),
                                            inputFormatters: const [
                                              TurkceBasHarflerBuyukFormatter()
                                            ],
                                            decoration: modernInput(
                                              label:
                                                  'UNVAN (ÖRN: BÜRO / DESTEK PERSONELİ)',
                                              prefixIcon: const Icon(
                                                  Icons.work_outline,
                                                  size: 18),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 9),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                    color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  bolumBasligi(Icons.verified_user_rounded,
                                      'Kurum Statüsü, Görev ve Ücret Tarifesi'),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: ChoiceChip(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                label: const Center(
                                                  child: Text(
                                                    'GSB Personeli',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                selected: seciliStatusu ==
                                                    PersonelStatusu
                                                        .gsbPersoneli,
                                                selectedColor:
                                                    const Color(0xFFDCFCE7),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            9)),
                                                onSelected: (_) {
                                                  setDialogState(() =>
                                                      seciliStatusu =
                                                          PersonelStatusu
                                                              .gsbPersoneli);
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: ChoiceChip(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                label: const Center(
                                                  child: Text(
                                                    'Kurum Dışı',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                selected: seciliStatusu ==
                                                    PersonelStatusu.kurumDisi,
                                                selectedColor:
                                                    const Color(0xFFFEF3C7),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            9)),
                                                onSelected: (_) {
                                                  setDialogState(() =>
                                                      seciliStatusu =
                                                          PersonelStatusu
                                                              .kurumDisi);
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        flex: 5,
                                        child: Builder(
                                          builder: (context) {
                                            final List<GorevSecenegi>
                                                gorevListesi = sekmeIndex == 0
                                                    ? tumHakemGorevleri
                                                    : (sekmeIndex == 1
                                                        ? tumPersonelGorevleri
                                                        : tumSozlesmeliGorevleri);
                                            final String? aktifGorev =
                                                (seciliGorevAdi != null &&
                                                        gorevListesi.any((g) =>
                                                            g.gorevAdi ==
                                                            seciliGorevAdi))
                                                    ? seciliGorevAdi
                                                    : null;

                                            return DropdownButtonFormField<
                                                String>(
                                              value: aktifGorev,
                                              isExpanded: true,
                                              dropdownColor: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              menuMaxHeight: 400,
                                              decoration: modernInput(
                                                label: 'Görevi',
                                                hint:
                                                    'Görev seçin (ücret tarifesinden bağımsız)',
                                              ),
                                              items: gorevListesi.map((g) {
                                                return DropdownMenuItem<String>(
                                                  value: g.gorevAdi,
                                                  child: Text(
                                                    g.gorevAdi,
                                                    softWrap: true,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 12.5),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: (secilenGorev) {
                                                if (secilenGorev != null) {
                                                  setDialogState(() {
                                                    seciliGorevAdi =
                                                        secilenGorev;
                                                  });
                                                }
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 9),
                                  InkWell(
                                    onTap: modernTarifeSeciciAc,
                                    borderRadius: BorderRadius.circular(11),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 9),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            temaAna.withValues(alpha: 0.06),
                                            const Color(0xFFF8FAFC),
                                          ],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(11),
                                        border: Border.all(
                                          color: temaAna.withValues(alpha: 0.55),
                                          width: 1.4,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              color: temaAna,
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                            child: const Icon(
                                              Icons.receipt_long_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                          const SizedBox(width: 11),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'GÖREV ÜCRET TARİFESİ • ${aktifTarifeObj.grupBasligi}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: temaAna,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  aktifTarifeObj.unvan,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF0F2942),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF0F2942),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${tlFormat(aktifBirimBrut)} / Seans',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFFCBD5E1)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'Değiştir',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: temaAna,
                                                  ),
                                                ),
                                                const SizedBox(width: 2),
                                                Icon(
                                                    Icons
                                                        .keyboard_arrow_down_rounded,
                                                    size: 16,
                                                    color: temaAna),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final List<GorevSecenegi> gorevListesi =
                                          sekmeIndex == 0
                                              ? tumHakemGorevleri
                                              : (sekmeIndex == 1
                                                  ? tumPersonelGorevleri
                                                  : tumSozlesmeliGorevleri);
                                      final bool uyusmaz = _gorevTarifeUyusmazMi(
                                        seciliGorevAdi: seciliGorevAdi,
                                        tarife: aktifTarifeObj,
                                        gorevSecenekleri: gorevListesi,
                                        hakemMi: sekmeIndex == 0,
                                      );
                                      if (!uyusmaz) {
                                        return const SizedBox.shrink();
                                      }
                                      return Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(top: 7),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade50,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: Colors.orange.shade700,
                                              width: 1.1),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.warning_amber_rounded,
                                                color: Colors.orange.shade800,
                                                size: 18),
                                            const SizedBox(width: 7),
                                            Expanded(
                                              child: Text(
                                                'Uyarı: Seçilen Görevi ("$seciliGorevAdi") ile Görev Ücret Tarifesi ("${aktifTarifeObj.unvan}") farklı!',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.orange.shade900,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 9),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                    color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  bolumBasligi(Icons.tune_rounded,
                                      'Seans ve Vergi / Yol Ayarları'),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: InputDecorator(
                                          decoration: modernInput(
                                            label: 'Toplam Seans Sayısı',
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  if (seans > 1) {
                                                    setDialogState(
                                                        () => seans--);
                                                  }
                                                },
                                                child: const Padding(
                                                  padding: EdgeInsets.all(2),
                                                  child: Icon(
                                                      Icons
                                                          .remove_circle_outline,
                                                      size: 20),
                                                ),
                                              ),
                                              Text(
                                                '$seans',
                                                style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w800),
                                              ),
                                              InkWell(
                                                onTap: () => setDialogState(
                                                    () => seans++),
                                                child: const Padding(
                                                  padding: EdgeInsets.all(2),
                                                  child: Icon(
                                                      Icons.add_circle_outline,
                                                      size: 20),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (vergiDilimliMi) ...[
                                        const SizedBox(width: 14),
                                        Expanded(
                                          flex: 6,
                                          child: Wrap(
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            spacing: 8,
                                            runSpacing: 6,
                                            children: [
                                              const Text(
                                                'Gelir Vergisi Dilimi:',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                  color: Color(0xFF0F2942),
                                                ),
                                              ),
                                              ...personelGelirVergisiDilimleri
                                                  .map((dilim) {
                                                final bool secili =
                                                    seciliGelirDilimi == dilim;
                                                return ChoiceChip(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  label: Text(
                                                    '%${dilim.toStringAsFixed(0)}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: secili
                                                          ? Colors.white
                                                          : const Color(
                                                              0xFF0F2942),
                                                    ),
                                                  ),
                                                  selected: secili,
                                                  selectedColor:
                                                      const Color(0xFFC8102E),
                                                  onSelected: (_) {
                                                    setDialogState(() =>
                                                        seciliGelirDilimi =
                                                            dilim);
                                                  },
                                                );
                                              }),
                                            ],
                                          ),
                                        ),
                                      ],
                                      if (sekmeIndex == 0) ...[
                                        const SizedBox(width: 12),
                                        Expanded(
                                          flex: 6,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: ilcedenGeliyor
                                                  ? const Color(0xFFEFF6FF)
                                                  : const Color(0xFFF8FAFC),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: ilcedenGeliyor
                                                    ? const Color(0xFF2563EB)
                                                    : const Color(0xFFCBD5E1),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .directions_bus_filled_rounded,
                                                  color: Color(0xFF1D4ED8),
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 8),
                                                const Expanded(
                                                  child: Text(
                                                    'İlçeden Gelen Yol + %50 Ücreti (Gidiş-Geliş)',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                      color: Color(0xFF0F2942),
                                                    ),
                                                  ),
                                                ),
                                                Switch(
                                                  materialTapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  value: ilcedenGeliyor,
                                                  activeColor:
                                                      const Color(0xFF1D4ED8),
                                                  onChanged: (val) {
                                                    setDialogState(() {
                                                      ilcedenGeliyor = val;
                                                    });
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (sekmeIndex == 1) ...[
                                    const SizedBox(height: 9),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: ilcedenGeliyor
                                            ? const Color(0xFFEFF6FF)
                                            : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: ilcedenGeliyor
                                              ? const Color(0xFF2563EB)
                                              : const Color(0xFFCBD5E1),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.directions_bus_filled_rounded,
                                            color: Color(0xFF1D4ED8),
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          const Expanded(
                                            child: Text(
                                              'İlçeden Gelen Personel Yol + %50 Ücreti (Gidiş-Geliş)',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: Color(0xFF0F2942),
                                              ),
                                            ),
                                          ),
                                          Switch(
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            value: ilcedenGeliyor,
                                            activeColor:
                                                const Color(0xFF1D4ED8),
                                            onChanged: (val) {
                                              setDialogState(() {
                                                ilcedenGeliyor = val;
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if ((sekmeIndex == 0 || sekmeIndex == 1) && ilcedenGeliyor) ...[
                                    const SizedBox(height: 9),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: const Color(0xFF93C5FD)),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                flex: 3,
                                                child: DropdownButtonFormField<
                                                    String>(
                                                  value: seciliIlce,
                                                  isExpanded: true,
                                                  dropdownColor: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  decoration: modernInput(
                                                    label: 'Geldiği İlçe',
                                                    fillColor: Colors.white,
                                                  ),
                                                  items: BelgeCiktiServisi
                                                      .bursaIlceleri
                                                      .map((ilce) =>
                                                          DropdownMenuItem(
                                                            value: ilce,
                                                            child: Text(
                                                              ilce,
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          12.5),
                                                            ),
                                                          ))
                                                      .toList(),
                                                  onChanged: (val) {
                                                    if (val != null) {
                                                      setDialogState(() =>
                                                          seciliIlce = val);
                                                    }
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                flex: 3,
                                                child: TextField(
                                                  controller:
                                                      tekYonRayicController,
                                                  style: const TextStyle(
                                                      fontSize: 13),
                                                  keyboardType: const TextInputType
                                                      .numberWithOptions(
                                                      decimal: true),
                                                  onChanged: (_) =>
                                                      setDialogState(() {}),
                                                  decoration: modernInput(
                                                    label:
                                                        'Belediye Rayiç Tek Yön (₺)',
                                                    hint: 'Örn: 275',
                                                    fillColor: Colors.white,
                                                    prefixIcon: const Icon(
                                                        Icons.payments_outlined,
                                                        size: 17),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                flex: 2,
                                                child: InputDecorator(
                                                  decoration: modernInput(
                                                    label: 'Geldiği Gün',
                                                    fillColor: Colors.white,
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          if (yolGunSayisi >
                                                              1) {
                                                            setDialogState(() =>
                                                                yolGunSayisi--);
                                                          }
                                                        },
                                                        child: const Icon(
                                                            Icons.remove,
                                                            size: 16),
                                                      ),
                                                      Text(
                                                        '$yolGunSayisi',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 13.5,
                                                        ),
                                                      ),
                                                      InkWell(
                                                        onTap: () =>
                                                            setDialogState(() =>
                                                                yolGunSayisi++),
                                                        child: const Icon(
                                                            Icons.add,
                                                            size: 16),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 7),
                                          Builder(
                                            builder: (context) {
                                              final double tekYon =
                                                  BelgeCiktiServisi.paraCozTr(
                                                      tekYonRayicController
                                                          .text);
                                              final double gunluk =
                                                  yuvarlaKurus(tekYon * 2.0);
                                              final double toplamYol =
                                                  yuvarlaKurus(
                                                      gunluk * yolGunSayisi);
                                              final double yuzde50Tutar =
                                                  yuvarlaKurus(
                                                      (aktifBirimBrut * 0.5) *
                                                          yolGunSayisi);
                                              return Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFDBEAFE),
                                                  borderRadius:
                                                      BorderRadius.circular(7),
                                                ),
                                                child: Text(
                                                  tekYon > 0
                                                      ? '$seciliIlce: ${tlFormat(tekYon)}×2 = ${tlFormat(gunluk)}/Gün ($yolGunSayisi Gün Yol: ${tlFormat(toplamYol)})  •  %50 İlave ($yolGunSayisi Gün): ${tlFormat(yuzde50Tutar)}'
                                                      : 'Belediye rayiç tek yön tutarını girin (örn. 275 → günlük 550 ₺ yol + günde 1 kez %50 seans ilavesi eklenir).',
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF1E3A8A),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border:
                            Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF475569),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                            ),
                            child: const Text(
                              'Vazgeç',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC8102E),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: Text(
                              duzenlenecek != null
                                  ? 'Güncelle'
                                  : 'Bordroya Ekle',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            onPressed: () => formuKaydet(setDialogState),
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

  @override
  Widget build(BuildContext context) {
    final int aktifSekme = _tabController.index;
    final int tumGorevliSayisi =
        _aktifHakemler.length + _aktifPersoneller.length;
    final String ekleButonEtiketi = aktifSekme == 0
        ? 'Hakem Ekle'
        : (aktifSekme == 1
            ? 'Personel Ekle'
            : 'Görevli Sözleşmeli Personel Ekle');

    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: const Color(0xFFC8102E),
            unselectedLabelColor: const Color(0xFF0F2942),
            indicatorColor: const Color(0xFFC8102E),
            indicatorWeight: 3,
            labelPadding: const EdgeInsets.symmetric(horizontal: 10),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            tabs: [
              Tab(
                icon: _HareketliModernLogo(
                  ikon: Icons.sports_handball_rounded,
                  renkler: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  boyut: 21,
                  aktifMi: aktifSekme == 0,
                ),
                text: 'Hakem Bordrosu (${_aktifHakemler.length})',
              ),
              Tab(
                icon: _HareketliModernLogo(
                  ikon: Icons.badge_rounded,
                  renkler: const [Color(0xFF059669), Color(0xFF0284C7)],
                  boyut: 21,
                  aktifMi: aktifSekme == 1,
                ),
                text:
                    'Müsabakada Görevli Personel Bordrosu (${_aktifPersoneller.length})',
              ),
              Tab(
                icon: _HareketliModernLogo(
                  ikon: Icons.assignment_ind_rounded,
                  renkler: const [Color(0xFFD97706), Color(0xFFDC2626)],
                  boyut: 21,
                  aktifMi: aktifSekme == 2,
                ),
                text:
                    'Görevli Sözleşmeli Personel Bordrosu (${_aktifSozlesmeliler.length})',
              ),
              Tab(
                icon: _HareketliModernLogo(
                  ikon: Icons.groups_rounded,
                  renkler: const [Color(0xFFDB2777), Color(0xFF7C3AED)],
                  boyut: 21,
                  aktifMi: aktifSekme == 3,
                ),
                text: 'Tüm Görevliler ($tumGorevliSayisi)',
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        _gunSecimCubugu(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _hakemBordrosuSekmesi(),
              _personelBordrosuSekmesi(
                sekmeIndex: 1,
                baslik: 'Müsabakada Görevli Personel Bordrosu',
                kisiEtiketi: 'TOPLAM PERSONEL',
                bosBaslik: 'Henüz personel bordrosuna kayıt eklenmedi.',
                bosAciklama:
                    'Sağ alttaki "Personel Ekle" butonuna tıklayarak kayıt ekleyebilirsiniz.',
                tarifeler: widget.personelTarifeleri,
                kayitlar: _aktifPersoneller,
                onSil: widget.onPersonelSil,
                onSirala: widget.onPersonelSirala,
                onTemizle: widget.onPersonelTemizle,
              ),
              _sozlesmeliBordrosuSekmesi(),
              _tumGorevlilerSekmesi(),
            ],
          ),
        ),

      ],
    );
  }

  Widget _ekleButonuCubugu({
    required int sekmeIndex,
    required String etiket,
    required IconData ikon,
  }) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF4F6F9),
      padding: const EdgeInsets.fromLTRB(16, 8, 22, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'bordro_ekle_btn_$sekmeIndex',
            backgroundColor: const Color(0xFFC8102E),
            foregroundColor: Colors.white,
            elevation: 3,
            onPressed: () => _kayitDialogAc(sekmeIndex: sekmeIndex),
            icon: Icon(ikon),
            label: Text(
              etiket,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tumGorevlilerSekmesi() {
    final List<_TumGorevliSatir> satirlar = [];
    double genelBrut = 0;
    double genelGelirVergisi = 0;
    double genelDamga = 0;
    double genelNet = 0;

    // 1. Hakem Bordrosu kayitlari (Sozlesmeli personel haric)
    if (widget.hakemTarifeleri.isNotEmpty) {
      for (final kayit in _aktifHakemler) {
        final tarife = widget.hakemTarifeleri.firstWhere(
          (t) => t.id == kayit.tarifeId,
          orElse: () => widget.hakemTarifeleri.first,
        );
        final hesap = _hakemYolIleHesapla(
          kayit: kayit,
          tarife: tarife,
        );
        final String gorevAdi = kayit.gorevEtiketi(tarife);
        satirlar.add(
          _TumGorevliSatir(
            adSoyad: kayit.adSoyad,
            gorev: gorevAdi,
            kategoriEtiketi: 'Hakem',
            hakemMi: true,
            brut: hesap.toplamBrut,
            gelirVergisi: 0.0,
            damgaVergisi: hesap.damgaVergisi,
            netEleGecen: hesap.netEleGecen,
          ),
        );
        genelBrut = yuvarlaKurus(genelBrut + hesap.toplamBrut);
        genelDamga = yuvarlaKurus(genelDamga + hesap.damgaVergisi);
        genelNet = yuvarlaKurus(genelNet + hesap.netEleGecen);
      }
    }

    // 2. Musabakada Gorevli Personel Bordrosu kayitlari (Sozlesmeli personel haric)
    if (widget.personelTarifeleri.isNotEmpty) {
      for (final kayit in _aktifPersoneller) {
        final tarife = widget.personelTarifeleri.firstWhere(
          (t) => t.id == kayit.tarifeId,
          orElse: () => widget.personelTarifeleri.first,
        );
        final hesap = _personelYolIleHesapla(
          kayit: kayit,
          tarife: tarife,
        );
        final String gorevAdi = kayit.gorevEtiketi(tarife);
        satirlar.add(
          _TumGorevliSatir(
            adSoyad: kayit.adSoyad,
            gorev: gorevAdi,
            kategoriEtiketi: 'Personel',
            hakemMi: false,
            brut: hesap.toplamBrut,
            gelirVergisi: hesap.gelirVergisi,
            damgaVergisi: hesap.damgaVergisi,
            netEleGecen: hesap.netEleGecen,
          ),
        );
        genelBrut = yuvarlaKurus(genelBrut + hesap.toplamBrut);
        genelGelirVergisi =
            yuvarlaKurus(genelGelirVergisi + hesap.gelirVergisi);
        genelDamga = yuvarlaKurus(genelDamga + hesap.damgaVergisi);
        genelNet = yuvarlaKurus(genelNet + hesap.netEleGecen);
      }
    }

    return Column(
      children: [
        _ustBilgiCubugu(
          baslik: 'Tüm Görevliler İcmali (Hakem + Görevli Personel)',
          donem: widget.donemBasligi,
          damga: widget.damgaOraniBinde,
          listeDoluMu: false,
          onTemizle: () {},
        ),
        Expanded(
          child: satirlar.isEmpty
              ? _bosListeUyarisi(
                  'Henüz hakem veya görevli personel kaydı eklenmedi.',
                  'Hakem Bordrosu veya Müsabakada Görevli Personel Bordrosu sekmelerinden eklediğiniz kişiler burada otomatik olarak listelenir. Görevli sözleşmeli personel bu listeye dahil edilmez.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 34, 12, 12),
                  child: Card(
                    elevation: 1,
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 1200,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabloBaslikSatiri(
                              kolonlar: const [
                                _KolonTanimi('#', width: 44),
                                _KolonTanimi('İsim Soyisim', width: 210),
                                _KolonTanimi('Müsabakadaki Görevi', width: 350),
                                _KolonTanimi('Aldıkları Brüt',
                                    width: 140, alignRight: true),
                                _KolonTanimi('Gelir Vergisi',
                                    width: 135, alignRight: true),
                                _KolonTanimi('Damga Vergisi',
                                    width: 135, alignRight: true),
                                _KolonTanimi('Ele Geçen',
                                    width: 150, alignRight: true),
                              ],
                            ),
                            ...List.generate(satirlar.length, (index) {
                              final satir = satirlar[index];
                              return Container(
                                decoration: BoxDecoration(
                                  color: index.isEven
                                      ? Colors.white
                                      : Colors.grey.shade50,
                                  border: Border(
                                    bottom:
                                        BorderSide(color: Colors.grey.shade200),
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 9),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 44,
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 210,
                                      child: Text(
                                        satir.adSoyad,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 350,
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 2),
                                            margin:
                                                const EdgeInsets.only(right: 8),
                                            decoration: BoxDecoration(
                                              color: satir.hakemMi
                                                  ? const Color(0xFFFFEBEE)
                                                  : const Color(0xFFE3F2FD),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              satir.kategoriEtiketi,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: satir.hakemMi
                                                    ? const Color(0xFFC8102E)
                                                    : const Color(0xFF0F2942),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              satir.gorev,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 12.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 140,
                                      child: Text(
                                        tlFormat(satir.brut),
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 135,
                                      child: Text(
                                        satir.gelirVergisi > 0
                                            ? '- ${tlFormat(satir.gelirVergisi)}'
                                            : '0,00 ₺',
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: satir.gelirVergisi > 0
                                              ? Colors.orange.shade800
                                              : Colors.grey.shade500,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 135,
                                      child: Text(
                                        '- ${tlFormat(satir.damgaVergisi)}',
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 150,
                                      child: Text(
                                        tlFormat(satir.netEleGecen),
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green.shade800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            // Tablo sonundaki GENEL TOPLAM satiri
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8EEF5),
                                border: Border(
                                  top: BorderSide(
                                      color: const Color(0xFF0F2942)
                                          .withValues(alpha: 0.45),
                                      width: 1.5),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 11),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 44 + 210 + 350,
                                    child: Text(
                                      'GENEL TOPLAM (${satirlar.length} Görevli — ${_aktifHakemler.length} Hakem, ${_aktifPersoneller.length} Personel)',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Color(0xFF0F2942),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 140,
                                    child: Text(
                                      tlFormat(genelBrut),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Color(0xFF0F2942),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 135,
                                    child: Text(
                                      genelGelirVergisi > 0
                                          ? '- ${tlFormat(genelGelirVergisi)}'
                                          : '0,00 ₺',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Colors.orange.shade900,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 135,
                                    child: Text(
                                      '- ${tlFormat(genelDamga)}',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Colors.red.shade800,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: Text(
                                      tlFormat(genelNet),
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13.5,
                                        color: Colors.green.shade900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: const Color(0xFF0F2942),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            runSpacing: 12,
            children: [
              _OzetKutu(
                baslik: 'TOPLAM GÖREVLİ',
                deger: '${satirlar.length} Kişi',
                renk: Colors.white,
              ),
              _OzetKutu(
                baslik: 'TOPLAM BRÜT',
                deger: tlFormat(genelBrut),
                renk: Colors.amber.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM GELİR VERGİSİ',
                deger: tlFormat(genelGelirVergisi),
                renk: Colors.orange.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM DAMGA VERGİSİ',
                deger: tlFormat(genelDamga),
                renk: Colors.red.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM ELE GEÇEN',
                deger: tlFormat(genelNet),
                renk: Colors.greenAccent.shade200,
                buyuk: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hakemBordrosuSekmesi() {
    double genelBrut = 0;
    double genelDamga = 0;
    double genelNet = 0;

    final List<SatirHesaplama> hesaplar = [];
    if (widget.hakemTarifeleri.isNotEmpty) {
      for (final kayit in _aktifHakemler) {
        final tarife = widget.hakemTarifeleri.firstWhere(
          (t) => t.id == kayit.tarifeId,
          orElse: () => widget.hakemTarifeleri.first,
        );
        final hesap = _hakemYolIleHesapla(
          kayit: kayit,
          tarife: tarife,
        );
        hesaplar.add(hesap);
        genelBrut = yuvarlaKurus(genelBrut + hesap.toplamBrut);
        genelDamga = yuvarlaKurus(genelDamga + hesap.damgaVergisi);
        genelNet = yuvarlaKurus(genelNet + hesap.netEleGecen);
      }
    }

    return Column(
      children: [
        _ustBilgiCubugu(
          baslik: 'Hakem Bordrosu',
          donem: widget.donemBasligi,
          damga: widget.damgaOraniBinde,
          listeDoluMu: _aktifHakemler.isNotEmpty,
          onTemizle: () {
            BelgeCiktiServisi.tumHakemYolBilgileriniTemizle();
            widget.onHakemTemizle();
          },
        ),
        Expanded(
          child: _aktifHakemler.isEmpty
              ? _bosListeUyarisi(
                  'Henüz hakem bordrosuna kayıt eklenmedi.',
                  'Sağ alttaki "Hakem Ekle" butonuna tıklayarak T.C., telefon, IBAN ve görev bilgilerini ekleyebilirsiniz.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    elevation: 1,
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 1222,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabloBaslikSatiri(
                              kolonlar: const [
                                _KolonTanimi('', width: 20),
                                _KolonTanimi('#', width: 22),
                                _KolonTanimi('Adı Soyadı', width: 96),
                                _KolonTanimi('T.C. Kimlik', width: 82),
                                _KolonTanimi('Telefon', width: 82),
                                _KolonTanimi('IBAN', width: 90),
                                _KolonTanimi('Statü', width: 92),
                                _KolonTanimi('Görevi', width: 92),
                                _KolonTanimi('Görev Ücret Tarifesi', width: 114),
                                _KolonTanimi('Seans', width: 62),
                                _KolonTanimi('Birim Brüt',
                                    width: 72, alignRight: true),
                                _KolonTanimi('Yol / %50',
                                    width: 96, alignRight: true),
                                _KolonTanimi('Toplam Brüt',
                                    width: 76, alignRight: true),
                                _KolonTanimi('Damga V.',
                                    width: 66, alignRight: true),
                                _KolonTanimi('Net Ele Geçen',
                                    width: 78, alignRight: true),
                                _KolonTanimi('İşlem', width: 58),
                              ],
                            ),
                            ...List.generate(_aktifHakemler.length,
                                (index) {
                              final kayit = _aktifHakemler[index];
                              final hesap = index < hesaplar.length
                                  ? hesaplar[index]
                                  : const SatirHesaplama(
                                      gosterge: 0,
                                      birimBrut: 0,
                                      toplamBrut: 0,
                                      damgaVergisi: 0,
                                      netEleGecen: 0,
                                    );

                              return DragTarget<int>(
                                key: ValueKey('hakem_target_${kayit.id}'),
                                onWillAcceptWithDetails: (details) =>
                                    details.data != index,
                                onAcceptWithDetails: (details) {
                                  final int from = details.data;
                                  final int to =
                                      index > from ? index + 1 : index;
                                  widget.onHakemSirala(from, to);
                                },
                                builder: (context, candidateData, _) {
                                  final bool hedefAktif =
                                      candidateData.isNotEmpty;
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: hedefAktif
                                          ? const Color(0xFFFFEBEE)
                                          : (index.isEven
                                              ? Colors.white
                                              : Colors.grey.shade50),
                                      border: Border(
                                        top: hedefAktif
                                            ? const BorderSide(
                                                color: Color(0xFFC8102E),
                                                width: 2)
                                            : BorderSide.none,
                                        bottom: BorderSide(
                                            color: Colors.grey.shade200),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 7),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          child: Draggable<int>(
                                            data: index,
                                            feedback: Material(
                                              elevation: 6,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8),
                                                color: const Color(0xFF0F2942),
                                                child: Text(
                                                  '${index + 1}. ${kayit.adSoyad}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            childWhenDragging: Icon(
                                              Icons.drag_indicator,
                                              color: Colors.grey.shade400,
                                              size: 18,
                                            ),
                                            child: Icon(
                                              Icons.drag_indicator,
                                              color: Colors.grey.shade700,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 22,
                                          child: Text('${index + 1}',
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                        ),
                                        SizedBox(
                                          width: 96,
                                          child: Text(
                                            kayit.adSoyad,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 82,
                                          child: Text(
                                            kayit.tcKimlikNo.isEmpty
                                                ? '-'
                                                : kayit.tcKimlikNo,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 82,
                                          child: Text(
                                            kayit.telefon.isEmpty
                                                ? '-'
                                                : kayit.telefon,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 90,
                                          child: Text(
                                            kayit.iban.isEmpty
                                                ? '-'
                                                : kayit.iban,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                const TextStyle(fontSize: 11),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 92,
                                          child: _statuAcilirMenusu(
                                            deger: kayit.statusu,
                                            onDegisti: (yeniStatu) {
                                              kayit.statusu = yeniStatu;
                                              widget.onGuncelle();
                                            },
                                          ),
                                        ),
                                        SizedBox(
                                          width: 92,
                                          child: _gorevSecici(
                                            kayit: kayit,
                                            tarifeler: _siraliHakemTarifeleri(),
                                            gorevSecenekleri: tumHakemGorevleri,
                                            hakemMi: true,
                                            onDegisti: widget.onGuncelle,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 114,
                                          child: _genisTarifeSecici(
                                            tarifeler: _siraliHakemTarifeleri(),
                                            kayit: kayit,
                                            gorevSecenekleri: tumHakemGorevleri,
                                            hakemMi: true,
                                            tamEtiketGoster: true,
                                            onDegisti: widget.onGuncelle,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 62,
                                          child: _satirSeansKontrolu(
                                            seans: kayit.seansSayisi,
                                            onAzalt: () {
                                              if (kayit.seansSayisi > 1) {
                                                kayit.seansSayisi--;
                                                widget.onGuncelle();
                                              }
                                            },
                                            onArtir: () {
                                              kayit.seansSayisi++;
                                              widget.onGuncelle();
                                            },
                                          ),
                                        ),
                                        SizedBox(
                                          width: 72,
                                          child: Text(
                                            tlFormat(hesap.birimBrut),
                                            textAlign: TextAlign.right,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        Builder(
                                          builder: (context) {
                                            final HakemYolBilgisi? yol =
                                                BelgeCiktiServisi
                                                    .hakemYolBilgisiGetir(
                                              kayitId: kayit.id,
                                              adSoyad: kayit.adSoyad,
                                            );
                                            return SizedBox(
                                              width: 96,
                                              child: InkWell(
                                                onTap: () => _kayitDialogAc(
                                                  sekmeIndex: 0,
                                                  duzenlenecek: kayit,
                                                ),
                                                child: Text(
                                                  yol != null
                                                      ? '${yol.ilce}: ${tlFormat(yol.toplamYolUcreti)}\n%50: ${tlFormat(yol.yuzdeElliTutari(hesap.birimBrut))}'
                                                      : '-',
                                                  textAlign: TextAlign.right,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: yol != null
                                                        ? FontWeight.w700
                                                        : FontWeight.normal,
                                                    color: yol != null
                                                        ? const Color(
                                                            0xFF1D4ED8)
                                                        : Colors.grey.shade600,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        SizedBox(
                                          width: 76,
                                          child: Text(
                                            tlFormat(hesap.toplamBrut),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 66,
                                          child: Text(
                                            '- ${tlFormat(hesap.damgaVergisi)}',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                                color: Colors.red.shade700,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 78,
                                          child: Text(
                                            tlFormat(hesap.netEleGecen),
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green.shade800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 58,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 28,
                                                        minHeight: 28),
                                                icon: const Icon(
                                                    Icons.edit_outlined,
                                                    color: Color(0xFF0F2942),
                                                    size: 18),
                                                onPressed: () => _kayitDialogAc(
                                                  sekmeIndex: 0,
                                                  duzenlenecek: kayit,
                                                ),
                                              ),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 28,
                                                        minHeight: 28),
                                                icon: Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.red.shade600,
                                                    size: 18),
                                                onPressed: () =>
                                                    widget.onHakemSil(kayit.id),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        _ekleButonuCubugu(
          sekmeIndex: 0,
          etiket: 'Hakem Ekle',
          ikon: Icons.add_circle_outline,
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: const Color(0xFF0F2942),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            runSpacing: 12,
            children: [
              _OzetKutu(
                baslik: 'TOPLAM HAKEM',
                deger: '${_aktifHakemler.length} Kişi',
                renk: Colors.white,
              ),
              _OzetKutu(
                baslik: 'TOPLAM BRÜT TUTAR',
                deger: tlFormat(genelBrut),
                renk: Colors.amber.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM DAMGA VERGİSİ',
                deger: tlFormat(genelDamga),
                renk: Colors.red.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM NET ELE GEÇEN',
                deger: tlFormat(genelNet),
                renk: Colors.greenAccent.shade200,
                buyuk: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _personelBordrosuSekmesi({
    required int sekmeIndex,
    required String baslik,
    required String kisiEtiketi,
    required String bosBaslik,
    required String bosAciklama,
    required List<TarifeKalemi> tarifeler,
    required List<BordroKaydi> kayitlar,
    required void Function(String kayitId) onSil,
    required void Function(int oldIndex, int newIndex) onSirala,
    required VoidCallback onTemizle,
  }) {
    double genelBrut = 0;
    double genelGelirVergisi = 0;
    double genelDamga = 0;
    double genelNet = 0;

    final List<SatirHesaplama> hesaplar = [];
    if (tarifeler.isNotEmpty) {
      for (final kayit in kayitlar) {
        final tarife = tarifeler.firstWhere(
          (t) => t.id == kayit.tarifeId,
          orElse: () => tarifeler.first,
        );
        final hesap = _personelYolIleHesapla(
          kayit: kayit,
          tarife: tarife,
        );
        hesaplar.add(hesap);
        genelBrut = yuvarlaKurus(genelBrut + hesap.toplamBrut);
        genelGelirVergisi =
            yuvarlaKurus(genelGelirVergisi + hesap.gelirVergisi);
        genelDamga = yuvarlaKurus(genelDamga + hesap.damgaVergisi);
        genelNet = yuvarlaKurus(genelNet + hesap.netEleGecen);
      }
    }

    return Column(
      children: [
        _ustBilgiCubugu(
          baslik: baslik,
          donem: widget.donemBasligi,
          damga: widget.damgaOraniBinde,
          listeDoluMu: kayitlar.isNotEmpty,
          onTemizle: onTemizle,
        ),
        Expanded(
          child: kayitlar.isEmpty
              ? _bosListeUyarisi(bosBaslik, bosAciklama)
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    elevation: 1,
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 1244,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabloBaslikSatiri(
                              kolonlar: const [
                                _KolonTanimi('', width: 20),
                                _KolonTanimi('#', width: 20),
                                _KolonTanimi('Adı Soyadı', width: 90),
                                _KolonTanimi('T.C. Kimlik', width: 76),
                                _KolonTanimi('Telefon', width: 76),
                                _KolonTanimi('IBAN', width: 76),
                                _KolonTanimi('Statü', width: 86),
                                _KolonTanimi('Görevi', width: 88),
                                _KolonTanimi('Görev Ücret Tarifesi', width: 100),
                                _KolonTanimi('Dilim', width: 46),
                                _KolonTanimi('Seans', width: 58),
                                _KolonTanimi('Birim Brüt',
                                    width: 68, alignRight: true),
                                _KolonTanimi('Yol / %50',
                                    width: 86, alignRight: true),
                                _KolonTanimi('Toplam Brüt',
                                    width: 72, alignRight: true),
                                _KolonTanimi('Gelir V.',
                                    width: 64, alignRight: true),
                                _KolonTanimi('Damga V.',
                                    width: 62, alignRight: true),
                                _KolonTanimi('Net Ele Geçen',
                                    width: 74, alignRight: true),
                                _KolonTanimi('İşlem', width: 56),
                              ],
                            ),
                            ...List.generate(kayitlar.length, (index) {
                              final kayit = kayitlar[index];
                              final hesap = index < hesaplar.length
                                  ? hesaplar[index]
                                  : const SatirHesaplama(
                                      gosterge: 0,
                                      birimBrut: 0,
                                      toplamBrut: 0,
                                      damgaVergisi: 0,
                                      netEleGecen: 0,
                                    );

                              return DragTarget<int>(
                                key: ValueKey(
                                    'p_${sekmeIndex}_target_${kayit.id}'),
                                onWillAcceptWithDetails: (details) =>
                                    details.data != index,
                                onAcceptWithDetails: (details) {
                                  final int from = details.data;
                                  final int to =
                                      index > from ? index + 1 : index;
                                  onSirala(from, to);
                                },
                                builder: (context, candidateData, _) {
                                  final bool hedefAktif =
                                      candidateData.isNotEmpty;
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: hedefAktif
                                          ? const Color(0xFFFFEBEE)
                                          : (index.isEven
                                              ? Colors.white
                                              : Colors.grey.shade50),
                                      border: Border(
                                        top: hedefAktif
                                            ? const BorderSide(
                                                color: Color(0xFFC8102E),
                                                width: 2)
                                            : BorderSide.none,
                                        bottom: BorderSide(
                                            color: Colors.grey.shade200),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 7),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          child: Draggable<int>(
                                            data: index,
                                            feedback: Material(
                                              elevation: 6,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8),
                                                color: const Color(0xFF0F2942),
                                                child: Text(
                                                  '${index + 1}. ${kayit.adSoyad}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            childWhenDragging: Icon(
                                              Icons.drag_indicator,
                                              color: Colors.grey.shade400,
                                              size: 18,
                                            ),
                                            child: Icon(
                                              Icons.drag_indicator,
                                              color: Colors.grey.shade700,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 20,
                                          child: Text('${index + 1}',
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                        ),
                                        SizedBox(
                                          width: 90,
                                          child: Text(
                                            kayit.adSoyad,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 76,
                                          child: Text(
                                            kayit.tcKimlikNo.isEmpty
                                                ? '-'
                                                : kayit.tcKimlikNo,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 76,
                                          child: Text(
                                            kayit.telefon.isEmpty
                                                ? '-'
                                                : kayit.telefon,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 76,
                                          child: Text(
                                            kayit.iban.isEmpty
                                                ? '-'
                                                : kayit.iban,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                const TextStyle(fontSize: 11),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 86,
                                          child: _statuAcilirMenusu(
                                            deger: kayit.statusu,
                                            onDegisti: (yeniStatu) {
                                              kayit.statusu = yeniStatu;
                                              widget.onGuncelle();
                                            },
                                          ),
                                        ),
                                        SizedBox(
                                          width: 88,
                                          child: _gorevSecici(
                                            kayit: kayit,
                                            tarifeler: tarifeler,
                                            gorevSecenekleri: sekmeIndex == 1
                                                ? tumPersonelGorevleri
                                                : tumSozlesmeliGorevleri,
                                            hakemMi: false,
                                            onDegisti: widget.onGuncelle,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 100,
                                          child: _genisTarifeSecici(
                                            tarifeler: tarifeler,
                                            kayit: kayit,
                                            gorevSecenekleri: sekmeIndex == 1
                                                ? tumPersonelGorevleri
                                                : tumSozlesmeliGorevleri,
                                            hakemMi: false,
                                            tamEtiketGoster: false,
                                            onDegisti: widget.onGuncelle,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 46,
                                          child: DropdownButton<double>(
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
                                            value: personelGelirVergisiDilimleri
                                                    .contains(
                                                        kayit.gelirVergisiDilimi)
                                                ? kayit.gelirVergisiDilimi
                                                : 15.0,
                                            underline: const SizedBox(),
                                            isDense: true,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                            items: personelGelirVergisiDilimleri
                                                .map((d) {
                                              return DropdownMenuItem(
                                                value: d,
                                                child: Text(
                                                  '%${d.toStringAsFixed(0)}',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              );
                                            }).toList(),
                                            onChanged: (yeniDilim) {
                                              if (yeniDilim != null) {
                                                kayit.gelirVergisiDilimi =
                                                    yeniDilim;
                                                widget.onGuncelle();
                                              }
                                            },
                                          ),
                                        ),

                                        SizedBox(
                                          width: 58,
                                          child: _satirSeansKontrolu(
                                            seans: kayit.seansSayisi,
                                            onAzalt: () {
                                              if (kayit.seansSayisi > 1) {
                                                kayit.seansSayisi--;
                                                widget.onGuncelle();
                                              }
                                            },
                                            onArtir: () {
                                              kayit.seansSayisi++;
                                              widget.onGuncelle();
                                            },
                                          ),
                                        ),
                                        SizedBox(
                                          width: 68,
                                          child: Text(
                                            tlFormat(hesap.birimBrut),
                                            textAlign: TextAlign.right,
                                            style:
                                                const TextStyle(fontSize: 11.5),
                                          ),
                                        ),
                                        Builder(
                                          builder: (context) {
                                            final HakemYolBilgisi? yol =
                                                BelgeCiktiServisi
                                                    .hakemYolBilgisiGetir(
                                              kayitId: kayit.id,
                                              adSoyad: kayit.adSoyad,
                                            );
                                            return SizedBox(
                                              width: 86,
                                              child: InkWell(
                                                onTap: () => _kayitDialogAc(
                                                  sekmeIndex: sekmeIndex,
                                                  duzenlenecek: kayit,
                                                ),
                                                child: Text(
                                                  yol != null
                                                      ? '${yol.ilce}: ${tlFormat(yol.toplamYolUcreti)}\n%50: ${tlFormat(yol.yuzdeElliTutari(hesap.birimBrut))}'
                                                      : '-',
                                                  textAlign: TextAlign.right,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: yol != null
                                                        ? FontWeight.w700
                                                        : FontWeight.normal,
                                                    color: yol != null
                                                        ? const Color(
                                                            0xFF1D4ED8)
                                                        : Colors.grey.shade600,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        SizedBox(
                                          width: 72,
                                          child: Text(
                                            tlFormat(hesap.toplamBrut),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 64,
                                          child: Text(
                                            '- ${tlFormat(hesap.gelirVergisi)}',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                                color: Colors.orange.shade800,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 62,
                                          child: Text(
                                            '- ${tlFormat(hesap.damgaVergisi)}',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                                color: Colors.red.shade700,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 74,
                                          child: Text(
                                            tlFormat(hesap.netEleGecen),
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green.shade800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 56,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 28,
                                                        minHeight: 28),
                                                icon: const Icon(
                                                    Icons.edit_outlined,
                                                    color: Color(0xFF0F2942),
                                                    size: 18),
                                                onPressed: () => _kayitDialogAc(
                                                  sekmeIndex: sekmeIndex,
                                                  duzenlenecek: kayit,
                                                ),
                                              ),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 28,
                                                        minHeight: 28),
                                                icon: Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.red.shade600,
                                                    size: 18),
                                                onPressed: () => onSil(kayit.id),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        _ekleButonuCubugu(
          sekmeIndex: sekmeIndex,
          etiket: 'Personel Ekle',
          ikon: Icons.person_add,
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: const Color(0xFF0F2942),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            runSpacing: 12,
            children: [
              _OzetKutu(
                baslik: kisiEtiketi,
                deger: '${kayitlar.length} Kişi',
                renk: Colors.white,
              ),
              _OzetKutu(
                baslik: 'TOPLAM BRÜT',
                deger: tlFormat(genelBrut),
                renk: Colors.amber.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM GELİR VERGİSİ',
                deger: tlFormat(genelGelirVergisi),
                renk: Colors.orange.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM DAMGA VERGİSİ',
                deger: tlFormat(genelDamga),
                renk: Colors.red.shade200,
              ),
              _OzetKutu(
                baslik: 'TOPLAM NET ELE GEÇEN',
                deger: tlFormat(genelNet),
                renk: Colors.greenAccent.shade200,
                buyuk: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sozlesmeliBordrosuSekmesi() {
    double genelBrut = 0;

    final List<SatirHesaplama> hesaplar = [];
    if (widget.sozlesmeliTarifeleri.isNotEmpty) {
      for (final kayit in _aktifSozlesmeliler) {
        final tarife = widget.sozlesmeliTarifeleri.firstWhere(
          (t) => t.id == kayit.tarifeId,
          orElse: () => widget.sozlesmeliTarifeleri.first,
        );
        final hesap = hakemSatirHesapla(
          kayit: kayit,
          tarife: tarife,
          damgaOraniBinde: 0.0,
        );
        hesaplar.add(hesap);
        genelBrut = yuvarlaKurus(genelBrut + hesap.toplamBrut);
      }
    }

    return Column(
      children: [
        _ustBilgiCubugu(
          baslik: 'Görevli Sözleşmeli Personel Bordrosu',
          donem: widget.donemBasligi,
          damga: widget.damgaOraniBinde,
          listeDoluMu: _aktifSozlesmeliler.isNotEmpty,
          onTemizle: widget.onSozlesmeliTemizle,
        ),
        Expanded(
          child: _aktifSozlesmeliler.isEmpty
              ? _bosListeUyarisi(
                  'Henüz görevli sözleşmeli personel bordrosuna kayıt eklenmedi.',
                  'Sağ alttaki "Görevli Sözleşmeli Personel Ekle" butonuna tıklayarak kayıt ekleyebilirsiniz.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    elevation: 1,
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 1300,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabloBaslikSatiri(
                              kolonlar: const [
                                _KolonTanimi('', width: 24),
                                _KolonTanimi('#', width: 28),
                                _KolonTanimi('Adı Soyadı', width: 135),
                                _KolonTanimi('T.C. Kimlik', width: 100),
                                _KolonTanimi('Telefon', width: 102),
                                _KolonTanimi('IBAN', width: 145),
                                _KolonTanimi('Görevi', width: 145),
                                _KolonTanimi('Görev Ücret Tarifesi', width: 195),
                                _KolonTanimi('Seans', width: 76),
                                _KolonTanimi('Birim Brüt',
                                    width: 96, alignRight: true),
                                _KolonTanimi('Toplam Brüt',
                                    width: 118, alignRight: true),
                                _KolonTanimi('İşlem', width: 68),
                              ],
                            ),
                            ...List.generate(_aktifSozlesmeliler.length,
                                (index) {
                              final kayit = _aktifSozlesmeliler[index];
                              final hesap = index < hesaplar.length
                                  ? hesaplar[index]
                                  : const SatirHesaplama(
                                      gosterge: 0,
                                      birimBrut: 0,
                                      toplamBrut: 0,
                                      damgaVergisi: 0,
                                      netEleGecen: 0,
                                    );

                              return DragTarget<int>(
                                key: ValueKey('sozlesmeli_target_${kayit.id}'),
                                onWillAcceptWithDetails: (details) =>
                                    details.data != index,
                                onAcceptWithDetails: (details) {
                                  final int from = details.data;
                                  final int to =
                                      index > from ? index + 1 : index;
                                  widget.onSozlesmeliSirala(from, to);
                                },
                                builder: (context, candidateData, _) {
                                  final bool hedefAktif =
                                      candidateData.isNotEmpty;
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: hedefAktif
                                          ? const Color(0xFFFFEBEE)
                                          : (index.isEven
                                              ? Colors.white
                                              : Colors.grey.shade50),
                                      border: Border(
                                        top: hedefAktif
                                            ? const BorderSide(
                                                color: Color(0xFFC8102E),
                                                width: 2)
                                            : BorderSide.none,
                                        bottom: BorderSide(
                                            color: Colors.grey.shade200),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 7),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          child: Draggable<int>(
                                            data: index,
                                            feedback: Material(
                                              elevation: 6,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8),
                                                color: const Color(0xFF0F2942),
                                                child: Text(
                                                  '${index + 1}. ${kayit.adSoyad}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            childWhenDragging: Icon(
                                              Icons.drag_indicator,
                                              color: Colors.grey.shade400,
                                              size: 18,
                                            ),
                                            child: Icon(
                                              Icons.drag_indicator,
                                              color: Colors.grey.shade700,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 28,
                                          child: Text('${index + 1}',
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                        ),
                                        SizedBox(
                                          width: 135,
                                          child: Text(
                                            kayit.adSoyad,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 100,
                                          child: Text(
                                            kayit.tcKimlikNo.isEmpty
                                                ? '-'
                                                : kayit.tcKimlikNo,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 102,
                                          child: Text(
                                            kayit.telefon.isEmpty
                                                ? '-'
                                                : kayit.telefon,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 145,
                                          child: Text(
                                            kayit.iban.isEmpty
                                                ? '-'
                                                : kayit.iban,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                const TextStyle(fontSize: 11),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 145,
                                          child: _gorevSecici(
                                            kayit: kayit,
                                            tarifeler:
                                                widget.sozlesmeliTarifeleri,
                                            gorevSecenekleri:
                                                tumSozlesmeliGorevleri,
                                            hakemMi: false,
                                            onDegisti: widget.onGuncelle,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 195,
                                          child: _genisTarifeSecici(
                                            tarifeler:
                                                widget.sozlesmeliTarifeleri,
                                            kayit: kayit,
                                            gorevSecenekleri:
                                                tumSozlesmeliGorevleri,
                                            hakemMi: false,
                                            tamEtiketGoster: false,
                                            onDegisti: widget.onGuncelle,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 76,
                                          child: _satirSeansKontrolu(
                                            seans: kayit.seansSayisi,
                                            onAzalt: () {
                                              if (kayit.seansSayisi > 1) {
                                                kayit.seansSayisi--;
                                                widget.onGuncelle();
                                              }
                                            },
                                            onArtir: () {
                                              kayit.seansSayisi++;
                                              widget.onGuncelle();
                                            },
                                          ),
                                        ),
                                        SizedBox(
                                          width: 96,
                                          child: Text(
                                            tlFormat(hesap.birimBrut),
                                            textAlign: TextAlign.right,
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 118,
                                          child: Text(
                                            tlFormat(hesap.toplamBrut),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0F2942),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 68,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 28,
                                                        minHeight: 28),
                                                icon: const Icon(
                                                    Icons.edit_outlined,
                                                    color: Color(0xFF0F2942),
                                                    size: 18),
                                                onPressed: () => _kayitDialogAc(
                                                  sekmeIndex: 2,
                                                  duzenlenecek: kayit,
                                                ),
                                              ),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 28,
                                                        minHeight: 28),
                                                icon: Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.red.shade600,
                                                    size: 18),
                                                onPressed: () =>
                                                    widget.onSozlesmeliSil(
                                                        kayit.id),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        _ekleButonuCubugu(
          sekmeIndex: 2,
          etiket: 'Görevli Sözleşmeli Personel Ekle',
          ikon: Icons.person_add,
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: const Color(0xFF0F2942),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            runSpacing: 12,
            children: [
              _OzetKutu(
                baslik: 'TOPLAM SÖZLEŞMELİ PERSONEL',
                deger: '${_aktifSozlesmeliler.length} Kişi',
                renk: Colors.white,
              ),
              _OzetKutu(
                baslik: 'TOPLAM BRÜT TUTAR',
                deger: tlFormat(genelBrut),
                renk: Colors.greenAccent.shade200,
                buyuk: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Sadece gorev adini secer; ucret tarifesinden tamamen bagimsizdir.
  /// Secili tarife ile uyusmazlik varsa uyari ikonu ve bildirim gosterir.
  Widget _gorevSecici({
    required BordroKaydi kayit,
    required List<TarifeKalemi> tarifeler,
    required List<GorevSecenegi> gorevSecenekleri,
    required bool hakemMi,
    required VoidCallback onDegisti,
  }) {
    final String ozelGorev = (kayit.seciliGorevAdi ?? '').trim();
    final bool seciliVar = ozelGorev.isNotEmpty;
    final TarifeKalemi? seciliTarife = tarifeler.isEmpty
        ? null
        : tarifeler.firstWhere(
            (t) => t.id == kayit.tarifeId,
            orElse: () => tarifeler.first,
          );
    final bool uyusmaz = seciliTarife != null &&
        _gorevTarifeUyusmazMi(
          seciliGorevAdi: kayit.seciliGorevAdi,
          tarife: seciliTarife,
          gorevSecenekleri: gorevSecenekleri,
          hakemMi: hakemMi,
        );

    return PopupMenuButton<String>(
      tooltip: '',
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      constraints: const BoxConstraints(
        minWidth: 260,
        maxWidth: 420,
        maxHeight: 420,
      ),
      onSelected: (secilenGorev) {
        kayit.seciliGorevAdi = secilenGorev;
        onDegisti();
        if (seciliTarife != null &&
            _gorevTarifeUyusmazMi(
              seciliGorevAdi: secilenGorev,
              tarife: seciliTarife,
              gorevSecenekleri: gorevSecenekleri,
              hakemMi: hakemMi,
            )) {
          _uyusmazlikSnackBarGoster(
            adSoyad: kayit.adSoyad,
            gorevAdi: secilenGorev,
            tarifeUnvan: seciliTarife.unvan,
          );
        }
      },
      itemBuilder: (context) {
        return gorevSecenekleri.map((g) {
          final bool aktif = ozelGorev == g.gorevAdi;
          return PopupMenuItem<String>(
            value: g.gorevAdi,
            child: Row(
              children: [
                if (aktif)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child:
                        Icon(Icons.check, size: 16, color: Color(0xFFC8102E)),
                  ),
                Expanded(
                  child: Text(
                    g.gorevAdi,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
                      color: aktif ? const Color(0xFFC8102E) : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 3),
        decoration: uyusmaz
            ? BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.orange.shade700, width: 1),
              )
            : null,
        child: Row(
          children: [
            if (uyusmaz)
              Tooltip(
                message:
                    'Uyarı: Görevi ("$ozelGorev") ile Görev Ücret Tarifesi ("${seciliTarife.unvan}") uyuşmuyor!',
                child: Padding(
                  padding: const EdgeInsets.only(right: 3),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
            Expanded(
              child: Text(
                seciliVar ? ozelGorev : 'Görev Seç',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: uyusmaz
                      ? Colors.orange.shade900
                      : (seciliVar ? Colors.black87 : Colors.grey.shade500),
                  fontWeight: uyusmaz
                      ? FontWeight.bold
                      : (seciliVar ? FontWeight.w500 : FontWeight.normal),
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 18, color: Colors.grey.shade700),
          ],
        ),
      ),
    );
  }

  /// Sadece Gorev Ucret Tarifesini secer; secili gorev adina dokunmaz.
  /// Secili gorev ile uyusmazlik varsa uyari ikonu ve bildirim gosterir.
  Widget _genisTarifeSecici({
    required List<TarifeKalemi> tarifeler,
    required BordroKaydi kayit,
    required List<GorevSecenegi> gorevSecenekleri,
    required bool hakemMi,
    required bool tamEtiketGoster,
    required VoidCallback onDegisti,
  }) {
    if (tarifeler.isEmpty) return const Text('-');
    final TarifeKalemi secili = tarifeler.firstWhere(
      (t) => t.id == kayit.tarifeId,
      orElse: () => tarifeler.first,
    );
    final String gorunenYazi =
        tamEtiketGoster ? secili.tamEtiket() : secili.unvan;
    final bool uyusmaz = _gorevTarifeUyusmazMi(
      seciliGorevAdi: kayit.seciliGorevAdi,
      tarife: secili,
      gorevSecenekleri: gorevSecenekleri,
      hakemMi: hakemMi,
    );

    return PopupMenuButton<String>(
      tooltip: '',
      constraints: const BoxConstraints(
        minWidth: 420,
        maxWidth: 620,
        maxHeight: 460,
      ),
      onSelected: (yeniId) {
        kayit.tarifeId = yeniId;
        onDegisti();
        final TarifeKalemi yeniTarife = tarifeler.firstWhere(
          (t) => t.id == yeniId,
          orElse: () => tarifeler.first,
        );
        if (_gorevTarifeUyusmazMi(
          seciliGorevAdi: kayit.seciliGorevAdi,
          tarife: yeniTarife,
          gorevSecenekleri: gorevSecenekleri,
          hakemMi: hakemMi,
        )) {
          _uyusmazlikSnackBarGoster(
            adSoyad: kayit.adSoyad,
            gorevAdi: kayit.seciliGorevAdi ?? '',
            tarifeUnvan: yeniTarife.unvan,
          );
        }
      },
      itemBuilder: (context) {
        return tarifeler.map((t) {
          final String metin = tamEtiketGoster ? t.tamEtiket() : t.unvan;
          final bool aktif = t.id == secili.id;
          return PopupMenuItem<String>(
            value: t.id,
            child: Row(
              children: [
                if (aktif)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child:
                        Icon(Icons.check, size: 16, color: Color(0xFF0F2942)),
                  ),
                Expanded(
                  child: Text(
                    metin,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
                      color: aktif ? const Color(0xFF0F2942) : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 3),
        decoration: uyusmaz
            ? BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.orange.shade700, width: 1),
              )
            : null,
        child: Row(
          children: [
            Expanded(
              child: Text(
                gorunenYazi,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: uyusmaz ? Colors.orange.shade900 : Colors.black87,
                  fontWeight: uyusmaz ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 18, color: Colors.grey.shade700),
          ],
        ),
      ),
    );
  }

  Widget _tabloBaslikSatiri({required List<_KolonTanimi> kolonlar}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F2942), Color(0xFF1E3A5F)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: Border(
          bottom: BorderSide(color: Color(0xFF7A0C24), width: 2),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        children: kolonlar.map((k) {
          return SizedBox(
            width: k.width,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                k.baslik,
                textAlign: k.alignRight ? TextAlign.right : TextAlign.left,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _ustBilgiCubugu({
    required String baslik,
    required String donem,
    required double damga,
    required bool listeDoluMu,
    required VoidCallback onTemizle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _HareketliModernLogo(
                ikon: Icons.auto_awesome,
                renkler: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                boyut: 20,
                aktifMi: true,
              ),
              const SizedBox(width: 10),
              Text(
                baslik,
                style: const TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F2942),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(
                avatar: const Icon(Icons.calendar_today, size: 15),
                label: Text(
                  donem,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Chip(
                avatar: const Icon(Icons.percent, size: 15),
                label: Text(
                  'Damga: Binde ${damga.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (listeDoluMu)
                OutlinedButton.icon(
                  onPressed: () => _listeTemizleOnayDialogAc(
                    baslik: baslik,
                    onOnaylandi: onTemizle,
                  ),
                  icon: const Icon(Icons.delete_sweep, size: 18),
                  label: const Text('Listeyi Temizle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statuAcilirMenusu({
    required PersonelStatusu deger,
    required void Function(PersonelStatusu yeniStatu) onDegisti,
  }) {
    return DropdownButton<PersonelStatusu>(
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
      value: deger,
      isExpanded: true,
      underline: const SizedBox(),
      isDense: true,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      items: PersonelStatusu.values.map((s) {
        return DropdownMenuItem(
          value: s,
          child: Text(
            s.etiket,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (yeni) {
        if (yeni != null) {
          onDegisti(yeni);
        }
      },
    );
  }

  Widget _satirSeansKontrolu({
    required int seans,
    required VoidCallback onAzalt,
    required VoidCallback onArtir,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline, size: 16),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
          onPressed: onAzalt,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '$seans',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline, size: 16),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
          onPressed: onArtir,
        ),
      ],
    );
  }

  Widget _bosListeUyarisi(String baslik, String aciklama) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool darYerden = constraints.maxHeight < 170;
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : 0,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: darYerden ? 8 : 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: darYerden ? 32 : 64,
                      color: Colors.grey.shade400,
                    ),
                    SizedBox(height: darYerden ? 6 : 12),
                    Text(
                      baslik,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: darYerden ? 13.5 : 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      aciklama,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: darYerden ? 12 : 13.5,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KolonTanimi {
  final String baslik;
  final double width;
  final bool alignRight;

  const _KolonTanimi(this.baslik,
      {required this.width, this.alignRight = false});
}

class _OzetKutu extends StatelessWidget {
  final String baslik;
  final String deger;
  final Color renk;
  final bool buyuk;

  const _OzetKutu({
    required this.baslik,
    required this.deger,
    required this.renk,
    this.buyuk = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          baslik,
          style: TextStyle(
            color: Colors.grey.shade300,
            fontSize: 11,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          deger,
          style: TextStyle(
            color: renk,
            fontSize: buyuk ? 22 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _TumGorevliSatir {
  final String adSoyad;
  final String gorev;
  final String kategoriEtiketi;
  final bool hakemMi;
  final double brut;
  final double gelirVergisi;
  final double damgaVergisi;
  final double netEleGecen;

  const _TumGorevliSatir({
    required this.adSoyad,
    required this.gorev,
    required this.kategoriEtiketi,
    required this.hakemMi,
    required this.brut,
    required this.gelirVergisi,
    required this.damgaVergisi,
    required this.netEleGecen,
  });
}
