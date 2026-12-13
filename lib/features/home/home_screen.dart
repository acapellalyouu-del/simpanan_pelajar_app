import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/retry_view.dart';
import '../auth/login_screen.dart';
import '../calendar/savings_calendar_screen.dart';
import '../card/savings_card_screen.dart';
import '../history/archive_screen.dart';
import '../history/transaction_detail_screen.dart';

typedef _HomeData = ({StudentProfile profile, List<TransactionItem> recent, ThemeInfo theme});

/// 2b. Beranda (Dashboard Kartu) — SimPel
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onSeeAll,
    required this.onOpenProfile,
  });

  final VoidCallback onSeeAll;
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _data;
  bool _hideBalance = false;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_HomeData> _load() async {
    try {
      final profile = await ApiClient.instance.me();
      final page = await ApiClient.instance.transactions(1);
      ThemeInfo theme;
      try {
        theme = await ApiClient.instance.theme();
      } on ApiException {
        theme = const ThemeInfo(code: 'default', name: 'Default');
      }
      AppTheme.active.value = theme;
      return (profile: profile, recent: page.items, theme: theme);
    } on UnauthorizedException {
      await ApiClient.instance.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
      rethrow;
    }
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _data = next);
    try {
      await next;
    } catch (_) {
      // Error sudah tampil lewat FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return RetryView(message: '${snapshot.error}', onRetry: _refresh);
        }

        final profile = snapshot.data!.profile;
        final account = profile.account;
        final allTx = snapshot.data!.recent;
        final recent = allTx.take(3).toList();
        final theme = snapshot.data!.theme;
        final isEventTheme = !theme.isDefault;
        final eventImage = AppTheme.resolveImage(theme.imageUrl);

        final now = DateTime.now();
        final monthName = DateFormat('MMMM', 'id_ID').format(now);
        final monthDeposits = allTx.where((t) {
          if (!t.isDeposit || t.transactedAt == null) return false;
          final d = t.transactedAt!.toLocal();
          return d.year == now.year && d.month == now.month;
        }).toList();
        final monthTotal = monthDeposits.fold<double>(0, (sum, t) => sum + t.amount);
        const monthlyTarget = 200000.0;
        final targetRatio = (monthTotal / monthlyTarget).clamp(0.0, 1.0);
        final targetPct = (targetRatio * 100).round();
        final accNum = account?.accountNumber ?? '';
        final last4 = accNum.length >= 4 ? accNum.substring(accNum.length - 4) : accNum;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 16,
              right: 16,
              bottom: 24,
            ),
            children: [
              // Top Greeting Header (light surface, matches Stitch 2b)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Halo,',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: SimPelColors.slate600),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                profile.fullName.isEmpty ? 'Pelajar' : profile.fullName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: SimPelColors.gray800,
                                  letterSpacing: -0.25,
                                ),
                              ),
                            ),
                            if (isEventTheme) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.nightlight_round, size: 18, color: AppTheme.accent),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SavingsCalendarScreen(account: account, transactions: allTx),
                      ),
                    ),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: SimPelColors.slate200),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.notifications_outlined, size: 20, color: SimPelColors.emeraldDark),
                          if (!theme.isDefault || (account?.currentStreak ?? 0) > 0)
                            Positioned(
                              top: 9,
                              right: 9,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: SimPelColors.natal, shape: BoxShape.circle),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: widget.onOpenProfile,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: SimPelColors.slate200),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/stitch/2-node_15696591161949123771_img1.jpeg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Rekening Saya + Lihat QR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Rekening Saya',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SavingsCardScreen(profile: profile)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: SimPelColors.babyblueSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.qr_code_2_rounded, size: 14, color: SimPelColors.onBabyblue),
                          SizedBox(width: 4),
                          Text(
                            'Lihat QR',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: SimPelColors.onBabyblue),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Primary Emerald Savings Card
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => SavingsCardScreen(profile: profile)),
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.primary, AppTheme.primaryDark, SimPelColors.authBtn],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Color(0x180B1C30), blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SimPel •••• ${last4.isEmpty ? "0000" : last4}',
                            style: const TextStyle(fontSize: 13, color: SimPelColors.babyblue),
                          ),
                          if (isEventTheme && eventImage.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                eventImage,
                                width: 76,
                                height: 46,
                                fit: BoxFit.cover,
                                errorBuilder: (context, _, _) => const Icon(
                                  Icons.contactless_outlined,
                                  size: 22,
                                  color: SimPelColors.babyblue,
                                ),
                              ),
                            )
                          else
                            const Icon(Icons.contactless_outlined, size: 22, color: SimPelColors.babyblue),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'SALDO TABUNGAN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: SimPelColors.babyblue,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _hideBalance ? 'Rp ••••••' : formatRupiah(account?.balance ?? 0),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _hideBalance = !_hideBalance),
                            icon: Icon(
                              _hideBalance ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: SimPelColors.babyblue,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Target Bulan Ini
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Target Bulan Ini',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
                  ),
                  Text(
                    '$targetPct%',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: targetRatio,
                  minHeight: 11,
                  backgroundColor: SimPelColors.babyblueSoft,
                  valueColor: AlwaysStoppedAnimation(AppTheme.primary),
                ),
              ),
              const SizedBox(height: 20),

              // Pintasan Siswa (4 circular tiles matching Stitch 2b)
              const Text(
                'Pintasan Siswa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ShortcutTile(
                      icon: Icons.qr_code_2_rounded,
                      label: 'Kartu QR',
                      bg: SimPelColors.babyblueSoft,
                      fg: SimPelColors.emeraldDark,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => SavingsCardScreen(profile: profile)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ShortcutTile(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Streak',
                      bg: SimPelColors.emerald50,
                      fg: SimPelColors.emerald700,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SavingsCalendarScreen(account: account, transactions: allTx),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ShortcutTile(
                      icon: Icons.calendar_view_month_rounded,
                      label: 'Arsip',
                      bg: Colors.white,
                      fg: SimPelColors.emeraldDark,
                      bordered: true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ArchiveScreen(
                            firstName: profile.firstName,
                            transactions: allTx,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ShortcutTile(
                      icon: Icons.receipt_rounded,
                      label: 'Struk',
                      bg: SimPelColors.natalSoft,
                      fg: SimPelColors.onNatal,
                      onTap: () {
                        if (allTx.isNotEmpty) {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => TransactionDetailScreen(item: allTx.first)),
                          );
                        } else {
                          widget.onSeeAll();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Ringkasan Bulan Ini (Donut Ring Card)
              SimPelCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan $monthName',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        SizedBox(
                          width: 112,
                          height: 112,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 112,
                                height: 112,
                                child: CircularProgressIndicator(
                                  value: targetRatio == 0 ? 0.15 : targetRatio,
                                  strokeWidth: 11,
                                  backgroundColor: SimPelColors.babyblueSoft,
                                  valueColor: AlwaysStoppedAnimation(AppTheme.primary),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _compactRupiah(monthTotal),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                  const Text(
                                    'Total Ditabung',
                                    style: TextStyle(fontSize: 11, color: SimPelColors.slate600),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              _SummaryStatRow(
                                label: 'Setoran Masuk',
                                value: '$targetPct%',
                                valueColor: AppTheme.primary,
                                dotColor: AppTheme.primary,
                              ),
                              const SizedBox(height: 8),
                              _SummaryStatRow(
                                label: 'Frekuensi setor',
                                value: '${monthDeposits.length} kali',
                                valueColor: AppTheme.primary,
                              ),
                              const Divider(height: 18, color: SimPelColors.slate200),
                              _SummaryStatRow(
                                label: 'Streak aktif',
                                value: '${account?.currentStreak ?? 0} minggu',
                                valueColor: SimPelColors.emerald700,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Streak + Maskot Si SimPel
              SimPelCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: SimPelColors.slate200),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Image.asset(
                          'assets/stitch/2-node_15696591161949123771_img2.jpeg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'STREAK MENABUNG',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: SimPelColors.slate600,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${account?.currentStreak ?? 0} minggu',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: SimPelColors.emeraldDark,
                            ),
                          ),
                          Text(
                            'Rekor ${account?.longestStreak ?? 0} minggu',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: SimPelColors.emerald800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SavingsCalendarScreen(account: account, transactions: allTx),
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: SimPelColors.babyblue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.calendar_month_outlined, size: 15, color: SimPelColors.onBabyblue),
                                  SizedBox(width: 5),
                                  Text(
                                    'Lihat kalender',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: SimPelColors.onBabyblue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Setoran Terbaru Card
              SimPelCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Setoran Terbaru',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SimPelColors.gray800),
                        ),
                        GestureDetector(
                          onTap: widget.onSeeAll,
                          child: const Text(
                            'Lihat Semua',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SimPelColors.emerald700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (recent.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Belum ada transaksi.', style: TextStyle(color: SimPelColors.slate500)),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < recent.length; i++) ...[
                            if (i > 0) const Divider(height: 16, color: SimPelColors.slate200),
                            _RecentTile(
                              item: recent[i],
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => TransactionDetailScreen(item: recent[i])),
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _compactRupiah(double value) {
    if (value >= 1000000) {
      return 'Rp ${(value / 1000000).toStringAsFixed(1)}jt';
    }
    if (value >= 1000) {
      return 'Rp ${(value / 1000).round()}rb';
    }
    return formatRupiah(value);
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.bordered = false,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: bordered ? Border.all(color: SimPelColors.slate200) : null,
            ),
            child: Icon(icon, color: fg, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: SimPelColors.slate600),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatRow extends StatelessWidget {
  const _SummaryStatRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.dotColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (dotColor != null) ...[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
            ],
            Text(label, style: const TextStyle(fontSize: 12, color: SimPelColors.slate600)),
          ],
        ),
        Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: valueColor)),
      ],
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.item, required this.onTap});

  final TransactionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sign = item.isDeposit ? '+' : '-';
    final amountColor = item.isDeposit ? SimPelColors.emerald700 : SimPelColors.rose700;
    final title = (item.notes != null && item.notes!.isNotEmpty)
        ? item.notes!
        : (item.isDeposit ? 'Tabungan Mingguan' : 'Penarikan Tunai');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      TypeBadge(deposit: item.isDeposit),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: SimPelColors.gray800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.referenceNumber}${item.recordedBy != null ? ' • ${item.recordedBy}' : ''}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: SimPelColors.slate600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign${formatRupiah(item.amount)}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: amountColor),
                ),
                if (item.transactedAt != null)
                  Text(
                    formatRelatif(item.transactedAt!),
                    style: const TextStyle(fontSize: 11, color: SimPelColors.slate600),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
