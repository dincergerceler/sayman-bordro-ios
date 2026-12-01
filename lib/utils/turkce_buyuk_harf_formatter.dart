import 'package:flutter/services.dart';

String _turkceKarakterBuyut(String ch) {
  switch (ch) {
    case 'i':
      return 'İ';
    case 'ı':
      return 'I';
    case 'ğ':
      return 'Ğ';
    case 'ü':
      return 'Ü';
    case 'ş':
      return 'Ş';
    case 'ö':
      return 'Ö';
    case 'ç':
      return 'Ç';
    default:
      return ch.toUpperCase();
  }
}

String _turkceKarakterKucult(String ch) {
  switch (ch) {
    case 'İ':
      return 'i';
    case 'I':
      return 'ı';
    case 'Ğ':
      return 'ğ';
    case 'Ü':
      return 'ü';
    case 'Ş':
      return 'ş';
    case 'Ö':
      return 'ö';
    case 'Ç':
      return 'ç';
    default:
      return ch.toLowerCase();
  }
}

String turkceBuyukHarf(String input) {
  final sb = StringBuffer();
  for (int i = 0; i < input.length; i++) {
    sb.write(_turkceKarakterBuyut(input[i]));
  }
  return sb.toString();
}

/// Her kelimenin bas harfini Turkce karakter kurallarina gore buyuk yazar.
/// Ornek: "badminton il secimleri" -> "Badminton İl Seçimleri"
String turkceBasHarflerBuyuk(String input) {
  if (input.isEmpty) return input;
  final sb = StringBuffer();
  bool yeniKelime = true;
  for (int i = 0; i < input.length; i++) {
    final ch = input[i];
    final bool ayirici = ch == ' ' ||
        ch == '\n' ||
        ch == '\t' ||
        ch == '-' ||
        ch == '/' ||
        ch == '(' ||
        ch == ')';
    if (ayirici) {
      sb.write(ch);
      yeniKelime = true;
    } else {
      if (yeniKelime) {
        sb.write(_turkceKarakterBuyut(ch));
        yeniKelime = false;
      } else {
        sb.write(_turkceKarakterKucult(ch));
      }
    }
  }
  return sb.toString();
}

TextEditingValue _secimKoruyarakDonustur(
  TextEditingValue newValue,
  String donusmus,
) {
  final int maxLen = donusmus.length;
  int base = newValue.selection.baseOffset;
  int extent = newValue.selection.extentOffset;
  if (base < 0) base = maxLen;
  if (extent < 0) extent = maxLen;
  if (base > maxLen) base = maxLen;
  if (extent > maxLen) extent = maxLen;
  return TextEditingValue(
    text: donusmus,
    selection: TextSelection(baseOffset: base, extentOffset: extent),
    composing: TextRange.empty,
  );
}

class TurkceBuyukHarfFormatter extends TextInputFormatter {
  const TurkceBuyukHarfFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid) {
      return newValue;
    }
    if (newValue.text == oldValue.text) {
      return newValue;
    }
    final donusmus = turkceBuyukHarf(newValue.text);
    return _secimKoruyarakDonustur(newValue, donusmus);
  }
}

class TurkceBasHarflerBuyukFormatter extends TextInputFormatter {
  const TurkceBasHarflerBuyukFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid) {
      return newValue;
    }
    if (newValue.text == oldValue.text) {
      return newValue;
    }
    final donusmus = turkceBasHarflerBuyuk(newValue.text);
    return _secimKoruyarakDonustur(newValue, donusmus);
  }
}
