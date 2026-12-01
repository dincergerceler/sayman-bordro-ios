import '../models/bordro_models.dart';

const String varsayilanDonemBasligi = '01.07.2026 ÜCRET TABLOSU';
const double varsayilanKatsayi = 1.575512;
const double varsayilanDamgaOraniBinde = 7.59;
const List<double> personelGelirVergisiDilimleri = [15.0, 20.0, 27.0];

/// Verilen maas katsayisina gore tum 3, 4, 5 ve 6 sayili tablolarin brut tutarlarini hesaplar.
List<TarifeKalemi> katsayiyaGoreTarifeOlustur({double katsayi = varsayilanKatsayi}) {
  TarifeKalemi olustur({
    required String id,
    required BordroKategorisi kategori,
    required String grupBasligi,
    required String unvan,
    required int gsbGosterge,
    required int kurumDisiGosterge,
  }) {
    return TarifeKalemi(
      id: id,
      kategori: kategori,
      grupBasligi: grupBasligi,
      unvan: unvan,
      gsbGosterge: gsbGosterge,
      kurumDisiGosterge: kurumDisiGosterge,
      gsbBrut: yuvarlaKurus(gsbGosterge * katsayi),
      kurumDisiBrut: yuvarlaKurus(kurumDisiGosterge * katsayi),
    );
  }

  return [
    // =========================================================================
    // HAKEM TARIFELERI (4, 5 ve 6 Sayili Tablolar - GSB & Kurum Disi)
    // =========================================================================

    // Yerel Lig - 4 Sayili Tablo: Ferdi Sporlar Hakemi
    olustur(
      id: 'h_yl_t4_fs_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_yl_t4_fs_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_yl_t4_fs_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
      unvan: 'İl Hakemi',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_yl_t4_fs_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
      unvan: 'Aday Hakem',
      gsbGosterge: 675,
      kurumDisiGosterge: 375,
    ),

    // Yerel Lig - 4 Sayili Tablo: Takim Sporlari Bas Hakem Olarak
    olustur(
      id: 'h_yl_t4_bh_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Takım Sporları Baş Hakem',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_yl_t4_bh_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Takım Sporları Baş Hakem',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_yl_t4_bh_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Takım Sporları Baş Hakem',
      unvan: 'İl Hakemi',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_yl_t4_bh_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Yerel Lig (4 Sayılı Tablo) - Takım Sporları Baş Hakem',
      unvan: 'Aday Hakem',
      gsbGosterge: 675,
      kurumDisiGosterge: 375,
    ),

    // Yerel Lig - 4 Sayili Tablo: Yardimci - Masa - Cizgi ve Kale Hakemi
    olustur(
      id: 'h_yl_t4_ym_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Yerel Lig (4 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 540,
      kurumDisiGosterge: 300,
    ),
    olustur(
      id: 'h_yl_t4_ym_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Yerel Lig (4 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 540,
      kurumDisiGosterge: 300,
    ),
    olustur(
      id: 'h_yl_t4_ym_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Yerel Lig (4 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'İl Hakemi',
      gsbGosterge: 540,
      kurumDisiGosterge: 300,
    ),
    olustur(
      id: 'h_yl_t4_ym_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Yerel Lig (4 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'Aday Hakem',
      gsbGosterge: 495,
      kurumDisiGosterge: 275,
    ),

    // Grup Yari Final & Turkiye Sampiyonasi - 5 Sayili Tablo: Bas Hakem
    olustur(
      id: 'h_gy_t5_bh_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Baş Hakem',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'h_gy_t5_bh_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Baş Hakem',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'h_gy_t5_bh_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Baş Hakem',
      unvan: 'İl Hakemi',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'h_gy_t5_bh_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Baş Hakem',
      unvan: 'Aday Hakem',
      gsbGosterge: 1035,
      kurumDisiGosterge: 575,
    ),

    // Grup Yari Final & Turkiye Sampiyonasi - 5 Sayili Tablo: Yardimci - Masa - Cizgi - Kale
    olustur(
      id: 'h_gy_t5_ym_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_gy_t5_ym_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_gy_t5_ym_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'İl Hakemi',
      gsbGosterge: 720,
      kurumDisiGosterge: 400,
    ),
    olustur(
      id: 'h_gy_t5_ym_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Yardımcı, Masa, Çizgi ve Kale Hakemi',
      unvan: 'Aday Hakem',
      gsbGosterge: 675,
      kurumDisiGosterge: 375,
    ),

    // Grup Yari Final & Turkiye Sampiyonasi - 5 Sayili Tablo: Ferdi Sporlar
    olustur(
      id: 'h_gy_t5_fs_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Ferdi Sporlar',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'h_gy_t5_fs_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Ferdi Sporlar',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'h_gy_t5_fs_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Ferdi Sporlar',
      unvan: 'İl Hakemi',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'h_gy_t5_fs_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Grup Yarı Final & Türkiye Şampiyonası (5 Sayılı Tablo) - Ferdi Sporlar',
      unvan: 'Aday Hakem',
      gsbGosterge: 1035,
      kurumDisiGosterge: 575,
    ),

    // Halk Oyunlari - 6 Sayili Tablo: Bas Hakem Yarismalari
    olustur(
      id: 'h_ho_t6_bh_uh',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Halk Oyunları (6 Sayılı Tablo) - Baş Hakem Yarışmaları',
      unvan: 'Uluslararası Hakem',
      gsbGosterge: 900,
      kurumDisiGosterge: 500,
    ),
    olustur(
      id: 'h_ho_t6_bh_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Halk Oyunları (6 Sayılı Tablo) - Baş Hakem Yarışmaları',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 900,
      kurumDisiGosterge: 500,
    ),
    olustur(
      id: 'h_ho_t6_bh_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Halk Oyunları (6 Sayılı Tablo) - Baş Hakem Yarışmaları',
      unvan: 'İl Hakemi',
      gsbGosterge: 855,
      kurumDisiGosterge: 475,
    ),
    olustur(
      id: 'h_ho_t6_bh_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi: 'Halk Oyunları (6 Sayılı Tablo) - Baş Hakem Yarışmaları',
      unvan: 'Aday Hakem',
      gsbGosterge: 810,
      kurumDisiGosterge: 450,
    ),

    // Halk Oyunlari - 6 Sayili Tablo: Degerlendirme - Sure - Yazi - Yardimci Hakem
    olustur(
      id: 'h_ho_t6_dy_ul',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Halk Oyunları (6 Sayılı Tablo) - Değerlendirme, Süre, Yazı ve Yardımcı Hakem',
      unvan: 'Ulusal Hakem',
      gsbGosterge: 900,
      kurumDisiGosterge: 475,
    ),
    olustur(
      id: 'h_ho_t6_dy_il',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Halk Oyunları (6 Sayılı Tablo) - Değerlendirme, Süre, Yazı ve Yardımcı Hakem',
      unvan: 'İl Hakemi',
      gsbGosterge: 855,
      kurumDisiGosterge: 450,
    ),
    olustur(
      id: 'h_ho_t6_dy_ad',
      kategori: BordroKategorisi.hakem,
      grupBasligi:
          'Halk Oyunları (6 Sayılı Tablo) - Değerlendirme, Süre, Yazı ve Yardımcı Hakem',
      unvan: 'Aday Hakem',
      gsbGosterge: 810,
      kurumDisiGosterge: 425,
    ),

    // =========================================================================
    // MUSABAKALARDA GOREVLI PERSONEL TARIFELERI (3 Sayili Tablo - 7 Unvan)
    // (%15, %20 ve %27 gelir vergisi dilimi personel ekleme ekraninda secilir)
    // =========================================================================
    olustur(
      id: 'p_t3_temsilci',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Bakanlık, Genel Müdürlük Temsilcisi ve Gözlemcisi',
      gsbGosterge: 630,
      kurumDisiGosterge: 350,
    ),
    olustur(
      id: 'p_t3_doktor',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Doktor',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 'p_t3_mudur',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Müsabaka Müdürü',
      gsbGosterge: 450,
      kurumDisiGosterge: 250,
    ),
    olustur(
      id: 'p_t3_sayman_tesis',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Sayman, Tesis Amiri, Saha Tanzim',
      gsbGosterge: 450,
      kurumDisiGosterge: 250,
    ),
    olustur(
      id: 'p_t3_saha_saglik',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Saha Kom-Sağlık Pers-Gözlemci-İl Tems.',
      gsbGosterge: 450,
      kurumDisiGosterge: 250,
    ),
    olustur(
      id: 'p_t3_soyunma_kapi',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem.',
      gsbGosterge: 360,
      kurumDisiGosterge: 200,
    ),
    olustur(
      id: 'p_t3_sayi_top',
      kategori: BordroKategorisi.personel,
      grupBasligi: '3 Sayılı Tablo - Müsabaka Görevlileri',
      unvan: 'Sayı Sayıcı Top Toplayıcı',
      gsbGosterge: 270,
      kurumDisiGosterge: 150,
    ),
  
    // =========================================================================
    // GOREVLI SOZLESMELI PERSONEL TARIFELERI (3 Sayili Tablo - Sozlesmeli)
    // =========================================================================
    olustur(
      id: 's_t3_temsilci',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Bakanlık, Genel Müdürlük Temsilcisi ve Gözlemcisi',
      gsbGosterge: 630,
      kurumDisiGosterge: 350,
    ),
    olustur(
      id: 's_t3_doktor',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Doktor',
      gsbGosterge: 1080,
      kurumDisiGosterge: 600,
    ),
    olustur(
      id: 's_t3_mudur',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Müsabaka Müdürü',
      gsbGosterge: 450,
      kurumDisiGosterge: 250,
    ),
    olustur(
      id: 's_t3_sayman_tesis',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Sayman, Tesis Amiri, Saha Tanzim',
      gsbGosterge: 450,
      kurumDisiGosterge: 250,
    ),
    olustur(
      id: 's_t3_saha_saglik',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Saha Kom-Sağlık Pers-Gözlemci-İl Tems.',
      gsbGosterge: 450,
      kurumDisiGosterge: 250,
    ),
    olustur(
      id: 's_t3_soyunma_kapi',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem.',
      gsbGosterge: 360,
      kurumDisiGosterge: 200,
    ),
    olustur(
      id: 's_t3_sayi_top',
      kategori: BordroKategorisi.sozlesmeli,
      grupBasligi: '3 Sayılı Tablo - Görevli Sözleşmeli Personel',
      unvan: 'Sayı Sayıcı Top Toplayıcı',
      gsbGosterge: 270,
      kurumDisiGosterge: 150,
    ),
  ];
}


