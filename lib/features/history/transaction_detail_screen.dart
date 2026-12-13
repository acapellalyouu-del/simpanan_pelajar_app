import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/format.dart';
import '../../core/models.dart';

/// 4. Detail Setoran — SimPel
class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.item});

  final TransactionItem item;

  @override
  Widget build(BuildContext context) {
    final isDeposit = item.isDeposit;
    final sign = isDeposit ? '+' : '-';
    final amountColor = isDeposit ? SimPelColors.emerald700 : SimPelColors.rose700;
    final balanceBefore = isDeposit ? item.balanceAfter - item.amount : item.balanceAfter + item.amount;

    return Scaffold(
      backgroundColor: SimPelColors.gray100,
      appBar: AppBar(
        title: Text(
          isDeposit ? 'Detail Setoran' : 'Detail Penarikan',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SimPelCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    _Dot(color: SimPelColors.natal),
                    SizedBox(width: 6),
                    _Dot(color: SimPelColors.streakGold),
                    SizedBox(width: 6),
                    _Dot(color: SimPelColors.emerald600),
                    SizedBox(width: 6),
                    _Dot(color: SimPelColors.babyblue),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BrandMark(size: 24),
                    SizedBox(width: 8),
                    Text(
                      'SimPel',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: SimPelColors.emeraldDark),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isDeposit ? 'BUKTI SETORAN TABUNGAN' : 'BUKTI PENARIKAN TABUNGAN',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SimPelColors.slate500,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 16),
                TypeBadge(deposit: isDeposit),
                const SizedBox(height: 10),
                Text(
                  '$sign${formatRupiah(item.amount)}',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: amountColor),
                ),
                const SizedBox(height: 4),
                Text(
                  (item.notes != null && item.notes!.isNotEmpty)
                      ? item.notes!
                      : (isDeposit ? 'Tabungan Pelajar' : 'Penarikan Tunai'),
                  style: const TextStyle(fontSize: 13, color: SimPelColors.slate500),
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, color: SimPelColors.slate200),
                const SizedBox(height: 12),
                _ReceiptRow(label: 'Jenis', value: isDeposit ? 'Setoran Tunai' : 'Penarikan Tunai'),
                _ReceiptRow(label: 'Saldo Sebelum', value: formatRupiah(balanceBefore < 0 ? 0 : balanceBefore)),
                _ReceiptRow(label: 'Saldo Sesudah', value: formatRupiah(item.balanceAfter), bold: true),
                const Divider(height: 20, color: SimPelColors.slate100),
                _ReceiptRow(
                  label: 'Waktu',
                  value: item.transactedAt != null ? formatTanggal(item.transactedAt!) : '-',
                ),
                _ReceiptRow(label: 'No. Referensi', value: item.referenceNumber),
                if (item.recordedBy != null && item.recordedBy!.isNotEmpty)
                  _ReceiptRow(label: 'Dicatat oleh', value: item.recordedBy!),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () {
                final formattedTime = item.transactedAt != null ? formatTanggal(item.transactedAt!) : '-';
                final summary =
                    'Bukti ${isDeposit ? "Setoran" : "Penarikan"} SimPel\nNominal: $sign${formatRupiah(item.amount)}\nNo. Ref: ${item.referenceNumber}\nWaktu: $formattedTime';
                Clipboard.setData(ClipboardData(text: summary));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bukti transaksi disalin ke clipboard.')),
                );
              },
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text('Bagikan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SimPelColors.babyblueSoft,
                foregroundColor: SimPelColors.emeraldDark,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: SimPelColors.slate500)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: SimPelColors.slate800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
