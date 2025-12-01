import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/utils/currency_format.dart';

void main() {
  group('Currency Helper Test -', () {
    test('Harus memformat ribuan dengan titik', () {
      // Act
      String hasil = CurrencyFormat.convertToIdr(15000, 0);
      // Assert
      // Karena format Rupiah kadang pakai spasi non-breaking, kita cek isi angkanya saja
      expect(hasil, contains('15.000'));
      expect(hasil, contains('Rp'));
    });

    test('Harus memformat jutaan dengan benar', () {
      // Act
      String hasil = CurrencyFormat.convertToIdr(2500000, 0);
      // Assert
      expect(hasil, contains('2.500.000'));
    });

    test('Harus menangani angka nol', () {
      String hasil = CurrencyFormat.convertToIdr(0, 0);
      expect(hasil, contains('0'));
    });
  });
}
