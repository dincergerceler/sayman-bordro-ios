import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '../models/bordro_models.dart';
import '../screens/musabaka_ekrani.dart';
import '../utils/turkce_buyuk_harf_formatter.dart';

enum BelgeTuru {
  ilTemsilcisiDilekcesi,
  bordroIcmali,
  personelHakemTopluIcmal,
  sozlesmeliPersonelBordrosu,
  personelBordrosu,
  hakemBordrosu,
  bilgiler,
}

class BelgeBilgiModeli {
  final BelgeTuru tur;
  final String kod;
  final String baslik;
  final String dosyaAdi;
  final String aciklama;

  const BelgeBilgiModeli({
    required this.tur,
    required this.kod,
    required this.baslik,
    required this.dosyaAdi,
    required this.aciklama,
  });
}

const List<BelgeBilgiModeli> tumBelgeModelleri = [
  BelgeBilgiModeli(
    tur: BelgeTuru.ilTemsilcisiDilekcesi,
    kod: 'BELGE-01',
    baslik: 'İL TEMSİLCİSİ DİLEKÇESİ',
    dosyaAdi: '01_IL_TEMSILCISI_DILEKCESI.xlsx',
    aciklama:
        'İl Müdürlüğü (Spor Faaliyetleri Şube Müdürlüğü) dilekçe metni ve müsabaka gün-saat çizelgesi',
  ),
  BelgeBilgiModeli(
    tur: BelgeTuru.bordroIcmali,
    kod: 'BELGE-02',
    baslik: 'BORDRO İCMALİ',
    dosyaAdi: '02_BORDRO_ICMALI.xlsx',
    aciklama:
        'Personel ve hakem brüt, gelir vergisi, damga vergisi ve net ödenen icmali',
  ),
  BelgeBilgiModeli(
    tur: BelgeTuru.personelHakemTopluIcmal,
    kod: 'BELGE-03',
    baslik: 'PERSONEL-HAKEM TOPLU İCMAL',
    dosyaAdi: '03_PERSONEL_HAKEM_TOPLU_ICMAL.xlsx',
    aciklama:
        'Görev yapan hakem ve personel ücretlerinin toplu icmal cetveli (sözleşmeli hariç)',
  ),
  BelgeBilgiModeli(
    tur: BelgeTuru.sozlesmeliPersonelBordrosu,
    kod: 'BELGE-04',
    baslik: 'SÖZLEŞMELİ PERSONEL BORDROSU',
    dosyaAdi: '04_SOZLESMELI_PERSONEL_BORDROSU.xlsx',
    aciklama:
        'Görev yapan sözleşmeli personel görevlendirme ve brüt ücret bordrosu',
  ),
  BelgeBilgiModeli(
    tur: BelgeTuru.personelBordrosu,
    kod: 'BELGE-05',
    baslik: 'PERSONEL BORDROSU',
    dosyaAdi: '05_PERSONEL_BORDROSU.xlsx',
    aciklama:
        'Görev yapan personel ücret bordrosu (brüt, gelir vergisi, damga, net, imza)',
  ),
  BelgeBilgiModeli(
    tur: BelgeTuru.hakemBordrosu,
    kod: 'BELGE-06',
    baslik: 'HAKEM BORDROSU',
    dosyaAdi: '06_HAKEM_BORDROSU.xlsx',
    aciklama:
        'Görev yapan hakem ücret bordrosu (seans, brüt, damga vergisi, ele geçen)',
  ),
  BelgeBilgiModeli(
    tur: BelgeTuru.bilgiler,
    kod: 'BELGE-07',
    baslik: 'BİLGİLER',
    dosyaAdi: '07_BILGILER.xlsx',
    aciklama:
        'Müsabaka künyesi ve görev yapan hakem/personel iletişim-IBAN-TC listesi',
  ),
];

class _Hucre {
  final dynamic deger;
  final bool formulMu;
  final int stilIndex;

  const _Hucre(
    this.deger, {
    this.formulMu = false,
    this.stilIndex = 0,
  });
}

double _yuvarlaKurusBelge(double tutar) {
  return (tutar * 100).roundToDouble() / 100.0;
}

class SatirHesapSonucu {
  final double birimBrut;
  final double toplamBrut;
  final double gelirVergisi;
  final double damgaVergisi;
  final double netEleGecen;

  const SatirHesapSonucu({
    required this.birimBrut,
    required this.toplamBrut,
    this.gelirVergisi = 0.0,
    required this.damgaVergisi,
    required this.netEleGecen,
  });
}

SatirHesapSonucu sozlesmeliSatirHesapla({
  required BordroKaydi kayit,
  required TarifeKalemi tarife,
}) {
  final double birim = kayit.statusu == PersonelStatusu.gsbPersoneli
      ? tarife.gsbBrut
      : tarife.kurumDisiBrut;
  final double brut = _yuvarlaKurusBelge(birim * kayit.seansSayisi);
  return SatirHesapSonucu(
    birimBrut: birim,
    toplamBrut: brut,
    damgaVergisi: 0.0,
    netEleGecen: brut,
  );
}


class DilekceGunSatiri {
  String tarih;
  String baslamaSaati;
  String bitisSaati;

  DilekceGunSatiri({
    this.tarih = '',
    this.baslamaSaati = '',
    this.bitisSaati = '',
  });

  DilekceGunSatiri kopyala() => DilekceGunSatiri(
        tarih: tarih,
        baslamaSaati: baslamaSaati,
        bitisSaati: bitisSaati,
      );
}







class BilgiListeSatiri {
  String siraNo;
  String adSoyad;
  String telefonNumarasi;
  String tcKimlikNo;
  String ibanNo;
  String unvani;

  BilgiListeSatiri({
    required this.siraNo,
    required this.adSoyad,
    required this.telefonNumarasi,
    required this.tcKimlikNo,
    required this.ibanNo,
    required this.unvani,
  });

  BilgiListeSatiri kopyala() => BilgiListeSatiri(
        siraNo: siraNo,
        adSoyad: adSoyad,
        telefonNumarasi: telefonNumarasi,
        tcKimlikNo: tcKimlikNo,
        ibanNo: ibanNo,
        unvani: unvani,
      );
}

class BilgilerBelgesiVerisi {
  String ustBaslik;
  String altBaslik;
  List<BilgiListeSatiri> satirlar;
  String solImzaAd;
  String solImzaUnvan;
  String sagImzaAd;
  String sagImzaUnvan;

  BilgilerBelgesiVerisi({
    required this.ustBaslik,
    this.altBaslik = 'GÖREV YAPAN HAKEM VE PERSONEL BİLGİLERİ',
    required this.satirlar,
    required this.solImzaAd,
    this.solImzaUnvan = 'Müsabaka Saymanı',
    required this.sagImzaAd,
    this.sagImzaUnvan = 'Müsabaka Müdürü',
  });

  BilgilerBelgesiVerisi kopyala() => BilgilerBelgesiVerisi(
        ustBaslik: ustBaslik,
        altBaslik: altBaslik,
        satirlar: satirlar.map((s) => s.kopyala()).toList(),
        solImzaAd: solImzaAd,
        solImzaUnvan: solImzaUnvan,
        sagImzaAd: sagImzaAd,
        sagImzaUnvan: sagImzaUnvan,
      );
}

class HakemBordroSatiri {
  String siraNo;
  String adiSoyadi;
  String tcKimlikNo;
  String iban;
  String gorevi;
  String gsbPersoneli;
  String seans;
  String brutUcret;
  String yuzdeElli;
  String yolUcreti;
  String brutToplam;
  String damgaVergisi;
  String eleGecen;
  String imza;

  HakemBordroSatiri({
    required this.siraNo,
    required this.adiSoyadi,
    required this.tcKimlikNo,
    required this.iban,
    required this.gorevi,
    required this.gsbPersoneli,
    required this.seans,
    required this.brutUcret,
    this.yuzdeElli = '',
    this.yolUcreti = '',
    required this.brutToplam,
    required this.damgaVergisi,
    required this.eleGecen,
    this.imza = '',
  });

  HakemBordroSatiri kopyala() => HakemBordroSatiri(
        siraNo: siraNo,
        adiSoyadi: adiSoyadi,
        tcKimlikNo: tcKimlikNo,
        iban: iban,
        gorevi: gorevi,
        gsbPersoneli: gsbPersoneli,
        seans: seans,
        brutUcret: brutUcret,
        yuzdeElli: yuzdeElli,
        yolUcreti: yolUcreti,
        brutToplam: brutToplam,
        damgaVergisi: damgaVergisi,
        eleGecen: eleGecen,
        imza: imza,
      );
}

class HakemBordroVerisi {
  String ustBaslik;
  String altBaslik;
  List<HakemBordroSatiri> satirlar;
  String toplamBrutUcret;
  String toplamYuzdeElli;
  String toplamYolUcreti;
  String toplamBrutToplam;
  String toplamDamgaVergisi;
  String toplamEleGecen;
  String onayMetni;
  String solImzaAd;
  String solImzaUnvan;
  String sagImzaAd;
  String sagImzaUnvan;

  HakemBordroVerisi({
    required this.ustBaslik,
    this.altBaslik = 'GÖREV YAPAN HAKEM ÜCRET BORDROSU',
    required this.satirlar,
    required this.toplamBrutUcret,
    this.toplamYuzdeElli = '',
    this.toplamYolUcreti = '',
    required this.toplamBrutToplam,
    required this.toplamDamgaVergisi,
    required this.toplamEleGecen,
    required this.onayMetni,
    required this.solImzaAd,
    this.solImzaUnvan = 'Müsabaka Saymanı',
    required this.sagImzaAd,
    this.sagImzaUnvan = 'Müsabaka Müdürü',
  });

  HakemBordroVerisi kopyala() => HakemBordroVerisi(
        ustBaslik: ustBaslik,
        altBaslik: altBaslik,
        satirlar: satirlar.map((s) => s.kopyala()).toList(),
        toplamBrutUcret: toplamBrutUcret,
        toplamYuzdeElli: toplamYuzdeElli,
        toplamYolUcreti: toplamYolUcreti,
        toplamBrutToplam: toplamBrutToplam,
        toplamDamgaVergisi: toplamDamgaVergisi,
        toplamEleGecen: toplamEleGecen,
        onayMetni: onayMetni,
        solImzaAd: solImzaAd,
        solImzaUnvan: solImzaUnvan,
        sagImzaAd: sagImzaAd,
        sagImzaUnvan: sagImzaUnvan,
      );
}

class PersonelBordroSatiri {
  String siraNo;
  String adiSoyadi;
  String tcKimlikNo;
  String gorevi;
  String gsbPersoneli;
  String seans;
  String brutUcret;
  String yuzdeElli;
  String yolUcreti;
  String brutToplam;
  String gelirVergisi;
  String damgaVergisi;
  String eleGecen;
  String imza;

  PersonelBordroSatiri({
    required this.siraNo,
    required this.adiSoyadi,
    required this.tcKimlikNo,
    required this.gorevi,
    required this.gsbPersoneli,
    required this.seans,
    required this.brutUcret,
    this.yuzdeElli = '',
    this.yolUcreti = '',
    required this.brutToplam,
    required this.gelirVergisi,
    required this.damgaVergisi,
    required this.eleGecen,
    this.imza = '',
  });

  PersonelBordroSatiri kopyala() => PersonelBordroSatiri(
        siraNo: siraNo,
        adiSoyadi: adiSoyadi,
        tcKimlikNo: tcKimlikNo,
        gorevi: gorevi,
        gsbPersoneli: gsbPersoneli,
        seans: seans,
        brutUcret: brutUcret,
        yuzdeElli: yuzdeElli,
        yolUcreti: yolUcreti,
        brutToplam: brutToplam,
        gelirVergisi: gelirVergisi,
        damgaVergisi: damgaVergisi,
        eleGecen: eleGecen,
        imza: imza,
      );
}

class PersonelBordroVerisi {
  String ustBaslik;
  String altBaslik;
  List<PersonelBordroSatiri> satirlar;
  String toplamBrutUcret;
  String toplamYuzdeElli;
  String toplamYolUcreti;
  String toplamBrutToplam;
  String toplamGelirVergisi;
  String toplamDamgaVergisi;
  String toplamEleGecen;
  String onayMetni;
  String solImzaAd;
  String solImzaUnvan;
  String sagImzaAd;
  String sagImzaUnvan;

  PersonelBordroVerisi({
    required this.ustBaslik,
    this.altBaslik = 'GÖREV YAPAN PERSONEL ÜCRET BORDROSU',
    required this.satirlar,
    required this.toplamBrutUcret,
    this.toplamYuzdeElli = '',
    this.toplamYolUcreti = '',
    required this.toplamBrutToplam,
    required this.toplamGelirVergisi,
    required this.toplamDamgaVergisi,
    required this.toplamEleGecen,
    required this.onayMetni,
    required this.solImzaAd,
    this.solImzaUnvan = 'Müsabaka Saymanı',
    required this.sagImzaAd,
    this.sagImzaUnvan = 'Müsabaka Müdürü',
  });

  PersonelBordroVerisi kopyala() => PersonelBordroVerisi(
        ustBaslik: ustBaslik,
        altBaslik: altBaslik,
        satirlar: satirlar.map((s) => s.kopyala()).toList(),
        toplamBrutUcret: toplamBrutUcret,
        toplamYuzdeElli: toplamYuzdeElli,
        toplamYolUcreti: toplamYolUcreti,
        toplamBrutToplam: toplamBrutToplam,
        toplamGelirVergisi: toplamGelirVergisi,
        toplamDamgaVergisi: toplamDamgaVergisi,
        toplamEleGecen: toplamEleGecen,
        onayMetni: onayMetni,
        solImzaAd: solImzaAd,
        solImzaUnvan: solImzaUnvan,
        sagImzaAd: sagImzaAd,
        sagImzaUnvan: sagImzaUnvan,
      );
}

class HakemYolBilgisi {
  final String ilce;
  final double tekYonRayic;
  final int gunSayisi;

  const HakemYolBilgisi({
    required this.ilce,
    required this.tekYonRayic,
    this.gunSayisi = 1,
  });

  double get gunlukGidisGelis => _yuvarlaKurusBelge(tekYonRayic * 2.0);
  double get toplamYolUcreti =>
      _yuvarlaKurusBelge(gunlukGidisGelis * gunSayisi);

  /// Sadece yol ucreti alan gorevlilere gunde 1 kere bir seansin %50'si ilave edilir.
  double yuzdeElliTutari(double birimBrut) =>
      _yuvarlaKurusBelge((birimBrut * 0.5) * gunSayisi);

  String get formulMetni {
    final String ty = tekYonRayic == tekYonRayic.roundToDouble()
        ? tekYonRayic.toInt().toString()
        : tekYonRayic.toStringAsFixed(2).replaceAll('.', ',');
    final double top = toplamYolUcreti;
    final String topStr = top == top.roundToDouble()
        ? top.toInt().toString()
        : top.toStringAsFixed(2).replaceAll('.', ',');
    if (gunSayisi <= 1) {
      return '$ty*2=$topStr';
    }
    return '$ty*2*$gunSayisi=$topStr';
  }
}

class SozlesmeliBordroSatiri {
  String siraNo;
  String adiSoyadi;
  String tcKimlikNo;
  String gorevYaptigiTarih;
  String unvani;
  String gorevi;
  String seans;
  String brutUcret;
  String imza;

  SozlesmeliBordroSatiri({
    required this.siraNo,
    required this.adiSoyadi,
    required this.tcKimlikNo,
    required this.gorevYaptigiTarih,
    required this.unvani,
    required this.gorevi,
    required this.seans,
    required this.brutUcret,
    this.imza = '',
  });

  SozlesmeliBordroSatiri kopyala() => SozlesmeliBordroSatiri(
        siraNo: siraNo,
        adiSoyadi: adiSoyadi,
        tcKimlikNo: tcKimlikNo,
        gorevYaptigiTarih: gorevYaptigiTarih,
        unvani: unvani,
        gorevi: gorevi,
        seans: seans,
        brutUcret: brutUcret,
        imza: imza,
      );
}

class SozlesmeliBordroVerisi {
  String ustBaslik;
  String altBaslik;
  List<SozlesmeliBordroSatiri> satirlar;
  String toplamSeans;
  String toplamBrutUcret;
  String onayMetni;
  String solImzaAd;
  String solImzaUnvan;
  String sagImzaAd;
  String sagImzaUnvan;

  SozlesmeliBordroVerisi({
    required this.ustBaslik,
    this.altBaslik = 'GÖREV YAPAN 4/B SÖZLEŞMELİ PERSONEL GÖREVLENDİRME BORDROSU',
    required this.satirlar,
    required this.toplamSeans,
    required this.toplamBrutUcret,
    required this.onayMetni,
    required this.solImzaAd,
    this.solImzaUnvan = 'Müsabaka Saymanı',
    required this.sagImzaAd,
    this.sagImzaUnvan = 'Müsabaka Müdürü',
  });

  SozlesmeliBordroVerisi kopyala() => SozlesmeliBordroVerisi(
        ustBaslik: ustBaslik,
        altBaslik: altBaslik,
        satirlar: satirlar.map((s) => s.kopyala()).toList(),
        toplamSeans: toplamSeans,
        toplamBrutUcret: toplamBrutUcret,
        onayMetni: onayMetni,
        solImzaAd: solImzaAd,
        solImzaUnvan: solImzaUnvan,
        sagImzaAd: sagImzaAd,
        sagImzaUnvan: sagImzaUnvan,
      );
}

class TopluIcmalSatiri {
  String siraNo;
  String adSoyad;
  String gorevi;
  String tutar1;
  String tutar2;

  TopluIcmalSatiri({
    required this.siraNo,
    required this.adSoyad,
    required this.gorevi,
    required this.tutar1,
    required this.tutar2,
  });

  TopluIcmalSatiri kopyala() => TopluIcmalSatiri(
        siraNo: siraNo,
        adSoyad: adSoyad,
        gorevi: gorevi,
        tutar1: tutar1,
        tutar2: tutar2,
      );
}

class PersonelHakemTopluIcmalVerisi {
  String ustBaslik;
  String musabakaTarihi;
  List<TopluIcmalSatiri> satirlar;
  String toplamTutar1;
  String toplamTutar2;
  String saymanAdi;
  String saymanUnvani;

  PersonelHakemTopluIcmalVerisi({
    required this.ustBaslik,
    required this.musabakaTarihi,
    required this.satirlar,
    required this.toplamTutar1,
    required this.toplamTutar2,
    this.saymanAdi = '',
    this.saymanUnvani = 'MÜSABAKA SAYMANI',
  });

  PersonelHakemTopluIcmalVerisi kopyala() => PersonelHakemTopluIcmalVerisi(
        ustBaslik: ustBaslik,
        musabakaTarihi: musabakaTarihi,
        satirlar: satirlar.map((s) => s.kopyala()).toList(),
        toplamTutar1: toplamTutar1,
        toplamTutar2: toplamTutar2,
        saymanAdi: saymanAdi,
        saymanUnvani: saymanUnvani,
      );
}

class BordroIcmaliVerisi {
  String kirmiziBaslikKismi;
  String siyahBaslikKismi;
  String musabakaTarihi;
  String personelBrut;
  String personelGelirVergisi;
  String personelDamgaVergisi;
  String personelNetOdenen;
  String hakemBrut;
  String hakemGelirVergisi;
  String hakemDamgaVergisi;
  String hakemNetOdenen;
  String toplamBrut;
  String toplamGelirVergisi;
  String toplamDamgaVergisi;
  String toplamNetOdenen;
  String saymanAdi;
  String saymanUnvani;

  BordroIcmaliVerisi({
    required this.kirmiziBaslikKismi,
    this.siyahBaslikKismi = 'BORDRO İCMALİ',
    required this.musabakaTarihi,
    required this.personelBrut,
    required this.personelGelirVergisi,
    required this.personelDamgaVergisi,
    required this.personelNetOdenen,
    required this.hakemBrut,
    this.hakemGelirVergisi = '',
    required this.hakemDamgaVergisi,
    required this.hakemNetOdenen,
    required this.toplamBrut,
    required this.toplamGelirVergisi,
    required this.toplamDamgaVergisi,
    required this.toplamNetOdenen,
    this.saymanAdi = '',
    this.saymanUnvani = 'Müsabaka Saymanı',
  });

  BordroIcmaliVerisi kopyala() => BordroIcmaliVerisi(
        kirmiziBaslikKismi: kirmiziBaslikKismi,
        siyahBaslikKismi: siyahBaslikKismi,
        musabakaTarihi: musabakaTarihi,
        personelBrut: personelBrut,
        personelGelirVergisi: personelGelirVergisi,
        personelDamgaVergisi: personelDamgaVergisi,
        personelNetOdenen: personelNetOdenen,
        hakemBrut: hakemBrut,
        hakemGelirVergisi: hakemGelirVergisi,
        hakemDamgaVergisi: hakemDamgaVergisi,
        hakemNetOdenen: hakemNetOdenen,
        toplamBrut: toplamBrut,
        toplamGelirVergisi: toplamGelirVergisi,
        toplamDamgaVergisi: toplamDamgaVergisi,
        toplamNetOdenen: toplamNetOdenen,
        saymanAdi: saymanAdi,
        saymanUnvani: saymanUnvani,
      );
}

class IlTemsilcisiDilekceVerisi {
  String makamBasligi;
  String dilekceMetni;
  String mudurUnvani;
  String mudurAdi;
  List<DilekceGunSatiri> gunSatirlari;

  IlTemsilcisiDilekceVerisi({
    required this.makamBasligi,
    required this.dilekceMetni,
    this.mudurUnvani = 'Müsabaka Müdürü',
    this.mudurAdi = '',
    required this.gunSatirlari,
  });

  IlTemsilcisiDilekceVerisi kopyala() => IlTemsilcisiDilekceVerisi(
        makamBasligi: makamBasligi,
        dilekceMetni: dilekceMetni,
        mudurUnvani: mudurUnvani,
        mudurAdi: mudurAdi,
        gunSatirlari: gunSatirlari.map((g) => g.kopyala()).toList(),
      );
}

class BelgeCiktiServisi {
  static String paraFormatTr(double deger) {
    final neg = deger < 0;
    final absVal = deger.abs();
    final fixed = absVal.toStringAsFixed(2);
    final parts = fixed.split('.');
    final tam = parts[0];
    final kurus = parts[1];
    final buf = StringBuffer();
    for (int i = 0; i < tam.length; i++) {
      if (i > 0 && (tam.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(tam[i]);
    }
    return '${neg ? '-' : ''}${buf.toString()},$kurus';
  }

  static double paraCozTr(String metin) {
    final temiz = metin.trim();
    if (temiz.isEmpty) return 0.0;
    final norm = temiz.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(norm) ?? 0.0;
  }

  static String tarihIcmalKisa(List<DateTime> tarihler) {
    if (tarihler.isEmpty) return '';
    final sirali = List<DateTime>.from(tarihler)
      ..sort((a, b) => a.compareTo(b));
    final Map<String, List<String>> gruplar = {};
    for (final d in sirali) {
      final ay = d.month.toString().padLeft(2, '0');
      final anahtar = '$ay/${d.year}';
      final gun = d.day.toString().padLeft(2, '0');
      gruplar.putIfAbsent(anahtar, () => []).add(gun);
    }
    return gruplar.entries
        .map((e) => '${e.value.join('-')}/${e.key}')
        .join(', ');
  }

  static const List<String> bursaIlceleri = <String>[
    'KARACABEY',
    'MUSTAFAKEMALPAŞA',
    'İNEGÖL',
    'YENİŞEHİR',
    'GEMLİK',
    'ORHANGAZİ',
    'İZNİK',
    'MUDANYA',
    'KESTEL',
    'GÜRSU',
    'HARMANCIK',
    'KELES',
    'ORHANELİ',
    'BÜYÜKORHAN',
    'DİĞER İLÇE',
  ];

  static Map<String, dynamic> ekVerileriHaritayaCevir() {
    final yolMap = <String, dynamic>{};
    _hakemYolBilgileri.forEach((k, v) {
      yolMap[k] = <String, dynamic>{
        'ilce': v.ilce,
        'tekYonRayic': v.tekYonRayic,
        'gunSayisi': v.gunSayisi,
      };
    });
    return <String, dynamic>{
      'gunAnahtarlari': Map<String, String>.from(_kayitGunAnahtarlari),
      'yolBilgileri': yolMap,
      'kayitUnvanlari': Map<String, String>.from(_kayitUnvanlari),
    };
  }

  static void ekVerileriHaritadanYukle(Map<String, dynamic>? map) {
    _kayitGunAnahtarlari.clear();
    _hakemYolBilgileri.clear();
    _kayitUnvanlari.clear();
    if (map == null) return;

    final gunler = map['gunAnahtarlari'];
    if (gunler is Map) {
      gunler.forEach((k, v) {
        if (k != null && v != null) {
          _kayitGunAnahtarlari[k.toString()] = v.toString();
        }
      });
    }

    final yollar = map['yolBilgileri'];
    if (yollar is Map) {
      yollar.forEach((k, v) {
        if (k != null && v is Map) {
          final ilce = (v['ilce'] ?? '').toString();
          final rayic = (v['tekYonRayic'] is num)
              ? (v['tekYonRayic'] as num).toDouble()
              : (double.tryParse((v['tekYonRayic'] ?? '0').toString()) ?? 0.0);
          final gun = (v['gunSayisi'] is num)
              ? (v['gunSayisi'] as num).toInt()
              : (int.tryParse((v['gunSayisi'] ?? '1').toString()) ?? 1);
          if (rayic > 0) {
            _hakemYolBilgileri[k.toString()] = HakemYolBilgisi(
              ilce: ilce,
              tekYonRayic: rayic,
              gunSayisi: gun > 0 ? gun : 1,
            );
          }
        }
      });
    }

    final unvanlar = map['kayitUnvanlari'];
    if (unvanlar is Map) {
      unvanlar.forEach((k, v) {
        if (k != null && v != null) {
          _kayitUnvanlari[k.toString()] = v.toString();
        }
      });
    }
  }

  static final Map<String, String> _kayitGunAnahtarlari = <String, String>{};

  static String tarihAnahtari(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final g = d.day.toString().padLeft(2, '0');
    return '$y-$m-$g';
  }

  static String tarihKisaEtiket(DateTime d) {
    final g = d.day.toString().padLeft(2, '0');
    final m = d.month.toString().padLeft(2, '0');
    return '$g.$m.${d.year}';
  }

  static void kayitGunuAyarla({
    required String kayitId,
    required String? gunAnahtari,
  }) {
    final id = kayitId.trim();
    if (id.isEmpty) return;
    if (gunAnahtari == null || gunAnahtari.trim().isEmpty) {
      _kayitGunAnahtarlari.remove(id);
    } else {
      _kayitGunAnahtarlari[id] = gunAnahtari.trim();
    }
  }

  static String? kayitGunuGetir(String kayitId) {
    return _kayitGunAnahtarlari[kayitId.trim()];
  }

  static List<BordroKaydi> guneGoreFiltrele(
    List<BordroKaydi> kayitlar,
    DateTime? seciliGun,
  ) {
    if (seciliGun == null) return kayitlar;
    final hedef = tarihAnahtari(seciliGun);
    return kayitlar.where((k) => kayitGunuGetir(k.id) == hedef).toList();
  }

  static final Map<String, HakemYolBilgisi> _hakemYolBilgileri =
      <String, HakemYolBilgisi>{};

  static void hakemYolBilgisiAyarla({
    required String kayitId,
    required String adSoyad,
    required HakemYolBilgisi? yolBilgisi,
  }) {
    final adKey = turkceBuyukHarf(adSoyad.trim());
    if (yolBilgisi == null || yolBilgisi.tekYonRayic <= 0) {
      if (kayitId.trim().isNotEmpty) {
        _hakemYolBilgileri.remove('id:${kayitId.trim()}');
      }
      if (adKey.isNotEmpty) {
        _hakemYolBilgileri.remove('ad:$adKey');
      }
      return;
    }
    if (kayitId.trim().isNotEmpty) {
      _hakemYolBilgileri['id:${kayitId.trim()}'] = yolBilgisi;
    }
    if (adKey.isNotEmpty) {
      _hakemYolBilgileri['ad:$adKey'] = yolBilgisi;
    }
  }

  static HakemYolBilgisi? hakemYolBilgisiGetir({
    required String kayitId,
    required String adSoyad,
  }) {
    if (kayitId.trim().isNotEmpty &&
        _hakemYolBilgileri.containsKey('id:${kayitId.trim()}')) {
      return _hakemYolBilgileri['id:${kayitId.trim()}'];
    }
    final adKey = turkceBuyukHarf(adSoyad.trim());
    if (adKey.isNotEmpty && _hakemYolBilgileri.containsKey('ad:$adKey')) {
      return _hakemYolBilgileri['ad:$adKey'];
    }
    return null;
  }

  static void tumHakemYolBilgileriniTemizle() {
    _hakemYolBilgileri.clear();
  }

  static final Map<String, String> _kayitUnvanlari = <String, String>{};

  static void kayitUnvaniAyarla({
    required String kayitId,
    required String adSoyad,
    required String unvan,
  }) {
    final temizUnvan = turkceBuyukHarf(unvan.trim());
    if (kayitId.trim().isNotEmpty) {
      _kayitUnvanlari['id:${kayitId.trim()}'] = temizUnvan;
    }
    final adKey = turkceBuyukHarf(adSoyad.trim());
    if (adKey.isNotEmpty) {
      _kayitUnvanlari['ad:$adKey'] = temizUnvan;
    }
  }

  static String kayitUnvaniGetir({
    required String kayitId,
    required String adSoyad,
    String varsayilan = '',
  }) {
    if (kayitId.trim().isNotEmpty &&
        _kayitUnvanlari.containsKey('id:${kayitId.trim()}')) {
      return _kayitUnvanlari['id:${kayitId.trim()}']!;
    }
    final adKey = turkceBuyukHarf(adSoyad.trim());
    if (adKey.isNotEmpty && _kayitUnvanlari.containsKey('ad:$adKey')) {
      return _kayitUnvanlari['ad:$adKey']!;
    }
    return turkceBuyukHarf(varsayilan.trim());
  }

  static String seciliGorevMetni(BordroKaydi k, TarifeKalemi t) {
    final secili = (k.seciliGorevAdi ?? '').trim();
    if (secili.isNotEmpty) {
      return turkceBuyukHarf(secili);
    }
    final etiket = k.gorevEtiketi(t).trim();
    final tarifeEtiket = t.tamEtiket().trim();
    if (etiket.isNotEmpty && etiket != tarifeEtiket && etiket != t.unvan.trim()) {
      return turkceBuyukHarf(etiket);
    }
    return etiket.isNotEmpty ? turkceBuyukHarf(etiket) : turkceBuyukHarf(t.unvan.trim());
  }

  static BilgilerBelgesiVerisi varsayilanBilgilerBelgesiOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
  }) {
    final m = musabakaBilgileri;
    final tOzet = tarihOzeti(m.seciliTarihler);
    final yer = turkceBuyukHarf(m.musabakaYeri.trim());
    final ad = turkceBuyukHarf(m.musabakaAdi.trim());

    final parcalar = <String>[];
    if (tOzet.isNotEmpty) parcalar.add('$tOzet TARİHLERİNDE');
    if (yer.isNotEmpty) parcalar.add(yer);
    if (ad.isNotEmpty) {
      if (ad.endsWith('MÜSABAKALARI')) {
        parcalar.add('$ad/YARIŞMALARI');
      } else if (ad.contains('MÜSABAKALARI/YARIŞMALARI')) {
        parcalar.add(ad);
      } else {
        parcalar.add('$ad MÜSABAKALARI/YARIŞMALARI');
      }
    } else {
      parcalar.add('MÜSABAKALARI/YARIŞMALARI');
    }
    final ustBaslik = parcalar.join('  ');

    final List<BilgiListeSatiri> satirlar = [];
    int sira = 1;

    String gorevVeyaUnvanAl(BordroKaydi k, TarifeKalemi? t,
        {bool sozlesmeliMi = false}) {
      if (sozlesmeliMi) {
        final ozelUnvan =
            kayitUnvaniGetir(kayitId: k.id, adSoyad: k.adSoyad);
        if (ozelUnvan.isNotEmpty) return ozelUnvan;
      }
      if (t != null) return seciliGorevMetni(k, t);
      return turkceBuyukHarf((k.seciliGorevAdi ?? '').trim());
    }

    // 1. Once Hakemler
    for (final k in hakemKayitlari) {
      final t = hakemTarifeleri.isNotEmpty
          ? hakemTarifeleri.firstWhere((x) => x.id == k.tarifeId,
              orElse: () => hakemTarifeleri.first)
          : null;
      satirlar.add(
        BilgiListeSatiri(
          siraNo: '${sira++}',
          adSoyad: turkceBuyukHarf(k.adSoyad.trim()),
          telefonNumarasi: k.telefon.trim(),
          tcKimlikNo: k.tcKimlikNo.trim(),
          ibanNo: k.iban.trim().toUpperCase(),
          unvani: gorevVeyaUnvanAl(k, t),
        ),
      );
    }

    // 2. Sonra Gorevli Personel
    for (final k in personelKayitlari) {
      final t = personelTarifeleri.isNotEmpty
          ? personelTarifeleri.firstWhere((x) => x.id == k.tarifeId,
              orElse: () => personelTarifeleri.first)
          : null;
      satirlar.add(
        BilgiListeSatiri(
          siraNo: '${sira++}',
          adSoyad: turkceBuyukHarf(k.adSoyad.trim()),
          telefonNumarasi: k.telefon.trim(),
          tcKimlikNo: k.tcKimlikNo.trim(),
          ibanNo: k.iban.trim().toUpperCase(),
          unvani: gorevVeyaUnvanAl(k, t),
        ),
      );
    }

    // 3. En son Sozlesmeli Personel
    for (final k in sozlesmeliKayitlari) {
      final t = sozlesmeliTarifeleri.isNotEmpty
          ? sozlesmeliTarifeleri.firstWhere((x) => x.id == k.tarifeId,
              orElse: () => sozlesmeliTarifeleri.first)
          : null;
      satirlar.add(
        BilgiListeSatiri(
          siraNo: '${sira++}',
          adSoyad: turkceBuyukHarf(k.adSoyad.trim()),
          telefonNumarasi: k.telefon.trim(),
          tcKimlikNo: k.tcKimlikNo.trim(),
          ibanNo: k.iban.trim().toUpperCase(),
          unvani: gorevVeyaUnvanAl(k, t, sozlesmeliMi: true),
        ),
      );
    }

    final saymanAdBuyuk = turkceBuyukHarf(m.musabakaSaymani.trim());

    return BilgilerBelgesiVerisi(
      ustBaslik: ustBaslik,
      altBaslik: 'GÖREV YAPAN HAKEM VE PERSONEL BİLGİLERİ',
      satirlar: satirlar,
      solImzaAd: '',
      solImzaUnvan: '',
      sagImzaAd: saymanAdBuyuk,
      sagImzaUnvan: 'Müsabaka Saymanı',
    );
  }