/// Birlesik tarife unvanlarindaki tum gorevleri tek tek secilebilecek sekilde ayirir.
class GorevSecenegi {
  final String gorevAdi;
  final String tarifeId;
  final String tarifeOzeti;

  const GorevSecenegi({
    required this.gorevAdi,
    required this.tarifeId,
    required this.tarifeOzeti,
  });
}

const List<GorevSecenegi> tumPersonelGorevleri = [
  GorevSecenegi(
    gorevAdi: 'Bakanlık Temsilcisi',
    tarifeId: 'p_t3_temsilci',
    tarifeOzeti: '3 Sayılı Tablo — Temsilci ve Gözlemci (630 / 350)',
  ),
  GorevSecenegi(
    gorevAdi: 'Genel Müdürlük Temsilcisi',
    tarifeId: 'p_t3_temsilci',
    tarifeOzeti: '3 Sayılı Tablo — Temsilci ve Gözlemci (630 / 350)',
  ),
  GorevSecenegi(
    gorevAdi: 'Gözlemci',
    tarifeId: 'p_t3_temsilci',
    tarifeOzeti: '3 Sayılı Tablo — Temsilci ve Gözlemci (630 / 350)',
  ),
  GorevSecenegi(
    gorevAdi: 'Doktor',
    tarifeId: 'p_t3_doktor',
    tarifeOzeti: '3 Sayılı Tablo — Doktor (1080 / 600)',
  ),
  GorevSecenegi(
    gorevAdi: 'Müsabaka Müdürü',
    tarifeId: 'p_t3_mudur',
    tarifeOzeti: '3 Sayılı Tablo — Müsabaka Müdürü (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Sayman',
    tarifeId: 'p_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Tesis Amiri',
    tarifeId: 'p_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Saha Tanzim',
    tarifeId: 'p_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Saha Komiseri',
    tarifeId: 'p_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Sağlık Personeli',
    tarifeId: 'p_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Müsabaka Gözlemcisi',
    tarifeId: 'p_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'İl Temsilcisi',
    tarifeId: 'p_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Soyunma Odası Bakıcısı',
    tarifeId: 'p_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Kapı Kontrol Görevlisi',
    tarifeId: 'p_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Şoför',
    tarifeId: 'p_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Gişe Memuru',
    tarifeId: 'p_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Sayı Sayıcı',
    tarifeId: 'p_t3_sayi_top',
    tarifeOzeti: '3 Sayılı Tablo — Sayı Sayıcı Top Toplayıcı (270 / 150)',
  ),
  GorevSecenegi(
    gorevAdi: 'Top Toplayıcı',
    tarifeId: 'p_t3_sayi_top',
    tarifeOzeti: '3 Sayılı Tablo — Sayı Sayıcı Top Toplayıcı (270 / 150)',
  ),
  GorevSecenegi(
    gorevAdi: 'Anons / Skorbord Görevlisi',
    tarifeId: 'p_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Güvenlik / Salon Görevlisi',
    tarifeId: 'p_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Teknik / Bilgi İşlem Görevlisi',
    tarifeId: 'p_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
];

const List<GorevSecenegi> tumSozlesmeliGorevleri = [
  GorevSecenegi(
    gorevAdi: 'Bakanlık Temsilcisi',
    tarifeId: 's_t3_temsilci',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Temsilci ve Gözlemci (630 / 350)',
  ),
  GorevSecenegi(
    gorevAdi: 'Genel Müdürlük Temsilcisi',
    tarifeId: 's_t3_temsilci',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Temsilci ve Gözlemci (630 / 350)',
  ),
  GorevSecenegi(
    gorevAdi: 'Gözlemci',
    tarifeId: 's_t3_temsilci',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Temsilci ve Gözlemci (630 / 350)',
  ),
  GorevSecenegi(
    gorevAdi: 'Doktor',
    tarifeId: 's_t3_doktor',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Doktor (1080 / 600)',
  ),
  GorevSecenegi(
    gorevAdi: 'Müsabaka Müdürü',
    tarifeId: 's_t3_mudur',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Müsabaka Müdürü (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Sayman',
    tarifeId: 's_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Tesis Amiri',
    tarifeId: 's_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Saha Tanzim',
    tarifeId: 's_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Saha Komiseri',
    tarifeId: 's_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Sağlık Personeli',
    tarifeId: 's_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Müsabaka Gözlemcisi',
    tarifeId: 's_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'İl Temsilcisi',
    tarifeId: 's_t3_saha_saglik',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Saha Kom-Sağlık Pers-Gözlemci-İl Tems. (450 / 250)',
  ),
  GorevSecenegi(
    gorevAdi: 'Soyunma Odası Bakıcısı',
    tarifeId: 's_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Kapı Kontrol Görevlisi',
    tarifeId: 's_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Şoför',
    tarifeId: 's_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Gişe Memuru',
    tarifeId: 's_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Sayı Sayıcı',
    tarifeId: 's_t3_sayi_top',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Sayı Sayıcı Top Toplayıcı (270 / 150)',
  ),
  GorevSecenegi(
    gorevAdi: 'Top Toplayıcı',
    tarifeId: 's_t3_sayi_top',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Sayı Sayıcı Top Toplayıcı (270 / 150)',
  ),
  GorevSecenegi(
    gorevAdi: 'Anons / Skorbord Görevlisi',
    tarifeId: 's_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Güvenlik / Salon Görevlisi',
    tarifeId: 's_t3_soyunma_kapi',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Soy.Oda Bak-Kapı Kontrol-Şoför-Gişe Mem. (360 / 200)',
  ),
  GorevSecenegi(
    gorevAdi: 'Teknik / Bilgi İşlem Görevlisi',
    tarifeId: 's_t3_sayman_tesis',
    tarifeOzeti: '3 Sayılı Tablo (Sözleşmeli) — Sayman, Tesis Amiri, Saha Tanzim (450 / 250)',
  ),
];

const List<GorevSecenegi> tumHakemGorevleri = [
  GorevSecenegi(
    gorevAdi: 'Uluslararası Hakem',
    tarifeId: 'h_yl_t4_fs_uh',
    tarifeOzeti: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
  ),
  GorevSecenegi(
    gorevAdi: 'Ulusal Hakem',
    tarifeId: 'h_yl_t4_fs_ul',
    tarifeOzeti: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
  ),
  GorevSecenegi(
    gorevAdi: 'İl Hakemi',
    tarifeId: 'h_yl_t4_fs_il',
    tarifeOzeti: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
  ),
  GorevSecenegi(
    gorevAdi: 'Aday Hakem',
    tarifeId: 'h_yl_t4_fs_ad',
    tarifeOzeti: 'Yerel Lig (4 Sayılı Tablo) - Ferdi Sporlar Hakemi',
  ),
];
