import 'package:intl/intl.dart';

/// Utility class untuk formatting data
class Formatters {
  // Format Rupiah Lengkap (Rp 50.000)
  static String formatRupiah(int number) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  // Format Rupiah Kompak (4.5jt, 100rb)
  static String formatCompactRupiah(int number) {
    return NumberFormat.compactCurrency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 1,
    ).format(number);
  }

  // Format Tanggal Sederhana (21-11-2025)
  static String formatDate(DateTime date) {
    return "${date.day}-${date.month}-${date.year}";
  }

  // Format Tanggal Lengkap (21 Nov 2025, 14:30)
  static String formatDateTimeFull(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }
}

