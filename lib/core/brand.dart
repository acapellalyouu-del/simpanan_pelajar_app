import 'package:material_ui/material_ui.dart';

/// Palet & komponen brand SimPel, mengikuti desain mobile SimPel dari Stitch.
abstract final class SimPelColors {
  static const Color babyblue = Color(0xFFA9C8DF);
  static const Color onBabyblue = Color(0xFF0B1C30);
  static const Color babyblueSoft = Color(0xFFE4F3FF);
  static const Color emeraldDark = Color(0xFF264965);
  static const Color onEmeraldDark = Color(0xFFFFFFFF);
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald800 = Color(0xFF065F46);
  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose700 = Color(0xFFBE123C);
  static const Color natal = Color(0xFFFF6B6B);
  static const Color onNatal = Color(0xFF410006);
  static const Color natalSoft = Color(0xFFFFEDEB);
  static const Color authBtn = Color(0xFF1F2937);
  static const Color focusIndigo = Color(0xFF4F46E5);
  static const Color inputBorder = Color(0xFFD1D5DB);
  static const Color streakGold = Color(0xFFD97706);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray800 = Color(0xFF1F2937);
}

/// Kotak "SS" emerald, sama dengan logo di navbar web.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: SimPelColors.emerald600,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        'SS',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.45),
      ),
    );
  }
}

/// Pil jenis transaksi: Setoran (emerald) / Penarikan (rose), sama dengan web.
class TypeBadge extends StatelessWidget {
  const TypeBadge({super.key, required this.deposit});

  final bool deposit;

  @override
  Widget build(BuildContext context) {
    final color = deposit ? SimPelColors.emerald700 : SimPelColors.rose700;
    final background = deposit ? SimPelColors.emerald50 : SimPelColors.rose50;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(
        deposit ? 'Setoran' : 'Penarikan',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

/// Kartu putih khas web: rounded-xl, border slate-200, shadow tipis.
class SimPelCard extends StatelessWidget {
  const SimPelCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SimPelColors.slate200),
        boxShadow: const [BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 1))],
      ),
      child: child,
    );
  }
}

/// Label judul kartu: xs, semibold, uppercase, slate-500 (gaya header kartu web).
class CardLabel extends StatelessWidget {
  const CardLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: SimPelColors.slate500, letterSpacing: 0.5),
    );
  }
}
