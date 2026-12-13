import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/format.dart';
import '../../core/models.dart';

/// 3b. Arsip — SimPel
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({
    super.key,
    required this.firstName,
    required this.transactions,
  });

  final String firstName;
  final List<TransactionItem> transactions;

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByMonth(transactions);

    return Scaffold(
      backgroundColor: SimPelColors.gray100,
      appBar: AppBar(
        title: const Text(
          'Arsip Tabungan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SimPelCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: SimPelColors.slate200),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/stitch/4-node_15453937139740188839_img1.jpeg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo ${firstName.isEmpty ? "Pelajar" : firstName},',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
                      ),
                      const Text(
                        'Cek rekap tabungan per bulan!',
                        style: TextStyle(fontSize: 12, color: SimPelColors.slate500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Arsip Per Bulan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
              ),
              Text(
                '${DateTime.now().year}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: SimPelColors.slate500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (grouped.isEmpty)
            const SimPelCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('Belum ada arsip transaksi.', style: TextStyle(color: SimPelColors.slate500)),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: grouped.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final bucket = grouped[index];
                final palette = _monthPalettes[index % _monthPalettes.length];
                return SimPelCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 68,
                        decoration: BoxDecoration(
                          color: palette.bg,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                        ),
                        child: index == 0
                            ? Center(
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/stitch/4-node_15453937139740188839_img2.jpeg',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              )
                            : Icon(palette.icon, size: 32, color: palette.fg),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bucket.monthLabel,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: SimPelColors.gray800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${bucket.count} transaksi',
                                    style: const TextStyle(fontSize: 11, color: SimPelColors.slate500),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '+${formatRupiah(bucket.totalDeposit)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: SimPelColors.emerald700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: bucket.totalDeposit > 0 ? 0.75 : 0.1,
                                      minHeight: 4,
                                      backgroundColor: SimPelColors.slate100,
                                      valueColor: AlwaysStoppedAnimation(palette.fg),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
    );
  }

  List<_MonthBucket> _groupByMonth(List<TransactionItem> items) {
    final map = <String, _MonthBucket>{};
    for (final item in items) {
      final dt = (item.transactedAt ?? DateTime.now()).toLocal();
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      final label = DateFormat('MMMM', 'id_ID').format(dt);
      final current = map[key];
      final addedDeposit = item.isDeposit ? item.amount : 0.0;
      if (current == null) {
        map[key] = _MonthBucket(key: key, monthLabel: label, count: 1, totalDeposit: addedDeposit);
      } else {
        map[key] = _MonthBucket(
          key: key,
          monthLabel: label,
          count: current.count + 1,
          totalDeposit: current.totalDeposit + addedDeposit,
        );
      }
    }
    final list = map.values.toList()..sort((a, b) => b.key.compareTo(a.key));
    return list;
  }
}

class _MonthBucket {
  const _MonthBucket({
    required this.key,
    required this.monthLabel,
    required this.count,
    required this.totalDeposit,
  });

  final String key;
  final String monthLabel;
  final int count;
  final double totalDeposit;
}

class _MonthPalette {
  const _MonthPalette({required this.bg, required this.fg, required this.icon});

  final Color bg;
  final Color fg;
  final IconData icon;
}

const _monthPalettes = [
  _MonthPalette(bg: SimPelColors.natalSoft, fg: SimPelColors.natal, icon: Icons.celebration_rounded),
  _MonthPalette(bg: SimPelColors.emerald50, fg: SimPelColors.emerald700, icon: Icons.trending_up_rounded),
  _MonthPalette(bg: SimPelColors.babyblueSoft, fg: SimPelColors.emeraldDark, icon: Icons.savings_rounded),
  _MonthPalette(bg: Color(0xFFFEF3C7), fg: SimPelColors.streakGold, icon: Icons.star_rounded),
];
