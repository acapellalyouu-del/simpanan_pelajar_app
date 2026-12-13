import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/models.dart';

/// 6. Kartu Tabungan Saya — SimPel
class SavingsCardScreen extends StatelessWidget {
  const SavingsCardScreen({super.key, required this.profile});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final accountNumber = profile.account?.accountNumber ?? '-';
    final formattedAccount = _formatAccountNumber(accountNumber);
    final meta = [
      'NIS ${profile.nis}',
      if (profile.className != null && profile.className!.isNotEmpty) 'Kelas ${profile.className}',
    ].join(' • ');

    return Scaffold(
      backgroundColor: SimPelColors.gray100,
      appBar: AppBar(
        title: const Text(
          'Kartu Tabungan Saya',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1F3B57), SimPelColors.emeraldDark],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x240B1C30), blurRadius: 16, offset: Offset(0, 8)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Text(
                        'SS',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KARTU TABUNGAN PELAJAR',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: SimPelColors.babyblue,
                              letterSpacing: 0.8,
                            ),
                          ),
                          Text(
                            'SimPel Digital',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: SimPelColors.natal,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '• AKTIF',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'NOMOR REKENING',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: SimPelColors.babyblue,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formattedAccount,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 72,
                      height: 72,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.asset(
                        'assets/stitch/7-node_16189357025363772509_img1.jpeg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SimPelCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  children: [
                    Icon(Icons.qr_code_scanner_rounded, size: 20, color: SimPelColors.emeraldDark),
                    SizedBox(width: 8),
                    Text(
                      'Cara Pakai di Bank Sekolah',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Tunjukkan QR Code di atas kepada petugas bank sekolah saat melakukan setoran atau penarikan agar nomor rekeningmu langsung teridentifikasi.',
                  style: TextStyle(fontSize: 13, height: 1.45, color: SimPelColors.slate600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatAccountNumber(String raw) {
    final cleaned = raw.replaceAll(' ', '');
    if (cleaned.length <= 4) return raw;
    final buffer = StringBuffer();
    for (var i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }
}