  static Uint8List _bilgilerBelgesiXlsxOlustur(BilgilerBelgesiVerisi d) {
    final sheetRows = StringBuffer();
    final merges = <String>[
      'A1:F1',
      'A2:F2',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    sheetRows.write('<row r="1" ht="34" customHeight="1">'
        '${strCell("A1", d.ustBaslik, 1)}'
        '<c r="B1" s="1"/><c r="C1" s="1"/><c r="D1" s="1"/><c r="E1" s="1"/><c r="F1" s="1"/>'
        '</row>');
    sheetRows.write('<row r="2" ht="24" customHeight="1">'
        '${strCell("A2", d.altBaslik, 2)}'
        '<c r="B2" s="2"/><c r="C2" s="2"/><c r="D2" s="2"/><c r="E2" s="2"/><c r="F2" s="2"/>'
        '</row>');
    sheetRows.write('<row r="3" ht="30" customHeight="1">'
        '${strCell("A3", "Sıra No", 3)}'
        '${strCell("B3", "AD SOYAD", 3)}'
        '${strCell("C3", "TELEFON NUMARASI", 3)}'
        '${strCell("D3", "T.C. KİMLİK NO", 3)}'
        '${strCell("E3", "IBAN NO", 3)}'
        '${strCell("F3", "UNVAN", 3)}'
        '</row>');

    int r = 4;
    for (final s in d.satirlar) {
      final siraInt = int.tryParse(s.siraNo.trim());
      sheetRows.write('<row r="$r" ht="24" customHeight="1">'
          '${siraInt != null ? '<c r="A$r" s="4"><v>$siraInt</v></c>' : strCell("A$r", s.siraNo, 4)}'
          '${strCell("B$r", s.adSoyad, 5)}'
          '${strCell("C$r", s.telefonNumarasi, 4)}'
          '${strCell("D$r", s.tcKimlikNo, 4)}'
          '${strCell("E$r", s.ibanNo, 4)}'
          '${strCell("F$r", s.unvani, 4)}'
          '</row>');
      r++;
    }

    r += 2;
    final int adRow = r;
    merges.add('E$adRow:F$adRow');
    sheetRows.write('<row r="$adRow" ht="22" customHeight="1">'
        '${strCell("E$adRow", d.sagImzaAd, 6)}'
        '<c r="F$adRow" s="6"/>'
        '</row>');
    r++;

    final int unvanRow = r;
    merges.add('E$unvanRow:F$unvanRow');
    sheetRows.write('<row r="$unvanRow" ht="20" customHeight="1">'
        '${strCell("E$unvanRow", d.sagImzaUnvan, 6)}'
        '<c r="F$unvanRow" s="6"/>'
        '</row>');

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="8" customWidth="1"/>
    <col min="2" max="2" width="28" customWidth="1"/>
    <col min="3" max="3" width="18" customWidth="1"/>
    <col min="4" max="4" width="17" customWidth="1"/>
    <col min="5" max="5" width="30" customWidth="1"/>
    <col min="6" max="6" width="24" customWidth="1"/>
  </cols>
  <sheetData>
    ${sheetRows.toString()}
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="portrait" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="3">
    <font><sz val="10"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="10"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="12"/><name val="Arial"/><color rgb="FF000000"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="medium"><color auto="1"/></left>
      <right style="medium"><color auto="1"/></right>
      <top style="medium"><color auto="1"/></top>
      <bottom style="medium"><color auto="1"/></bottom>
      <diagonal/>
    </border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="7">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="BİLGİLER" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static HakemBordroVerisi varsayilanHakemBordroOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required double damgaOraniBinde,
  }) {
    final m = musabakaBilgileri;
    final String tOzet = m.seciliTarihler.length == 1
        ? '${m.seciliTarihler.first.day.toString().padLeft(2, '0')}.${m.seciliTarihler.first.month.toString().padLeft(2, '0')}.${m.seciliTarihler.first.year} TARİHİNDE'
        : (tarihOzeti(m.seciliTarihler).isNotEmpty
            ? '${tarihOzeti(m.seciliTarihler)} TARİHLERİNDE'
            : '');
    final yer = turkceBuyukHarf(m.musabakaYeri.trim());
    final ad = turkceBuyukHarf(m.musabakaAdi.trim());

    final parcalar = <String>[];
    if (tOzet.isNotEmpty) parcalar.add(tOzet);
    if (yer.isNotEmpty) parcalar.add(yer);
    if (ad.isNotEmpty) {
      if (ad.endsWith('MÜSABAKALARI')) {
        parcalar.add('$ad/YARIŞMALARI');
      } else if (ad.contains('MÜSABAKALARI/YARIŞMALARI')) {
        parcalar.add(ad);
      } else {
        parcalar.add('$ad MÜSABAKALARI/YARIŞMALARI');
      }
    } else {
      parcalar.add('MÜSABAKALARI/YARIŞMALARI');
    }
    final ustBaslik = parcalar.join('  ');

    final List<HakemBordroSatiri> satirlar = [];
    double sumBrutUcret = 0, sumYuzde50 = 0, sumYol = 0, sumBrutTop = 0, sumDv = 0, sumNet = 0;

    if (hakemTarifeleri.isNotEmpty) {
      for (int i = 0; i < hakemKayitlari.length; i++) {
        final k = hakemKayitlari[i];
        final t = hakemTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => hakemTarifeleri.first,
        );
        final h = _hakemHesapla(
          kayit: k,
          tarife: t,
          damgaOraniBinde: damgaOraniBinde,
        );
        final HakemYolBilgisi? yol = hakemYolBilgisiGetir(
          kayitId: k.id,
          adSoyad: k.adSoyad,
        );
        final double yolTutar = yol?.toplamYolUcreti ?? 0.0;
        final double yuzde50Tutar = (yol != null && yolTutar > 0)
            ? yol.yuzdeElliTutari(h.birimBrut)
            : 0.0;
        sumBrutUcret = _yuvarlaKurusBelge(sumBrutUcret + h.birimBrut);
        sumYuzde50 = _yuvarlaKurusBelge(sumYuzde50 + yuzde50Tutar);
        sumYol = _yuvarlaKurusBelge(sumYol + yolTutar);
        sumBrutTop = _yuvarlaKurusBelge(sumBrutTop + h.toplamBrut);
        sumDv = _yuvarlaKurusBelge(sumDv + h.damgaVergisi);
        sumNet = _yuvarlaKurusBelge(sumNet + h.netEleGecen);

        satirlar.add(
          HakemBordroSatiri(
            siraNo: '${i + 1}',
            adiSoyadi: turkceBuyukHarf(k.adSoyad.trim()),
            tcKimlikNo: k.tcKimlikNo.trim(),
            iban: k.iban.trim().toUpperCase(),
            gorevi: seciliGorevMetni(k, t),
            gsbPersoneli:
                k.statusu == PersonelStatusu.gsbPersoneli ? 'EVET' : 'HAYIR',
            seans: '${k.seansSayisi}',
            brutUcret: paraFormatTr(h.birimBrut),
            yuzdeElli: yuzde50Tutar > 0 ? paraFormatTr(yuzde50Tutar) : '',
            yolUcreti: yol != null ? yol.formulMetni : '',
            brutToplam: paraFormatTr(h.toplamBrut),
            damgaVergisi: paraFormatTr(h.damgaVergisi),
            eleGecen: paraFormatTr(h.netEleGecen),
            imza: '',
          ),
        );
      }
    }

    final seciliImza =
        ((m.imzaYetkilisi as String?) ?? 'MÜSABAKA MÜDÜRÜ');
    final mudurHam = seciliImza == 'İL TEMSİLCİSİ'
        ? (((m.ilTemsilcisi as String?) ?? '').trim().isNotEmpty
            ? ((m.ilTemsilcisi as String?) ?? '').trim()
            : m.musabakaMuduru.trim())
        : m.musabakaMuduru.trim();
    final mudurAdBuyuk = turkceBuyukHarf(mudurHam);
    final saymanAdBuyuk = turkceBuyukHarf(m.musabakaSaymani.trim());

    final onayMetni =
        '$ustBaslik GÖREVLİ YUKARIDA ADI SOYADI YAZILI KİŞİLERİN İMZALARI KENDİLERİNE AİT OLUP, GÖREVLERİNİ YERİNE GETİRMİŞLERDİR.';

