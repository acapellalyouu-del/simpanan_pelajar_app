import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/brand.dart';
import 'card/savings_card_screen.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Future<void> _openCard() async {
    try {
      final profile = await ApiClient.instance.me();
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SavingsCardScreen(profile: profile)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat kartu tabungan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _index == 0
          ? null
          : AppBar(
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BrandMark(size: 28),
                  SizedBox(width: 8),
                  Text(
                    'SimPel',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SimPelColors.emeraldDark),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton.icon(
                    onPressed: _openCard,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 16, color: SimPelColors.emeraldDark),
                    label: const Text(
                      'Kartu',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: SimPelColors.emeraldDark),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: SimPelColors.babyblueSoft,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                  ),
                ),
              ],
            ),
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onSeeAll: () => setState(() => _index = 1),
            onOpenProfile: () => setState(() => _index = 2),
          ),
          const HistoryScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        backgroundColor: Colors.white,
        indicatorColor: SimPelColors.babyblueSoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: SimPelColors.emeraldDark),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: SimPelColors.emeraldDark),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: SimPelColors.emeraldDark),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
