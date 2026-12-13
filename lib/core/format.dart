import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
final DateFormat _tanggal = DateFormat('d MMM yyyy • HH:mm', 'id_ID');
final DateFormat _waktuWeb = DateFormat('dd/MM/y HH:mm', 'id_ID');
final DateFormat _tanggalPendek = DateFormat('d/M/y', 'id_ID');

String formatRupiah(num value) => _rupiah.format(value);

String formatTanggal(DateTime value) => _tanggal.format(value.toLocal());

/// Format kolom "Waktu" tabel web: dd/MM/yyyy HH:mm.
String formatWaktuWeb(DateTime value) => _waktuWeb.format(value.toLocal());

/// Waktu relatif seperti diffForHumans() di web.
String formatRelatif(DateTime value) {
  final selisih = DateTime.now().difference(value.toLocal());
  if (selisih.inMinutes < 1) return 'Baru saja';
  if (selisih.inMinutes < 60) return '${selisih.inMinutes} mnt lalu';
  if (selisih.inHours < 24) return '${selisih.inHours} jam lalu';
  if (selisih.inDays < 7) return '${selisih.inDays} hari lalu';
  return _tanggalPendek.format(value.toLocal());
}
