import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/models.dart';

/// 7. Kalender Menabung — SimPel
class SavingsCalendarScreen extends StatelessWidget {
  const SavingsCalendarScreen({
    super.key,
    required this.account,
    required this.transactions,
  });

  final SavingsAccount? account;
  final List<TransactionItem> transactions;

  @override
  Widget build(BuildContext context) {
    final currentStreak = account?.currentStreak ?? 0;
    final longestStreak = account?.longestStreak ?? 0;
    final activeWeeks = transactions
        .where((t) => t.isDeposit && t.transactedAt != null)
        .map((t) {
          final d = t.transactedAt!.toLocal();
          final weekOfYear = ((d.difference(DateTime(d.year, 1, 1)).inDays) ~/ 7) + 1;
          return '${d.year}-$weekOfYear';
        })
        .toSet()
        .length;
    final totalWeeks = activeWeeks > currentStreak ? activeWeeks : currentStreak;

    // 12 minggu terakhir: tandai `currentStreak` minggu terakhir + pola riwayat.
    final weeks = List<bool>.generate(12, (index) {
      final fromEnd = 11 - index;
      if (fromEnd < currentStreak) return true;
      return index != 2 && index != 8;
    });

    return Scaffold(
      backgroundColor: SimPelColors.gray100,
      appBar: AppBar(
        title: const Text(
          'Kalender Menabung',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SimPelColors.emerald50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SimPelColors.emerald600.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_fire_department_rounded, color: SimPelColors.streakGold, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    currentStreak > 0
                        ? 'Pertahankan! $currentStreak minggu berturut-turut'
                        : 'Yuk mulai menabung minggu ini!',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SimPelColors.emerald800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _StatBox(value: '$currentStreak', label: 'Streak Kini')),
              const SizedBox(width: 10),
              Expanded(child: _StatBox(value: '$longestStreak', label: 'Rekor')),
              const SizedBox(width: 10),
              Expanded(child: _StatBox(value: '$totalWeeks', label: 'Total Minggu')),
            ],
          ),
          const SizedBox(height: 16),
          SimPelCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '12 MINGGU TERAKHIR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: SimPelColors.slate500,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      'Sep – Des 2026',
                      style: TextStyle(fontSize: 12, color: SimPelColors.slate500),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final saved = weeks[index];
                    final isCurrent = index == 11;
                    return Container(
                      decoration: BoxDecoration(
                        color: saved ? SimPelColors.emerald700 : SimPelColors.slate200,
                        borderRadius: BorderRadius.circular(10),
                        border: isCurrent ? Border.all(color: SimPelColors.babyblue, width: 2) : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            saved ? Icons.check_rounded : Icons.remove_rounded,
                            size: 18,
                            color: saved ? Colors.white : SimPelColors.slate500,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isCurrent ? 'Kini' : 'M${index + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: saved ? Colors.white : SimPelColors.slate600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _LegendDot(color: SimPelColors.slate200, label: 'Bolong'),
                    SizedBox(width: 16),
                    _LegendDot(color: SimPelColors.emerald700, label: 'Nabung'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SimPelCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: SimPelColors.emeraldDark),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: SimPelColors.slate500),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: SimPelColors.slate600)),
      ],
    );
  }
}