    return HakemBordroVerisi(
      ustBaslik: ustBaslik,
      altBaslik: 'GÖREV YAPAN HAKEM ÜCRET BORDROSU',
      satirlar: satirlar,
      toplamBrutUcret: paraFormatTr(sumBrutUcret),
      toplamYuzdeElli: sumYuzde50 > 0 ? paraFormatTr(sumYuzde50) : '',
      toplamYolUcreti: sumYol > 0 ? paraFormatTr(sumYol) : '',
      toplamBrutToplam: paraFormatTr(sumBrutTop),
      toplamDamgaVergisi: paraFormatTr(sumDv),
      toplamEleGecen: paraFormatTr(sumNet),
      onayMetni: onayMetni,
      solImzaAd: saymanAdBuyuk,
      solImzaUnvan: 'Müsabaka Saymanı',
      sagImzaAd: mudurAdBuyuk,
      sagImzaUnvan: seciliImza == 'İL TEMSİLCİSİ'
          ? 'İl Temsilcisi'
          : 'Müsabaka Müdürü',
    );
  }

  static Uint8List _hakemBordroXlsxOlustur(HakemBordroVerisi d) {
    final sheetRows = StringBuffer();
    final merges = <String>[
      'A1:O1',
      'A2:O2',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    String numOrStrCell(String ref, String val, int styleIdx) {
      final temiz = val.trim();
      if (temiz.isEmpty) {
        return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t></t></is></c>';
      }
      final numVal = paraCozTr(temiz);
      return '<c r="$ref" s="$styleIdx"><v>${numVal.toStringAsFixed(2)}</v></c>';
    }

    sheetRows.write('<row r="1" ht="36" customHeight="1">'
        '${strCell("A1", d.ustBaslik, 1)}'
        '<c r="B1" s="1"/><c r="C1" s="1"/><c r="D1" s="1"/><c r="E1" s="1"/><c r="F1" s="1"/><c r="G1" s="1"/><c r="H1" s="1"/><c r="I1" s="1"/><c r="J1" s="1"/><c r="K1" s="1"/><c r="L1" s="1"/><c r="M1" s="1"/><c r="N1" s="1"/><c r="O1" s="1"/>'
        '</row>');
    sheetRows.write('<row r="2" ht="24" customHeight="1">'
        '${strCell("A2", d.altBaslik, 2)}'
        '<c r="B2" s="2"/><c r="C2" s="2"/><c r="D2" s="2"/><c r="E2" s="2"/><c r="F2" s="2"/><c r="G2" s="2"/><c r="H2" s="2"/><c r="I2" s="2"/><c r="J2" s="2"/><c r="K2" s="2"/><c r="L2" s="2"/><c r="M2" s="2"/><c r="N2" s="2"/><c r="O2" s="2"/>'
        '</row>');
    sheetRows.write('<row r="3" ht="34" customHeight="1">'
        '${strCell("A3", "Sıra No", 3)}'
        '${strCell("B3", "Adı Soyadı", 3)}'
        '${strCell("C3", "T.C. KİMLİK NO", 3)}'
        '${strCell("D3", "IBAN", 3)}'
        '${strCell("E3", "Görevi", 3)}'
        '${strCell("F3", "GSB PERSONELİ\nEVET/HAYIR", 3)}'
        '${strCell("G3", "Seans", 3)}'
        '${strCell("H3", "Brüt\nÜcret", 3)}'
        '${strCell("I3", "%50", 3)}'
        '${strCell("J3", "Yol\nÜcreti", 3)}'
        '${strCell("K3", "Brüt\nToplam", 3)}'
        '${strCell("L3", "Damga\nVergisi", 3)}'
        '${strCell("M3", "Ele\nGeçen", 3)}'
        '${strCell("N3", "Alacaklının\nİmzası", 3)}'
        '${strCell("O3", "Sıra No", 3)}'
        '</row>');

    int r = 4;
    for (final s in d.satirlar) {
      final siraInt = int.tryParse(s.siraNo.trim());
      final seansInt = int.tryParse(s.seans.trim());
      final siraCell = siraInt != null
          ? '<v>$siraInt</v>'
          : '<is><t>${_xmlEscape(s.siraNo)}</t></is>';
      sheetRows.write('<row r="$r" ht="26" customHeight="1">'
          '<c r="A$r" s="4" ${siraInt == null ? 't="inlineStr"' : ''}>$siraCell</c>'
          '${strCell("B$r", s.adiSoyadi, 5)}'
          '${strCell("C$r", s.tcKimlikNo, 4)}'
          '${strCell("D$r", s.iban, 4)}'
          '${strCell("E$r", s.gorevi, 4)}'
          '${strCell("F$r", s.gsbPersoneli, 4)}'
          '${seansInt != null ? '<c r="G$r" s="4"><v>$seansInt</v></c>' : strCell("G$r", s.seans, 4)}'
          '${numOrStrCell("H$r", s.brutUcret, 6)}'
          '${numOrStrCell("I$r", s.yuzdeElli, 6)}'
          '${strCell("J$r", s.yolUcreti, 6)}'
          '${numOrStrCell("K$r", s.brutToplam, 6)}'
          '${numOrStrCell("L$r", s.damgaVergisi, 6)}'
          '${numOrStrCell("M$r", s.eleGecen, 8)}'
          '${strCell("N$r", s.imza, 4)}'
          '<c r="O$r" s="4" ${siraInt == null ? 't="inlineStr"' : ''}>$siraCell</c>'
          '</row>');
      r++;
    }

    final int topRow = r;
    merges.add('A$topRow:G$topRow');
    sheetRows.write('<row r="$topRow" ht="26" customHeight="1">'
        '${strCell("A$topRow", "TOPLAM", 7)}'
        '<c r="B$topRow" s="7"/><c r="C$topRow" s="7"/><c r="D$topRow" s="7"/><c r="E$topRow" s="7"/><c r="F$topRow" s="7"/><c r="G$topRow" s="7"/>'
        '${numOrStrCell("H$topRow", d.toplamBrutUcret, 8)}'
        '${numOrStrCell("I$topRow", d.toplamYuzdeElli, 8)}'
        '${numOrStrCell("J$topRow", d.toplamYolUcreti, 8)}'
        '${numOrStrCell("K$topRow", d.toplamBrutToplam, 8)}'
        '${numOrStrCell("L$topRow", d.toplamDamgaVergisi, 8)}'
        '${numOrStrCell("M$topRow", d.toplamEleGecen, 8)}'
        '${strCell("N$topRow", "", 8)}'
        '${strCell("O$topRow", "", 8)}'
        '</row>');
    r++;

    final int onayRow = r;
    merges.add('A$onayRow:O$onayRow');
    sheetRows.write('<row r="$onayRow" ht="26" customHeight="1">'
        '${strCell("A$onayRow", d.onayMetni, 9)}'
        '</row>');
    r += 2;

    final int adRow = r;
    merges.add('C$adRow:E$adRow');
    merges.add('L$adRow:N$adRow');
    sheetRows.write('<row r="$adRow" ht="22" customHeight="1">'
        '${strCell("C$adRow", d.solImzaAd, 10)}'
        '<c r="D$adRow" s="10"/><c r="E$adRow" s="10"/>'
        '${strCell("L$adRow", d.sagImzaAd, 10)}'
        '<c r="M$adRow" s="10"/><c r="N$adRow" s="10"/>'
        '</row>');
    r++;

    final int unvanRow = r;
    merges.add('C$unvanRow:E$unvanRow');
    merges.add('L$unvanRow:N$unvanRow');
    sheetRows.write('<row r="$unvanRow" ht="20" customHeight="1">'
        '${strCell("C$unvanRow", d.solImzaUnvan, 10)}'
        '<c r="D$unvanRow" s="10"/><c r="E$unvanRow" s="10"/>'
        '${strCell("L$unvanRow", d.sagImzaUnvan, 10)}'
        '<c r="M$unvanRow" s="10"/><c r="N$unvanRow" s="10"/>'
        '</row>');

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="7" customWidth="1"/>
    <col min="2" max="2" width="22" customWidth="1"/>
    <col min="3" max="3" width="14" customWidth="1"/>
    <col min="4" max="4" width="20" customWidth="1"/>
    <col min="5" max="5" width="13" customWidth="1"/>
    <col min="6" max="6" width="12" customWidth="1"/>
    <col min="7" max="7" width="7" customWidth="1"/>
    <col min="8" max="8" width="11" customWidth="1"/>
    <col min="9" max="9" width="9" customWidth="1"/>
    <col min="10" max="10" width="11" customWidth="1"/>
    <col min="11" max="11" width="12" customWidth="1"/>
    <col min="12" max="12" width="11" customWidth="1"/>
    <col min="13" max="13" width="12" customWidth="1"/>
    <col min="14" max="14" width="13" customWidth="1"/>
    <col min="15" max="15" width="7" customWidth="1"/>
  </cols>
  <sheetData>
    ${sheetRows.toString()}
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="landscape" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="#,##0.00"/>
  </numFmts>
  <fonts count="3">
    <font><sz val="10"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="10"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="12"/><name val="Arial"/><color rgb="FF000000"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="medium"><color auto="1"/></left>
      <right style="medium"><color auto="1"/></right>
      <top style="medium"><color auto="1"/></top>
      <bottom style="medium"><color auto="1"/></bottom>
      <diagonal/>
    </border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="11">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="164" fontId="1" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="HAKEM BORDROSU" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static PersonelBordroVerisi varsayilanPersonelBordroOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<BordroKaydi> personelKayitlari,
    required double damgaOraniBinde,
  }) {
    final m = musabakaBilgileri;
    final String tOzet = m.seciliTarihler.length == 1
        ? '${m.seciliTarihler.first.day.toString().padLeft(2, '0')}.${m.seciliTarihler.first.month.toString().padLeft(2, '0')}.${m.seciliTarihler.first.year} TARİHİNDE'
        : (tarihOzeti(m.seciliTarihler).isNotEmpty
            ? '${tarihOzeti(m.seciliTarihler)} TARİHLERİNDE'
            : '');
    final yer = turkceBuyukHarf(m.musabakaYeri.trim());
    final ad = turkceBuyukHarf(m.musabakaAdi.trim());

    final parcalar = <String>[];
    if (tOzet.isNotEmpty) parcalar.add(tOzet);
    if (yer.isNotEmpty) parcalar.add(yer);
    if (ad.isNotEmpty) {
      if (ad.endsWith('MÜSABAKALARI')) {
        parcalar.add('$ad/YARIŞMALARI');
      } else if (ad.contains('MÜSABAKALARI/YARIŞMALARI')) {
        parcalar.add(ad);
      } else {
        parcalar.add('$ad MÜSABAKALARI/YARIŞMALARI');
      }
    } else {
      parcalar.add('MÜSABAKALARI/YARIŞMALARI');
    }
    final ustBaslik = parcalar.join('  ');

    final List<PersonelBordroSatiri> satirlar = [];
    double sumBrutUcret = 0, sumYuzde50 = 0, sumYol = 0, sumBrutTop = 0, sumGv = 0, sumDv = 0, sumNet = 0;

    if (personelTarifeleri.isNotEmpty) {
      for (int i = 0; i < personelKayitlari.length; i++) {
        final k = personelKayitlari[i];
        final t = personelTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => personelTarifeleri.first,
        );
        final h = _personelHesapla(
          kayit: k,
          tarife: t,
          damgaOraniBinde: damgaOraniBinde,
        );
        final HakemYolBilgisi? yol = hakemYolBilgisiGetir(
          kayitId: k.id,
          adSoyad: k.adSoyad,
        );
        final double yolTutar = yol?.toplamYolUcreti ?? 0.0;
        final double yuzde50Tutar = (yol != null && yolTutar > 0)
            ? yol.yuzdeElliTutari(h.birimBrut)
            : 0.0;
        sumBrutUcret = _yuvarlaKurusBelge(sumBrutUcret + h.birimBrut);
        sumYuzde50 = _yuvarlaKurusBelge(sumYuzde50 + yuzde50Tutar);
        sumYol = _yuvarlaKurusBelge(sumYol + yolTutar);
        sumBrutTop = _yuvarlaKurusBelge(sumBrutTop + h.toplamBrut);
        sumGv = _yuvarlaKurusBelge(sumGv + h.gelirVergisi);
        sumDv = _yuvarlaKurusBelge(sumDv + h.damgaVergisi);
        sumNet = _yuvarlaKurusBelge(sumNet + h.netEleGecen);

        satirlar.add(
          PersonelBordroSatiri(
            siraNo: '${i + 1}',
            adiSoyadi: turkceBuyukHarf(k.adSoyad.trim()),
            tcKimlikNo: k.tcKimlikNo.trim(),
            gorevi: seciliGorevMetni(k, t),
            gsbPersoneli:
                k.statusu == PersonelStatusu.gsbPersoneli ? 'EVET' : 'HAYIR',
            seans: '${k.seansSayisi}',
            brutUcret: paraFormatTr(h.birimBrut),
            yuzdeElli: yuzde50Tutar > 0 ? paraFormatTr(yuzde50Tutar) : '',
            yolUcreti: yol != null ? yol.formulMetni : '',
            brutToplam: paraFormatTr(h.toplamBrut),
            gelirVergisi: paraFormatTr(h.gelirVergisi),
            damgaVergisi: paraFormatTr(h.damgaVergisi),
            eleGecen: paraFormatTr(h.netEleGecen),
            imza: '',
          ),
        );
      }
    }

    final seciliImza =
        ((m.imzaYetkilisi as String?) ?? 'MÜSABAKA MÜDÜRÜ');
    final mudurHam = seciliImza == 'İL TEMSİLCİSİ'
        ? (((m.ilTemsilcisi as String?) ?? '').trim().isNotEmpty
            ? ((m.ilTemsilcisi as String?) ?? '').trim()
            : m.musabakaMuduru.trim())
        : m.musabakaMuduru.trim();
    final mudurAdBuyuk = turkceBuyukHarf(mudurHam);
    final saymanAdBuyuk = turkceBuyukHarf(m.musabakaSaymani.trim());

    final onayMetni =
        '$ustBaslik GÖREVLİ YUKARIDA ADI SOYADI YAZILI KİŞİLERİN İMZALARI KENDİLERİNE AİT OLUP, GÖREVLERİNİ YERİNE GETİRMİŞLERDİR.';

    return PersonelBordroVerisi(
      ustBaslik: ustBaslik,
      altBaslik: 'GÖREV YAPAN PERSONEL ÜCRET BORDROSU',
      satirlar: satirlar,
      toplamBrutUcret: paraFormatTr(sumBrutUcret),
      toplamYuzdeElli: sumYuzde50 > 0 ? paraFormatTr(sumYuzde50) : '',
      toplamYolUcreti: sumYol > 0 ? paraFormatTr(sumYol) : '',
      toplamBrutToplam: paraFormatTr(sumBrutTop),
      toplamGelirVergisi: paraFormatTr(sumGv),
      toplamDamgaVergisi: paraFormatTr(sumDv),
      toplamEleGecen: paraFormatTr(sumNet),
      onayMetni: onayMetni,
      solImzaAd: saymanAdBuyuk,
      solImzaUnvan: 'Müsabaka Saymanı',
      sagImzaAd: mudurAdBuyuk,
      sagImzaUnvan: seciliImza == 'İL TEMSİLCİSİ'
          ? 'İl Temsilcisi'
          : 'Müsabaka Müdürü',
    );
  }

  static Uint8List _personelBordroXlsxOlustur(PersonelBordroVerisi d) {
    final sheetRows = StringBuffer();
    final merges = <String>[
      'A1:O1',
      'A2:O2',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    String numOrStrCell(String ref, String val, int styleIdx) {
      final temiz = val.trim();
      if (temiz.isEmpty) {
        return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t></t></is></c>';
      }
      final numVal = paraCozTr(temiz);
      return '<c r="$ref" s="$styleIdx"><v>${numVal.toStringAsFixed(2)}</v></c>';
    }

    sheetRows.write('<row r="1" ht="36" customHeight="1">'
        '${strCell("A1", d.ustBaslik, 1)}'
        '<c r="B1" s="1"/><c r="C1" s="1"/><c r="D1" s="1"/><c r="E1" s="1"/><c r="F1" s="1"/><c r="G1" s="1"/><c r="H1" s="1"/><c r="I1" s="1"/><c r="J1" s="1"/><c r="K1" s="1"/><c r="L1" s="1"/><c r="M1" s="1"/><c r="N1" s="1"/><c r="O1" s="1"/>'
        '</row>');
    sheetRows.write('<row r="2" ht="24" customHeight="1">'
        '${strCell("A2", d.altBaslik, 2)}'
        '<c r="B2" s="2"/><c r="C2" s="2"/><c r="D2" s="2"/><c r="E2" s="2"/><c r="F2" s="2"/><c r="G2" s="2"/><c r="H2" s="2"/><c r="I2" s="2"/><c r="J2" s="2"/><c r="K2" s="2"/><c r="L2" s="2"/><c r="M2" s="2"/><c r="N2" s="2"/><c r="O2" s="2"/>'
        '</row>');
    sheetRows.write('<row r="3" ht="32" customHeight="1">'
        '${strCell("A3", "Sıra No", 3)}'
        '${strCell("B3", "Adı Soyadı", 3)}'
        '${strCell("C3", "T.C. KİMLİK NO", 3)}'
        '${strCell("D3", "Görevi", 3)}'
        '${strCell("E3", "GSB PERSONELİ\nEVET/HAYIR", 3)}'
        '${strCell("F3", "Seans", 3)}'
        '${strCell("G3", "Brüt\nÜcret", 3)}'
        '${strCell("H3", "%50", 3)}'
        '${strCell("I3", "Yol\nÜcreti", 3)}'
        '${strCell("J3", "Brüt\nToplam", 3)}'
        '${strCell("K3", "Gelir\nVergisi", 3)}'
        '${strCell("L3", "Damga\nVergisi", 3)}'
        '${strCell("M3", "Ele\nGeçen", 3)}'
        '${strCell("N3", "Alacaklının\nİmzası", 3)}'
        '${strCell("O3", "Sıra No", 3)}'
        '</row>');

    int r = 4;
    for (final s in d.satirlar) {
      final siraInt = int.tryParse(s.siraNo.trim());
      final seansInt = int.tryParse(s.seans.trim());
      final siraCell = siraInt != null
          ? '<v>$siraInt</v>'
          : '<is><t>${_xmlEscape(s.siraNo)}</t></is>';
      sheetRows.write('<row r="$r" ht="26" customHeight="1">'
          '<c r="A$r" s="4" ${siraInt == null ? 't="inlineStr"' : ''}>$siraCell</c>'
          '${strCell("B$r", s.adiSoyadi, 5)}'
          '${strCell("C$r", s.tcKimlikNo, 4)}'
          '${strCell("D$r", s.gorevi, 4)}'
          '${strCell("E$r", s.gsbPersoneli, 4)}'
          '${seansInt != null ? '<c r="F$r" s="4"><v>$seansInt</v></c>' : strCell("F$r", s.seans, 4)}'
          '${numOrStrCell("G$r", s.brutUcret, 6)}'
          '${numOrStrCell("H$r", s.yuzdeElli, 6)}'
          '${numOrStrCell("I$r", s.yolUcreti, 6)}'
          '${numOrStrCell("J$r", s.brutToplam, 6)}'
          '${numOrStrCell("K$r", s.gelirVergisi, 6)}'
          '${numOrStrCell("L$r", s.damgaVergisi, 6)}'
          '${numOrStrCell("M$r", s.eleGecen, 6)}'
          '${strCell("N$r", s.imza, 4)}'
          '<c r="O$r" s="4" ${siraInt == null ? 't="inlineStr"' : ''}>$siraCell</c>'
          '</row>');
      r++;
    }

    final int topRow = r;
    merges.add('A$topRow:F$topRow');
    sheetRows.write('<row r="$topRow" ht="26" customHeight="1">'
        '${strCell("A$topRow", "TOPLAM", 7)}'
        '<c r="B$topRow" s="7"/><c r="C$topRow" s="7"/><c r="D$topRow" s="7"/><c r="E$topRow" s="7"/><c r="F$topRow" s="7"/>'
        '${numOrStrCell("G$topRow", d.toplamBrutUcret, 8)}'
        '${numOrStrCell("H$topRow", d.toplamYuzdeElli, 8)}'
        '${numOrStrCell("I$topRow", d.toplamYolUcreti, 8)}'
        '${numOrStrCell("J$topRow", d.toplamBrutToplam, 8)}'
        '${numOrStrCell("K$topRow", d.toplamGelirVergisi, 8)}'
        '${numOrStrCell("L$topRow", d.toplamDamgaVergisi, 8)}'
        '${numOrStrCell("M$topRow", d.toplamEleGecen, 8)}'
        '${strCell("N$topRow", "", 8)}'
        '${strCell("O$topRow", "", 8)}'
        '</row>');
    r++;

    final int onayRow = r;
    merges.add('A$onayRow:O$onayRow');
    sheetRows.write('<row r="$onayRow" ht="26" customHeight="1">'
        '${strCell("A$onayRow", d.onayMetni, 9)}'
        '</row>');
    r += 2;

    final int adRow = r;
    merges.add('C$adRow:E$adRow');
    merges.add('L$adRow:N$adRow');
    sheetRows.write('<row r="$adRow" ht="22" customHeight="1">'
        '${strCell("C$adRow", d.solImzaAd, 10)}'
        '<c r="D$adRow" s="10"/><c r="E$adRow" s="10"/>'
        '${strCell("L$adRow", d.sagImzaAd, 10)}'
        '<c r="M$adRow" s="10"/><c r="N$adRow" s="10"/>'
        '</row>');
    r++;

    final int unvanRow = r;
    merges.add('C$unvanRow:E$unvanRow');
    merges.add('L$unvanRow:N$unvanRow');
    sheetRows.write('<row r="$unvanRow" ht="20" customHeight="1">'
        '${strCell("C$unvanRow", d.solImzaUnvan, 10)}'
        '<c r="D$unvanRow" s="10"/><c r="E$unvanRow" s="10"/>'
        '${strCell("L$unvanRow", d.sagImzaUnvan, 10)}'
        '<c r="M$unvanRow" s="10"/><c r="N$unvanRow" s="10"/>'
        '</row>');

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="7" customWidth="1"/>
    <col min="2" max="2" width="22" customWidth="1"/>
    <col min="3" max="3" width="15" customWidth="1"/>
    <col min="4" max="4" width="15" customWidth="1"/>
    <col min="5" max="5" width="14" customWidth="1"/>
    <col min="6" max="6" width="8" customWidth="1"/>
    <col min="7" max="7" width="12" customWidth="1"/>
    <col min="8" max="8" width="10" customWidth="1"/>
    <col min="9" max="9" width="11" customWidth="1"/>
    <col min="10" max="10" width="13" customWidth="1"/>
    <col min="11" max="11" width="12" customWidth="1"/>
    <col min="12" max="12" width="12" customWidth="1"/>
    <col min="13" max="13" width="13" customWidth="1"/>
    <col min="14" max="14" width="14" customWidth="1"/>
    <col min="15" max="15" width="7" customWidth="1"/>
  </cols>
  <sheetData>
    ${sheetRows.toString()}
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="landscape" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="#,##0.00"/>
  </numFmts>
  <fonts count="3">
    <font><sz val="10"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="10"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="12"/><name val="Arial"/><color rgb="FF000000"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="medium"><color auto="1"/></left>
      <right style="medium"><color auto="1"/></right>
      <top style="medium"><color auto="1"/></top>
      <bottom style="medium"><color auto="1"/></bottom>
      <diagonal/>
    </border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="11">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="164" fontId="1" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="PERSONEL BORDROSU" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static SozlesmeliBordroVerisi varsayilanSozlesmeliBordroOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> sozlesmeliKayitlari,
  }) {
    final m = musabakaBilgileri;
    final String tOzet = m.seciliTarihler.length == 1
        ? '${m.seciliTarihler.first.day.toString().padLeft(2, '0')}.${m.seciliTarihler.first.month.toString().padLeft(2, '0')}.${m.seciliTarihler.first.year} TARİHİNDE'
        : (tarihOzeti(m.seciliTarihler).isNotEmpty
            ? '${tarihOzeti(m.seciliTarihler)} TARİHLERİNDE'
            : '');
    final yer = turkceBuyukHarf(m.musabakaYeri.trim());
    final ad = turkceBuyukHarf(m.musabakaAdi.trim());

    final parcalar = <String>[];
    if (tOzet.isNotEmpty) parcalar.add(tOzet);
    if (yer.isNotEmpty) parcalar.add(yer);
    if (ad.isNotEmpty) {
      if (ad.endsWith('MÜSABAKALARI')) {
        parcalar.add('$ad/YARIŞMALARI');
      } else if (ad.contains('MÜSABAKALARI/YARIŞMALARI')) {
        parcalar.add(ad);
      } else {
        parcalar.add('$ad MÜSABAKALARI/YARIŞMALARI');
      }
    } else {
      parcalar.add('MÜSABAKALARI/YARIŞMALARI');
    }
    final ustBaslik = parcalar.join('  ');

    final List<SozlesmeliBordroSatiri> satirlar = [];
    int toplamSeansSayisi = 0;
    double toplamBrutDeger = 0.0;

    if (sozlesmeliTarifeleri.isNotEmpty) {
      for (int i = 0; i < sozlesmeliKayitlari.length; i++) {
        final k = sozlesmeliKayitlari[i];
        final t = sozlesmeliTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => sozlesmeliTarifeleri.first,
        );
        final h = sozlesmeliSatirHesapla(kayit: k, tarife: t);
        toplamSeansSayisi += k.seansSayisi;
        toplamBrutDeger = _yuvarlaKurusBelge(toplamBrutDeger + h.toplamBrut);
        final unvanMetni = kayitUnvaniGetir(
          kayitId: k.id,
          adSoyad: k.adSoyad,
          varsayilan: t.unvan,
        );
        satirlar.add(
          SozlesmeliBordroSatiri(
            siraNo: '${i + 1}',
            adiSoyadi: turkceBuyukHarf(k.adSoyad.trim()),
            tcKimlikNo: k.tcKimlikNo.trim(),
            gorevYaptigiTarih: tOzet,
            unvani: unvanMetni,
            gorevi: seciliGorevMetni(k, t),
            seans: '${k.seansSayisi}',
            brutUcret: paraFormatTr(h.toplamBrut),
            imza: '',
          ),
        );
      }
    }

    final seciliImza =
        ((m.imzaYetkilisi as String?) ?? 'MÜSABAKA MÜDÜRÜ');
    final mudurHam = seciliImza == 'İL TEMSİLCİSİ'
        ? (((m.ilTemsilcisi as String?) ?? '').trim().isNotEmpty
            ? ((m.ilTemsilcisi as String?) ?? '').trim()
            : m.musabakaMuduru.trim())
        : m.musabakaMuduru.trim();
    final solImzaAd = turkceBuyukHarf(mudurHam);
    final sagImzaAd = turkceBuyukHarf(m.musabakaSaymani.trim());

    final onayMetni =
        '$ustBaslik GÖREVLİ YUKARIDA ADI SOYADI YAZILI KİŞİLERİN İMZALARI KENDİLERİNE AİT OLUP, GÖREVLERİNİ YERİNE GETİRMİŞLERDİR.';

    return SozlesmeliBordroVerisi(
      ustBaslik: ustBaslik,
      altBaslik: 'GÖREV YAPAN 4/B SÖZLEŞMELİ PERSONEL GÖREVLENDİRME BORDROSU',
      satirlar: satirlar,
      toplamSeans: '$toplamSeansSayisi',
      toplamBrutUcret: paraFormatTr(toplamBrutDeger),
      onayMetni: onayMetni,
      solImzaAd: sagImzaAd,
      solImzaUnvan: 'Müsabaka Saymanı',
      sagImzaAd: solImzaAd,
      sagImzaUnvan: seciliImza == 'İL TEMSİLCİSİ'
          ? 'İl Temsilcisi'
          : 'Müsabaka Müdürü',
    );
  }

  /// Sozlesmeli Personel Bordrosu icin gorseldeki resmi tablo duzeninde XLSX uretir.
  static Uint8List _sozlesmeliBordroXlsxOlustur(SozlesmeliBordroVerisi d) {
    final sheetRows = StringBuffer();
    final merges = <String>[
      'A1:I1',
      'A2:I2',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    String numOrStrCell(String ref, String val, int styleIdx) {
      final temiz = val.trim();
      if (temiz.isEmpty) {
        return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t></t></is></c>';
      }
      final numVal = paraCozTr(temiz);
      return '<c r="$ref" s="$styleIdx"><v>${numVal.toStringAsFixed(2)}</v></c>';
    }

    sheetRows.write('<row r="1" ht="36" customHeight="1">'
        '${strCell("A1", d.ustBaslik, 1)}'
        '<c r="B1" s="1"/><c r="C1" s="1"/><c r="D1" s="1"/><c r="E1" s="1"/><c r="F1" s="1"/><c r="G1" s="1"/><c r="H1" s="1"/><c r="I1" s="1"/>'
        '</row>');
    sheetRows.write('<row r="2" ht="24" customHeight="1">'
        '${strCell("A2", d.altBaslik, 2)}'
        '<c r="B2" s="2"/><c r="C2" s="2"/><c r="D2" s="2"/><c r="E2" s="2"/><c r="F2" s="2"/><c r="G2" s="2"/><c r="H2" s="2"/><c r="I2" s="2"/>'
        '</row>');
    sheetRows.write('<row r="3" ht="28" customHeight="1">'
        '${strCell("A3", "SIRA NO", 3)}'
        '${strCell("B3", "ADI SOYADI", 3)}'
        '${strCell("C3", "T.C.KİMLİK NO", 4)}'
        '${strCell("D3", "GÖREV YAPTIĞI TARİH", 3)}'
        '${strCell("E3", "UNVAN", 3)}'
        '${strCell("F3", "GÖREVİ", 3)}'
        '${strCell("G3", "SEANS", 3)}'
        '${strCell("H3", "BRÜT ÜCRET", 3)}'
        '${strCell("I3", "İMZA", 3)}'
        '</row>');

    int r = 4;
    for (final s in d.satirlar) {
      final siraInt = int.tryParse(s.siraNo.trim());
      final seansInt = int.tryParse(s.seans.trim());
      sheetRows.write('<row r="$r" ht="28" customHeight="1">'
          '${siraInt != null ? '<c r="A$r" s="5"><v>$siraInt</v></c>' : strCell("A$r", s.siraNo, 5)}'
          '${strCell("B$r", s.adiSoyadi, 5)}'
          '${strCell("C$r", s.tcKimlikNo, 5)}'
          '${strCell("D$r", s.gorevYaptigiTarih, 5)}'
          '${strCell("E$r", s.unvani, 5)}'
          '${strCell("F$r", s.gorevi, 5)}'
          '${seansInt != null ? '<c r="G$r" s="5"><v>$seansInt</v></c>' : strCell("G$r", s.seans, 5)}'
          '${numOrStrCell("H$r", s.brutUcret, 6)}'
          '${strCell("I$r", s.imza, 5)}'
          '</row>');
      r++;
    }

    final int topRow = r;
    merges.add('A$topRow:F$topRow');
    final topSeansInt = int.tryParse(d.toplamSeans.trim());
    sheetRows.write('<row r="$topRow" ht="24" customHeight="1">'
        '${strCell("A$topRow", "TOPLAM", 7)}'
        '<c r="B$topRow" s="7"/><c r="C$topRow" s="7"/><c r="D$topRow" s="7"/><c r="E$topRow" s="7"/><c r="F$topRow" s="7"/>'
        '${topSeansInt != null ? '<c r="G$topRow" s="8"><v>$topSeansInt</v></c>' : strCell("G$topRow", d.toplamSeans, 8)}'
        '${numOrStrCell("H$topRow", d.toplamBrutUcret, 6)}'
        '${strCell("I$topRow", "", 8)}'
        '</row>');
    r++;

    final int onayRow = r;
    merges.add('A$onayRow:I$onayRow');
    sheetRows.write('<row r="$onayRow" ht="28" customHeight="1">'
        '${strCell("A$onayRow", d.onayMetni, 9)}'
        '</row>');
    r += 2;

    final int adRow = r;
    merges.add('B$adRow:C$adRow');
    merges.add('H$adRow:I$adRow');
    sheetRows.write('<row r="$adRow" ht="22" customHeight="1">'
        '${strCell("B$adRow", d.solImzaAd, 10)}'
        '<c r="C$adRow" s="10"/>'
        '${strCell("H$adRow", d.sagImzaAd, 10)}'
        '<c r="I$adRow" s="10"/>'
        '</row>');
    r++;

    final int unvanRow = r;
    merges.add('B$unvanRow:C$unvanRow');
    merges.add('H$unvanRow:I$unvanRow');
    sheetRows.write('<row r="$unvanRow" ht="20" customHeight="1">'
        '${strCell("B$unvanRow", d.solImzaUnvan, 11)}'
        '<c r="C$unvanRow" s="11"/>'
        '${strCell("H$unvanRow", d.sagImzaUnvan, 11)}'
        '<c r="I$unvanRow" s="11"/>'
        '</row>');

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="8" customWidth="1"/>
    <col min="2" max="2" width="24" customWidth="1"/>
    <col min="3" max="3" width="18" customWidth="1"/>
    <col min="4" max="4" width="22" customWidth="1"/>
    <col min="5" max="5" width="22" customWidth="1"/>
    <col min="6" max="6" width="18" customWidth="1"/>
    <col min="7" max="7" width="10" customWidth="1"/>
    <col min="8" max="8" width="16" customWidth="1"/>
    <col min="9" max="9" width="16" customWidth="1"/>
  </cols>
  <sheetData>
    ${sheetRows.toString()}
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="landscape" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="#,##0.00"/>
  </numFmts>
  <fonts count="4">
    <font><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="12"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="medium"><color auto="1"/></left>
      <right style="medium"><color auto="1"/></right>
      <top style="medium"><color auto="1"/></top>
      <bottom style="medium"><color auto="1"/></bottom>
      <diagonal/>
    </border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="12">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="3" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="SÖZLEŞMELİ PERSONEL BORDROSU" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static PersonelHakemTopluIcmalVerisi varsayilanTopluIcmalOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required double damgaOraniBinde,
  }) {
    final m = musabakaBilgileri;
    final tOzet = tarihOzeti(m.seciliTarihler);
    final tKisa = tarihIcmalKisa(m.seciliTarihler);
    final yer = turkceBuyukHarf(m.musabakaYeri.trim());
    final ad = turkceBuyukHarf(m.musabakaAdi.trim());

    final parcalar = <String>[];
    if (tOzet.isNotEmpty) parcalar.add('$tOzet TARİHLERİNDE');
    if (yer.isNotEmpty) parcalar.add(yer);
    if (ad.isNotEmpty) {
      if (ad.endsWith('MÜSABAKALARI')) {
        parcalar.add('$ad/YARIŞMALARI');
      } else if (ad.contains('MÜSABAKALARI/YARIŞMALARI')) {
        parcalar.add(ad);
      } else {
        parcalar.add('$ad MÜSABAKALARI/YARIŞMALARI');
      }
    } else {
      parcalar.add('MÜSABAKALARI/YARIŞMALARI');
    }
    parcalar.add('GÖREV YAPAN PERSONEL, HAKEM VE DİĞER PERSONEL ÜCRET İCMALİ');
    final tamBaslik = parcalar.join(' ');

    final List<TopluIcmalSatiri> satirlar = [];
    int sira = 1;
    double genelNetToplam = 0.0;

    if (hakemTarifeleri.isNotEmpty) {
      for (final k in hakemKayitlari) {
        final t = hakemTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => hakemTarifeleri.first,
        );
        final h = _hakemHesapla(
          kayit: k,
          tarife: t,
          damgaOraniBinde: damgaOraniBinde,
        );
        genelNetToplam = _yuvarlaKurusBelge(genelNetToplam + h.netEleGecen);
        final netStr = paraFormatTr(h.netEleGecen);
        satirlar.add(
          TopluIcmalSatiri(
            siraNo: '${sira++}',
            adSoyad: turkceBuyukHarf(k.adSoyad.trim()),
            gorevi: seciliGorevMetni(k, t),
            tutar1: netStr,
            tutar2: netStr,
          ),
        );
      }
    }

    if (personelTarifeleri.isNotEmpty) {
      for (final k in personelKayitlari) {
        final t = personelTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => personelTarifeleri.first,
        );
        final h = _personelHesapla(
          kayit: k,
          tarife: t,
          damgaOraniBinde: damgaOraniBinde,
        );
        genelNetToplam = _yuvarlaKurusBelge(genelNetToplam + h.netEleGecen);
        final netStr = paraFormatTr(h.netEleGecen);
        satirlar.add(
          TopluIcmalSatiri(
            siraNo: '${sira++}',
            adSoyad: turkceBuyukHarf(k.adSoyad.trim()),
            gorevi: seciliGorevMetni(k, t),
            tutar1: netStr,
            tutar2: netStr,
          ),
        );
      }
    }

    final toplamStr = paraFormatTr(genelNetToplam);

    return PersonelHakemTopluIcmalVerisi(
      ustBaslik: tamBaslik,
      musabakaTarihi: tKisa,
      satirlar: satirlar,
      toplamTutar1: toplamStr,
      toplamTutar2: toplamStr,
      saymanAdi: turkceBuyukHarf(m.musabakaSaymani.trim()),
      saymanUnvani: 'MÜSABAKA SAYMANI',
    );
  }

  /// Personel-Hakem Toplu Icmal icin gorseldeki resmi tablo duzeninde XLSX uretir.
  static Uint8List _topluIcmalXlsxOlustur(PersonelHakemTopluIcmalVerisi d) {
    final sheetRows = StringBuffer();
    final merges = <String>[
      'A1:E1',
      'A2:A3',
      'B2:B3',
      'C2:C3',
      'E2:E3',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    String numOrStrCell(String ref, String val, int styleIdx) {
      final temiz = val.trim();
      if (temiz.isEmpty) {
        return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t></t></is></c>';
      }
      final numVal = paraCozTr(temiz);
      return '<c r="$ref" s="$styleIdx"><v>${numVal.toStringAsFixed(2)}</v></c>';
    }

    // Satir 1: Ust Cerceveli Baslik
    sheetRows.write('<row r="1" ht="56" customHeight="1">'
        '${strCell("A1", d.ustBaslik, 1)}'
        '<c r="B1" s="1"/><c r="C1" s="1"/><c r="D1" s="1"/><c r="E1" s="1"/>'
        '</row>');

    // Satir 2-3: Tablo Basliklari (D2: TARIH, D3: <musabakaTarihi>)
    sheetRows.write('<row r="2" ht="22" customHeight="1">'
        '${strCell("A2", "Sıra No", 2)}'
        '${strCell("B2", "AD SOYAD", 2)}'
        '${strCell("C2", "GÖREVİ", 2)}'
        '${strCell("D2", "TARİH", 2)}'
        '${strCell("E2", "TOPLAM TUTAR", 2)}'
        '</row>');
    sheetRows.write('<row r="3" ht="22" customHeight="1">'
        '<c r="A3" s="2"/><c r="B3" s="2"/><c r="C3" s="2"/>'
        '${strCell("D3", d.musabakaTarihi, 2)}'
        '<c r="E3" s="2"/>'
        '</row>');

    int r = 4;
    for (final s in d.satirlar) {
      final siraInt = int.tryParse(s.siraNo.trim());
      final siraXml = siraInt != null
          ? '<c r="A$r" s="3"><v>$siraInt</v></c>'
          : strCell("A$r", s.siraNo, 3);
      sheetRows.write('<row r="$r" ht="24" customHeight="1">'
          '$siraXml'
          '${strCell("B$r", s.adSoyad, 4)}'
          '${strCell("C$r", s.gorevi, 3)}'
          '${numOrStrCell("D$r", s.tutar1, 5)}'
          '${numOrStrCell("E$r", s.tutar2, 5)}'
          '</row>');
      r++;
    }

    // TOPLAM satiri (A..C birlesik, D ve E toplam tutarlar)
    merges.add('A$r:C$r');
    sheetRows.write('<row r="$r" ht="26" customHeight="1">'
        '${strCell("A$r", "TOPLAM", 6)}'
        '<c r="B$r" s="6"/><c r="C$r" s="6"/>'
        '${numOrStrCell("D$r", d.toplamTutar1, 5)}'
        '${numOrStrCell("E$r", d.toplamTutar2, 5)}'
        '</row>');
    r++;

    // Bos satir + Musabaka Saymani imza blogu (D..E birlesik)
    sheetRows.write('<row r="$r" ht="16" customHeight="1"/>');
    r++;
    merges.add('D$r:E$r');
    sheetRows.write('<row r="$r" ht="22" customHeight="1">'
        '${strCell("D$r", d.saymanAdi, 7)}'
        '<c r="E$r" s="7"/>'
        '</row>');
    r++;
    merges.add('D$r:E$r');
    sheetRows.write('<row r="$r" ht="22" customHeight="1">'
        '${strCell("D$r", d.saymanUnvani, 7)}'
        '<c r="E$r" s="7"/>'
        '</row>');

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="9" customWidth="1"/>
    <col min="2" max="2" width="32" customWidth="1"/>
    <col min="3" max="3" width="18" customWidth="1"/>
    <col min="4" max="4" width="18" customWidth="1"/>
    <col min="5" max="5" width="18" customWidth="1"/>
  </cols>
  <sheetData>
    ${sheetRows.toString()}
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="portrait" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="#,##0.00"/>
  </numFmts>
  <fonts count="3">
    <font><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="12"/><name val="Arial"/><color rgb="FF000000"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="medium"><color auto="1"/></left>
      <right style="medium"><color auto="1"/></right>
      <top style="medium"><color auto="1"/></top>
      <bottom style="medium"><color auto="1"/></bottom>
      <diagonal/>
    </border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="8">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="164" fontId="2" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="PERSONEL-HAKEM TOPLU İCMAL" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static BordroIcmaliVerisi varsayilanBordroIcmaliOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required double damgaOraniBinde,
  }) {
    final m = musabakaBilgileri;
    final tOzet = tarihOzeti(m.seciliTarihler);
    final tKisa = tarihIcmalKisa(m.seciliTarihler);
    final yer = turkceBuyukHarf(m.musabakaYeri.trim());
    final ad = turkceBuyukHarf(m.musabakaAdi.trim());

    final parcalar = <String>[];
    if (tOzet.isNotEmpty) parcalar.add('$tOzet TARİHLERİNDE');
    if (yer.isNotEmpty) parcalar.add(yer);
    if (ad.isNotEmpty) {
      if (ad.endsWith('MÜSABAKALARI')) {
        parcalar.add('$ad/YARIŞMALARI');
      } else if (ad.contains('MÜSABAKALARI/YARIŞMALARI')) {
        parcalar.add(ad);
      } else {
        parcalar.add('$ad MÜSABAKALARI/YARIŞMALARI');
      }
    } else {
      parcalar.add('MÜSABAKALARI/YARIŞMALARI');
    }
    final ustSatirBaslik = parcalar.join(' ');

    double pBrut = 0, pGv = 0, pDv = 0, pNet = 0;
    if (personelTarifeleri.isNotEmpty) {
      for (final k in personelKayitlari) {
        final t = personelTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => personelTarifeleri.first,
        );
        final h = _personelHesapla(
          kayit: k,
          tarife: t,
          damgaOraniBinde: damgaOraniBinde,
        );
        pBrut = _yuvarlaKurusBelge(pBrut + h.toplamBrut);
        pGv = _yuvarlaKurusBelge(pGv + h.gelirVergisi);
        pDv = _yuvarlaKurusBelge(pDv + h.damgaVergisi);
        pNet = _yuvarlaKurusBelge(pNet + h.netEleGecen);
      }
    }

    double hBrut = 0, hDv = 0, hNet = 0;
    if (hakemTarifeleri.isNotEmpty) {
      for (final k in hakemKayitlari) {
        final t = hakemTarifeleri.firstWhere(
          (x) => x.id == k.tarifeId,
          orElse: () => hakemTarifeleri.first,
        );
        final h = _hakemHesapla(
          kayit: k,
          tarife: t,
          damgaOraniBinde: damgaOraniBinde,
        );
        hBrut = _yuvarlaKurusBelge(hBrut + h.toplamBrut);
        hDv = _yuvarlaKurusBelge(hDv + h.damgaVergisi);
        hNet = _yuvarlaKurusBelge(hNet + h.netEleGecen);
      }
    }

    final topBrut = _yuvarlaKurusBelge(pBrut + hBrut);
    final topGv = _yuvarlaKurusBelge(pGv);
    final topDv = _yuvarlaKurusBelge(pDv + hDv);
    final topNet = _yuvarlaKurusBelge(pNet + hNet);

    return BordroIcmaliVerisi(
      kirmiziBaslikKismi: ustSatirBaslik,
      siyahBaslikKismi: 'BORDRO İCMALİ',
      musabakaTarihi: tKisa,
      personelBrut: paraFormatTr(pBrut),
      personelGelirVergisi: pGv == 0 ? '' : paraFormatTr(pGv),
      personelDamgaVergisi: paraFormatTr(pDv),
      personelNetOdenen: paraFormatTr(pNet),
      hakemBrut: paraFormatTr(hBrut),
      hakemGelirVergisi: '',
      hakemDamgaVergisi: paraFormatTr(hDv),
      hakemNetOdenen: paraFormatTr(hNet),
      toplamBrut: paraFormatTr(topBrut),
      toplamGelirVergisi: topGv == 0 ? '' : paraFormatTr(topGv),
      toplamDamgaVergisi: paraFormatTr(topDv),
      toplamNetOdenen: paraFormatTr(topNet),
      saymanAdi: turkceBuyukHarf(m.musabakaSaymani.trim()),
      saymanUnvani: 'Müsabaka Saymanı',
    );
  }

  /// Bordro Icmali icin gorseldeki resmi tablo duzeninde XLSX uretir.
  static Uint8List _bordroIcmaliXlsxOlustur(BordroIcmaliVerisi d) {
    final merges = <String>[
      'B2:G2',
      'C5:C6',
      'B7:C7',
      'F9:G9',
      'F10:G10',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    String numOrStrCell(String ref, String val, int styleIdx) {
      final temiz = val.trim();
      if (temiz.isEmpty) {
        return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t></t></is></c>';
      }
      final numVal = paraCozTr(temiz);
      return '<c r="$ref" s="$styleIdx"><v>${numVal.toStringAsFixed(2)}</v></c>';
    }

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final tamBaslik = '${d.kirmiziBaslikKismi} ${d.siyahBaslikKismi}';

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="3" customWidth="1"/>
    <col min="2" max="2" width="22" customWidth="1"/>
    <col min="3" max="3" width="22" customWidth="1"/>
    <col min="4" max="4" width="18" customWidth="1"/>
    <col min="5" max="5" width="18" customWidth="1"/>
    <col min="6" max="6" width="18" customWidth="1"/>
    <col min="7" max="7" width="18" customWidth="1"/>
  </cols>
  <sheetData>
    <row r="2" ht="54" customHeight="1">
      ${strCell("B2", tamBaslik, 1)}
      <c r="C2" s="1"/><c r="D2" s="1"/><c r="E2" s="1"/><c r="F2" s="1"/><c r="G2" s="1"/>
    </row>
    <row r="3" ht="14" customHeight="1"/>
    <row r="4" ht="42" customHeight="1">
      ${strCell("B4", "Görevin Nevi", 2)}
      ${strCell("C4", "Müsabaka Tarihi", 2)}
      ${strCell("D4", "Brüt Toplam", 2)}
      ${strCell("E4", "Gelir Vergisi", 2)}
      ${strCell("F4", "Damga Vergisi", 2)}
      ${strCell("G4", "Net Ödenen", 2)}
    </row>
    <row r="5" ht="46" customHeight="1">
      ${strCell("B5", "Personel Ücreti", 3)}
      ${strCell("C5", d.musabakaTarihi, 4)}
      ${numOrStrCell("D5", d.personelBrut, 5)}
      ${numOrStrCell("E5", d.personelGelirVergisi, 5)}
      ${numOrStrCell("F5", d.personelDamgaVergisi, 5)}
      ${numOrStrCell("G5", d.personelNetOdenen, 6)}
    </row>
    <row r="6" ht="46" customHeight="1">
      ${strCell("B6", "Hakem Tazminatı", 3)}
      <c r="C6" s="4"/>
      ${numOrStrCell("D6", d.hakemBrut, 5)}
      ${numOrStrCell("E6", d.hakemGelirVergisi, 5)}
      ${numOrStrCell("F6", d.hakemDamgaVergisi, 5)}
      ${numOrStrCell("G6", d.hakemNetOdenen, 5)}
    </row>
    <row r="7" ht="28" customHeight="1">
      ${strCell("B7", "TOPLAM", 7)}
      <c r="C7" s="7"/>
      ${numOrStrCell("D7", d.toplamBrut, 6)}
      ${numOrStrCell("E7", d.toplamGelirVergisi, 6)}
      ${numOrStrCell("F7", d.toplamDamgaVergisi, 6)}
      ${numOrStrCell("G7", d.toplamNetOdenen, 6)}
    </row>
    <row r="8" ht="18" customHeight="1"/>
    <row r="9" ht="22" customHeight="1">
      ${strCell("F9", d.saymanAdi, 2)}
      ${strCell("G9", "", 2)}
    </row>
    <row r="10" ht="20" customHeight="1">
      ${strCell("F10", d.saymanUnvani, 2)}
      ${strCell("G10", "", 2)}
    </row>
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="landscape" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="#,##0.00"/>
  </numFmts>
  <fonts count="5">
    <font><sz val="11"/><name val="Arial"/><color theme="1"/></font>
    <font><b/><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="11"/><name val="Arial"/><color theme="1"/></font>
    <font><sz val="11"/><name val="Arial"/><color rgb="FF000000"/></font>
    <font><b/><sz val="12"/><name val="Arial"/><color theme="1"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="medium"><color auto="1"/></left>
      <right style="medium"><color auto="1"/></right>
      <top style="medium"><color auto="1"/></top>
      <bottom style="medium"><color auto="1"/></bottom>
      <diagonal/>
    </border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="8">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
    <xf numFmtId="0" fontId="1" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="left"/></xf>
    <xf numFmtId="0" fontId="3" fillId="0" borderId="2" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="164" fontId="2" fillId="0" borderId="2" applyNumberFormat="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" horizontal="right"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="BORDRO İCMALİ" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static IlTemsilcisiDilekceVerisi varsayilanDilekceOlustur(
      MusabakaBilgileri m) {
    final String tarihStr = tarihOzeti(m.seciliTarihler);
    final String birimGirisi = m.musabakaBirimi.trim();
    final String kurumGirisi = ((m.kurumVeBirim as String?) ?? '').trim();
    final String ustMakam = kurumGirisi.isNotEmpty
        ? kurumGirisi.split('\n').first.trim()
        : 'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE';
    String ekMetin = '';
    if (kurumGirisi.contains('\n')) {
      final altSatir = kurumGirisi.split('\n').sublist(1).join(' ').trim();
      ekMetin = altSatir.replaceAll('(', '').replaceAll(')', '').trim();
    }
    if (ekMetin.isEmpty && birimGirisi.isNotEmpty) {
      ekMetin = birimGirisi;
    }
    final String parantezBirim = ekMetin.isNotEmpty ? '($ekMetin)' : '()';
    final String bransGirisi =
        turkceBasHarflerBuyuk(((m.brans as String?) ?? '').trim());
    final String bransMetni =
        bransGirisi.isNotEmpty ? '$bransGirisi branşı' : 'branşı';
    final String musabakaAdiBasHarf =
        turkceBasHarflerBuyuk(m.musabakaAdi.trim());
    final String musabakaYeriBasHarf =
        turkceBasHarflerBuyuk(m.musabakaYeri.trim());
    final String seciliImza =
        ((m.imzaYetkilisi as String?) ?? 'MÜSABAKA MÜDÜRÜ');
    final String unvanMetni =
        seciliImza == 'İL TEMSİLCİSİ' ? 'İL TEMSİLCİSİ' : 'MÜSABAKA MÜDÜRÜ';
    final String imzaAdHam = seciliImza == 'İL TEMSİLCİSİ'
        ? (((m.ilTemsilcisi as String?) ?? '').trim())
        : m.musabakaMuduru.trim();
    final String imzaAdBuyuk = turkceBuyukHarf(imzaAdHam);

    final String makam =
        'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE\n$parantezBirim';

    final String metin =
        '           2026-2027 programında yer alan $bransMetni için $tarihStr tarihlerinde itibari ile $musabakaAdiBasHarf $musabakaYeriBasHarf yapılmış olup; Hakemler aşağıda belirtilen tabloda gün ve saatlerde görev yapmışlardır.\n'
        '           Hakemlik tazminatlarının Gençlik ve Spor Hizmetleri Uygulamasında görevlendirileceklere Ödenecek Ücretlerle İlgili Esaslar Genelgesinde belirtilen ilgili ücret tablosu üzerinden tahakkuk ettirilerek, görevli hakemlere ödenmesi hususunda müsaadelerinizi arz ederim.';

    final List<DateTime> siraliTarihler = List<DateTime>.from(m.seciliTarihler)
      ..sort((a, b) => a.compareTo(b));

    final List<DilekceGunSatiri> satirlar = [];
    for (final d in siraliTarihler) {
      final t =
          '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
      satirlar.add(DilekceGunSatiri(tarih: t, baslamaSaati: '', bitisSaati: ''));
    }
    satirlar.add(DilekceGunSatiri(tarih: '', baslamaSaati: '', bitisSaati: ''));

    return IlTemsilcisiDilekceVerisi(
      makamBasligi: makam,
      dilekceMetni: metin,
      mudurUnvani: unvanMetni,
      mudurAdi: imzaAdBuyuk,
      gunSatirlari: satirlar,
    );
  }

  /// Il Temsilcisi Dilekcesi icin resmi evrak duzeninde (A4 dikey, birlesik hucreli) XLSX uretir.
  static Uint8List _dilekceXlsxOlustur(IlTemsilcisiDilekceVerisi d) {
    final sheetRows = StringBuffer();
    final merges = <String>[
      'B2:G2',
      'B4:G4',
      'F6:G6',
      'F7:G7',
      'C9:E9',
    ];

    String strCell(String ref, String val, int styleIdx) {
      return '<c r="$ref" s="$styleIdx" t="inlineStr"><is><t xml:space="preserve">${_xmlEscape(val)}</t></is></c>';
    }

    // Satir 2: Makam Basligi (Ortalanmis, kalin, kenarliksiz - stil 4)
    sheetRows.write('<row r="2" ht="36" customHeight="1">${strCell("B2", d.makamBasligi, 4)}</row>');
    // Satir 4: Dilekce Metni (Metin kaydirmali, ustten hizali, kenarliksiz - stil 5)
    final int metinSatirTahmini = (d.dilekceMetni.length / 75).ceil() + 3;
    final double metinYukseklik = (metinSatirTahmini * 18.0).clamp(110.0, 260.0);
    sheetRows.write('<row r="4" ht="${metinYukseklik.toStringAsFixed(0)}" customHeight="1">${strCell("B4", d.dilekceMetni, 5)}</row>');
    // Satir 6-7: Musabaka Muduru Imza Blogu (Ortalanmis, kenarliksiz - stil 6 ve 7)
    sheetRows.write('<row r="6" ht="20" customHeight="1">${strCell("F6", d.mudurUnvani, 6)}</row>');
    sheetRows.write('<row r="7" ht="20" customHeight="1">${strCell("F7", d.mudurAdi, 7)}</row>');
    // Satir 9: M U S A B A K A N I N (Ortalanmis, kalin, kenarliksiz - stil 4)
    sheetRows.write('<row r="9" ht="15" customHeight="1">${strCell("C9", "M Ü S A B A K A N I N", 9)}</row>');
    // Satir 10: Tablo basliklari (Kenarlikli, gri dolgu, kalin - stil 2)
    sheetRows.write('<row r="10" ht="24" customHeight="1">'
        '${strCell("C10", "TARİH", 2)}'
        '${strCell("D10", "BAŞLAMA SAATİ", 2)}'
        '${strCell("E10", "BİTİŞ SAATİ", 2)}'
        '</row>');

    // Satir 11+: Gun satirlari (Kenarlikli, ortalanmis - stil 8)
    int r = 11;
    for (final g in d.gunSatirlari) {
      sheetRows.write('<row r="$r" ht="22" customHeight="1">'
          '${strCell("C$r", g.tarih, 8)}'
          '${strCell("D$r", g.baslamaSaati, 8)}'
          '${strCell("E$r", g.bitisSaati, 8)}'
          '</row>');
      r++;
    }

    final mergesXml = StringBuffer('<mergeCells count="${merges.length}">');
    for (final mRef in merges) {
      mergesXml.write('<mergeCell ref="$mRef"/>');
    }
    mergesXml.write('</mergeCells>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <cols>
    <col min="1" max="1" width="4" customWidth="1"/>
    <col min="2" max="2" width="12" customWidth="1"/>
    <col min="3" max="3" width="22" customWidth="1"/>
    <col min="4" max="4" width="22" customWidth="1"/>
    <col min="5" max="5" width="22" customWidth="1"/>
    <col min="6" max="6" width="14" customWidth="1"/>
    <col min="7" max="7" width="14" customWidth="1"/>
  </cols>
  <sheetData>
    ${sheetRows.toString()}
  </sheetData>
  ${mergesXml.toString()}
  <pageSetup orientation="portrait" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="4">
    <font><sz val="12"/><name val="Times New Roman"/><color theme="1"/></font>
    <font><b/><sz val="12"/><name val="Times New Roman"/><color rgb="FFFFFFFF"/></font>
    <font><b/><sz val="12"/><name val="Times New Roman"/><color theme="1"/></font>
    <font><b/><sz val="12"/><name val="Times New Roman"/><color theme="1"/></font>
  </fonts>
  <fills count="4">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF0F2942"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFF3F4F6"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="10">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="3" borderId="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="3" borderId="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center"/></xf>
    <xf numFmtId="0" fontId="3" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="top" horizontal="justify"/></xf>
    <xf numFmtId="0" fontId="2" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" applyFont="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" applyFont="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    const wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="İL TEMSİLCİSİ DİLEKÇESİ" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }

  static SatirHesapSonucu _hakemHesapla({
    required BordroKaydi kayit,
    required TarifeKalemi tarife,
    required double damgaOraniBinde,
  }) {
    final double birim = kayit.statusu == PersonelStatusu.gsbPersoneli
        ? tarife.gsbBrut
        : tarife.kurumDisiBrut;
    final HakemYolBilgisi? yol = hakemYolBilgisiGetir(
      kayitId: kayit.id,
      adSoyad: kayit.adSoyad,
    );
    final double yolTutar = yol?.toplamYolUcreti ?? 0.0;
    final double yuzde50Tutar =
        (yol != null && yolTutar > 0) ? yol.yuzdeElliTutari(birim) : 0.0;
    final double brut = _yuvarlaKurusBelge(
        (birim * kayit.seansSayisi) + yuzde50Tutar + yolTutar);
    final double damga =
        _yuvarlaKurusBelge(brut * (damgaOraniBinde / 1000.0));
    final double net = _yuvarlaKurusBelge(brut - damga);
    return SatirHesapSonucu(
      birimBrut: birim,
      toplamBrut: brut,
      damgaVergisi: damga,
      netEleGecen: net,
    );
  }

  static SatirHesapSonucu _personelHesapla({
    required BordroKaydi kayit,
    required TarifeKalemi tarife,
    required double damgaOraniBinde,
  }) {
    final double birim = kayit.statusu == PersonelStatusu.gsbPersoneli
        ? tarife.gsbBrut
        : tarife.kurumDisiBrut;
    final HakemYolBilgisi? yol = hakemYolBilgisiGetir(
      kayitId: kayit.id,
      adSoyad: kayit.adSoyad,
    );
    final double yolTutar = yol?.toplamYolUcreti ?? 0.0;
    final double yuzde50Tutar =
        (yol != null && yolTutar > 0) ? yol.yuzdeElliTutari(birim) : 0.0;
    final double brut = _yuvarlaKurusBelge(
        (birim * kayit.seansSayisi) + yuzde50Tutar + yolTutar);
    final double gelirVergisi =
        _yuvarlaKurusBelge(brut * (kayit.gelirVergisiDilimi / 100.0));
    final double damga =
        _yuvarlaKurusBelge(brut * (damgaOraniBinde / 1000.0));
    final double net = _yuvarlaKurusBelge(brut - gelirVergisi - damga);
    return SatirHesapSonucu(
      birimBrut: birim,
      toplamBrut: brut,
      gelirVergisi: gelirVergisi,
      damgaVergisi: damga,
      netEleGecen: net,
    );
  }

  static String tarihOzeti(List<DateTime> tarihler) {
    if (tarihler.isEmpty) return '';
    final sirali = List<DateTime>.from(tarihler)
      ..sort((a, b) => a.compareTo(b));
    final Map<String, List<String>> gruplar = {};
    for (final d in sirali) {
      final ay = d.month.toString().padLeft(2, '0');
      final anahtar = '$ay/${d.year}';
      final gun = d.day.toString().padLeft(2, '0');
      gruplar.putIfAbsent(anahtar, () => []).add(gun);
    }
    return gruplar.entries
        .map((e) => '${e.value.join('-')} /${e.key}')
        .join(', ');
  }

  static String ustBaslikMetni(MusabakaBilgileri m, String altBaslik) {
    final birim = m.musabakaBirimi.trim();
    final yer = m.musabakaYeri.trim();
    final ad = m.musabakaAdi.trim();

    final parcalar = <String>[];
    if (m.seciliTarihler.length == 1) {
      final d = m.seciliTarihler.first;
      final tekGun =
          '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
      parcalar.add('$tekGun TARİHİNDE');
    } else {
      final tarih = tarihOzeti(m.seciliTarihler);
      if (tarih.isNotEmpty) parcalar.add('$tarih TARİHLERİNDE');
    }
    if (yer.isNotEmpty) parcalar.add(yer);
    if (birim.isNotEmpty) parcalar.add(birim);
    if (ad.isNotEmpty) parcalar.add(ad);
    if (altBaslik.isNotEmpty) parcalar.add(altBaslik);

    return parcalar.isEmpty ? altBaslik : parcalar.join(' ');
  }

  static Directory ciktiKlasoruGetir() {
    final String? userProfile = Platform.environment['USERPROFILE'];
    final String baseDir = (userProfile != null && userProfile.isNotEmpty)
        ? '$userProfile\\Downloads\\GSB_Belgeler'
        : 'C:\\GSB\\Belgeler';
    final dir = Directory(baseDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  static Future<File> excelDosyasiOlustur({
    required BelgeTuru tur,
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
    required double damgaOraniBinde,
    required String donemBasligi,
  }) async {
    final model = tumBelgeModelleri.firstWhere((b) => b.tur == tur);
    final rows = _satirlariHazirla(
      tur: tur,
      m: musabakaBilgileri,
      hakemTarifeleri: hakemTarifeleri,
      personelTarifeleri: personelTarifeleri,
      sozlesmeliTarifeleri: sozlesmeliTarifeleri,
      hakemKayitlari: hakemKayitlari,
      personelKayitlari: personelKayitlari,
      sozlesmeliKayitlari: sozlesmeliKayitlari,
      damgaOraniBinde: damgaOraniBinde,
      donemBasligi: donemBasligi,
    );

    final xlsxBytes = _xlsxPaketiOlustur(
      sayfaAdi: _guvenliSayfaAdi(model.baslik),
      rows: rows,
    );

    final dir = ciktiKlasoruGetir();
    final file = File('${dir.path}${Platform.pathSeparator}${model.dosyaAdi}');
    await file.writeAsBytes(xlsxBytes, flush: true);
    return file;
  }

  static Future<List<File>> tumExcelleriOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
    required double damgaOraniBinde,
    required String donemBasligi,
  }) async {
    final List<File> olusanlar = [];
    for (final b in tumBelgeModelleri) {
      final f = await excelDosyasiOlustur(
        tur: b.tur,
        musabakaBilgileri: musabakaBilgileri,
        hakemTarifeleri: hakemTarifeleri,
        personelTarifeleri: personelTarifeleri,
        sozlesmeliTarifeleri: sozlesmeliTarifeleri,
        hakemKayitlari: hakemKayitlari,
        personelKayitlari: personelKayitlari,
        sozlesmeliKayitlari: sozlesmeliKayitlari,
        damgaOraniBinde: damgaOraniBinde,
        donemBasligi: donemBasligi,
      );
      olusanlar.add(f);
    }
    return olusanlar;
  }

  static Future<void> dosyayiYazdirVeyaAc(
    File file, {
    bool yazdirmaIstegi = true,
  }) async {
    if (!Platform.isWindows) return;
    if (yazdirmaIstegi) {
      try {
        await Process.start(
          'cmd',
          ['/c', 'start', '', '/min', 'excel.exe', '/p', file.path],
          runInShell: true,
        );
        return;
      } catch (_) {}
    }
    await Process.start(
      'cmd',
      ['/c', 'start', '', file.path],
      runInShell: true,
    );
  }

  static String _guvenliSayfaAdi(String ad) {
    final temiz = ad.replaceAll(RegExp(r'[\\/\?\*\[\]:]'), ' ').trim();
    return temiz.length > 31 ? temiz.substring(0, 31) : temiz;
  }

  static List<List<_Hucre?>> _satirlariHazirla({
    required BelgeTuru tur,
    required MusabakaBilgileri m,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
    required double damgaOraniBinde,
    required String donemBasligi,
  }) {
    final tarihStr = tarihOzeti(m.seciliTarihler);
    final mudur = m.musabakaMuduru.trim();
    final sayman = m.musabakaSaymani.trim();
    final birim = m.musabakaBirimi.trim();
    final yer = m.musabakaYeri.trim();
    final ad = m.musabakaAdi.trim();

    switch (tur) {
      case BelgeTuru.ilTemsilcisiDilekcesi:
        final String birimliParantez =
            birim.isNotEmpty ? '($birim)' : '()';
        final String kurumBirimMetni =
            'BURSA GENÇLİK VE SPOR İL MÜDÜRLÜĞÜNE\n$birimliParantez';

        final String birimEtiketi =
            birim.isNotEmpty ? birim : 'OKUL SPOR FAALİYETLERİ';
        final String tarihEtiketi =
            tarihStr.isNotEmpty ? tarihStr : '';
        final String yerEtiketi = yer.isNotEmpty ? yer : '';
        final String musabakaEtiketi = ad.isNotEmpty ? ad : '';

        final String dilekceParagraf1 =
            '           $birimEtiketi programında yer alan Badminton branşı için $tarihEtiketi tarihlerinde itibari ile $musabakaEtiketi $yerEtiketi yapılmış olup; Hakemler aşağıda belirtilen tabloda gün ve saatlerde görev yapmışlardır.';
        const String dilekceParagraf2 =
            '           Hakemlik tazminatlarının Gençlik ve Spor Hizmetleri Uygulamasında görevlendirileceklere Ödenecek Ücretlerle İlgili Esaslar Genelgesinde belirtilen ilgili ücret tablosu üzerinden tahakkuk ettirilerek, görevli hakemlere ödenmesi hususunda müsaadelerinizi arz ederim.';

        final rows = <List<_Hucre?>>[
          [
            null,
            _Hucre(kurumBirimMetni, stilIndex: 1),
          ],
          [],
          [
            null,
            _Hucre('$dilekceParagraf1\n$dilekceParagraf2', stilIndex: 0),
          ],
          [],
          [
            null,
            null,
            null,
            null,
            null,
            null,
            _Hucre('Müsabaka Müdürü', stilIndex: 2),
          ],
          [
            null,
            null,
            null,
            null,
            null,
            null,
            _Hucre(mudur, stilIndex: 0),
          ],
          [],
          [null, null, _Hucre('M Ü S A B A K A N I N', stilIndex: 1)],
          [
            null,
            null,
            _Hucre('TARİH', stilIndex: 2),
            _Hucre('BAŞLAMA SAATİ', stilIndex: 2),
            _Hucre('BİTİŞ SAATİ', stilIndex: 2),
          ],
        ];

        final sirali = List<DateTime>.from(m.seciliTarihler)
          ..sort((a, b) => a.compareTo(b));
        if (sirali.isEmpty) {
          rows.add([
            null,
            null,
            _Hucre('', stilIndex: 0),
            _Hucre('', stilIndex: 0),
            _Hucre('', stilIndex: 0),
          ]);
        } else {
          for (final d in sirali) {
            final t =
                '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
            rows.add([
              null,
              null,
              _Hucre(t, stilIndex: 0),
              _Hucre('', stilIndex: 0),
              _Hucre('', stilIndex: 0),
            ]);
          }
        }
        // Altina bir gun icin daha bos yer ekle
        rows.add([
          null,
          null,
          _Hucre('', stilIndex: 0),
          _Hucre('', stilIndex: 0),
          _Hucre('', stilIndex: 0),
        ]);
        return rows;

      case BelgeTuru.bordroIcmali:
        double pBrut = 0, pGv = 0, pDv = 0, pNet = 0;
        if (personelTarifeleri.isNotEmpty) {
          for (final k in personelKayitlari) {
            final t = personelTarifeleri.firstWhere(
                (x) => x.id == k.tarifeId,
                orElse: () => personelTarifeleri.first);
            final h = _personelHesapla(
                kayit: k, tarife: t, damgaOraniBinde: damgaOraniBinde);
            pBrut = _yuvarlaKurusBelge(pBrut + h.toplamBrut);
            pGv = _yuvarlaKurusBelge(pGv + h.gelirVergisi);
            pDv = _yuvarlaKurusBelge(pDv + h.damgaVergisi);
            pNet = _yuvarlaKurusBelge(pNet + h.netEleGecen);
          }
        }
        double hBrut = 0, hDv = 0, hNet = 0;
        if (hakemTarifeleri.isNotEmpty) {
          for (final k in hakemKayitlari) {
            final t = hakemTarifeleri.firstWhere((x) => x.id == k.tarifeId,
                orElse: () => hakemTarifeleri.first);
            final h = _hakemHesapla(
                kayit: k, tarife: t, damgaOraniBinde: damgaOraniBinde);
            hBrut = _yuvarlaKurusBelge(hBrut + h.toplamBrut);
            hDv = _yuvarlaKurusBelge(hDv + h.damgaVergisi);
            hNet = _yuvarlaKurusBelge(hNet + h.netEleGecen);
          }
        }
        return [
          [_Hucre(ustBaslikMetni(m, 'BORDRO İCMALİ'), stilIndex: 1)],
          [_Hucre('Dönem: $donemBasligi', stilIndex: 0)],
          [
            _Hucre('Görevin Nevi', stilIndex: 2),
            _Hucre('Müsabaka Tarihi', stilIndex: 2),
            _Hucre('Brüt Toplam', stilIndex: 2),
            _Hucre('Gelir Vergisi', stilIndex: 2),
            _Hucre('Damga Vergisi', stilIndex: 2),
            _Hucre('Net Ödenen', stilIndex: 2),
          ],
          [
            _Hucre('Personel Ücreti', stilIndex: 0),
            _Hucre(tarihStr, stilIndex: 0),
            _Hucre(pBrut, stilIndex: 0),
            _Hucre(pGv, stilIndex: 0),
            _Hucre(pDv, stilIndex: 0),
            _Hucre(pNet, stilIndex: 0),
          ],
          [
            _Hucre('Hakem Tazminatı', stilIndex: 0),
            _Hucre(tarihStr, stilIndex: 0),
            _Hucre(hBrut, stilIndex: 0),
            _Hucre(0.0, stilIndex: 0),
            _Hucre(hDv, stilIndex: 0),
            _Hucre(hNet, stilIndex: 0),
          ],
          [
            _Hucre('TOPLAM', stilIndex: 3),
            _Hucre(tarihStr, stilIndex: 3),
            _Hucre('SUM(C4:C5)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(D4:D5)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(E4:E5)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(F4:F5)', formulMu: true, stilIndex: 3),
          ],
          [],
          [
            null,
            null,
            null,
            null,
            _Hucre('$sayman\nMüsabaka Saymanı', stilIndex: 0)
          ],
        ];

      case BelgeTuru.personelHakemTopluIcmal:
        final rows = <List<_Hucre?>>[
          [
            _Hucre(
                ustBaslikMetni(
                    m, 'GÖREV YAPAN PERSONEL VE HAKEM ÜCRET İCMALİ'),
                stilIndex: 1)
          ],
          [
            _Hucre('Sıra No', stilIndex: 2),
            _Hucre('AD SOYAD', stilIndex: 2),
            _Hucre('GÖREVİ', stilIndex: 2),
            _Hucre('TARİH', stilIndex: 2),
            _Hucre('TOPLAM TUTAR', stilIndex: 2),
          ],
        ];
        int sira = 1;
        if (hakemTarifeleri.isNotEmpty) {
          for (final k in hakemKayitlari) {
            final t = hakemTarifeleri.firstWhere((x) => x.id == k.tarifeId,
                orElse: () => hakemTarifeleri.first);
            final h = _hakemHesapla(
                kayit: k, tarife: t, damgaOraniBinde: damgaOraniBinde);
            rows.add([
              _Hucre(sira++, stilIndex: 0),
              _Hucre(k.adSoyad, stilIndex: 0),
              _Hucre(k.gorevEtiketi(t), stilIndex: 0),
              _Hucre(tarihStr, stilIndex: 0),
              _Hucre(h.netEleGecen, stilIndex: 0),
            ]);
          }
        }
        if (personelTarifeleri.isNotEmpty) {
          for (final k in personelKayitlari) {
            final t = personelTarifeleri.firstWhere(
                (x) => x.id == k.tarifeId,
                orElse: () => personelTarifeleri.first);
            final h = _personelHesapla(
                kayit: k, tarife: t, damgaOraniBinde: damgaOraniBinde);
            rows.add([
              _Hucre(sira++, stilIndex: 0),
              _Hucre(k.adSoyad, stilIndex: 0),
              _Hucre(k.gorevEtiketi(t), stilIndex: 0),
              _Hucre(tarihStr, stilIndex: 0),
              _Hucre(h.netEleGecen, stilIndex: 0),
            ]);
          }
        }
        final int sonSatir = rows.length;
        if (sonSatir >= 3) {
          rows.add([
            null,
            _Hucre('TOPLAM', stilIndex: 3),
            null,
            null,
            _Hucre('SUM(E3:E$sonSatir)', formulMu: true, stilIndex: 3),
          ]);
        } else {
          rows.add([null, _Hucre('TOPLAM', stilIndex: 3), null, null, _Hucre(0.0, stilIndex: 3)]);
        }
        rows.add([]);
        rows.add([
          null,
          null,
          null,
          _Hucre('$sayman\nMÜSABAKA SAYMANI', stilIndex: 0)
        ]);
        return rows;

      case BelgeTuru.sozlesmeliPersonelBordrosu:
        final rows = <List<_Hucre?>>[
          [
            _Hucre(
                ustBaslikMetni(
                    m, 'GÖREV YAPAN SÖZLEŞMELİ PERSONEL GÖREVLENDİRME BORDROSU'),
                stilIndex: 1)
          ],
          [
            _Hucre('SIRA NO', stilIndex: 2),
            _Hucre('ADI SOYADI', stilIndex: 2),
            _Hucre('T.C. KİMLİK NO', stilIndex: 2),
            _Hucre('GÖREV YAPTIĞI TARİH', stilIndex: 2),
            _Hucre('GÖREVİ', stilIndex: 2),
            _Hucre('SEANS', stilIndex: 2),
            _Hucre('BRÜT ÜCRET', stilIndex: 2),
            _Hucre('İMZA', stilIndex: 2),
          ],
        ];
        if (sozlesmeliTarifeleri.isNotEmpty) {
          for (int i = 0; i < sozlesmeliKayitlari.length; i++) {
            final k = sozlesmeliKayitlari[i];
            final t = sozlesmeliTarifeleri.firstWhere(
                (x) => x.id == k.tarifeId,
                orElse: () => sozlesmeliTarifeleri.first);
            final h = sozlesmeliSatirHesapla(kayit: k, tarife: t);
            rows.add([
              _Hucre(i + 1, stilIndex: 0),
              _Hucre(k.adSoyad, stilIndex: 0),
              _Hucre(k.tcKimlikNo, stilIndex: 0),
              _Hucre(tarihStr, stilIndex: 0),
              _Hucre(k.gorevEtiketi(t), stilIndex: 0),
              _Hucre(k.seansSayisi, stilIndex: 0),
              _Hucre(h.toplamBrut, stilIndex: 0),
              _Hucre('', stilIndex: 0),
            ]);
          }
        }
        final int sonS = rows.length;
        if (sonS >= 3) {
          rows.add([
            null,
            _Hucre('TOPLAM', stilIndex: 3),
            null,
            null,
            null,
            _Hucre('SUM(F3:F$sonS)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(G3:G$sonS)', formulMu: true, stilIndex: 3),
            null,
          ]);
        }
        rows.add([]);
        rows.add([
          _Hucre('$mudur\nMüsabaka Müdürü', stilIndex: 0),
          null,
          null,
          null,
          null,
          _Hucre('$sayman\nMüsabaka Saymanı', stilIndex: 0),
        ]);
        return rows;

      case BelgeTuru.personelBordrosu:
        final rows = <List<_Hucre?>>[
          [
            _Hucre(ustBaslikMetni(m, 'GÖREV YAPAN PERSONEL ÜCRET BORDROSU'),
                stilIndex: 1)
          ],
          [
            _Hucre('Sıra No', stilIndex: 2),
            _Hucre('Adı Soyadı', stilIndex: 2),
            _Hucre('T.C. KİMLİK NO', stilIndex: 2),
            _Hucre('Görevi', stilIndex: 2),
            _Hucre('GSB PERSONELİ', stilIndex: 2),
            _Hucre('Seans', stilIndex: 2),
            _Hucre('Birim Brüt', stilIndex: 2),
            _Hucre('Toplam Brüt', stilIndex: 2),
            _Hucre('Gelir Vergisi', stilIndex: 2),
            _Hucre('Damga Vergisi', stilIndex: 2),
            _Hucre('Ele Geçen', stilIndex: 2),
            _Hucre('Alacaklının İmzası', stilIndex: 2),
          ],
        ];
        if (personelTarifeleri.isNotEmpty) {
          for (int i = 0; i < personelKayitlari.length; i++) {
            final k = personelKayitlari[i];
            final t = personelTarifeleri.firstWhere(
                (x) => x.id == k.tarifeId,
                orElse: () => personelTarifeleri.first);
            final h = _personelHesapla(
                kayit: k, tarife: t, damgaOraniBinde: damgaOraniBinde);
            rows.add([
              _Hucre(i + 1, stilIndex: 0),
              _Hucre(k.adSoyad, stilIndex: 0),
              _Hucre(k.tcKimlikNo, stilIndex: 0),
              _Hucre(k.gorevEtiketi(t), stilIndex: 0),
              _Hucre(
                  k.statusu == PersonelStatusu.gsbPersoneli ? 'EVET' : 'HAYIR',
                  stilIndex: 0),
              _Hucre(k.seansSayisi, stilIndex: 0),
              _Hucre(h.birimBrut, stilIndex: 0),
              _Hucre(h.toplamBrut, stilIndex: 0),
              _Hucre(h.gelirVergisi, stilIndex: 0),
              _Hucre(h.damgaVergisi, stilIndex: 0),
              _Hucre(h.netEleGecen, stilIndex: 0),
              _Hucre('', stilIndex: 0),
            ]);
          }
        }
        final int sonP = rows.length;
        if (sonP >= 3) {
          rows.add([
            null,
            _Hucre('TOPLAM', stilIndex: 3),
            null,
            null,
            null,
            _Hucre('SUM(F3:F$sonP)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(G3:G$sonP)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(H3:H$sonP)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(I3:I$sonP)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(J3:J$sonP)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(K3:K$sonP)', formulMu: true, stilIndex: 3),
            null,
          ]);
        }
        rows.add([]);
        rows.add([
          null,
          _Hucre('$sayman\nMüsabaka Saymanı', stilIndex: 0),
          null,
          null,
          null,
          null,
          null,
          null,
          _Hucre('$mudur\nMüsabaka Müdürü', stilIndex: 0),
        ]);
        return rows;

      case BelgeTuru.hakemBordrosu:
        final rows = <List<_Hucre?>>[
          [
            _Hucre(ustBaslikMetni(m, 'GÖREV YAPAN HAKEM ÜCRET BORDROSU'),
                stilIndex: 1)
          ],
          [
            _Hucre('Sıra No', stilIndex: 2),
            _Hucre('Adı Soyadı', stilIndex: 2),
            _Hucre('T.C. KİMLİK NO', stilIndex: 2),
            _Hucre('IBAN', stilIndex: 2),
            _Hucre('Görevi', stilIndex: 2),
            _Hucre('GSB PERSONELİ', stilIndex: 2),
            _Hucre('Seans', stilIndex: 2),
            _Hucre('Birim Brüt', stilIndex: 2),
            _Hucre('Toplam Brüt', stilIndex: 2),
            _Hucre('Damga Vergisi', stilIndex: 2),
            _Hucre('Ele Geçen', stilIndex: 2),
            _Hucre('Alacaklının İmzası', stilIndex: 2),
          ],
        ];
        if (hakemTarifeleri.isNotEmpty) {
          for (int i = 0; i < hakemKayitlari.length; i++) {
            final k = hakemKayitlari[i];
            final t = hakemTarifeleri.firstWhere((x) => x.id == k.tarifeId,
                orElse: () => hakemTarifeleri.first);
            final h = _hakemHesapla(
                kayit: k, tarife: t, damgaOraniBinde: damgaOraniBinde);
            rows.add([
              _Hucre(i + 1, stilIndex: 0),
              _Hucre(k.adSoyad, stilIndex: 0),
              _Hucre(k.tcKimlikNo, stilIndex: 0),
              _Hucre(k.iban, stilIndex: 0),
              _Hucre(k.gorevEtiketi(t), stilIndex: 0),
              _Hucre(
                  k.statusu == PersonelStatusu.gsbPersoneli ? 'EVET' : 'HAYIR',
                  stilIndex: 0),
              _Hucre(k.seansSayisi, stilIndex: 0),
              _Hucre(h.birimBrut, stilIndex: 0),
              _Hucre(h.toplamBrut, stilIndex: 0),
              _Hucre(h.damgaVergisi, stilIndex: 0),
              _Hucre(h.netEleGecen, stilIndex: 0),
              _Hucre('', stilIndex: 0),
            ]);
          }
        }
        final int sonH = rows.length;
        if (sonH >= 3) {
          rows.add([
            null,
            _Hucre('TOPLAM', stilIndex: 3),
            null,
            null,
            null,
            null,
            _Hucre('SUM(G3:G$sonH)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(H3:H$sonH)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(I3:I$sonH)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(J3:J$sonH)', formulMu: true, stilIndex: 3),
            _Hucre('SUM(K3:K$sonH)', formulMu: true, stilIndex: 3),
            null,
          ]);
        }
        rows.add([]);
        rows.add([
          null,
          _Hucre('$sayman\nMüsabaka Saymanı', stilIndex: 0),
          null,
          null,
          null,
          null,
          null,
          null,
          _Hucre('$mudur\nMüsabaka Müdürü', stilIndex: 0),
        ]);
        return rows;

      case BelgeTuru.bilgiler:
        final rows = <List<_Hucre?>>[
          [
            _Hucre(
                ustBaslikMetni(m, 'GÖREV YAPAN HAKEM VE PERSONEL BİLGİLERİ'),
                stilIndex: 1)
          ],
          [
            _Hucre('Müsabaka Birimi', stilIndex: 2),
            _Hucre(birim, stilIndex: 0),
            _Hucre('Müsabaka Tarihi', stilIndex: 2),
            _Hucre(tarihStr, stilIndex: 0),
          ],
          [
            _Hucre('Müsabaka Yeri', stilIndex: 2),
            _Hucre(yer, stilIndex: 0),
            _Hucre('Müsabaka Müdürü', stilIndex: 2),
            _Hucre(mudur, stilIndex: 0),
          ],
          [
            _Hucre('Müsabaka Saymanı', stilIndex: 2),
            _Hucre(sayman, stilIndex: 0),
            _Hucre('Dönem', stilIndex: 2),
            _Hucre(donemBasligi, stilIndex: 0),
          ],
          [],
          [
            _Hucre('Sıra No', stilIndex: 2),
            _Hucre('AD SOYAD', stilIndex: 2),
            _Hucre('TİPİ', stilIndex: 2),
            _Hucre('TELEFON NUMARASI', stilIndex: 2),
            _Hucre('T.C. KİMLİK NO', stilIndex: 2),
            _Hucre('IBAN NO', stilIndex: 2),
            _Hucre('GÖREVİ', stilIndex: 2),
          ],
        ];
        int no = 1;
        for (final k in hakemKayitlari) {
          final t = hakemTarifeleri.isNotEmpty
              ? hakemTarifeleri.firstWhere((x) => x.id == k.tarifeId,
                  orElse: () => hakemTarifeleri.first)
              : null;
          rows.add([
            _Hucre(no++, stilIndex: 0),
            _Hucre(k.adSoyad, stilIndex: 0),
            _Hucre('HAKEM', stilIndex: 0),
            _Hucre(k.telefon, stilIndex: 0),
            _Hucre(k.tcKimlikNo, stilIndex: 0),
            _Hucre(k.iban, stilIndex: 0),
            _Hucre(
                t != null ? k.gorevEtiketi(t) : (k.seciliGorevAdi ?? ''),
                stilIndex: 0),
          ]);
        }
        for (final k in personelKayitlari) {
          final t = personelTarifeleri.isNotEmpty
              ? personelTarifeleri.firstWhere((x) => x.id == k.tarifeId,
                  orElse: () => personelTarifeleri.first)
              : null;
          rows.add([
            _Hucre(no++, stilIndex: 0),
            _Hucre(k.adSoyad, stilIndex: 0),
            _Hucre('PERSONEL', stilIndex: 0),
            _Hucre(k.telefon, stilIndex: 0),
            _Hucre(k.tcKimlikNo, stilIndex: 0),
            _Hucre(k.iban, stilIndex: 0),
            _Hucre(
                t != null ? k.gorevEtiketi(t) : (k.seciliGorevAdi ?? ''),
                stilIndex: 0),
          ]);
        }
        for (final k in sozlesmeliKayitlari) {
          final t = sozlesmeliTarifeleri.isNotEmpty
              ? sozlesmeliTarifeleri.firstWhere((x) => x.id == k.tarifeId,
                  orElse: () => sozlesmeliTarifeleri.first)
              : null;
          rows.add([
            _Hucre(no++, stilIndex: 0),
            _Hucre(k.adSoyad, stilIndex: 0),
            _Hucre('SÖZLEŞMELİ', stilIndex: 0),
            _Hucre(k.telefon, stilIndex: 0),
            _Hucre(k.tcKimlikNo, stilIndex: 0),
            _Hucre(k.iban, stilIndex: 0),
            _Hucre(
                t != null ? k.gorevEtiketi(t) : (k.seciliGorevAdi ?? ''),
                stilIndex: 0),
          ]);
        }
        return rows;
    }
  }


  /// Kullaniciya Excel dosyasini nereye kaydedecegini soran pencere acar.
  /// Iptal edilirse null doner.
  static Future<File?> excelKaydetPenceresiIle({
    required BelgeTuru tur,
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
    required double damgaOraniBinde,
    required String donemBasligi,
    List<List<String>>? ozelSatirlar,
    IlTemsilcisiDilekceVerisi? dilekceVerisi,
    BordroIcmaliVerisi? icmalVerisi,
    PersonelHakemTopluIcmalVerisi? topluIcmalVerisi,
    SozlesmeliBordroVerisi? sozlesmeliBordroVerisi,
    PersonelBordroVerisi? personelBordroVerisi,
    HakemBordroVerisi? hakemBordroVerisi,
    BilgilerBelgesiVerisi? bilgilerVerisi,
  }) async {
    if (!Platform.isWindows) {
      return excelDosyasiOlustur(
        tur: tur,
        musabakaBilgileri: musabakaBilgileri,
        hakemTarifeleri: hakemTarifeleri,
        personelTarifeleri: personelTarifeleri,
        sozlesmeliTarifeleri: sozlesmeliTarifeleri,
        hakemKayitlari: hakemKayitlari,
        personelKayitlari: personelKayitlari,
        sozlesmeliKayitlari: sozlesmeliKayitlari,
        damgaOraniBinde: damgaOraniBinde,
        donemBasligi: donemBasligi,
      );
    }

    final model = tumBelgeModelleri.firstWhere((b) => b.tur == tur);
    final defaultDir = ciktiKlasoruGetir().path;
    final safeDefaultName = model.dosyaAdi.replaceAll("'", "");
    final safeDir = defaultDir.replaceAll("'", "''");

    final scriptFile = File('${ciktiKlasoruGetir().path}${Platform.pathSeparator}_save_dialog.ps1');
    final linesPs = <String>[
      'Add-Type -AssemblyName System.Windows.Forms',
      '${String.fromCharCode(36)}dlg = New-Object System.Windows.Forms.SaveFileDialog',
      '${String.fromCharCode(36)}dlg.Title = "Excel Dosyasini Kaydet - ${model.baslik}"',
      '${String.fromCharCode(36)}dlg.InitialDirectory = "$defaultDir"',
      '${String.fromCharCode(36)}dlg.FileName = "${model.dosyaAdi}"',
      '${String.fromCharCode(36)}dlg.Filter = "Excel Calisma Kitabi (*.xlsx)|*.xlsx|Tum Dosyalar (*.*)|*.*"',
      '${String.fromCharCode(36)}dlg.OverwritePrompt = ${String.fromCharCode(36)}true',
      '${String.fromCharCode(36)}res = ${String.fromCharCode(36)}dlg.ShowDialog()',
      'if (${String.fromCharCode(36)}res -eq [System.Windows.Forms.DialogResult]::OK) {',
      '  [Console]::Out.WriteLine(${String.fromCharCode(36)}dlg.FileName)',
      '}',
    ];
    await scriptFile.writeAsString(linesPs.join('\r\n'), flush: true);

    final res = await Process.run(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', scriptFile.path],
      runInShell: true,
    );
    try { if (scriptFile.existsSync()) scriptFile.deleteSync(); } catch (_) {}

    final secilenYol = (res.stdout ?? '').toString().trim().split('\n').last.trim();
    if (secilenYol.isEmpty) {
      return null;
    }

    final finalPath =
        secilenYol.toLowerCase().endsWith('.xlsx') ? secilenYol : '$secilenYol.xlsx';

    late final Uint8List xlsxBytes;
    if (tur == BelgeTuru.ilTemsilcisiDilekcesi) {
      final dVerisi = dilekceVerisi ?? varsayilanDilekceOlustur(musabakaBilgileri);
      xlsxBytes = _dilekceXlsxOlustur(dVerisi);
    } else if (tur == BelgeTuru.bordroIcmali) {
      final iVerisi = icmalVerisi ??
          varsayilanBordroIcmaliOlustur(
            musabakaBilgileri: musabakaBilgileri,
            hakemTarifeleri: hakemTarifeleri,
            personelTarifeleri: personelTarifeleri,
            hakemKayitlari: hakemKayitlari,
            personelKayitlari: personelKayitlari,
            damgaOraniBinde: damgaOraniBinde,
          );
      xlsxBytes = _bordroIcmaliXlsxOlustur(iVerisi);
    } else if (tur == BelgeTuru.personelHakemTopluIcmal) {
      final tVerisi = topluIcmalVerisi ??
          varsayilanTopluIcmalOlustur(
            musabakaBilgileri: musabakaBilgileri,
            hakemTarifeleri: hakemTarifeleri,
            personelTarifeleri: personelTarifeleri,
            hakemKayitlari: hakemKayitlari,
            personelKayitlari: personelKayitlari,
            damgaOraniBinde: damgaOraniBinde,
          );
      xlsxBytes = _topluIcmalXlsxOlustur(tVerisi);
    } else if (tur == BelgeTuru.sozlesmeliPersonelBordrosu) {
      final sVerisi = sozlesmeliBordroVerisi ??
          varsayilanSozlesmeliBordroOlustur(
            musabakaBilgileri: musabakaBilgileri,
            sozlesmeliTarifeleri: sozlesmeliTarifeleri,
            sozlesmeliKayitlari: sozlesmeliKayitlari,
          );
      xlsxBytes = _sozlesmeliBordroXlsxOlustur(sVerisi);
    } else if (tur == BelgeTuru.personelBordrosu) {
      final pVerisi = personelBordroVerisi ??
          varsayilanPersonelBordroOlustur(
            musabakaBilgileri: musabakaBilgileri,
            personelTarifeleri: personelTarifeleri,
            personelKayitlari: personelKayitlari,
            damgaOraniBinde: damgaOraniBinde,
          );
      xlsxBytes = _personelBordroXlsxOlustur(pVerisi);
    } else if (tur == BelgeTuru.hakemBordrosu) {
      final hVerisi = hakemBordroVerisi ??
          varsayilanHakemBordroOlustur(
            musabakaBilgileri: musabakaBilgileri,
            hakemTarifeleri: hakemTarifeleri,
            hakemKayitlari: hakemKayitlari,
            damgaOraniBinde: damgaOraniBinde,
          );
      xlsxBytes = _hakemBordroXlsxOlustur(hVerisi);
    } else if (tur == BelgeTuru.bilgiler) {
      final bVerisi = bilgilerVerisi ??
          varsayilanBilgilerBelgesiOlustur(
            musabakaBilgileri: musabakaBilgileri,
            hakemTarifeleri: hakemTarifeleri,
            personelTarifeleri: personelTarifeleri,
            sozlesmeliTarifeleri: sozlesmeliTarifeleri,
            hakemKayitlari: hakemKayitlari,
            personelKayitlari: personelKayitlari,
            sozlesmeliKayitlari: sozlesmeliKayitlari,
          );
      xlsxBytes = _bilgilerBelgesiXlsxOlustur(bVerisi);
    } else {
      final rows = ozelSatirlar != null
          ? ozelSatirlar
              .map((r) => r.map((c) => _Hucre(c, stilIndex: 0)).toList())
              .toList()
          : _satirlariHazirla(
              tur: tur,
              m: musabakaBilgileri,
              hakemTarifeleri: hakemTarifeleri,
              personelTarifeleri: personelTarifeleri,
              sozlesmeliTarifeleri: sozlesmeliTarifeleri,
              hakemKayitlari: hakemKayitlari,
              personelKayitlari: personelKayitlari,
              sozlesmeliKayitlari: sozlesmeliKayitlari,
              damgaOraniBinde: damgaOraniBinde,
              donemBasligi: donemBasligi,
            );
      xlsxBytes = _xlsxPaketiOlustur(
        sayfaAdi: _guvenliSayfaAdi(model.baslik),
        rows: rows,
      );
    }
    final outFile = File(finalPath);
    if (!outFile.parent.existsSync()) {
      outFile.parent.createSync(recursive: true);
    }
    await outFile.writeAsBytes(xlsxBytes, flush: true);
    return outFile;
  }

  static int bosBordroVarsayilanSatir(BelgeTuru tur) {
    if (tur == BelgeTuru.hakemBordrosu) return 25;
    if (tur == BelgeTuru.personelBordrosu) return 15;
    if (tur == BelgeTuru.sozlesmeliPersonelBordrosu) return 5;
    return 25;
  }

  /// 25 satirlik el ile doldurulabilir bos Hakem Bordrosu olusturur (Sayman ve Mudur imzalari hazir).
  static HakemBordroVerisi bosHakemBordrosuOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    int satirSayisi = 25,
  }) {
    final temel = varsayilanHakemBordroOlustur(
      musabakaBilgileri: musabakaBilgileri,
      hakemTarifeleri: const [],
      hakemKayitlari: const [],
      damgaOraniBinde: 7.59,
    );
    final bosSatirlar = List<HakemBordroSatiri>.generate(
      satirSayisi,
      (i) => HakemBordroSatiri(
        siraNo: '${i + 1}',
        adiSoyadi: '',
        tcKimlikNo: '',
        iban: '',
        gorevi: '',
        gsbPersoneli: '',
        seans: '',
        brutUcret: '',
        yuzdeElli: '',
        yolUcreti: '',
        brutToplam: '',
        damgaVergisi: '',
        eleGecen: '',
        imza: '',
      ),
    );
    return HakemBordroVerisi(
      ustBaslik: temel.ustBaslik,
      altBaslik: temel.altBaslik,
      satirlar: bosSatirlar,
      toplamBrutUcret: '',
      toplamYuzdeElli: '',
      toplamYolUcreti: '',
      toplamBrutToplam: '',
      toplamDamgaVergisi: '',
      toplamEleGecen: '',
      onayMetni: temel.onayMetni,
      solImzaAd: temel.solImzaAd,
      solImzaUnvan: temel.solImzaUnvan,
      sagImzaAd: temel.sagImzaAd,
      sagImzaUnvan: temel.sagImzaUnvan,
    );
  }

  /// 15 satirlik el ile doldurulabilir bos Personel Bordrosu olusturur (Sayman ve Mudur imzalari hazir).
  static PersonelBordroVerisi bosPersonelBordrosuOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    int satirSayisi = 15,
  }) {
    final temel = varsayilanPersonelBordroOlustur(
      musabakaBilgileri: musabakaBilgileri,
      personelTarifeleri: const [],
      personelKayitlari: const [],
      damgaOraniBinde: 7.59,
    );
    final bosSatirlar = List<PersonelBordroSatiri>.generate(
      satirSayisi,
      (i) => PersonelBordroSatiri(
        siraNo: '${i + 1}',
        adiSoyadi: '',
        tcKimlikNo: '',
        gorevi: '',
        gsbPersoneli: '',
        seans: '',
        brutUcret: '',
        yuzdeElli: '',
        yolUcreti: '',
        brutToplam: '',
        gelirVergisi: '',
        damgaVergisi: '',
        eleGecen: '',
        imza: '',
      ),
    );
    return PersonelBordroVerisi(
      ustBaslik: temel.ustBaslik,
      altBaslik: temel.altBaslik,
      satirlar: bosSatirlar,
      toplamBrutUcret: '',
      toplamYuzdeElli: '',
      toplamYolUcreti: '',
      toplamBrutToplam: '',
      toplamGelirVergisi: '',
      toplamDamgaVergisi: '',
      toplamEleGecen: '',
      onayMetni: temel.onayMetni,
      solImzaAd: temel.solImzaAd,
      solImzaUnvan: temel.solImzaUnvan,
      sagImzaAd: temel.sagImzaAd,
      sagImzaUnvan: temel.sagImzaUnvan,
    );
  }

  /// 5 satirlik el ile doldurulabilir bos Sozlesmeli Personel Bordrosu olusturur (Sayman ve Mudur imzalari hazir).
  static SozlesmeliBordroVerisi bosSozlesmeliBordrosuOlustur({
    required MusabakaBilgileri musabakaBilgileri,
    int satirSayisi = 5,
  }) {
    final temel = varsayilanSozlesmeliBordroOlustur(
      musabakaBilgileri: musabakaBilgileri,
      sozlesmeliTarifeleri: const [],
      sozlesmeliKayitlari: const [],
    );
    final bosSatirlar = List<SozlesmeliBordroSatiri>.generate(
      satirSayisi,
      (i) => SozlesmeliBordroSatiri(
        siraNo: '${i + 1}',
        adiSoyadi: '',
        tcKimlikNo: '',
        gorevYaptigiTarih: '',
        unvani: '',
        gorevi: '',
        seans: '',
        brutUcret: '',
        imza: '',
      ),
    );
    return SozlesmeliBordroVerisi(
      ustBaslik: temel.ustBaslik,
      altBaslik: temel.altBaslik,
      satirlar: bosSatirlar,
      toplamSeans: '',
      toplamBrutUcret: '',
      onayMetni: temel.onayMetni,
      solImzaAd: temel.solImzaAd,
      solImzaUnvan: temel.solImzaUnvan,
      sagImzaAd: temel.sagImzaAd,
      sagImzaUnvan: temel.sagImzaUnvan,
    );
  }

  /// El yazisiyla doldurulacak bos bordroyu (Hakem 25, Personel 15, Sozlesmeli 5 satir) temiz A4 yatay yazdirma sayfasi olarak acar.
  static Future<void> bosBordroTarayicidaYazdirAc({
    required BelgeTuru tur,
    required MusabakaBilgileri musabakaBilgileri,
    int? satirSayisi,
  }) async {
    final int etkinSatir = satirSayisi ?? bosBordroVarsayilanSatir(tur);
    final String satirYukseklikPx = etkinSatir <= 5
        ? '34px'
        : (etkinSatir <= 15 ? '26px' : '21px');
    final buf = StringBuffer();
    buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
    buf.writeln('<title></title>');
    buf.writeln('''<style>
      @page { size: A4 landscape; margin: 0; }
      * { box-sizing: border-box; color: #000; }
      body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 8mm 9mm; }
      .no-print { position: fixed; top: 10px; right: 12px; z-index: 999; }
      .no-print button { background: #0F2942; color: #fff !important; border: none; padding: 8px 16px; font-weight: bold; border-radius: 6px; cursor: pointer; }
      .ust-baslik { text-align: center; font-weight: bold; font-size: 10pt; line-height: 1.3; margin-bottom: 2px; }
      .alt-baslik { text-align: center; font-weight: bold; font-size: 10.5pt; margin-bottom: 6px; }
      table { width: 100%; border-collapse: collapse; border: 1.8px solid #000; font-size: 8pt; }
      th, td { border: 1px solid #000; padding: 2px 4px; color: #000; }
      th { text-align: center; font-weight: bold; background: #f8f9fa; }
      tbody tr td { height: $satirYukseklikPx; }
      .ort { text-align: center; }
      .sag { text-align: right; }
      .kalin { font-weight: bold; }
      .onay-satir { margin-top: 6px; font-weight: bold; font-size: 8.5pt; line-height: 1.3; }
      .imza-cift { width: 100%; display: flex; justify-content: space-between; margin-top: 14px; font-size: 10pt; line-height: 1.35; padding: 0 36px; }
      .imza-kutu { width: 250px; text-align: center; font-weight: bold; }
      @media print { .no-print { display: none; } }
    </style></head><body>''');
    buf.writeln('<div class="no-print"><button onclick="window.print()">$etkinSatir SATIRLIK BOŞ BORDROYU YAZDIR</button></div>');

    if (tur == BelgeTuru.hakemBordrosu) {
      final d = bosHakemBordrosuOlustur(
        musabakaBilgileri: musabakaBilgileri,
        satirSayisi: etkinSatir,
      );
      buf.writeln('<div class="ust-baslik">${_xmlEscape(d.ustBaslik)}</div>');
      buf.writeln('<div class="alt-baslik">${_xmlEscape(d.altBaslik)}</div>');
      buf.writeln('<table><thead><tr>'
          '<th style="width:2.5%">No</th><th style="width:15%">Adı Soyadı</th><th style="width:8.5%">T.C. KİMLİK NO</th><th style="width:14%">IBAN</th><th style="width:9%">Görevi</th><th style="width:5.5%">GSB<br>E/H</th><th style="width:3.5%">Seans</th><th style="width:5.5%">Brüt<br>Ücret</th><th style="width:4.5%">%50</th><th style="width:5.5%">Yol<br>Ücreti</th><th style="width:5.5%">Brüt<br>Toplam</th><th style="width:5%">Damga<br>Vergisi</th><th style="width:5.5%">Ele<br>Geçen</th><th style="width:8%">Alacaklının<br>İmzası</th><th style="width:2.5%">No</th>'
          '</tr></thead><tbody>');
      for (final s in d.satirlar) {
        buf.writeln('<tr><td class="ort kalin">${_xmlEscape(s.siraNo)}</td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td class="ort kalin">${_xmlEscape(s.siraNo)}</td></tr>');
      }
      buf.writeln('<tr class="kalin"><td class="sag" colspan="7">TOPLAM</td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td></tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">${_xmlEscape(d.onayMetni)}</div>');
      buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(d.solImzaAd)}</div><div>${_xmlEscape(d.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(d.sagImzaAd)}</div><div>${_xmlEscape(d.sagImzaUnvan)}</div></div></div>');
    } else if (tur == BelgeTuru.personelBordrosu) {
      final d = bosPersonelBordrosuOlustur(
        musabakaBilgileri: musabakaBilgileri,
        satirSayisi: etkinSatir,
      );
      buf.writeln('<div class="ust-baslik">${_xmlEscape(d.ustBaslik)}</div>');
      buf.writeln('<div class="alt-baslik">${_xmlEscape(d.altBaslik)}</div>');
      buf.writeln('<table><thead><tr>'
          '<th style="width:2.5%">No</th><th style="width:17%">Adı Soyadı</th><th style="width:9.5%">T.C. KİMLİK NO</th><th style="width:11%">Görevi</th><th style="width:6%">GSB<br>E/H</th><th style="width:4%">Seans</th><th style="width:6%">Brüt<br>Ücret</th><th style="width:5%">%50</th><th style="width:6%">Yol<br>Ücreti</th><th style="width:6%">Brüt<br>Toplam</th><th style="width:5.5%">Gelir<br>Vergisi</th><th style="width:5.5%">Damga<br>Vergisi</th><th style="width:6%">Ele<br>Geçen</th><th style="width:7.5%">Alacaklının<br>İmzası</th><th style="width:2.5%">No</th>'
          '</tr></thead><tbody>');
      for (final s in d.satirlar) {
        buf.writeln('<tr><td class="ort kalin">${_xmlEscape(s.siraNo)}</td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td class="ort kalin">${_xmlEscape(s.siraNo)}</td></tr>');
      }
      buf.writeln('<tr class="kalin"><td class="sag" colspan="6">TOPLAM</td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td></tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">${_xmlEscape(d.onayMetni)}</div>');
      buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(d.solImzaAd)}</div><div>${_xmlEscape(d.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(d.sagImzaAd)}</div><div>${_xmlEscape(d.sagImzaUnvan)}</div></div></div>');
    } else {
      final d = bosSozlesmeliBordrosuOlustur(
        musabakaBilgileri: musabakaBilgileri,
        satirSayisi: etkinSatir,
      );
      buf.writeln('<div class="ust-baslik">${_xmlEscape(d.ustBaslik)}</div>');
      buf.writeln('<div class="alt-baslik">${_xmlEscape(d.altBaslik)}</div>');
      buf.writeln('<table><thead><tr>'
          '<th style="width:4%">SIRA<br>NO</th><th style="width:19%">ADI SOYADI</th><th style="width:11%">T.C.KİMLİK NO</th><th style="width:12%">GÖREV YAPTIĞI TARİH</th><th style="width:14%">UNVAN</th><th style="width:14%">GÖREVİ</th><th style="width:6%">SEANS</th><th style="width:9%">BRÜT ÜCRET</th><th style="width:11%">İMZA</th>'
          '</tr></thead><tbody>');
      for (final s in d.satirlar) {
        buf.writeln('<tr><td class="ort kalin">${_xmlEscape(s.siraNo)}</td><td></td><td></td><td></td><td></td><td></td><td></td><td></td><td></td></tr>');
      }
      buf.writeln('<tr class="kalin"><td class="sag" colspan="6">TOPLAM</td><td></td><td></td><td></td></tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">${_xmlEscape(d.onayMetni)}</div>');
      buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(d.solImzaAd)}</div><div>${_xmlEscape(d.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(d.sagImzaAd)}</div><div>${_xmlEscape(d.sagImzaUnvan)}</div></div></div>');
    }

    buf.writeln('<script>window.onload=function(){setTimeout(function(){window.print();},300);};</script></body></html>');

    final tempDir = Directory('${ciktiKlasoruGetir().path}${Platform.pathSeparator}onizleme');
    if (!tempDir.existsSync()) tempDir.createSync(recursive: true);
    final htmlFile = File('${tempDir.path}${Platform.pathSeparator}bos_bordro_${tur.name}_${etkinSatir}_satir.html');
    await htmlFile.writeAsString(buf.toString(), flush: true);

    const chromeExe = r'C:\Program Files\Google\Chrome\Application\chrome.exe';
    const chromeExe86 = r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe';
    if (File(chromeExe).existsSync()) {
      await Process.start(chromeExe, [htmlFile.path], mode: ProcessStartMode.detached);
    } else if (File(chromeExe86).existsSync()) {
      await Process.start(chromeExe86, [htmlFile.path], mode: ProcessStartMode.detached);
    } else {
      await Process.start('cmd', ['/c', 'start', '', htmlFile.path], runInShell: true);
    }
  }

  /// Secili gun icin Hakem + Personel + Sozlesmeli bordrolarini tek seferde (arka arkaya sayfalar halinde) yazdirir.
  static Future<void> gununBordrolariniTekSeferdeYazdir({
    required HakemBordroVerisi hakemBordroVerisi,
    required PersonelBordroVerisi personelBordroVerisi,
    required SozlesmeliBordroVerisi sozlesmeliBordroVerisi,
  }) async {
    final buf = StringBuffer();
    buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
    buf.writeln('<title></title>');
    buf.writeln('''<style>
      @page { size: A4 landscape; margin: 0; }
      * { box-sizing: border-box; color: #000; }
      body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 0; }
      .no-print { position: fixed; top: 12px; right: 12px; z-index: 999; }
      .no-print button { background: #0F2942; color: #fff !important; border: none; padding: 9px 18px; font-weight: bold; border-radius: 6px; cursor: pointer; }
      .sayfa-blok { width: 100%; padding: 14mm 12mm 10mm 12mm; page-break-after: always; break-after: page; }
      .sayfa-blok:last-of-type { page-break-after: auto; break-after: auto; }
      table { width: 100%; border-collapse: collapse; border: 2px solid #000; }
      th, td { border: 1.3px solid #000; padding: 5px 6px; color: #000; }
      th { text-align: center; font-weight: bold; }
      .ust-baslik { text-align: center; font-weight: bold; font-size: 11.5pt; line-height: 1.4; margin-bottom: 4px; }
      .alt-baslik { text-align: center; font-weight: bold; font-size: 12pt; margin-bottom: 10px; }
      .ort { text-align: center; }
      .sol { text-align: left; }
      .sag { text-align: right; font-variant-numeric: tabular-nums; }
      .kalin { font-weight: bold; }
      .onay-satir { margin-top: 8px; font-weight: bold; font-size: 9.5pt; line-height: 1.4; }
      .imza-cift { width: 100%; display: flex; justify-content: space-between; margin-top: 26px; font-size: 11pt; line-height: 1.4; padding: 0 36px; }
      .imza-kutu { width: 250px; text-align: center; font-weight: bold; }
      @media print { .no-print { display: none; } }
    </style></head><body>''');
    buf.writeln('<div class="no-print"><button onclick="window.print()">GÜNÜN BORDROLARINI YAZDIR</button></div>');

    // 1. Hakem Bordrosu
    buf.writeln('<div class="sayfa-blok">');
    buf.writeln('<div class="ust-baslik">${_xmlEscape(hakemBordroVerisi.ustBaslik)}</div>');
    buf.writeln('<div class="alt-baslik">${_xmlEscape(hakemBordroVerisi.altBaslik)}</div>');
    buf.writeln('<table style="font-size:9pt;"><thead><tr>'
        '<th>No</th><th>Adı Soyadı</th><th>T.C. KİMLİK NO</th><th>IBAN</th><th>Görevi</th><th>GSB PERSONELİ<br>EVET/HAYIR</th><th>Seans</th><th>Brüt<br>Ücret</th><th>%50</th><th>Yol<br>Ücreti</th><th>Brüt<br>Toplam</th><th>Damga<br>Vergisi</th><th>Ele<br>Geçen</th><th>Alacaklının<br>İmzası</th><th>No</th>'
        '</tr></thead><tbody>');
    for (final s in hakemBordroVerisi.satirlar) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="sol">${_xmlEscape(s.adiSoyadi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.iban)}</td><td class="ort">${_xmlEscape(s.gorevi)}</td><td class="ort">${_xmlEscape(s.gsbPersoneli)}</td><td class="ort">${_xmlEscape(s.seans)}</td><td class="sag">${_xmlEscape(s.brutUcret)}</td><td class="sag">${_xmlEscape(s.yuzdeElli)}</td><td class="sag">${_xmlEscape(s.yolUcreti)}</td><td class="sag">${_xmlEscape(s.brutToplam)}</td><td class="sag">${_xmlEscape(s.damgaVergisi)}</td><td class="sag">${_xmlEscape(s.eleGecen)}</td><td class="ort">${_xmlEscape(s.imza)}</td><td class="ort">${_xmlEscape(s.siraNo)}</td></tr>');
    }
    buf.writeln('<tr class="kalin"><td class="sag" colspan="7">TOPLAM</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamBrutUcret)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamYuzdeElli)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamYolUcreti)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamBrutToplam)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamDamgaVergisi)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamEleGecen)}</td><td></td><td></td></tr>');
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="onay-satir">${_xmlEscape(hakemBordroVerisi.onayMetni)}</div>');
    buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(hakemBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(hakemBordroVerisi.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(hakemBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(hakemBordroVerisi.sagImzaUnvan)}</div></div></div>');
    buf.writeln('</div>');

    // 2. Personel Bordrosu
    buf.writeln('<div class="sayfa-blok">');
    buf.writeln('<div class="ust-baslik">${_xmlEscape(personelBordroVerisi.ustBaslik)}</div>');
    buf.writeln('<div class="alt-baslik">${_xmlEscape(personelBordroVerisi.altBaslik)}</div>');
    buf.writeln('<table style="font-size:9.5pt;"><thead><tr>'
        '<th>No</th><th>Adı Soyadı</th><th>T.C. KİMLİK NO</th><th>Görevi</th><th>GSB PERSONELİ<br>EVET/HAYIR</th><th>Seans</th><th>Brüt<br>Ücret</th><th>%50</th><th>Yol<br>Ücreti</th><th>Brüt<br>Toplam</th><th>Gelir<br>Vergisi</th><th>Damga<br>Vergisi</th><th>Ele<br>Geçen</th><th>Alacaklının<br>İmzası</th><th>No</th>'
        '</tr></thead><tbody>');
    for (final s in personelBordroVerisi.satirlar) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="sol">${_xmlEscape(s.adiSoyadi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.gorevi)}</td><td class="ort">${_xmlEscape(s.gsbPersoneli)}</td><td class="ort">${_xmlEscape(s.seans)}</td><td class="sag">${_xmlEscape(s.brutUcret)}</td><td class="sag">${_xmlEscape(s.yuzdeElli)}</td><td class="sag">${_xmlEscape(s.yolUcreti)}</td><td class="sag">${_xmlEscape(s.brutToplam)}</td><td class="sag">${_xmlEscape(s.gelirVergisi)}</td><td class="sag">${_xmlEscape(s.damgaVergisi)}</td><td class="sag">${_xmlEscape(s.eleGecen)}</td><td class="ort">${_xmlEscape(s.imza)}</td><td class="ort">${_xmlEscape(s.siraNo)}</td></tr>');
    }
    buf.writeln('<tr class="kalin"><td class="sag" colspan="6">TOPLAM</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamBrutUcret)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamYuzdeElli)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamYolUcreti)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamBrutToplam)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamGelirVergisi)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamDamgaVergisi)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamEleGecen)}</td><td></td><td></td></tr>');
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="onay-satir">${_xmlEscape(personelBordroVerisi.onayMetni)}</div>');
    buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(personelBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(personelBordroVerisi.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(personelBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(personelBordroVerisi.sagImzaUnvan)}</div></div></div>');
    buf.writeln('</div>');

    // 3. Sozlesmeli Personel Bordrosu (doluysa veya her zaman ekle)
    if (sozlesmeliBordroVerisi.satirlar.isNotEmpty) {
      buf.writeln('<div class="sayfa-blok">');
      buf.writeln('<div class="ust-baslik">${_xmlEscape(sozlesmeliBordroVerisi.ustBaslik)}</div>');
      buf.writeln('<div class="alt-baslik">${_xmlEscape(sozlesmeliBordroVerisi.altBaslik)}</div>');
      buf.writeln('<table style="font-size:10pt;"><thead><tr>'
          '<th>SIRA<br>NO</th><th>ADI SOYADI</th><th>T.C.KİMLİK NO</th><th>GÖREV YAPTIĞI TARİH</th><th>UNVAN</th><th>GÖREVİ</th><th>SEANS</th><th>BRÜT ÜCRET</th><th>İMZA</th>'
          '</tr></thead><tbody>');
      for (final s in sozlesmeliBordroVerisi.satirlar) {
        buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="ort">${_xmlEscape(s.adiSoyadi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.gorevYaptigiTarih)}</td><td class="ort">${_xmlEscape(s.unvani)}</td><td class="ort">${_xmlEscape(s.gorevi)}</td><td class="ort">${_xmlEscape(s.seans)}</td><td class="sag">${_xmlEscape(s.brutUcret)}</td><td class="ort">${_xmlEscape(s.imza)}</td></tr>');
      }
      buf.writeln('<tr class="kalin"><td class="sag" colspan="6">TOPLAM</td><td class="ort">${_xmlEscape(sozlesmeliBordroVerisi.toplamSeans)}</td><td class="sag">${_xmlEscape(sozlesmeliBordroVerisi.toplamBrutUcret)}</td><td></td></tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">${_xmlEscape(sozlesmeliBordroVerisi.onayMetni)}</div>');
      buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(sozlesmeliBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(sozlesmeliBordroVerisi.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(sozlesmeliBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(sozlesmeliBordroVerisi.sagImzaUnvan)}</div></div></div>');
      buf.writeln('</div>');
    }

    buf.writeln('<script>window.onload=function(){setTimeout(function(){window.print();},300);};</script></body></html>');

    final tempDir = Directory('${ciktiKlasoruGetir().path}${Platform.pathSeparator}onizleme');
    if (!tempDir.existsSync()) tempDir.createSync(recursive: true);
    final htmlFile = File('${tempDir.path}${Platform.pathSeparator}gunun_bordrolari_yazdir.html');
    await htmlFile.writeAsString(buf.toString(), flush: true);

    const chromeExe = r'C:\Program Files\Google\Chrome\Application\chrome.exe';
    const chromeExe86 = r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe';
    if (File(chromeExe).existsSync()) {
      await Process.start(chromeExe, [htmlFile.path], mode: ProcessStartMode.detached);
    } else if (File(chromeExe86).existsSync()) {
      await Process.start(chromeExe86, [htmlFile.path], mode: ProcessStartMode.detached);
    } else {
      await Process.start('cmd', ['/c', 'start', '', htmlFile.path], runInShell: true);
    }
  }

  /// Kullaniciya tek seferde bir klasor sectirip 7 Excel belgesinin tamamini ayni anda kaydeder.
  static Future<List<File>> tumBelgeleriKlasoreExcelKaydet({
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
    required double damgaOraniBinde,
    required String donemBasligi,
    required Map<BelgeTuru, List<List<String>>> ozelSatirlarHaritasi,
    required IlTemsilcisiDilekceVerisi dilekceVerisi,
    required BordroIcmaliVerisi icmalVerisi,
    required PersonelHakemTopluIcmalVerisi topluIcmalVerisi,
    required SozlesmeliBordroVerisi sozlesmeliBordroVerisi,
    required PersonelBordroVerisi personelBordroVerisi,
    required HakemBordroVerisi hakemBordroVerisi,
    required BilgilerBelgesiVerisi bilgilerVerisi,
  }) async {
    Directory hedefKlasor = ciktiKlasoruGetir();
    if (Platform.isWindows) {
      final defaultDir = hedefKlasor.path;
      final scriptFile = File(
          '${hedefKlasor.path}${Platform.pathSeparator}_folder_dialog.ps1');
      final d = String.fromCharCode(36);
      final linesPs = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        '${d}fbd = New-Object System.Windows.Forms.FolderBrowserDialog',
        '${d}fbd.Description = "7 Resmi Excel Belgesinin Kaydedilecegi Klasoru Secin"',
        '${d}fbd.SelectedPath = "$defaultDir"',
        '${d}fbd.ShowNewFolderButton = ${d}true',
        'if (${d}fbd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  [Console]::Out.WriteLine(${d}fbd.SelectedPath)',
        '}',
      ];
      await scriptFile.writeAsString(linesPs.join('\r\n'), flush: true);
      final res = await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', scriptFile.path],
        runInShell: true,
      );
      try {
        if (scriptFile.existsSync()) scriptFile.deleteSync();
      } catch (_) {}
      final secilen =
          (res.stdout ?? '').toString().trim().split('\n').last.trim();
      if (secilen.isEmpty) {
        return <File>[];
      }
      hedefKlasor = Directory(secilen);
    }

    if (!hedefKlasor.existsSync()) {
      hedefKlasor.createSync(recursive: true);
    }

    final List<File> kaydedilenler = <File>[];
    for (final model in tumBelgeModelleri) {
      late final Uint8List xlsxBytes;
      if (model.tur == BelgeTuru.ilTemsilcisiDilekcesi) {
        xlsxBytes = _dilekceXlsxOlustur(dilekceVerisi);
      } else if (model.tur == BelgeTuru.bordroIcmali) {
        xlsxBytes = _bordroIcmaliXlsxOlustur(icmalVerisi);
      } else if (model.tur == BelgeTuru.personelHakemTopluIcmal) {
        xlsxBytes = _topluIcmalXlsxOlustur(topluIcmalVerisi);
      } else if (model.tur == BelgeTuru.sozlesmeliPersonelBordrosu) {
        xlsxBytes = _sozlesmeliBordroXlsxOlustur(sozlesmeliBordroVerisi);
      } else if (model.tur == BelgeTuru.personelBordrosu) {
        xlsxBytes = _personelBordroXlsxOlustur(personelBordroVerisi);
      } else if (model.tur == BelgeTuru.hakemBordrosu) {
        xlsxBytes = _hakemBordroXlsxOlustur(hakemBordroVerisi);
      } else if (model.tur == BelgeTuru.bilgiler) {
        xlsxBytes = _bilgilerBelgesiXlsxOlustur(bilgilerVerisi);
      } else {
        final ozel = ozelSatirlarHaritasi[model.tur];
        final rows = ozel != null
            ? ozel
                .map((r) => r.map((c) => _Hucre(c, stilIndex: 0)).toList())
                .toList()
            : _satirlariHazirla(
                tur: model.tur,
                m: musabakaBilgileri,
                hakemTarifeleri: hakemTarifeleri,
                personelTarifeleri: personelTarifeleri,
                sozlesmeliTarifeleri: sozlesmeliTarifeleri,
                hakemKayitlari: hakemKayitlari,
                personelKayitlari: personelKayitlari,
                sozlesmeliKayitlari: sozlesmeliKayitlari,
                damgaOraniBinde: damgaOraniBinde,
                donemBasligi: donemBasligi,
              );
        xlsxBytes = _xlsxPaketiOlustur(
          sayfaAdi: _guvenliSayfaAdi(model.baslik),
          rows: rows,
        );
      }

      final outFile = File(
          '${hedefKlasor.path}${Platform.pathSeparator}${model.dosyaAdi}');
      await outFile.writeAsBytes(xlsxBytes, flush: true);
      kaydedilenler.add(outFile);
    }

    return kaydedilenler;
  }

  /// 7 resmi belgenin tamamini tek bir yazdirma oturumunda (7 sayfa arka arkaya) Chrome / tarayicida acar.
  static Future<void> tumBelgeleriTekSeferdeYazdir({
    required IlTemsilcisiDilekceVerisi dilekceVerisi,
    required BordroIcmaliVerisi icmalVerisi,
    required PersonelHakemTopluIcmalVerisi topluIcmalVerisi,
    required SozlesmeliBordroVerisi sozlesmeliBordroVerisi,
    required PersonelBordroVerisi personelBordroVerisi,
    required HakemBordroVerisi hakemBordroVerisi,
    required BilgilerBelgesiVerisi bilgilerVerisi,
  }) async {
    final buf = StringBuffer();
    buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
    buf.writeln('<title></title>');
    buf.writeln('''<style>
      @page { size: A4 landscape; margin: 0; }
      * { box-sizing: border-box; color: #000; }
      body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 0; }
      .no-print { position: fixed; top: 12px; right: 12px; z-index: 999; }
      .no-print button { background: #0F2942; color: #fff !important; border: none; padding: 9px 18px; font-weight: bold; border-radius: 6px; cursor: pointer; box-shadow: 0 3px 10px rgba(0,0,0,0.25); }
      .sayfa-blok { width: 100%; padding: 14mm 12mm 10mm 12mm; page-break-after: always; break-after: page; }
      .sayfa-blok:last-of-type { page-break-after: auto; break-after: auto; }
      .dilekce-kagit { max-width: 720px; margin: 0 auto; font-family: "Times New Roman", Times, serif; font-size: 12pt; }
      .makam { text-align: center; font-weight: bold; font-size: 12pt; line-height: 1.45; margin-bottom: 18px; }
      .paragraf { font-size: 12pt; line-height: 1.5; text-align: justify; text-indent: 14mm; margin: 0 0 10px 0; }
      .imza-sag-tek { width: 100%; display: flex; justify-content: flex-end; margin-top: 20px; margin-bottom: 22px; }
      .imza-kutu { width: 250px; text-align: center; font-size: 11.5pt; line-height: 1.4; }
      .cizelge-baslik { text-align: left; font-weight: bold; font-size: 12pt; letter-spacing: 2px; margin-bottom: 2px; }
      table { width: 100%; border-collapse: collapse; border: 2px solid #000; }
      th, td { border: 1.3px solid #000; padding: 5px 6px; color: #000; }
      th { text-align: center; font-weight: bold; }
      .ust-kutu { border: 2px solid #000; padding: 10px 14px; text-align: center; font-weight: bold; font-size: 12pt; line-height: 1.45; margin-bottom: 12px; }
      .ust-baslik { text-align: center; font-weight: bold; font-size: 11.5pt; line-height: 1.4; margin-bottom: 4px; }
      .alt-baslik { text-align: center; font-weight: bold; font-size: 12pt; margin-bottom: 10px; }
      .ort { text-align: center; }
      .sol { text-align: left; }
      .sag { text-align: right; font-variant-numeric: tabular-nums; }
      .kalin { font-weight: bold; }
      .onay-satir { margin-top: 8px; font-weight: bold; font-size: 9.5pt; line-height: 1.4; }
      .imza-cift { width: 100%; display: flex; justify-content: space-between; margin-top: 26px; font-size: 11pt; line-height: 1.4; }
      th.sira-dik { writing-mode: vertical-rl; transform: rotate(180deg); width: 28px; padding: 6px 2px; }
      @media print {
        .no-print { display: none; }
      }
    </style></head><body>''');
    buf.writeln('<div class="no-print"><button onclick="window.print()">7 BELGEYİ TEK SEFERDE YAZDIR</button></div>');

    // 1. Il Temsilcisi Dilekcesi
    buf.writeln('<div class="sayfa-blok"><div class="dilekce-kagit">');
    final makamParca = dilekceVerisi.makamBasligi.split('\n');
    final String makamHtml = makamParca.length > 1
        ? '${_xmlEscape(makamParca.first)}<br><span style="font-size:13.5pt;">${_xmlEscape(makamParca.sublist(1).join(' '))}</span>'
        : _xmlEscape(dilekceVerisi.makamBasligi);
    buf.writeln('<div class="makam">$makamHtml</div>');
    for (final p in dilekceVerisi.dilekceMetni.split('\n')) {
      if (p.trim().isNotEmpty) {
        buf.writeln('<p class="paragraf">${_xmlEscape(p.trim())}</p>');
      }
    }
    buf.writeln('<div class="imza-sag-tek"><div class="imza-kutu">'
        '<div class="kalin">${_xmlEscape(dilekceVerisi.mudurUnvani)}</div>'
        '<div>${_xmlEscape(dilekceVerisi.mudurAdi)}</div>'
        '</div></div>');
    buf.writeln('<div class="cizelge-baslik">M Ü S A B A K A N I N</div>');
    buf.writeln('<table style="font-size:11.5pt;"><thead><tr>'
        '<th style="width:36%">TARİH</th>'
        '<th style="width:32%">BAŞLAMA SAATİ</th>'
        '<th style="width:32%">BİTİŞ SAATİ</th>'
        '</tr></thead><tbody>');
    for (final g in dilekceVerisi.gunSatirlari) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(g.tarih)}</td><td class="ort">${_xmlEscape(g.baslamaSaati)}</td><td class="ort">${_xmlEscape(g.bitisSaati)}</td></tr>');
    }
    buf.writeln('</tbody></table></div></div>');

    // 2. Bordro Icmali
    buf.writeln('<div class="sayfa-blok">');
    buf.writeln('<div class="ust-kutu">${_xmlEscape(icmalVerisi.kirmiziBaslikKismi)} ${_xmlEscape(icmalVerisi.siyahBaslikKismi)}</div>');
    buf.writeln('<table style="font-size:11.5pt;"><thead><tr>'
        '<th style="width:19%">Görevin Nevi</th>'
        '<th style="width:21%">Müsabaka Tarihi</th>'
        '<th style="width:15%">Brüt Toplam</th>'
        '<th style="width:15%">Gelir Vergisi</th>'
        '<th style="width:15%">Damga Vergisi</th>'
        '<th style="width:15%">Net Ödenen</th>'
        '</tr></thead><tbody>'
        '<tr><td class="sol">Personel Ücreti</td><td class="ort" rowspan="2">${_xmlEscape(icmalVerisi.musabakaTarihi)}</td>'
        '<td class="sag">${_xmlEscape(icmalVerisi.personelBrut)}</td><td class="sag">${_xmlEscape(icmalVerisi.personelGelirVergisi)}</td><td class="sag">${_xmlEscape(icmalVerisi.personelDamgaVergisi)}</td><td class="sag kalin">${_xmlEscape(icmalVerisi.personelNetOdenen)}</td></tr>'
        '<tr><td class="sol">Hakem Tazminatı</td>'
        '<td class="sag">${_xmlEscape(icmalVerisi.hakemBrut)}</td><td class="sag">${_xmlEscape(icmalVerisi.hakemGelirVergisi)}</td><td class="sag">${_xmlEscape(icmalVerisi.hakemDamgaVergisi)}</td><td class="sag">${_xmlEscape(icmalVerisi.hakemNetOdenen)}</td></tr>'
        '<tr class="kalin"><td class="sag" colspan="2">TOPLAM</td>'
        '<td class="sag">${_xmlEscape(icmalVerisi.toplamBrut)}</td><td class="sag">${_xmlEscape(icmalVerisi.toplamGelirVergisi)}</td><td class="sag">${_xmlEscape(icmalVerisi.toplamDamgaVergisi)}</td><td class="sag">${_xmlEscape(icmalVerisi.toplamNetOdenen)}</td></tr>'
        '</tbody></table>');
    buf.writeln('<div class="imza-sag-tek"><div class="imza-kutu"><div class="kalin">${_xmlEscape(icmalVerisi.saymanAdi)}</div><div>${_xmlEscape(icmalVerisi.saymanUnvani)}</div></div></div>');
    buf.writeln('</div>');

    // 3. Personel-Hakem Toplu Icmal
    buf.writeln('<div class="sayfa-blok"><div style="max-width:780px;margin:0 auto;">');
    buf.writeln('<div class="ust-kutu">${_xmlEscape(topluIcmalVerisi.ustBaslik)}</div>');
    buf.writeln('<table style="font-size:10.5pt;"><thead>'
        '<tr><th class="sira-dik" rowspan="2">Sıra No</th><th rowspan="2" style="width:37%">AD SOYAD</th><th rowspan="2" style="width:19%">GÖREVİ</th><th style="width:19%">TARİH</th><th rowspan="2" style="width:19%">TOPLAM<br>TUTAR</th></tr>'
        '<tr><th>${_xmlEscape(topluIcmalVerisi.musabakaTarihi)}</th></tr>'
        '</thead><tbody>');
    for (final s in topluIcmalVerisi.satirlar) {
      buf.writeln('<tr><td class="ort kalin">${_xmlEscape(s.siraNo)}</td><td class="sol kalin">${_xmlEscape(s.adSoyad)}</td><td class="ort kalin">${_xmlEscape(s.gorevi)}</td><td class="sag kalin">${_xmlEscape(s.tutar1)}</td><td class="sag kalin">${_xmlEscape(s.tutar2)}</td></tr>');
    }
    buf.writeln('<tr class="kalin"><td class="sag" colspan="3">TOPLAM</td><td class="sag">${_xmlEscape(topluIcmalVerisi.toplamTutar1)}</td><td class="sag">${_xmlEscape(topluIcmalVerisi.toplamTutar2)}</td></tr>');
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="imza-sag-tek"><div class="imza-kutu kalin"><div>${_xmlEscape(topluIcmalVerisi.saymanAdi)}</div><div>${_xmlEscape(topluIcmalVerisi.saymanUnvani)}</div></div></div>');
    buf.writeln('</div></div>');

    // 4. Sozlesmeli Personel Bordrosu
    buf.writeln('<div class="sayfa-blok">');
    buf.writeln('<div class="ust-baslik">${_xmlEscape(sozlesmeliBordroVerisi.ustBaslik)}</div>');
    buf.writeln('<div class="alt-baslik">${_xmlEscape(sozlesmeliBordroVerisi.altBaslik)}</div>');
    buf.writeln('<table style="font-size:10pt;"><thead><tr>'
        '<th>SIRA<br>NO</th><th>ADI SOYADI</th><th>T.C.KİMLİK NO</th><th>GÖREV YAPTIĞI TARİH</th><th>UNVAN</th><th>GÖREVİ</th><th>SEANS</th><th>BRÜT ÜCRET</th><th>İMZA</th>'
        '</tr></thead><tbody>');
    for (final s in sozlesmeliBordroVerisi.satirlar) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="ort">${_xmlEscape(s.adiSoyadi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.gorevYaptigiTarih)}</td><td class="ort">${_xmlEscape(s.unvani)}</td><td class="ort">${_xmlEscape(s.gorevi)}</td><td class="ort">${_xmlEscape(s.seans)}</td><td class="sag">${_xmlEscape(s.brutUcret)}</td><td class="ort">${_xmlEscape(s.imza)}</td></tr>');
    }
    buf.writeln('<tr class="kalin"><td class="sag" colspan="6">TOPLAM</td><td class="ort">${_xmlEscape(sozlesmeliBordroVerisi.toplamSeans)}</td><td class="sag">${_xmlEscape(sozlesmeliBordroVerisi.toplamBrutUcret)}</td><td></td></tr>');
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="onay-satir">${_xmlEscape(sozlesmeliBordroVerisi.onayMetni)}</div>');
    buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(sozlesmeliBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(sozlesmeliBordroVerisi.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(sozlesmeliBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(sozlesmeliBordroVerisi.sagImzaUnvan)}</div></div></div>');
    buf.writeln('</div>');

    // 5. Personel Bordrosu
    buf.writeln('<div class="sayfa-blok">');
    buf.writeln('<div class="ust-baslik">${_xmlEscape(personelBordroVerisi.ustBaslik)}</div>');
    buf.writeln('<div class="alt-baslik">${_xmlEscape(personelBordroVerisi.altBaslik)}</div>');
    buf.writeln('<table style="font-size:9.5pt;"><thead><tr>'
        '<th>No</th><th>Adı Soyadı</th><th>T.C. KİMLİK NO</th><th>Görevi</th><th>GSB PERSONELİ<br>EVET/HAYIR</th><th>Seans</th><th>Brüt<br>Ücret</th><th>%50</th><th>Yol<br>Ücreti</th><th>Brüt<br>Toplam</th><th>Gelir<br>Vergisi</th><th>Damga<br>Vergisi</th><th>Ele<br>Geçen</th><th>Alacaklının<br>İmzası</th><th>No</th>'
        '</tr></thead><tbody>');
    for (final s in personelBordroVerisi.satirlar) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="sol">${_xmlEscape(s.adiSoyadi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.gorevi)}</td><td class="ort">${_xmlEscape(s.gsbPersoneli)}</td><td class="ort">${_xmlEscape(s.seans)}</td><td class="sag">${_xmlEscape(s.brutUcret)}</td><td class="sag">${_xmlEscape(s.yuzdeElli)}</td><td class="sag">${_xmlEscape(s.yolUcreti)}</td><td class="sag">${_xmlEscape(s.brutToplam)}</td><td class="sag">${_xmlEscape(s.gelirVergisi)}</td><td class="sag">${_xmlEscape(s.damgaVergisi)}</td><td class="sag">${_xmlEscape(s.eleGecen)}</td><td class="ort">${_xmlEscape(s.imza)}</td><td class="ort">${_xmlEscape(s.siraNo)}</td></tr>');
    }
    buf.writeln('<tr class="kalin"><td class="sag" colspan="6">TOPLAM</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamBrutUcret)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamYuzdeElli)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamYolUcreti)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamBrutToplam)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamGelirVergisi)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamDamgaVergisi)}</td><td class="sag">${_xmlEscape(personelBordroVerisi.toplamEleGecen)}</td><td></td><td></td></tr>');
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="onay-satir">${_xmlEscape(personelBordroVerisi.onayMetni)}</div>');
    buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(personelBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(personelBordroVerisi.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(personelBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(personelBordroVerisi.sagImzaUnvan)}</div></div></div>');
    buf.writeln('</div>');

    // 6. Hakem Bordrosu
    buf.writeln('<div class="sayfa-blok">');
    buf.writeln('<div class="ust-baslik">${_xmlEscape(hakemBordroVerisi.ustBaslik)}</div>');
    buf.writeln('<div class="alt-baslik">${_xmlEscape(hakemBordroVerisi.altBaslik)}</div>');
    buf.writeln('<table style="font-size:9pt;"><thead><tr>'
        '<th>No</th><th>Adı Soyadı</th><th>T.C. KİMLİK NO</th><th>IBAN</th><th>Görevi</th><th>GSB PERSONELİ<br>EVET/HAYIR</th><th>Seans</th><th>Brüt<br>Ücret</th><th>%50</th><th>Yol<br>Ücreti</th><th>Brüt<br>Toplam</th><th>Damga<br>Vergisi</th><th>Ele<br>Geçen</th><th>Alacaklının<br>İmzası</th><th>No</th>'
        '</tr></thead><tbody>');
    for (final s in hakemBordroVerisi.satirlar) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="sol">${_xmlEscape(s.adiSoyadi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.iban)}</td><td class="ort">${_xmlEscape(s.gorevi)}</td><td class="ort">${_xmlEscape(s.gsbPersoneli)}</td><td class="ort">${_xmlEscape(s.seans)}</td><td class="sag">${_xmlEscape(s.brutUcret)}</td><td class="sag">${_xmlEscape(s.yuzdeElli)}</td><td class="sag">${_xmlEscape(s.yolUcreti)}</td><td class="sag">${_xmlEscape(s.brutToplam)}</td><td class="sag">${_xmlEscape(s.damgaVergisi)}</td><td class="sag">${_xmlEscape(s.eleGecen)}</td><td class="ort">${_xmlEscape(s.imza)}</td><td class="ort">${_xmlEscape(s.siraNo)}</td></tr>');
    }
    buf.writeln('<tr class="kalin"><td class="sag" colspan="7">TOPLAM</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamBrutUcret)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamYuzdeElli)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamYolUcreti)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamBrutToplam)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamDamgaVergisi)}</td><td class="sag">${_xmlEscape(hakemBordroVerisi.toplamEleGecen)}</td><td></td><td></td></tr>');
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="onay-satir">${_xmlEscape(hakemBordroVerisi.onayMetni)}</div>');
    buf.writeln('<div class="imza-cift"><div class="imza-kutu"><div>${_xmlEscape(hakemBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(hakemBordroVerisi.solImzaUnvan)}</div></div><div class="imza-kutu"><div>${_xmlEscape(hakemBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(hakemBordroVerisi.sagImzaUnvan)}</div></div></div>');
    buf.writeln('</div>');

    // 7. Bilgiler Belgesi
    buf.writeln('<div class="sayfa-blok"><div style="max-width:860px;margin:0 auto;">');
    buf.writeln('<div class="ust-baslik">${_xmlEscape(bilgilerVerisi.ustBaslik)}</div>');
    buf.writeln('<div class="alt-baslik">${_xmlEscape(bilgilerVerisi.altBaslik)}</div>');
    buf.writeln('<table style="font-size:10pt;"><thead><tr>'
        '<th class="sira-dik">Sıra No</th><th>AD SOYAD</th><th>TELEFON NUMARASI</th><th>T.C. KİMLİK NO</th><th>IBAN NO</th><th>UNVAN</th>'
        '</tr></thead><tbody>');
    for (final s in bilgilerVerisi.satirlar) {
      buf.writeln('<tr><td class="ort">${_xmlEscape(s.siraNo)}</td><td class="sol">${_xmlEscape(s.adSoyad)}</td><td class="ort">${_xmlEscape(s.telefonNumarasi)}</td><td class="ort">${_xmlEscape(s.tcKimlikNo)}</td><td class="ort">${_xmlEscape(s.ibanNo)}</td><td class="ort">${_xmlEscape(s.unvani)}</td></tr>');
    }
    buf.writeln('</tbody></table>');
    buf.writeln('<div class="imza-sag-tek"><div class="imza-kutu"><div>${_xmlEscape(bilgilerVerisi.sagImzaAd)}</div><div>${_xmlEscape(bilgilerVerisi.sagImzaUnvan)}</div></div></div>');
    buf.writeln('</div></div>');

    buf.writeln('<script>window.onload=function(){setTimeout(function(){window.print();},300);};</script></body></html>');

    final tempDir = Directory('${ciktiKlasoruGetir().path}${Platform.pathSeparator}onizleme');
    if (!tempDir.existsSync()) tempDir.createSync(recursive: true);
    final htmlFile = File('${tempDir.path}${Platform.pathSeparator}tum_belgeler_7_sayfa_yazdir.html');
    await htmlFile.writeAsString(buf.toString(), flush: true);

    const chromeExe = r'C:\Program Files\Google\Chrome\Application\chrome.exe';
    const chromeExe86 = r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe';
    if (File(chromeExe).existsSync()) {
      await Process.start(chromeExe, [htmlFile.path], mode: ProcessStartMode.detached);
    } else if (File(chromeExe86).existsSync()) {
      await Process.start(chromeExe86, [htmlFile.path], mode: ProcessStartMode.detached);
    } else {
      await Process.start('cmd', ['/c', 'start', '', htmlFile.path], runInShell: true);
    }
  }

  /// Belgeyi Chrome / varsayilan tarayicida yazdirmaya hazir sayfa olarak acar.
  static Future<void> tarayicidaYazdirAc({
    required BelgeBilgiModeli belge,
    required List<List<String>> satirlar,
    required String ustBaslik,
    IlTemsilcisiDilekceVerisi? dilekceVerisi,
    BordroIcmaliVerisi? icmalVerisi,
    PersonelHakemTopluIcmalVerisi? topluIcmalVerisi,
    SozlesmeliBordroVerisi? sozlesmeliBordroVerisi,
    PersonelBordroVerisi? personelBordroVerisi,
    HakemBordroVerisi? hakemBordroVerisi,
    BilgilerBelgesiVerisi? bilgilerVerisi,
  }) async {
    final buf = StringBuffer();

    if (belge.tur == BelgeTuru.ilTemsilcisiDilekcesi && dilekceVerisi != null) {
      final makamHtml =
          () {
            final p = dilekceVerisi.makamBasligi.split('\n');
            if (p.length <= 1) return _xmlEscape(dilekceVerisi.makamBasligi).replaceAll('\n', '<br>');
            return '${_xmlEscape(p.first)}<br><span style="font-size:13.5pt;">${_xmlEscape(p.sublist(1).join(' '))}</span>';
          }();
      final paragraflar = dilekceVerisi.dilekceMetni.split('\n');
      final metinHtml = StringBuffer();
      for (final p in paragraflar) {
        final temiz = p.trim();
        if (temiz.isEmpty) continue;
        metinHtml.writeln('<p class="paragraf">${_xmlEscape(temiz)}</p>');
      }
      final tabloSatirlari = StringBuffer();
      for (final g in dilekceVerisi.gunSatirlari) {
        tabloSatirlari.writeln(
          '<tr>'
          '<td>${_xmlEscape(g.tarih)}</td>'
          '<td>${_xmlEscape(g.baslamaSaati)}</td>'
          '<td>${_xmlEscape(g.bitisSaati)}</td>'
          '</tr>',
        );
      }

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 portrait; margin: 0; }
        body { font-family: "Times New Roman", Times, serif; font-size: 12pt; color: #000; background: #fff; margin: 0; padding: 20mm 22mm; box-sizing: border-box; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-family: "Times New Roman", Times, serif; font-size: 12pt; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .paper { width: 100%; background: #fff; }
        .makam { text-align: center; font-weight: bold; font-size: 12pt; line-height: 1.45; margin-bottom: 22px; }
        .paragraf { font-size: 12pt; line-height: 1.55; text-align: justify; text-indent: 14mm; margin: 0 0 12px 0; }
        .imza-alan { width: 100%; display: flex; justify-content: flex-end; margin-top: 24px; margin-bottom: 28px; }
        .imza-kutu { width: 240px; text-align: center; font-size: 12pt; line-height: 1.45; }
        .imza-unvan { font-weight: bold; margin-bottom: 4px; }
        .cizelge-baslik { text-align: left; font-weight: bold; font-size: 12pt; letter-spacing: 2px; line-height: 1.0; margin-bottom: 1px; }
        table.cizelge { width: 100%; border-collapse: collapse; font-size: 12pt; }
        table.cizelge th, table.cizelge td { border: 1px solid #000; padding: 6px 10px; text-align: center; height: 24px; font-size: 12pt; }
        table.cizelge th { background: #f3f4f6; font-weight: bold; }
        @media print {
          .no-print { display: none; }
          body { padding: 20mm 22mm; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="paper">');
      buf.writeln('<div class="makam">$makamHtml</div>');
      buf.writeln(metinHtml.toString());
      buf.writeln('<div class="imza-alan"><div class="imza-kutu">'
          '<div class="imza-unvan">${_xmlEscape(dilekceVerisi.mudurUnvani)}</div>'
          '<div>${_xmlEscape(dilekceVerisi.mudurAdi)}</div>'
          '</div></div>');
      buf.writeln('<div class="cizelge-baslik">M Ü S A B A K A N I N</div>');
      buf.writeln('<table class="cizelge"><thead><tr>'
          '<th style="width:36%">TARİH</th>'
          '<th style="width:32%">BAŞLAMA SAATİ</th>'
          '<th style="width:32%">BİTİŞ SAATİ</th>'
          '</tr></thead><tbody>');
      buf.writeln(tabloSatirlari.toString());
      buf.writeln('</tbody></table>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else if (belge.tur == BelgeTuru.bordroIcmali && icmalVerisi != null) {
      final kirmiziHtml = _xmlEscape(icmalVerisi.kirmiziBaslikKismi);
      final siyahHtml = _xmlEscape(icmalVerisi.siyahBaslikKismi);
      final tarihHtml = _xmlEscape(icmalVerisi.musabakaTarihi);

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 landscape; margin: 0; }
        body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 28px 24px; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .icmal-wrap { max-width: 980px; margin: 28px auto 0 auto; }
        .ust-kutu { border: 2px solid #000; padding: 14px 16px; text-align: center; font-weight: bold; font-size: 13pt; line-height: 1.55; margin-bottom: 20px; }
        .kirmizi { color: #000000; }
        .siyah { color: #000000; margin-left: 8px; }
        table.icmal { width: 100%; border-collapse: collapse; border: 2px solid #000; font-size: 12pt; }
        table.icmal th, table.icmal td { border: 1.5px solid #000; padding: 14px 12px; }
        table.icmal th { text-align: center; font-weight: bold; font-size: 12pt; height: 54px; }
        td.nevi { text-align: left; height: 56px; }
        td.tarih-hucre { text-align: center; color: #000000; vertical-align: middle; font-size: 12pt; }
        td.sayi { text-align: right; font-variant-numeric: tabular-nums; }
        td.sayi-kalin { text-align: right; font-weight: bold; font-variant-numeric: tabular-nums; }
        tr.toplam-satir td { border-top: 2px solid #000; font-weight: bold; padding: 10px 12px; }
        td.toplam-etiket { text-align: right; font-weight: bold; }
        @media print {
          .no-print { display: none; }
          body { padding: 24mm 18mm 16mm 18mm; }
          .icmal-wrap { margin-top: 0; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="icmal-wrap">');
      buf.writeln('<div class="ust-kutu"><span class="kirmizi">$kirmiziHtml</span> <span class="siyah">$siyahHtml</span></div>');
      buf.writeln('<table class="icmal"><thead><tr>'
          '<th style="width:19%">Görevin Nevi</th>'
          '<th style="width:21%">Müsabaka Tarihi</th>'
          '<th style="width:15%">Brüt Toplam</th>'
          '<th style="width:15%">Gelir Vergisi</th>'
          '<th style="width:15%">Damga Vergisi</th>'
          '<th style="width:15%">Net Ödenen</th>'
          '</tr></thead><tbody>');
      buf.writeln('<tr>'
          '<td class="nevi">Personel Ücreti</td>'
          '<td class="tarih-hucre" rowspan="2">$tarihHtml</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.personelBrut)}</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.personelGelirVergisi)}</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.personelDamgaVergisi)}</td>'
          '<td class="sayi-kalin">${_xmlEscape(icmalVerisi.personelNetOdenen)}</td>'
          '</tr>');
      buf.writeln('<tr>'
          '<td class="nevi">Hakem Tazminatı</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.hakemBrut)}</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.hakemGelirVergisi)}</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.hakemDamgaVergisi)}</td>'
          '<td class="sayi">${_xmlEscape(icmalVerisi.hakemNetOdenen)}</td>'
          '</tr>');
      buf.writeln('<tr class="toplam-satir">'
          '<td class="toplam-etiket" colspan="2">TOPLAM</td>'
          '<td class="sayi-kalin">${_xmlEscape(icmalVerisi.toplamBrut)}</td>'
          '<td class="sayi-kalin">${_xmlEscape(icmalVerisi.toplamGelirVergisi)}</td>'
          '<td class="sayi-kalin">${_xmlEscape(icmalVerisi.toplamDamgaVergisi)}</td>'
          '<td class="sayi-kalin">${_xmlEscape(icmalVerisi.toplamNetOdenen)}</td>'
          '</tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div style="width:100%;display:flex;justify-content:flex-end;margin-top:26px;">'
          '<div style="width:280px;text-align:center;font-size:12pt;line-height:1.45;">'
          '<div style="font-weight:bold;">${_xmlEscape(icmalVerisi.saymanAdi)}</div>'
          '<div>${_xmlEscape(icmalVerisi.saymanUnvani)}</div>'
          '</div></div>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else if (belge.tur == BelgeTuru.personelHakemTopluIcmal &&
        topluIcmalVerisi != null) {
      final baslikHtml = _xmlEscape(topluIcmalVerisi.ustBaslik);
      final tarihHtml = _xmlEscape(topluIcmalVerisi.musabakaTarihi);
      final satirlarHtml = StringBuffer();
      for (final s in topluIcmalVerisi.satirlar) {
        satirlarHtml.writeln(
          '<tr>'
          '<td class="sira">${_xmlEscape(s.siraNo)}</td>'
          '<td class="ad">${_xmlEscape(s.adSoyad)}</td>'
          '<td class="gorev">${_xmlEscape(s.gorevi)}</td>'
          '<td class="tutar">${_xmlEscape(s.tutar1)}</td>'
          '<td class="tutar">${_xmlEscape(s.tutar2)}</td>'
          '</tr>',
        );
      }

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 portrait; margin: 0; }
        body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 24px 20px; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .wrap { max-width: 780px; margin: 16px auto 0 auto; }
        .ust-kutu { border: 2px solid #000; padding: 10px 12px; text-align: center; font-weight: bold; font-size: 11.5pt; line-height: 1.45; margin-bottom: 4px; }
        table.toplu { width: 100%; border-collapse: collapse; border: 2px solid #000; font-size: 11pt; }
        table.toplu th, table.toplu td { border: 1.4px solid #000; padding: 6px 8px; }
        table.toplu th { text-align: center; font-weight: bold; }
        th.sira-dik { writing-mode: vertical-rl; transform: rotate(180deg); width: 34px; padding: 6px 2px; }
        td.sira { text-align: center; font-weight: bold; width: 34px; }
        td.ad { text-align: left; font-weight: bold; }
        td.gorev { text-align: center; font-weight: bold; }
        td.tutar { text-align: right; font-weight: bold; font-size: 12pt; font-variant-numeric: tabular-nums; }
        tr.toplam-satir td { border-top: 2px solid #000; font-weight: bold; padding: 8px; }
        td.toplam-etiket { text-align: right; font-weight: bold; }
        .imza-alan { width: 100%; display: flex; justify-content: flex-end; margin-top: 18px; }
        .imza-kutu { width: 290px; text-align: center; font-weight: bold; font-size: 11.5pt; line-height: 1.4; }
        @media print {
          .no-print { display: none; }
          body { padding: 16mm 14mm 12mm 14mm; }
          .wrap { margin-top: 0; max-width: none; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="wrap">');
      buf.writeln('<div class="ust-kutu">$baslikHtml</div>');
      buf.writeln('<table class="toplu"><thead>'
          '<tr>'
          '<th class="sira-dik" rowspan="2">Sıra No</th>'
          '<th rowspan="2" style="width:37%">AD SOYAD</th>'
          '<th rowspan="2" style="width:19%">GÖREVİ</th>'
          '<th style="width:19%">TARİH</th>'
          '<th rowspan="2" style="width:19%">TOPLAM<br>TUTAR</th>'
          '</tr>'
          '<tr><th style="font-size:10.5pt;">$tarihHtml</th></tr>'
          '</thead><tbody>');
      buf.writeln(satirlarHtml.toString());
      buf.writeln('<tr class="toplam-satir">'
          '<td class="toplam-etiket" colspan="3">TOPLAM</td>'
          '<td class="tutar">${_xmlEscape(topluIcmalVerisi.toplamTutar1)}</td>'
          '<td class="tutar">${_xmlEscape(topluIcmalVerisi.toplamTutar2)}</td>'
          '</tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="imza-alan"><div class="imza-kutu">'
          '<div>${_xmlEscape(topluIcmalVerisi.saymanAdi)}</div>'
          '<div>${_xmlEscape(topluIcmalVerisi.saymanUnvani)}</div>'
          '</div></div>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else if (belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu &&
        sozlesmeliBordroVerisi != null) {
      final ustHtml = _xmlEscape(sozlesmeliBordroVerisi.ustBaslik);
      final altHtml = _xmlEscape(sozlesmeliBordroVerisi.altBaslik);
      final onayHtml = _xmlEscape(sozlesmeliBordroVerisi.onayMetni);
      final satirHtml = StringBuffer();
      for (final s in sozlesmeliBordroVerisi.satirlar) {
        satirHtml.writeln(
          '<tr>'
          '<td class="ort">${_xmlEscape(s.siraNo)}</td>'
          '<td class="ort">${_xmlEscape(s.adiSoyadi)}</td>'
          '<td class="ort">${_xmlEscape(s.tcKimlikNo)}</td>'
          '<td class="ort">${_xmlEscape(s.gorevYaptigiTarih)}</td>'
          '<td class="ort">${_xmlEscape(s.unvani)}</td>'
          '<td class="ort">${_xmlEscape(s.gorevi)}</td>'
          '<td class="ort">${_xmlEscape(s.seans)}</td>'
          '<td class="sag">${_xmlEscape(s.brutUcret)}</td>'
          '<td class="ort">${_xmlEscape(s.imza)}</td>'
          '</tr>',
        );
      }

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 landscape; margin: 0; }
        body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 24px 20px; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .wrap { max-width: 1080px; margin: 18px auto 0 auto; }
        .ust-baslik { text-align: center; font-weight: bold; font-size: 12.5pt; line-height: 1.45; margin-bottom: 4px; }
        .alt-baslik { text-align: center; font-weight: bold; font-size: 13pt; margin-bottom: 12px; }
        table.soz { width: 100%; border-collapse: collapse; border: 2px solid #000; font-size: 11pt; }
        table.soz th, table.soz td { border: 1.4px solid #000; padding: 7px 6px; }
        table.soz th { text-align: center; font-weight: bold; font-size: 10.5pt; }
        td.ort { text-align: center; }
        td.sag { text-align: right; font-variant-numeric: tabular-nums; }
        tr.toplam-satir td { font-weight: bold; }
        .onay-satir { margin-top: 8px; font-weight: bold; font-size: 10.5pt; line-height: 1.4; }
        .imza-satir { width: 100%; display: flex; justify-content: space-between; margin-top: 34px; font-size: 11.5pt; line-height: 1.4; }
        .imza-kutu { width: 260px; text-align: center; }
        @media print {
          .no-print { display: none; }
          body { padding: 18mm 14mm 14mm 14mm; }
          .wrap { margin-top: 0; max-width: none; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="wrap">');
      buf.writeln('<div class="ust-baslik">$ustHtml</div>');
      buf.writeln('<div class="alt-baslik">$altHtml</div>');
      buf.writeln('<table class="soz"><thead><tr>'
          '<th style="width:6%">SIRA<br>NO</th>'
          '<th style="width:17%">ADI SOYADI</th>'
          '<th style="width:13%">T.C.KİMLİK NO</th>'
          '<th style="width:14%">GÖREV YAPTIĞI TARİH</th>'
          '<th style="width:15%">UNVAN</th>'
          '<th style="width:12%">GÖREVİ</th>'
          '<th style="width:6%">SEANS</th>'
          '<th style="width:10%">BRÜT ÜCRET</th>'
          '<th style="width:7%">İMZA</th>'
          '</tr></thead><tbody>');
      buf.writeln(satirHtml.toString());
      buf.writeln('<tr class="toplam-satir">'
          '<td colspan="6" style="text-align:right;padding-right:10px;">TOPLAM</td>'
          '<td class="ort">${_xmlEscape(sozlesmeliBordroVerisi.toplamSeans)}</td>'
          '<td class="sag">${_xmlEscape(sozlesmeliBordroVerisi.toplamBrutUcret)}</td>'
          '<td></td>'
          '</tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">$onayHtml</div>');
      buf.writeln('<div class="imza-satir">'
          '<div class="imza-kutu"><div>${_xmlEscape(sozlesmeliBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(sozlesmeliBordroVerisi.solImzaUnvan)}</div></div>'
          '<div class="imza-kutu"><div>${_xmlEscape(sozlesmeliBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(sozlesmeliBordroVerisi.sagImzaUnvan)}</div></div>'
          '</div>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else if (belge.tur == BelgeTuru.personelBordrosu &&
        personelBordroVerisi != null) {
      final ustHtml = _xmlEscape(personelBordroVerisi.ustBaslik);
      final altHtml = _xmlEscape(personelBordroVerisi.altBaslik);
      final onayHtml = _xmlEscape(personelBordroVerisi.onayMetni);
      final satirHtml = StringBuffer();
      for (final s in personelBordroVerisi.satirlar) {
        satirHtml.writeln(
          '<tr>'
          '<td class="ort">${_xmlEscape(s.siraNo)}</td>'
          '<td class="sol">${_xmlEscape(s.adiSoyadi)}</td>'
          '<td class="ort">${_xmlEscape(s.tcKimlikNo)}</td>'
          '<td class="ort">${_xmlEscape(s.gorevi)}</td>'
          '<td class="ort">${_xmlEscape(s.gsbPersoneli)}</td>'
          '<td class="ort">${_xmlEscape(s.seans)}</td>'
          '<td class="sag">${_xmlEscape(s.brutUcret)}</td>'
          '<td class="sag">${_xmlEscape(s.yuzdeElli)}</td>'
          '<td class="sag">${_xmlEscape(s.yolUcreti)}</td>'
          '<td class="sag">${_xmlEscape(s.brutToplam)}</td>'
          '<td class="sag">${_xmlEscape(s.gelirVergisi)}</td>'
          '<td class="sag">${_xmlEscape(s.damgaVergisi)}</td>'
          '<td class="sag">${_xmlEscape(s.eleGecen)}</td>'
          '<td class="ort">${_xmlEscape(s.imza)}</td>'
          '<td class="ort">${_xmlEscape(s.siraNo)}</td>'
          '</tr>',
        );
      }

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 landscape; margin: 0; }
        body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 20px 14px; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .wrap { max-width: 1140px; margin: 16px auto 0 auto; }
        .ust-baslik { text-align: center; font-weight: bold; font-size: 12pt; line-height: 1.4; margin-bottom: 4px; color: #000; }
        .alt-baslik { text-align: center; font-weight: bold; font-size: 12.5pt; margin-bottom: 10px; color: #000; }
        table.per { width: 100%; border-collapse: collapse; border: 2px solid #000; font-size: 10pt; color: #000; }
        table.per th, table.per td { border: 1.3px solid #000; padding: 5px 4px; color: #000; }
        table.per th { text-align: center; font-weight: bold; font-size: 9.5pt; }
        td.ort { text-align: center; }
        td.sol { text-align: left; }
        td.sag { text-align: right; font-variant-numeric: tabular-nums; }
        tr.toplam-satir td { font-weight: bold; }
        .onay-satir { margin-top: 8px; font-weight: bold; font-size: 10pt; line-height: 1.4; color: #000; }
        .imza-satir { width: 100%; display: flex; justify-content: space-between; margin-top: 30px; font-size: 11pt; line-height: 1.4; color: #000; }
        .imza-kutu { width: 260px; text-align: center; }
        @media print {
          .no-print { display: none; }
          body { padding: 16mm 10mm 12mm 10mm; }
          .wrap { margin-top: 0; max-width: none; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="wrap">');
      buf.writeln('<div class="ust-baslik">$ustHtml</div>');
      buf.writeln('<div class="alt-baslik">$altHtml</div>');
      buf.writeln('<table class="per"><thead><tr>'
          '<th>No</th>'
          '<th>Adı Soyadı</th>'
          '<th>T.C. KİMLİK NO</th>'
          '<th>Görevi</th>'
          '<th>GSB PERSONELİ<br>EVET/HAYIR</th>'
          '<th>Seans</th>'
          '<th>Brüt<br>Ücret</th>'
          '<th>%50</th>'
          '<th>Yol<br>Ücreti</th>'
          '<th>Brüt<br>Toplam</th>'
          '<th>Gelir<br>Vergisi</th>'
          '<th>Damga<br>Vergisi</th>'
          '<th>Ele<br>Geçen</th>'
          '<th>Alacaklının<br>İmzası</th>'
          '<th>No</th>'
          '</tr></thead><tbody>');
      buf.writeln(satirHtml.toString());
      buf.writeln('<tr class="toplam-satir">'
          '<td colspan="6" style="text-align:right;padding-right:8px;">TOPLAM</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamBrutUcret)}</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamYuzdeElli)}</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamYolUcreti)}</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamBrutToplam)}</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamGelirVergisi)}</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamDamgaVergisi)}</td>'
          '<td class="sag">${_xmlEscape(personelBordroVerisi.toplamEleGecen)}</td>'
          '<td></td>'
          '<td></td>'
          '</tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">$onayHtml</div>');
      buf.writeln('<div class="imza-satir">'
          '<div class="imza-kutu"><div>${_xmlEscape(personelBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(personelBordroVerisi.solImzaUnvan)}</div></div>'
          '<div class="imza-kutu"><div>${_xmlEscape(personelBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(personelBordroVerisi.sagImzaUnvan)}</div></div>'
          '</div>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else if (belge.tur == BelgeTuru.hakemBordrosu &&
        hakemBordroVerisi != null) {
      final ustHtml = _xmlEscape(hakemBordroVerisi.ustBaslik);
      final altHtml = _xmlEscape(hakemBordroVerisi.altBaslik);
      final onayHtml = _xmlEscape(hakemBordroVerisi.onayMetni);
      final satirHtml = StringBuffer();
      for (final s in hakemBordroVerisi.satirlar) {
        satirHtml.writeln(
          '<tr>'
          '<td class="ort">${_xmlEscape(s.siraNo)}</td>'
          '<td class="sol">${_xmlEscape(s.adiSoyadi)}</td>'
          '<td class="ort">${_xmlEscape(s.tcKimlikNo)}</td>'
          '<td class="ort">${_xmlEscape(s.iban)}</td>'
          '<td class="ort">${_xmlEscape(s.gorevi)}</td>'
          '<td class="ort">${_xmlEscape(s.gsbPersoneli)}</td>'
          '<td class="ort">${_xmlEscape(s.seans)}</td>'
          '<td class="sag">${_xmlEscape(s.brutUcret)}</td>'
          '<td class="sag">${_xmlEscape(s.yuzdeElli)}</td>'
          '<td class="sag">${_xmlEscape(s.yolUcreti)}</td>'
          '<td class="sag">${_xmlEscape(s.brutToplam)}</td>'
          '<td class="sag">${_xmlEscape(s.damgaVergisi)}</td>'
          '<td class="sag">${_xmlEscape(s.eleGecen)}</td>'
          '<td class="ort">${_xmlEscape(s.imza)}</td>'
          '<td class="ort">${_xmlEscape(s.siraNo)}</td>'
          '</tr>',
        );
      }

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 landscape; margin: 0; }
        body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 20px 14px; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .wrap { max-width: 1160px; margin: 16px auto 0 auto; }
        .ust-baslik { text-align: center; font-weight: bold; font-size: 12pt; line-height: 1.4; margin-bottom: 4px; color: #000; }
        .alt-baslik { text-align: center; font-weight: bold; font-size: 12.5pt; margin-bottom: 10px; color: #000; }
        table.hak { width: 100%; border-collapse: collapse; border: 2px solid #000; font-size: 9.5pt; color: #000; }
        table.hak th, table.hak td { border: 1.3px solid #000; padding: 5px 4px; color: #000; }
        table.hak th { text-align: center; font-weight: bold; font-size: 9pt; }
        td.ort { text-align: center; }
        td.sol { text-align: left; }
        td.sag { text-align: right; font-variant-numeric: tabular-nums; }
        tr.toplam-satir td { font-weight: bold; }
        .onay-satir { margin-top: 8px; font-weight: bold; font-size: 9.5pt; line-height: 1.4; color: #000; }
        .imza-satir { width: 100%; display: flex; justify-content: space-between; margin-top: 28px; font-size: 11pt; line-height: 1.4; color: #000; }
        .imza-kutu { width: 260px; text-align: center; }
        @media print {
          .no-print { display: none; }
          body { padding: 16mm 10mm 12mm 10mm; }
          .wrap { margin-top: 0; max-width: none; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="wrap">');
      buf.writeln('<div class="ust-baslik">$ustHtml</div>');
      buf.writeln('<div class="alt-baslik">$altHtml</div>');
      buf.writeln('<table class="hak"><thead><tr>'
          '<th>No</th>'
          '<th>Adı Soyadı</th>'
          '<th>T.C. KİMLİK NO</th>'
          '<th>IBAN</th>'
          '<th>Görevi</th>'
          '<th>GSB PERSONELİ<br>EVET/HAYIR</th>'
          '<th>Seans</th>'
          '<th>Brüt<br>Ücret</th>'
          '<th>%50</th>'
          '<th>Yol<br>Ücreti</th>'
          '<th>Brüt<br>Toplam</th>'
          '<th>Damga<br>Vergisi</th>'
          '<th>Ele<br>Geçen</th>'
          '<th>Alacaklının<br>İmzası</th>'
          '<th>No</th>'
          '</tr></thead><tbody>');
      buf.writeln(satirHtml.toString());
      buf.writeln('<tr class="toplam-satir">'
          '<td colspan="7" style="text-align:right;padding-right:8px;">TOPLAM</td>'
          '<td class="sag">${_xmlEscape(hakemBordroVerisi.toplamBrutUcret)}</td>'
          '<td class="sag">${_xmlEscape(hakemBordroVerisi.toplamYuzdeElli)}</td>'
          '<td class="sag">${_xmlEscape(hakemBordroVerisi.toplamYolUcreti)}</td>'
          '<td class="sag">${_xmlEscape(hakemBordroVerisi.toplamBrutToplam)}</td>'
          '<td class="sag">${_xmlEscape(hakemBordroVerisi.toplamDamgaVergisi)}</td>'
          '<td class="sag">${_xmlEscape(hakemBordroVerisi.toplamEleGecen)}</td>'
          '<td></td>'
          '<td></td>'
          '</tr>');
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="onay-satir">$onayHtml</div>');
      buf.writeln('<div class="imza-satir">'
          '<div class="imza-kutu"><div>${_xmlEscape(hakemBordroVerisi.solImzaAd)}</div><div>${_xmlEscape(hakemBordroVerisi.solImzaUnvan)}</div></div>'
          '<div class="imza-kutu"><div>${_xmlEscape(hakemBordroVerisi.sagImzaAd)}</div><div>${_xmlEscape(hakemBordroVerisi.sagImzaUnvan)}</div></div>'
          '</div>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else if (belge.tur == BelgeTuru.bilgiler &&
        bilgilerVerisi != null) {
      final ustHtml = _xmlEscape(bilgilerVerisi.ustBaslik);
      final altHtml = _xmlEscape(bilgilerVerisi.altBaslik);
      final satirHtml = StringBuffer();
      for (final s in bilgilerVerisi.satirlar) {
        satirHtml.writeln(
          '<tr>'
          '<td class="ort">${_xmlEscape(s.siraNo)}</td>'
          '<td class="sol">${_xmlEscape(s.adSoyad)}</td>'
          '<td class="ort">${_xmlEscape(s.telefonNumarasi)}</td>'
          '<td class="ort">${_xmlEscape(s.tcKimlikNo)}</td>'
          '<td class="ort">${_xmlEscape(s.ibanNo)}</td>'
          '<td class="ort">${_xmlEscape(s.unvani)}</td>'
          '</tr>',
        );
      }

      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 portrait; margin: 0; }
        body { font-family: Arial, "Segoe UI", sans-serif; color: #000; background: #fff; margin: 0; padding: 20px 18px; }
        .no-print { position: fixed; top: 12px; right: 12px; z-index: 99; }
        .no-print button { background: #0F2942; color: #fff; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; }
        .wrap { max-width: 820px; margin: 16px auto 0 auto; }
        .ust-baslik { text-align: center; font-weight: bold; font-size: 11.5pt; line-height: 1.4; margin-bottom: 4px; color: #000; }
        .alt-baslik { text-align: center; font-weight: bold; font-size: 12pt; margin-bottom: 10px; color: #000; }
        table.bil { width: 100%; border-collapse: collapse; border: 2px solid #000; font-size: 10pt; color: #000; }
        table.bil th, table.bil td { border: 1.3px solid #000; padding: 5px 6px; color: #000; }
        table.bil th { text-align: center; font-weight: bold; font-size: 9.5pt; }
        th.sira-dik { writing-mode: vertical-rl; transform: rotate(180deg); width: 28px; padding: 6px 2px; }
        td.ort { text-align: center; }
        td.sol { text-align: left; }
        .imza-satir { width: 100%; display: flex; justify-content: space-between; margin-top: 26px; font-size: 11pt; line-height: 1.4; color: #000; }
        .imza-kutu { width: 240px; text-align: center; }
        @media print {
          .no-print { display: none; }
          body { padding: 16mm 14mm 12mm 14mm; }
          .wrap { margin-top: 0; max-width: none; }
        }
      </style></head><body>''');
      buf.writeln('<div class="no-print"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<div class="wrap">');
      buf.writeln('<div class="ust-baslik">$ustHtml</div>');
      buf.writeln('<div class="alt-baslik">$altHtml</div>');
      buf.writeln('<table class="bil"><thead><tr>'
          '<th class="sira-dik">Sıra No</th>'
          '<th style="width:27%">AD SOYAD</th>'
          '<th style="width:16%">TELEFON NUMARASI</th>'
          '<th style="width:15%">T.C. KİMLİK NO</th>'
          '<th style="width:22%">IBAN NO</th>'
          '<th style="width:20%">UNVAN</th>'
          '</tr></thead><tbody>');
      buf.writeln(satirHtml.toString());
      buf.writeln('</tbody></table>');
      buf.writeln('<div class="imza-satir" style="justify-content:flex-end;">'
          '<div class="imza-kutu"><div>${_xmlEscape(bilgilerVerisi.sagImzaAd)}</div><div>${_xmlEscape(bilgilerVerisi.sagImzaUnvan)}</div></div>'
          '</div>');
      buf.writeln('</div><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    } else {
      buf.writeln('<!DOCTYPE html><html lang="tr"><head><meta charset="UTF-8">');
      buf.writeln('<title></title>');
      buf.writeln('''<style>
        @page { size: A4 landscape; margin: 12mm; }
        body { font-family: "Times New Roman", Times, serif; font-size: 12pt; color: #111; margin: 16px; }
        table { width: 100%; border-collapse: collapse; font-size: 12pt; }
        td { border: 1px solid #444; padding: 6px 8px; vertical-align: top; white-space: pre-line; font-size: 12pt; }
        @media print { .no-print { display: none; } }
      </style></head><body>''');
      buf.writeln('<div class="no-print" style="margin-bottom:10px;"><button onclick="window.print()">YAZDIR</button></div>');
      buf.writeln('<table>');
      for (final row in satirlar) {
        if (row.every((c) => c.trim().isEmpty)) {
          buf.writeln('<tr><td colspan="6" style="border:none;height:8px;background:transparent;"></td></tr>');
          continue;
        }
        buf.writeln('<tr>');
        for (final cell in row) {
          buf.writeln('<td>${_xmlEscape(cell)}</td>');
        }
        buf.writeln('</tr>');
      }
      buf.writeln('</table><script>window.onload=function(){setTimeout(function(){window.print();},250);};</script></body></html>');
    }

    final tempDir = Directory('${ciktiKlasoruGetir().path}${Platform.pathSeparator}onizleme');
    if (!tempDir.existsSync()) tempDir.createSync(recursive: true);
    final htmlFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_yazdir.html');
    await htmlFile.writeAsString(buf.toString(), flush: true);

    const chromeExe = r'C:\Program Files\Google\Chrome\Application\chrome.exe';
    const chromeExe86 = r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe';
    if (File(chromeExe).existsSync()) {
      await Process.start(chromeExe, [htmlFile.path], mode: ProcessStartMode.detached);
    } else if (File(chromeExe86).existsSync()) {
      await Process.start(chromeExe86, [htmlFile.path], mode: ProcessStartMode.detached);
    } else {
      await Process.start('cmd', ['/c', 'start', '', htmlFile.path], runInShell: true);
    }
  }

  /// Windows yazici secim penceresini acarak belgeyi yaziciya gonderir.
  static Future<void> yaziciSecVeYazdir({
    required BelgeBilgiModeli belge,
    required List<List<String>> satirlar,
    required String ustBaslik,
    IlTemsilcisiDilekceVerisi? dilekceVerisi,
    BordroIcmaliVerisi? icmalVerisi,
    PersonelHakemTopluIcmalVerisi? topluIcmalVerisi,
    SozlesmeliBordroVerisi? sozlesmeliBordroVerisi,
    PersonelBordroVerisi? personelBordroVerisi,
    HakemBordroVerisi? hakemBordroVerisi,
    BilgilerBelgesiVerisi? bilgilerVerisi,
  }) async {
    final tempDir = Directory('${ciktiKlasoruGetir().path}${Platform.pathSeparator}onizleme');
    if (!tempDir.existsSync()) tempDir.createSync(recursive: true);

    if (belge.tur == BelgeTuru.bilgiler &&
        bilgilerVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_bilgiler.json');
      final payload = jsonEncode({
        'ustBaslik': bilgilerVerisi.ustBaslik,
        'altBaslik': bilgilerVerisi.altBaslik,
        'satirlar': bilgilerVerisi.satirlar
            .map((s) => {
                  'sira': s.siraNo,
                  'ad': s.adSoyad,
                  'tel': s.telefonNumarasi,
                  'tc': s.tcKimlikNo,
                  'iban': s.ibanNo,
                  'unvan': s.unvani,
                })
            .toList(),
        'solAd': bilgilerVerisi.solImzaAd,
        'solUnvan': bilgilerVerisi.solImzaUnvan,
        'sagAd': bilgilerVerisi.sagImzaAd,
        'sagUnvan': bilgilerVerisi.sagImzaUnvan,
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_bilgiler.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DocumentName = "Gorevli Bilgileri"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top + 18',
        '  ${d}penThick = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)',
        '  ${d}penThin = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1.1)',
        '  ${d}fontBold = New-Object System.Drawing.Font("Arial", 9, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontBody = New-Object System.Drawing.Font("Arial", 9)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfLeft = New-Object System.Drawing.StringFormat',
        '  ${d}sfLeft.Alignment = [System.Drawing.StringAlignment]::Near',
        '  ${d}sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}g.DrawString([string]${d}data.ustBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 28)), ${d}sfCenter)',
        '  ${d}y += 28',
        '  ${d}g.DrawString([string]${d}data.altBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 22)), ${d}sfCenter)',
        '  ${d}y += 26',
        '  ${d}widths = @(${d}width*0.06,${d}width*0.26,${d}width*0.16,${d}width*0.14,${d}width*0.20,${d}width*0.18)',
        '  ${d}hdrs = @("No","AD SOYAD","TELEFON","T.C. KİMLİK","IBAN NO","UNVAN")',
        '  ${d}thH = [float]30',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}thH)',
        '  ${d}cx = ${d}left',
        '  for (${d}i = 0; ${d}i -lt 6; ${d}i++) {',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)',
        '    ${d}g.DrawString(${d}hdrs[${d}i], ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)), ${d}sfCenter)',
        '    ${d}cx += ${d}widths[${d}i]',
        '  }',
        '  ${d}y += ${d}thH',
        '  ${d}rH = [float]22',
        '  foreach (${d}sat in ${d}data.satirlar) {',
        '    ${d}vals = @([string]${d}sat.sira,[string]${d}sat.ad,[string]${d}sat.tel,[string]${d}sat.tc,[string]${d}sat.iban,[string]${d}sat.unvan)',
        '    ${d}cx = ${d}left',
        '    for (${d}i = 0; ${d}i -lt 6; ${d}i++) {',
        '      ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)',
        '      if (${d}i -eq 1) {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx + 4, ${d}y, ${d}widths[${d}i] - 6, ${d}rH)), ${d}sfLeft)',
        '      } else {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)), ${d}sfCenter)',
        '      }',
        '      ${d}cx += ${d}widths[${d}i]',
        '    }',
        '    ${d}y += ${d}rH',
        '  }',
        '  ${d}y += 24',
        '  ${d}g.DrawString([string]${d}data.sagAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 240, ${d}y, 220, 20)), ${d}sfCenter)',
        '  ${d}y += 20',
        '  ${d}g.DrawString([string]${d}data.sagUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 240, ${d}y, 220, 20)), ${d}sfCenter)',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    if (belge.tur == BelgeTuru.hakemBordrosu &&
        hakemBordroVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_hakem.json');
      final payload = jsonEncode({
        'ustBaslik': hakemBordroVerisi.ustBaslik,
        'altBaslik': hakemBordroVerisi.altBaslik,
        'satirlar': hakemBordroVerisi.satirlar
            .map((s) => {
                  'sira': s.siraNo,
                  'ad': s.adiSoyadi,
                  'tc': s.tcKimlikNo,
                  'iban': s.iban,
                  'gorev': s.gorevi,
                  'gsb': s.gsbPersoneli,
                  'seans': s.seans,
                  'brutUcret': s.brutUcret,
                  'yuzde50': s.yuzdeElli,
                  'yol': s.yolUcreti,
                  'brutTop': s.brutToplam,
                  'dv': s.damgaVergisi,
                  'net': s.eleGecen,
                  'imza': s.imza,
                })
            .toList(),
        'topBrutUcret': hakemBordroVerisi.toplamBrutUcret,
        'topYuzde50': hakemBordroVerisi.toplamYuzdeElli,
        'topYol': hakemBordroVerisi.toplamYolUcreti,
        'topBrutTop': hakemBordroVerisi.toplamBrutToplam,
        'topDv': hakemBordroVerisi.toplamDamgaVergisi,
        'topNet': hakemBordroVerisi.toplamEleGecen,
        'onay': hakemBordroVerisi.onayMetni,
        'solAd': hakemBordroVerisi.solImzaAd,
        'solUnvan': hakemBordroVerisi.solImzaUnvan,
        'sagAd': hakemBordroVerisi.sagImzaAd,
        'sagUnvan': hakemBordroVerisi.sagImzaUnvan,
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_hakem.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DefaultPageSettings.Landscape = ${d}true',
        '${d}doc.DocumentName = "Hakem Bordrosu"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top + 20',
        '  ${d}penThick = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)',
        '  ${d}penThin = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1.1)',
        '  ${d}fontBold = New-Object System.Drawing.Font("Arial", 8.5, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontBody = New-Object System.Drawing.Font("Arial", 8.5)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfLeft = New-Object System.Drawing.StringFormat',
        '  ${d}sfLeft.Alignment = [System.Drawing.StringAlignment]::Near',
        '  ${d}sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfRight = New-Object System.Drawing.StringFormat',
        '  ${d}sfRight.Alignment = [System.Drawing.StringAlignment]::Far',
        '  ${d}sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}g.DrawString([string]${d}data.ustBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 26)), ${d}sfCenter)',
        '  ${d}y += 26',
        '  ${d}g.DrawString([string]${d}data.altBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 22)), ${d}sfCenter)',
        '  ${d}y += 24',
        '  ${d}widths = @(${d}width*0.04,${d}width*0.14,${d}width*0.08,${d}width*0.12,${d}width*0.08,${d}width*0.07,${d}width*0.04,${d}width*0.07,${d}width*0.05,${d}width*0.06,${d}width*0.07,${d}width*0.07,${d}width*0.07,${d}width*0.04,${d}width*0.04)',
        '  ${d}hdrs = @("No","Adı Soyadı","T.C. No","IBAN","Görevi","GSB","Seans","Brüt","%50","Yol","Brüt Top.","Damga V.","Ele Geçen","İmza","No")',
        '  ${d}thH = [float]32',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}thH)',
        '  ${d}cx = ${d}left',
        '  for (${d}i = 0; ${d}i -lt 15; ${d}i++) {',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)',
        '    ${d}g.DrawString(${d}hdrs[${d}i], ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)), ${d}sfCenter)',
        '    ${d}cx += ${d}widths[${d}i]',
        '  }',
        '  ${d}y += ${d}thH',
        '  ${d}rH = [float]22',
        '  foreach (${d}sat in ${d}data.satirlar) {',
        '    ${d}vals = @([string]${d}sat.sira,[string]${d}sat.ad,[string]${d}sat.tc,[string]${d}sat.iban,[string]${d}sat.gorev,[string]${d}sat.gsb,[string]${d}sat.seans,[string]${d}sat.brutUcret,[string]${d}sat.yuzde50,[string]${d}sat.yol,[string]${d}sat.brutTop,[string]${d}sat.dv,[string]${d}sat.net,[string]${d}sat.imza,[string]${d}sat.sira)',
        '    ${d}cx = ${d}left',
        '    for (${d}i = 0; ${d}i -lt 15; ${d}i++) {',
        '      ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)',
        '      if (${d}i -eq 1) {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx + 3, ${d}y, ${d}widths[${d}i] - 5, ${d}rH)), ${d}sfLeft)',
        '      } elseif (${d}i -ge 7 -and ${d}i -le 12) {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i] - 3, ${d}rH)), ${d}sfRight)',
        '      } else {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)), ${d}sfCenter)',
        '      }',
        '      ${d}cx += ${d}widths[${d}i]',
        '    }',
        '    ${d}y += ${d}rH',
        '  }',
        '  ${d}preW = ${d}widths[0]+${d}widths[1]+${d}widths[2]+${d}widths[3]+${d}widths[4]+${d}widths[5]+${d}widths[6]',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}rH)',
        '  ${d}g.DrawString("TOPLAM", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}preW - 6, ${d}rH)), ${d}sfRight)',
        '  ${d}hVals = @([string]${d}data.topBrutUcret,[string]${d}data.topYuzde50,[string]${d}data.topYol,[string]${d}data.topBrutTop,[string]${d}data.topDv,[string]${d}data.topNet)',
        '  ${d}cx = ${d}left + ${d}preW',
        '  for (${d}k = 0; ${d}k -lt 6; ${d}k++) {',
        '    ${d}cw = ${d}widths[7 + ${d}k]',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}cw, ${d}rH)',
        '    ${d}g.DrawString(${d}hVals[${d}k], ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}cw - 3, ${d}rH)), ${d}sfRight)',
        '    ${d}cx += ${d}cw',
        '  }',
        '  ${d}y += ${d}rH + 8',
        '  ${d}g.DrawString([string]${d}data.onay, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 26)))',
        '  ${d}y += 32',
        '  ${d}g.DrawString([string]${d}data.solAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 30, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.sagAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 270, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}y += 20',
        '  ${d}g.DrawString([string]${d}data.solUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 30, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.sagUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 270, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    if (belge.tur == BelgeTuru.personelBordrosu &&
        personelBordroVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_personel.json');
      final payload = jsonEncode({
        'ustBaslik': personelBordroVerisi.ustBaslik,
        'altBaslik': personelBordroVerisi.altBaslik,
        'satirlar': personelBordroVerisi.satirlar
            .map((s) => {
                  'sira': s.siraNo,
                  'ad': s.adiSoyadi,
                  'tc': s.tcKimlikNo,
                  'gorev': s.gorevi,
                  'gsb': s.gsbPersoneli,
                  'seans': s.seans,
                  'brutUcret': s.brutUcret,
                  'yuzde50': s.yuzdeElli,
                  'yol': s.yolUcreti,
                  'brutTop': s.brutToplam,
                  'gv': s.gelirVergisi,
                  'dv': s.damgaVergisi,
                  'net': s.eleGecen,
                  'imza': s.imza,
                })
            .toList(),
        'topBrutUcret': personelBordroVerisi.toplamBrutUcret,
        'topYuzde50': personelBordroVerisi.toplamYuzdeElli,
        'topYol': personelBordroVerisi.toplamYolUcreti,
        'topBrutTop': personelBordroVerisi.toplamBrutToplam,
        'topGv': personelBordroVerisi.toplamGelirVergisi,
        'topDv': personelBordroVerisi.toplamDamgaVergisi,
        'topNet': personelBordroVerisi.toplamEleGecen,
        'onay': personelBordroVerisi.onayMetni,
        'solAd': personelBordroVerisi.solImzaAd,
        'solUnvan': personelBordroVerisi.solImzaUnvan,
        'sagAd': personelBordroVerisi.sagImzaAd,
        'sagUnvan': personelBordroVerisi.sagImzaUnvan,
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_personel.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DefaultPageSettings.Landscape = ${d}true',
        '${d}doc.DocumentName = "Personel Bordrosu"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top + 20',
        '  ${d}penThick = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)',
        '  ${d}penThin = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1.1)',
        '  ${d}fontBold = New-Object System.Drawing.Font("Arial", 9, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontBody = New-Object System.Drawing.Font("Arial", 9)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfLeft = New-Object System.Drawing.StringFormat',
        '  ${d}sfLeft.Alignment = [System.Drawing.StringAlignment]::Near',
        '  ${d}sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfRight = New-Object System.Drawing.StringFormat',
        '  ${d}sfRight.Alignment = [System.Drawing.StringAlignment]::Far',
        '  ${d}sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}g.DrawString([string]${d}data.ustBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 28)), ${d}sfCenter)',
        '  ${d}y += 28',
        '  ${d}g.DrawString([string]${d}data.altBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 22)), ${d}sfCenter)',
        '  ${d}y += 26',
        '  ${d}widths = @(${d}width*0.04,${d}width*0.14,${d}width*0.09,${d}width*0.09,${d}width*0.08,${d}width*0.04,${d}width*0.07,${d}width*0.05,${d}width*0.06,${d}width*0.07,${d}width*0.07,${d}width*0.07,${d}width*0.07,${d}width*0.09,${d}width*0.04)',
        '  ${d}hdrs = @("No","Adı Soyadı","T.C. No","Görevi","GSB","Seans","Brüt","%50","Yol","Brüt Top.","Gelir V.","Damga V.","Ele Geçen","İmza","No")',
        '  ${d}thH = [float]32',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}thH)',
        '  ${d}cx = ${d}left',
        '  for (${d}i = 0; ${d}i -lt 15; ${d}i++) {',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)',
        '    ${d}g.DrawString(${d}hdrs[${d}i], ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)), ${d}sfCenter)',
        '    ${d}cx += ${d}widths[${d}i]',
        '  }',
        '  ${d}y += ${d}thH',
        '  ${d}rH = [float]24',
        '  foreach (${d}sat in ${d}data.satirlar) {',
        '    ${d}vals = @([string]${d}sat.sira,[string]${d}sat.ad,[string]${d}sat.tc,[string]${d}sat.gorev,[string]${d}sat.gsb,[string]${d}sat.seans,[string]${d}sat.brutUcret,[string]${d}sat.yuzde50,[string]${d}sat.yol,[string]${d}sat.brutTop,[string]${d}sat.gv,[string]${d}sat.dv,[string]${d}sat.net,[string]${d}sat.imza,[string]${d}sat.sira)',
        '    ${d}cx = ${d}left',
        '    for (${d}i = 0; ${d}i -lt 15; ${d}i++) {',
        '      ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)',
        '      if (${d}i -eq 1) {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx + 4, ${d}y, ${d}widths[${d}i] - 6, ${d}rH)), ${d}sfLeft)',
        '      } elseif (${d}i -ge 6 -and ${d}i -le 12) {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i] - 3, ${d}rH)), ${d}sfRight)',
        '      } else {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)), ${d}sfCenter)',
        '      }',
        '      ${d}cx += ${d}widths[${d}i]',
        '    }',
        '    ${d}y += ${d}rH',
        '  }',
        '  ${d}preW = ${d}widths[0]+${d}widths[1]+${d}widths[2]+${d}widths[3]+${d}widths[4]+${d}widths[5]',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}rH)',
        '  ${d}g.DrawString("TOPLAM", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}preW - 6, ${d}rH)), ${d}sfRight)',
        '  ${d}tVals = @([string]${d}data.topBrutUcret,[string]${d}data.topYuzde50,[string]${d}data.topYol,[string]${d}data.topBrutTop,[string]${d}data.topGv,[string]${d}data.topDv,[string]${d}data.topNet)',
        '  ${d}cx = ${d}left + ${d}preW',
        '  for (${d}k = 0; ${d}k -lt 7; ${d}k++) {',
        '    ${d}cw = ${d}widths[6 + ${d}k]',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}cw, ${d}rH)',
        '    ${d}g.DrawString(${d}tVals[${d}k], ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}cw - 3, ${d}rH)), ${d}sfRight)',
        '    ${d}cx += ${d}cw',
        '  }',
        '  ${d}y += ${d}rH + 8',
        '  ${d}g.DrawString([string]${d}data.onay, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 28)))',
        '  ${d}y += 36',
        '  ${d}g.DrawString([string]${d}data.solAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 30, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.sagAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 270, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}y += 20',
        '  ${d}g.DrawString([string]${d}data.solUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 30, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.sagUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 270, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    if (belge.tur == BelgeTuru.sozlesmeliPersonelBordrosu &&
        sozlesmeliBordroVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_sozlesmeli.json');
      final payload = jsonEncode({
        'ustBaslik': sozlesmeliBordroVerisi.ustBaslik,
        'altBaslik': sozlesmeliBordroVerisi.altBaslik,
        'satirlar': sozlesmeliBordroVerisi.satirlar
            .map((s) => {
                  'sira': s.siraNo,
                  'ad': s.adiSoyadi,
                  'tc': s.tcKimlikNo,
                  'tarih': s.gorevYaptigiTarih,
                  'unvan': s.unvani,
                  'gorev': s.gorevi,
                  'seans': s.seans,
                  'brut': s.brutUcret,
                  'imza': s.imza,
                })
            .toList(),
        'topSeans': sozlesmeliBordroVerisi.toplamSeans,
        'topBrut': sozlesmeliBordroVerisi.toplamBrutUcret,
        'onay': sozlesmeliBordroVerisi.onayMetni,
        'solAd': sozlesmeliBordroVerisi.solImzaAd,
        'solUnvan': sozlesmeliBordroVerisi.solImzaUnvan,
        'sagAd': sozlesmeliBordroVerisi.sagImzaAd,
        'sagUnvan': sozlesmeliBordroVerisi.sagImzaUnvan,
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_sozlesmeli.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DefaultPageSettings.Landscape = ${d}true',
        '${d}doc.DocumentName = "Sozlesmeli Personel Bordrosu"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top + 28',
        '  ${d}penThick = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)',
        '  ${d}penThin = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1.2)',
        '  ${d}fontBold = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontBody = New-Object System.Drawing.Font("Arial", 10)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfRight = New-Object System.Drawing.StringFormat',
        '  ${d}sfRight.Alignment = [System.Drawing.StringAlignment]::Far',
        '  ${d}sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}g.DrawString([string]${d}data.ustBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 32)), ${d}sfCenter)',
        '  ${d}y += 32',
        '  ${d}g.DrawString([string]${d}data.altBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 24)), ${d}sfCenter)',
        '  ${d}y += 30',
        '  ${d}w1 = ${d}width * 0.06',
        '  ${d}w2 = ${d}width * 0.17',
        '  ${d}w3 = ${d}width * 0.13',
        '  ${d}w4 = ${d}width * 0.14',
        '  ${d}w5 = ${d}width * 0.15',
        '  ${d}w6 = ${d}width * 0.12',
        '  ${d}w7 = ${d}width * 0.06',
        '  ${d}w8 = ${d}width * 0.10',
        '  ${d}w9 = ${d}width * 0.07',
        '  ${d}thH = [float]34',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}thH)',
        '  ${d}cx = ${d}left',
        '  ${d}widths = @(${d}w1,${d}w2,${d}w3,${d}w4,${d}w5,${d}w6,${d}w7,${d}w8,${d}w9)',
        '  ${d}hdrs = @("NO","ADI SOYADI","T.C. KİMLİK","TARİH","UNVAN","GÖREVİ","SEANS","BRÜT ÜCRET","İMZA")',
        '  for (${d}i = 0; ${d}i -lt 9; ${d}i++) {',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)',
        '    ${d}g.DrawString(${d}hdrs[${d}i], ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}thH)), ${d}sfCenter)',
        '    ${d}cx += ${d}widths[${d}i]',
        '  }',
        '  ${d}y += ${d}thH',
        '  ${d}rH = [float]28',
        '  foreach (${d}sat in ${d}data.satirlar) {',
        '    ${d}vals = @([string]${d}sat.sira,[string]${d}sat.ad,[string]${d}sat.tc,[string]${d}sat.tarih,[string]${d}sat.unvan,[string]${d}sat.gorev,[string]${d}sat.seans,[string]${d}sat.brut,[string]${d}sat.imza)',
        '    ${d}cx = ${d}left',
        '    for (${d}i = 0; ${d}i -lt 9; ${d}i++) {',
        '      ${d}g.DrawRectangle(${d}penThin, ${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)',
        '      if (${d}i -eq 7) {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i] - 4, ${d}rH)), ${d}sfRight)',
        '      } else {',
        '        ${d}g.DrawString(${d}vals[${d}i], ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}cx, ${d}y, ${d}widths[${d}i], ${d}rH)), ${d}sfCenter)',
        '      }',
        '      ${d}cx += ${d}widths[${d}i]',
        '    }',
        '    ${d}y += ${d}rH',
        '  }',
        '  ${d}preW = ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5 + ${d}w6',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}rH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}preW, ${d}rH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}preW, ${d}y, ${d}w7, ${d}rH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}preW + ${d}w7, ${d}y, ${d}w8, ${d}rH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}preW + ${d}w7 + ${d}w8, ${d}y, ${d}w9, ${d}rH)',
        '  ${d}g.DrawString("TOPLAM", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}preW - 8, ${d}rH)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.topSeans, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}preW, ${d}y, ${d}w7, ${d}rH)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.topBrut, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}preW + ${d}w7, ${d}y, ${d}w8 - 4, ${d}rH)), ${d}sfRight)',
        '  ${d}y += ${d}rH + 10',
        '  ${d}g.DrawString([string]${d}data.onay, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 32)))',
        '  ${d}y += 42',
        '  ${d}g.DrawString([string]${d}data.solAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 30, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.sagAd, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 270, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}y += 20',
        '  ${d}g.DrawString([string]${d}data.solUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 30, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.sagUnvan, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}width - 270, ${d}y, 240, 20)), ${d}sfCenter)',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    if (belge.tur == BelgeTuru.personelHakemTopluIcmal &&
        topluIcmalVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_toplu.json');
      final payload = jsonEncode({
        'ustBaslik': topluIcmalVerisi.ustBaslik,
        'tarih': topluIcmalVerisi.musabakaTarihi,
        'satirlar': topluIcmalVerisi.satirlar
            .map((s) => {
                  'sira': s.siraNo,
                  'ad': s.adSoyad,
                  'gorev': s.gorevi,
                  't1': s.tutar1,
                  't2': s.tutar2,
                })
            .toList(),
        'top1': topluIcmalVerisi.toplamTutar1,
        'top2': topluIcmalVerisi.toplamTutar2,
        'saymanAdi': topluIcmalVerisi.saymanAdi,
        'saymanUnvani': topluIcmalVerisi.saymanUnvani,
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_toplu.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DocumentName = "Personel-Hakem Toplu Icmal"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top + 16',
        '  ${d}penThick = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)',
        '  ${d}penThin = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1.2)',
        '  ${d}fontBold = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontNum = New-Object System.Drawing.Font("Arial", 11, [System.Drawing.FontStyle]::Bold)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfLeft = New-Object System.Drawing.StringFormat',
        '  ${d}sfLeft.Alignment = [System.Drawing.StringAlignment]::Near',
        '  ${d}sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfRight = New-Object System.Drawing.StringFormat',
        '  ${d}sfRight.Alignment = [System.Drawing.StringAlignment]::Far',
        '  ${d}sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}hdrH = [float]54',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}hdrH)',
        '  ${d}g.DrawString([string]${d}data.ustBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 6, ${d}y + 2, ${d}width - 12, ${d}hdrH - 4)), ${d}sfCenter)',
        '  ${d}y += ${d}hdrH + 4',
        '  ${d}w1 = ${d}width * 0.06',
        '  ${d}w2 = ${d}width * 0.37',
        '  ${d}w3 = ${d}width * 0.19',
        '  ${d}w4 = ${d}width * 0.19',
        '  ${d}w5 = ${d}width * 0.19',
        '  ${d}thH = [float]42',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}thH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1, ${d}thH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1, ${d}y, ${d}w2, ${d}thH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}thH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}thH / 2)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y + (${d}thH / 2), ${d}w4, ${d}thH / 2)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}thH)',
        '  ${d}g.DrawString("No", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}w1, ${d}thH)), ${d}sfCenter)',
        '  ${d}g.DrawString("AD SOYAD", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1, ${d}y, ${d}w2, ${d}thH)), ${d}sfCenter)',
        '  ${d}g.DrawString("GÖREVİ", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}thH)), ${d}sfCenter)',
        '  ${d}g.DrawString("TARİH", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}thH / 2)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.tarih, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y + (${d}thH / 2), ${d}w4, ${d}thH / 2)), ${d}sfCenter)',
        '  ${d}g.DrawString("TOPLAM TUTAR", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}thH)), ${d}sfCenter)',
        '  ${d}y += ${d}thH',
        '  ${d}rH = [float]25',
        '  foreach (${d}sat in ${d}data.satirlar) {',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1, ${d}rH)',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1, ${d}y, ${d}w2, ${d}rH)',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}rH)',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}rH)',
        '    ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}rH)',
        '    ${d}g.DrawString([string]${d}sat.sira, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}w1, ${d}rH)), ${d}sfCenter)',
        '    ${d}g.DrawString([string]${d}sat.ad, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + 6, ${d}y, ${d}w2 - 8, ${d}rH)), ${d}sfLeft)',
        '    ${d}g.DrawString([string]${d}sat.gorev, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}rH)), ${d}sfCenter)',
        '    ${d}g.DrawString([string]${d}sat.t1, ${d}fontNum, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4 - 6, ${d}rH)), ${d}sfRight)',
        '    ${d}g.DrawString([string]${d}sat.t2, ${d}fontNum, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5 - 6, ${d}rH)), ${d}sfRight)',
        '    ${d}y += ${d}rH',
        '  }',
        '  ${d}tH = [float]28',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}tH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1 + ${d}w2 + ${d}w3, ${d}tH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}tH)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}tH)',
        '  ${d}g.DrawString("TOPLAM", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}w1 + ${d}w2 + ${d}w3 - 8, ${d}tH)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.top1, ${d}fontNum, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4 - 6, ${d}tH)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.top2, ${d}fontNum, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5 - 6, ${d}tH)), ${d}sfRight)',
        '  ${d}y += ${d}tH + 18',
        '  ${d}sigW = ${d}w4 + ${d}w5',
        '  ${d}sigX = ${d}left + ${d}width - ${d}sigW',
        '  ${d}g.DrawString([string]${d}data.saymanAdi, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}sigX, ${d}y, ${d}sigW, 20)), ${d}sfCenter)',
        '  ${d}y += 20',
        '  ${d}g.DrawString([string]${d}data.saymanUnvani, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}sigX, ${d}y, ${d}sigW, 20)), ${d}sfCenter)',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    if (belge.tur == BelgeTuru.bordroIcmali && icmalVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_icmal.json');
      final payload = jsonEncode({
        'kirmiziBaslik': icmalVerisi.kirmiziBaslikKismi,
        'siyahBaslik': icmalVerisi.siyahBaslikKismi,
        'tarih': icmalVerisi.musabakaTarihi,
        'pBrut': icmalVerisi.personelBrut,
        'pGv': icmalVerisi.personelGelirVergisi,
        'pDv': icmalVerisi.personelDamgaVergisi,
        'pNet': icmalVerisi.personelNetOdenen,
        'hBrut': icmalVerisi.hakemBrut,
        'hGv': icmalVerisi.hakemGelirVergisi,
        'hDv': icmalVerisi.hakemDamgaVergisi,
        'hNet': icmalVerisi.hakemNetOdenen,
        'tBrut': icmalVerisi.toplamBrut,
        'tGv': icmalVerisi.toplamGelirVergisi,
        'tDv': icmalVerisi.toplamDamgaVergisi,
        'tNet': icmalVerisi.toplamNetOdenen,
        'saymanAdi': icmalVerisi.saymanAdi,
        'saymanUnvani': icmalVerisi.saymanUnvani,
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_icmal.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DefaultPageSettings.Landscape = ${d}true',
        '${d}doc.DocumentName = "Bordro Icmali"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top + 42',
        '  ${d}penThick = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)',
        '  ${d}penThin = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1.2)',
        '  ${d}fontBold = New-Object System.Drawing.Font("Arial", 11, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontBody = New-Object System.Drawing.Font("Arial", 11)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfLeft = New-Object System.Drawing.StringFormat',
        '  ${d}sfLeft.Alignment = [System.Drawing.StringAlignment]::Near',
        '  ${d}sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfRight = New-Object System.Drawing.StringFormat',
        '  ${d}sfRight.Alignment = [System.Drawing.StringAlignment]::Far',
        '  ${d}sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}hdrH = [float]68',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}hdrH)',
        '  ${d}tamBaslik = ([string]${d}data.kirmiziBaslik) + "  " + ([string]${d}data.siyahBaslik)',
        '  ${d}g.DrawString(${d}tamBaslik, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 8, ${d}y + 4, ${d}width - 16, ${d}hdrH - 8)), ${d}sfCenter)',
        '  ${d}y += ${d}hdrH + 22',
        '  ${d}w1 = ${d}width * 0.19',
        '  ${d}w2 = ${d}width * 0.21',
        '  ${d}w3 = ${d}width * 0.15',
        '  ${d}w4 = ${d}width * 0.15',
        '  ${d}w5 = ${d}width * 0.15',
        '  ${d}w6 = ${d}width * 0.15',
        '  ${d}hRow = [float]54',
        '  ${d}dRow = [float]58',
        '  ${d}tRow = [float]34',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}hRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1, ${d}hRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1, ${d}y, ${d}w2, ${d}hRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}hRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}hRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}hRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6, ${d}hRow)',
        '  ${d}g.DrawString("Görevin Nevi", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}w1, ${d}hRow)), ${d}sfCenter)',
        '  ${d}g.DrawString("Müsabaka Tarihi", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1, ${d}y, ${d}w2, ${d}hRow)), ${d}sfCenter)',
        '  ${d}g.DrawString("Brüt Toplam", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}hRow)), ${d}sfCenter)',
        '  ${d}g.DrawString("Gelir Vergisi", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}hRow)), ${d}sfCenter)',
        '  ${d}g.DrawString("Damga Vergisi", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}hRow)), ${d}sfCenter)',
        '  ${d}g.DrawString("Net Ödenen", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6, ${d}hRow)), ${d}sfCenter)',
        '  ${d}y += ${d}hRow',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1, ${d}y, ${d}w2, ${d}dRow * 2)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6, ${d}dRow)',
        '  ${d}g.DrawString("Personel Ücreti", ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 8, ${d}y, ${d}w1 - 12, ${d}dRow)), ${d}sfLeft)',
        '  ${d}g.DrawString([string]${d}data.tarih, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1, ${d}y, ${d}w2, ${d}dRow * 2)), ${d}sfCenter)',
        '  ${d}g.DrawString([string]${d}data.pBrut, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.pGv, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.pDv, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.pNet, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}y += ${d}dRow',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}dRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6, ${d}dRow)',
        '  ${d}g.DrawString("Hakem Tazminatı", ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + 8, ${d}y, ${d}w1 - 12, ${d}dRow)), ${d}sfLeft)',
        '  ${d}g.DrawString([string]${d}data.hBrut, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.hGv, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.hDv, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.hNet, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6 - 8, ${d}dRow)), ${d}sfRight)',
        '  ${d}y += ${d}dRow',
        '  ${d}g.DrawRectangle(${d}penThick, ${d}left, ${d}y, ${d}width, ${d}tRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left, ${d}y, ${d}w1 + ${d}w2, ${d}tRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3, ${d}tRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4, ${d}tRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5, ${d}tRow)',
        '  ${d}g.DrawRectangle(${d}penThin, ${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6, ${d}tRow)',
        '  ${d}g.DrawString("TOPLAM", ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}w1 + ${d}w2 - 8, ${d}tRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.tBrut, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2, ${d}y, ${d}w3 - 8, ${d}tRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.tGv, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3, ${d}y, ${d}w4 - 8, ${d}tRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.tDv, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4, ${d}y, ${d}w5 - 8, ${d}tRow)), ${d}sfRight)',
        '  ${d}g.DrawString([string]${d}data.tNet, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}w1 + ${d}w2 + ${d}w3 + ${d}w4 + ${d}w5, ${d}y, ${d}w6 - 8, ${d}tRow)), ${d}sfRight)',
        '  ${d}y += ${d}tRow + 28',
        '  ${d}sigW = ${d}w5 + ${d}w6',
        '  ${d}sigX = ${d}left + ${d}width - ${d}sigW',
        '  ${d}g.DrawString([string]${d}data.saymanAdi, ${d}fontBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}sigX, ${d}y, ${d}sigW, 24)), ${d}sfCenter)',
        '  ${d}y += 24',
        '  ${d}g.DrawString([string]${d}data.saymanUnvani, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}sigX, ${d}y, ${d}sigW, 24)), ${d}sfCenter)',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    if (belge.tur == BelgeTuru.ilTemsilcisiDilekcesi && dilekceVerisi != null) {
      final jsonFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_dilekce.json');
      final payload = jsonEncode({
        'makam': dilekceVerisi.makamBasligi,
        'metin': dilekceVerisi.dilekceMetni,
        'unvan': dilekceVerisi.mudurUnvani,
        'mudur': dilekceVerisi.mudurAdi,
        'gunler': dilekceVerisi.gunSatirlari
            .map((g) => {
                  'tarih': g.tarih,
                  'baslama': g.baslamaSaati,
                  'bitis': g.bitisSaati,
                })
            .toList(),
      });
      await jsonFile.writeAsString(payload, flush: true);

      final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_dilekce.ps1');
      final d = String.fromCharCode(36);
      final psLines = <String>[
        'Add-Type -AssemblyName System.Windows.Forms',
        'Add-Type -AssemblyName System.Drawing',
        '${d}raw = [System.IO.File]::ReadAllText("${jsonFile.path}", [System.Text.Encoding]::UTF8)',
        '${d}data = ConvertFrom-Json ${d}raw',
        '${d}pd = New-Object System.Windows.Forms.PrintDialog',
        '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
        '${d}doc.DocumentName = "Il Temsilcisi Dilekcesi"',
        '${d}doc.add_PrintPage({',
        '  param(${d}sender, ${d}e)',
        '  ${d}g = ${d}e.Graphics',
        '  ${d}left = [float]${d}e.MarginBounds.Left',
        '  ${d}width = [float]${d}e.MarginBounds.Width',
        '  ${d}y = [float]${d}e.MarginBounds.Top',
        '  ${d}fontBold = New-Object System.Drawing.Font("Times New Roman", 12, [System.Drawing.FontStyle]::Bold)',
        '  ${d}fontBody = New-Object System.Drawing.Font("Times New Roman", 12)',
        '  ${d}fontSubBold = New-Object System.Drawing.Font("Times New Roman", 12, [System.Drawing.FontStyle]::Bold)',
        '  ${d}sfCenter = New-Object System.Drawing.StringFormat',
        '  ${d}sfCenter.Alignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center',
        '  ${d}rectMakam = New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, 55)',
        '  ${d}g.DrawString(${d}data.makam, ${d}fontBold, [System.Drawing.Brushes]::Black, ${d}rectMakam, ${d}sfCenter)',
        '  ${d}y += 72',
        '  ${d}paragraflar = (${d}data.metin -split "`n")',
        '  foreach (${d}p in ${d}paragraflar) {',
        '    if ([string]::IsNullOrWhiteSpace(${d}p)) { continue }',
        '    ${d}sz = ${d}g.MeasureString(${d}p, ${d}fontBody, [int]${d}width)',
        '    ${d}rectP = New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}width, ${d}sz.Height + 6)',
        '    ${d}g.DrawString(${d}p, ${d}fontBody, [System.Drawing.Brushes]::Black, ${d}rectP)',
        '    ${d}y += ${d}sz.Height + 14',
        '  }',
        '  ${d}y += 18',
        '  ${d}sigW = [float]220',
        '  ${d}sigX = ${d}left + ${d}width - ${d}sigW',
        '  ${d}g.DrawString(${d}data.unvan, ${d}fontSubBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}sigX, ${d}y, ${d}sigW, 22)), ${d}sfCenter)',
        '  ${d}y += 24',
        '  ${d}g.DrawString(${d}data.mudur, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}sigX, ${d}y, ${d}sigW, 22)), ${d}sfCenter)',
        '  ${d}y += 48',
        '  ${d}g.DrawString("M Ü S A B A K A N I N", ${d}fontSubBold, [System.Drawing.Brushes]::Black, ${d}left, ${d}y)',
        '  ${d}y += 28',
        '  ${d}c1 = ${d}width * 0.36',
        '  ${d}c2 = ${d}width * 0.32',
        '  ${d}c3 = ${d}width * 0.32',
        '  ${d}rowH = [float]28',
        '  ${d}pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 1)',
        '  ${d}brushHdr = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(243, 244, 246))',
        '  ${d}g.FillRectangle(${d}brushHdr, ${d}left, ${d}y, ${d}width, ${d}rowH)',
        '  ${d}g.DrawRectangle(${d}pen, ${d}left, ${d}y, ${d}c1, ${d}rowH)',
        '  ${d}g.DrawRectangle(${d}pen, ${d}left + ${d}c1, ${d}y, ${d}c2, ${d}rowH)',
        '  ${d}g.DrawRectangle(${d}pen, ${d}left + ${d}c1 + ${d}c2, ${d}y, ${d}c3, ${d}rowH)',
        '  ${d}g.DrawString("TARİH", ${d}fontSubBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}c1, ${d}rowH)), ${d}sfCenter)',
        '  ${d}g.DrawString("BAŞLAMA SAATİ", ${d}fontSubBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}c1, ${d}y, ${d}c2, ${d}rowH)), ${d}sfCenter)',
        '  ${d}g.DrawString("BİTİŞ SAATİ", ${d}fontSubBold, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}c1 + ${d}c2, ${d}y, ${d}c3, ${d}rowH)), ${d}sfCenter)',
        '  ${d}y += ${d}rowH',
        '  foreach (${d}gun in ${d}data.gunler) {',
        '    ${d}g.DrawRectangle(${d}pen, ${d}left, ${d}y, ${d}c1, ${d}rowH)',
        '    ${d}g.DrawRectangle(${d}pen, ${d}left + ${d}c1, ${d}y, ${d}c2, ${d}rowH)',
        '    ${d}g.DrawRectangle(${d}pen, ${d}left + ${d}c1 + ${d}c2, ${d}y, ${d}c3, ${d}rowH)',
        '    ${d}g.DrawString([string]${d}gun.tarih, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left, ${d}y, ${d}c1, ${d}rowH)), ${d}sfCenter)',
        '    ${d}g.DrawString([string]${d}gun.baslama, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}c1, ${d}y, ${d}c2, ${d}rowH)), ${d}sfCenter)',
        '    ${d}g.DrawString([string]${d}gun.bitis, ${d}fontBody, [System.Drawing.Brushes]::Black, (New-Object System.Drawing.RectangleF(${d}left + ${d}c1 + ${d}c2, ${d}y, ${d}c3, ${d}rowH)), ${d}sfCenter)',
        '    ${d}y += ${d}rowH',
        '  }',
        '  ${d}e.HasMorePages = ${d}false',
        '})',
        '${d}pd.Document = ${d}doc',
        'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
        '  ${d}doc.Print()',
        '}',
      ];
      await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
      await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
        runInShell: true,
      );
      try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
      return;
    }

    final txtFile = File('${tempDir.path}${Platform.pathSeparator}${belge.kod}_yazici.txt');

    final sb = StringBuffer();
    sb.writeln('=== ${belge.baslik} ===');
    sb.writeln(ustBaslik);
    sb.writeln('------------------------------------------------------------');
    for (final r in satirlar) {
      sb.writeln(r.where((c) => c.trim().isNotEmpty).join(' | '));
    }
    await txtFile.writeAsString(sb.toString(), flush: true);

    final psFile = File('${tempDir.path}${Platform.pathSeparator}_print_dialog.ps1');
    final d = String.fromCharCode(36);
    final psLines = <String>[
      'Add-Type -AssemblyName System.Windows.Forms',
      'Add-Type -AssemblyName System.Drawing',
      '${d}lines = [System.IO.File]::ReadAllLines("${txtFile.path}")',
      '${d}pd = New-Object System.Windows.Forms.PrintDialog',
      '${d}doc = New-Object System.Drawing.Printing.PrintDocument',
      '${d}doc.DocumentName = "${belge.baslik}"',
      '${d}script:idx = 0',
      '${d}doc.add_PrintPage({',
      '  param(${d}sender, ${d}e)',
      '  ${d}font = New-Object System.Drawing.Font("Times New Roman", 12)',
      '  ${d}y = ${d}e.MarginBounds.Top',
      '  while (${d}script:idx -lt ${d}lines.Count) {',
      '    if (${d}y + ${d}font.GetHeight(${d}e.Graphics) -gt ${d}e.MarginBounds.Bottom) {',
      '      ${d}e.HasMorePages = ${d}true',
      '      return',
      '    }',
      '    ${d}e.Graphics.DrawString(${d}lines[${d}script:idx], ${d}font, [System.Drawing.Brushes]::Black, ${d}e.MarginBounds.Left, ${d}y)',
      '    ${d}y += ${d}font.GetHeight(${d}e.Graphics) + 4',
      '    ${d}script:idx++',
      '  }',
      '  ${d}e.HasMorePages = ${d}false',
      '})',
      '${d}pd.Document = ${d}doc',
      'if (${d}pd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {',
      '  ${d}doc.Print()',
      '}',
    ];
    await psFile.writeAsBytes(<int>[0xEF, 0xBB, 0xBF, ...utf8.encode(psLines.join('\r\n'))], flush: true);
    await Process.run(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', psFile.path],
      runInShell: true,
    );
    try { if (psFile.existsSync()) psFile.deleteSync(); } catch (_) {}
  }

  static List<List<String>> metinSatirlariniGetir({
    required BelgeTuru tur,
    required MusabakaBilgileri musabakaBilgileri,
    required List<TarifeKalemi> hakemTarifeleri,
    required List<TarifeKalemi> personelTarifeleri,
    required List<TarifeKalemi> sozlesmeliTarifeleri,
    required List<BordroKaydi> hakemKayitlari,
    required List<BordroKaydi> personelKayitlari,
    required List<BordroKaydi> sozlesmeliKayitlari,
    required double damgaOraniBinde,
    required String donemBasligi,
  }) {
    final hucreRows = _satirlariHazirla(
      tur: tur,
      m: musabakaBilgileri,
      hakemTarifeleri: hakemTarifeleri,
      personelTarifeleri: personelTarifeleri,
      sozlesmeliTarifeleri: sozlesmeliTarifeleri,
      hakemKayitlari: hakemKayitlari,
      personelKayitlari: personelKayitlari,
      sozlesmeliKayitlari: sozlesmeliKayitlari,
      damgaOraniBinde: damgaOraniBinde,
      donemBasligi: donemBasligi,
    );
    return hucreRows
        .map((r) => r.map((h) => h?.deger?.toString() ?? '').toList())
        .toList();
  }

  static String _xmlEscape(String s) {
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _kolonHarfi(int index1Based) {
    int n = index1Based;
    String harf = '';
    while (n > 0) {
      final int rem = (n - 1) % 26;
      harf = String.fromCharCode(65 + rem) + harf;
      n = (n - 1) ~/ 26;
    }
    return harf;
  }

  static Uint8List _xlsxPaketiOlustur({
    required String sayfaAdi,
    required List<List<_Hucre?>> rows,
  }) {
    final sheetRowsXml = StringBuffer();
    int maxCol = 1;

    for (int r = 0; r < rows.length; r++) {
      final row = rows[r];
      if (row.length > maxCol) maxCol = row.length;
      final cellsXml = StringBuffer();
      for (int c = 0; c < row.length; c++) {
        final h = row[c];
        if (h == null || h.deger == null) continue;
        final ref = '${_kolonHarfi(c + 1)}${r + 1}';
        final sAttr = ' s="${h.stilIndex}"';

        if (h.formulMu) {
          cellsXml.write(
              '<c r="$ref"$sAttr><f>${_xmlEscape(h.deger.toString())}</f></c>');
        } else if (h.deger is num) {
          cellsXml.write('<c r="$ref"$sAttr><v>${h.deger}</v></c>');
        } else {
          final txt = _xmlEscape(h.deger.toString());
          cellsXml.write(
              '<c r="$ref"$sAttr t="inlineStr"><is><t xml:space="preserve">$txt</t></is></c>');
        }
      }
      sheetRowsXml.write('<row r="${r + 1}">${cellsXml.toString()}</row>');
    }

    final colsXml = StringBuffer('<cols>');
    for (int c = 1; c <= maxCol; c++) {
      final double width = c == 1 ? 14 : (c == 2 ? 28 : 20);
      colsXml.write('<col min="$c" max="$c" width="$width" customWidth="1"/>');
    }
    colsXml.write('</cols>');

    final sheetXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  ${colsXml.toString()}
  <sheetData>
    ${sheetRowsXml.toString()}
  </sheetData>
  <pageSetup orientation="landscape" paperSize="9"/>
</worksheet>''';

    const stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="3">
    <font><sz val="12"/><name val="Times New Roman"/><color theme="1"/></font>
    <font><b/><sz val="12"/><name val="Times New Roman"/><color rgb="FFFFFFFF"/></font>
    <font><b/><sz val="12"/><name val="Times New Roman"/><color theme="1"/></font>
  </fonts>
  <fills count="4">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF0F2942"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFE8EEF5"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="thin"><color auto="1"/></left>
      <right style="thin"><color auto="1"/></right>
      <top style="thin"><color auto="1"/></top>
      <bottom style="thin"><color auto="1"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellXfs count="4">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center"/></xf>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="3" borderId="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center" horizontal="center"/></xf>
    <xf numFmtId="0" fontId="2" fillId="3" borderId="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment wrapText="1" vertical="center"/></xf>
  </cellXfs>
</styleSheet>''';

    const contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>''';

    const rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    final wbXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="${_xmlEscape(sayfaAdi)}" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>''';

    const wbRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final entries = <String, Uint8List>{
      '[Content_Types].xml': Uint8List.fromList(utf8.encode(contentTypesXml)),
      '_rels/.rels': Uint8List.fromList(utf8.encode(rootRelsXml)),
      'xl/workbook.xml': Uint8List.fromList(utf8.encode(wbXml)),
      'xl/_rels/workbook.xml.rels': Uint8List.fromList(utf8.encode(wbRelsXml)),
      'xl/styles.xml': Uint8List.fromList(utf8.encode(stylesXml)),
      'xl/worksheets/sheet1.xml': Uint8List.fromList(utf8.encode(sheetXml)),
    };

    return _StoreZipBuilder.build(entries);
  }
}

class _StoreZipBuilder {
  static final List<int> _crcTable = _tabloOlustur();

  static List<int> _tabloOlustur() {
    final table = List<int>.filled(256, 0);
    for (int i = 0; i < 256; i++) {
      int crc = i;
      for (int j = 0; j < 8; j++) {
        crc = (crc & 1) != 0 ? ((crc >> 1) ^ 0xEDB88320) : (crc >> 1);
      }
      table[i] = crc;
    }
    return table;
  }

  static int _crc32(Uint8List data) {
    int crc = 0xFFFFFFFF;
    for (final byte in data) {
      crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  static Uint8List build(Map<String, Uint8List> files) {
    final out = BytesBuilder(copy: false);
    final central = BytesBuilder(copy: false);
    int offset = 0;
    int count = 0;

    files.forEach((name, content) {
      final nameBytes = Uint8List.fromList(utf8.encode(name));
      final crc = _crc32(content);
      final size = content.length;

      final lh = ByteData(30 + nameBytes.length);
      lh.setUint32(0, 0x04034b50, Endian.little);
      lh.setUint16(4, 20, Endian.little);
      lh.setUint16(6, 0x0800, Endian.little);
      lh.setUint16(8, 0, Endian.little);
      lh.setUint16(10, 0, Endian.little);
      lh.setUint16(12, 0x0021, Endian.little);
      lh.setUint32(14, crc, Endian.little);
      lh.setUint32(18, size, Endian.little);
      lh.setUint32(22, size, Endian.little);
      lh.setUint16(26, nameBytes.length, Endian.little);
      lh.setUint16(28, 0, Endian.little);
      for (int i = 0; i < nameBytes.length; i++) {
        lh.setUint8(30 + i, nameBytes[i]);
      }

      out.add(lh.buffer.asUint8List());
      out.add(content);

      final cd = ByteData(46 + nameBytes.length);
      cd.setUint32(0, 0x02014b50, Endian.little);
      cd.setUint16(4, 20, Endian.little);
      cd.setUint16(6, 20, Endian.little);
      cd.setUint16(8, 0x0800, Endian.little);
      cd.setUint16(10, 0, Endian.little);
      cd.setUint16(12, 0, Endian.little);
      cd.setUint16(14, 0x0021, Endian.little);
      cd.setUint32(16, crc, Endian.little);
      cd.setUint32(20, size, Endian.little);
      cd.setUint32(24, size, Endian.little);
      cd.setUint16(28, nameBytes.length, Endian.little);
      cd.setUint16(30, 0, Endian.little);
      cd.setUint16(32, 0, Endian.little);
      cd.setUint16(34, 0, Endian.little);
      cd.setUint16(36, 0, Endian.little);
      cd.setUint32(38, 0, Endian.little);
      cd.setUint32(42, offset, Endian.little);
      for (int i = 0; i < nameBytes.length; i++) {
        cd.setUint8(46 + i, nameBytes[i]);
      }
      central.add(cd.buffer.asUint8List());

      offset += 30 + nameBytes.length + size;
      count++;
    });

    final centralBytes = central.toBytes();
    final eocd = ByteData(22);
    eocd.setUint32(0, 0x06054b50, Endian.little);
    eocd.setUint16(4, 0, Endian.little);
    eocd.setUint16(6, 0, Endian.little);
    eocd.setUint16(8, count, Endian.little);
    eocd.setUint16(10, count, Endian.little);
    eocd.setUint32(12, centralBytes.length, Endian.little);
    eocd.setUint32(16, offset, Endian.little);
    eocd.setUint16(20, 0, Endian.little);

    out.add(centralBytes);
    out.add(eocd.buffer.asUint8List());
    return out.toBytes();
  }
}