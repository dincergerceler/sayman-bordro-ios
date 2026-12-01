enum PersonelStatusu {
  gsbPersoneli,
  kurumDisi,
}

extension PersonelStatusuUzanti on PersonelStatusu {
  String get etiket =>
      this == PersonelStatusu.gsbPersoneli ? 'GSB Personeli' : 'Kurum Dışı';
}

enum BordroKategorisi {
  hakem,
  personel,
  sozlesmeli,
}

class TarifeKalemi {
  final String id;
  final BordroKategorisi kategori;
  final String grupBasligi;
  final String unvan;
  int gsbGosterge;
  int kurumDisiGosterge;
  double gsbBrut;
  double kurumDisiBrut;

  TarifeKalemi({
    required this.id,
    required this.kategori,
    required this.grupBasligi,
    required this.unvan,
    required this.gsbGosterge,
    required this.kurumDisiGosterge,
    required this.gsbBrut,
    required this.kurumDisiBrut,
  });

  int gostergeGetir(PersonelStatusu statusu) {
    return statusu == PersonelStatusu.gsbPersoneli
        ? gsbGosterge
        : kurumDisiGosterge;
  }

  double birimBrutGetir(PersonelStatusu statusu) {
    return statusu == PersonelStatusu.gsbPersoneli ? gsbBrut : kurumDisiBrut;
  }

  String tamEtiket() {
    return '$grupBasligi — $unvan';
  }
}

class BordroKaydi {
  final String id;
  String adSoyad;
  String tcKimlikNo;
  String telefon;
  String iban;
  PersonelStatusu statusu;
  String tarifeId;
  /// Tek tek secilebilen ozel gorev adi (bos/null ise tarife unvani kullanilir)
  String? seciliGorevAdi;
  int seansSayisi;
  /// Sadece personel bordrosunda kullanilir: 15.0, 20.0 veya 27.0
  double gelirVergisiDilimi;

  BordroKaydi({
    required this.id,
    required this.adSoyad,
    this.tcKimlikNo = '',
    this.telefon = '',
    this.iban = '',
    required this.statusu,
    required this.tarifeId,
    this.seciliGorevAdi,
    this.seansSayisi = 1,
    this.gelirVergisiDilimi = 15.0,
  });

  String gorevEtiketi(TarifeKalemi tarife) {
    final String ozel = (seciliGorevAdi ?? '').trim();
    return ozel.isNotEmpty ? ozel : tarife.unvan;
  }
}

class SatirHesaplama {
  final int gosterge;
  final double birimBrut;
  final double toplamBrut;
  final double gelirVergisiOraniYuzde;
  final double gelirVergisi;
  final double damgaVergisi;
  final double netEleGecen;

  const SatirHesaplama({
    required this.gosterge,
    required this.birimBrut,
    required this.toplamBrut,
    this.gelirVergisiOraniYuzde = 0.0,
    this.gelirVergisi = 0.0,
    required this.damgaVergisi,
    required this.netEleGecen,
  });
}

/// Kurus hassasiyetinde (2 ondalik basamak) yuvarlama yapar.
double yuvarlaKurus(double deger) {
  return (deger * 100).roundToDouble() / 100;
}

/// Hakem bordro satirini hesaplar (sadece Damga Vergisi kesintisi uygulanir).
SatirHesaplama hakemSatirHesapla({
  required BordroKaydi kayit,
  required TarifeKalemi tarife,
  required double damgaOraniBinde,
}) {
  final int gosterge = tarife.gostergeGetir(kayit.statusu);
  final double birim = tarife.birimBrutGetir(kayit.statusu);
  final double brut = yuvarlaKurus(birim * kayit.seansSayisi);
  final double damga = yuvarlaKurus(brut * (damgaOraniBinde / 1000.0));
  final double net = yuvarlaKurus(brut - damga);

  return SatirHesaplama(
    gosterge: gosterge,
    birimBrut: birim,
    toplamBrut: brut,
    gelirVergisiOraniYuzde: 0.0,
    gelirVergisi: 0.0,
    damgaVergisi: damga,
    netEleGecen: net,
  );
}

/// Personel bordro satirini hesaplar (Secili %15/%20/%27 Gelir Vergisi + Damga Vergisi).
SatirHesaplama personelSatirHesapla({
  required BordroKaydi kayit,
  required TarifeKalemi tarife,
  required double damgaOraniBinde,
}) {
  final int gosterge = tarife.gostergeGetir(kayit.statusu);
  final double birim = tarife.birimBrutGetir(kayit.statusu);
  final double brut = yuvarlaKurus(birim * kayit.seansSayisi);
  final double uygulananGelirYuzde = kayit.gelirVergisiDilimi;
  final double gelir = yuvarlaKurus(brut * (uygulananGelirYuzde / 100.0));
  final double damga = yuvarlaKurus(brut * (damgaOraniBinde / 1000.0));
  final double net = yuvarlaKurus(brut - gelir - damga);

  return SatirHesaplama(
    gosterge: gosterge,
    birimBrut: birim,
    toplamBrut: brut,
    gelirVergisiOraniYuzde: uygulananGelirYuzde,
    gelirVergisi: gelir,
    damgaVergisi: damga,
    netEleGecen: net,
  );
}

/// Sayiyi Turkce para birimi formatina cevirir (Ornek: 12.450,75 ₺).
String tlFormat(double deger) {
  final bool negatif = deger < 0;
  final String sabit = deger.abs().toStringAsFixed(2);
  final List<String> parcalar = sabit.split('.');
  final String tamKisim = parcalar[0];
  final String kurusKisim = parcalar[1];

  final StringBuffer tampon = StringBuffer();
  for (int i = 0; i < tamKisim.length; i++) {
    final int tersIndeks = tamKisim.length - i;
    tampon.write(tamKisim[i]);
    if (tersIndeks > 1 && tersIndeks % 3 == 1) {
      tampon.write('.');
    }
  }

  return '${negatif ? "-" : ""}${tampon.toString()},$kurusKisim ₺';
}
