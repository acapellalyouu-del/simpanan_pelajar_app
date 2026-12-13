import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/brand.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/retry_view.dart';
import 'transaction_detail_screen.dart';

enum _HistoryFilter { all, deposit, withdrawal }

/// 3. Riwayat Tabungan — SimPel
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ScrollController _scroll = ScrollController();
  final List<TransactionItem> _items = [];
  _HistoryFilter _filter = _HistoryFilter.all;
  int _page = 0;
  int _lastPage = 1;
  bool _loadingFirst = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadFirst();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 240) {
      _loadMore();
    }
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loadingFirst = true;
      _error = null;
    });
    try {
      final result = await ApiClient.instance.transactions(1);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loadingFirst = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loadingFirst = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loadingFirst || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    try {
      final result = await ApiClient.instance.transactions(_page + 1);
      if (!mounted) return;
      setState(() {
        _items.addAll(result.items);
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loadingMore = false;
      });
    } on ApiException {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  List<TransactionItem> get _filteredItems {
    switch (_filter) {
      case _HistoryFilter.all:
        return _items;
      case _HistoryFilter.deposit:
        return _items.where((e) => e.isDeposit).toList();
      case _HistoryFilter.withdrawal:
        return _items.where((e) => !e.isDeposit).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Tabungan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: SimPelColors.gray800),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: _filter == _HistoryFilter.all,
                    onTap: () => setState(() => _filter = _HistoryFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Setoran',
                    selected: _filter == _HistoryFilter.deposit,
                    onTap: () => setState(() => _filter = _HistoryFilter.deposit),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Penarikan',
                    selected: _filter == _HistoryFilter.withdrawal,
                    onTap: () => setState(() => _filter = _HistoryFilter.withdrawal),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_loadingFirst) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return RetryView(message: _error!, onRetry: _loadFirst);
    }
    final list = _filteredItems;
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SimPelCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/stitch/3-node_18094229726047441733_img1.jpeg',
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada setoran tabungan.',
                  style: TextStyle(fontSize: 14, color: SimPelColors.slate600),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadFirst,
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: list.length + (_loadingMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= list.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = list[index];
          return _TransactionRowCard(
            item: item,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TransactionDetailScreen(item: item)),
            ),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? SimPelColors.emeraldDark : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? SimPelColors.emeraldDark : SimPelColors.slate200),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : SimPelColors.slate600,
          ),
        ),
      ),
    );
  }
}

class _TransactionRowCard extends StatelessWidget {
  const _TransactionRowCard({required this.item, required this.onTap});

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
      borderRadius: BorderRadius.circular(12),
      child: SimPelCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TypeBadge(deposit: item.isDeposit),
                const Spacer(),
                Text(
                  '$sign${formatRupiah(item.amount)}',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: amountColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: SimPelColors.slate900),
            ),
            const SizedBox(height: 2),
            Text(
              '${item.referenceNumber} • ${item.transactedAt != null ? formatTanggal(item.transactedAt!) : '-'}',
              style: const TextStyle(fontSize: 11, color: SimPelColors.slate500),
            ),
            if (item.recordedBy != null && item.recordedBy!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Dicatat oleh ${item.recordedBy}',
                style: const TextStyle(fontSize: 11, color: SimPelColors.slate400),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
