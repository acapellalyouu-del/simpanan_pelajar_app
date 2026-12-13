import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/brand.dart';
import '../../core/models.dart';
import '../../core/retry_view.dart';
import '../auth/login_screen.dart';
import '../card/savings_card_screen.dart';
import 'theme_screen.dart';

/// 5. Profil — SimPel
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<StudentProfile> _profile;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _profile = ApiClient.instance.me();
  }

  Future<void> _reload() async {
    setState(() => _profile = ApiClient.instance.me());
    try {
      await _profile;
    } catch (_) {
      // Error sudah tampil lewat FutureBuilder.
    }
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await ApiClient.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openEdit(StudentProfile profile) async {
    final updated = await showModalBottomSheet<StudentProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditProfileSheet(profile: profile),
    );
    if (updated != null && mounted) {
      setState(() => _profile = ApiClient.instance.me());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<StudentProfile>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return RetryView(message: '${snapshot.error}', onRetry: _reload);
        }
        final profile = snapshot.data!;
        final account = profile.account;
        final initials = _initials(profile.fullName);

        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              SimPelCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: SimPelColors.emeraldDark,
                      child: Text(
                        initials,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  profile.fullName.isEmpty ? 'Pelajar' : profile.fullName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: SimPelColors.slate900,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _openEdit(profile),
                                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.edit_rounded, size: 18, color: SimPelColors.slate500),
                                tooltip: 'Edit profil',
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: SimPelColors.babyblueSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Siswa',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: SimPelColors.emeraldDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SimPelCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardLabel(text: 'DATA PELAJAR'),
                    const SizedBox(height: 10),
                    _InfoRow(label: 'NIS', value: profile.nis),
                    const Divider(height: 1, color: SimPelColors.slate100),
                    _InfoRow(label: 'Kelas', value: profile.className ?? '-'),
                    const Divider(height: 1, color: SimPelColors.slate100),
                    _InfoRow(label: 'Tahun Ajaran', value: profile.academicYear ?? '-'),
                    const Divider(height: 1, color: SimPelColors.slate100),
                    _InfoRow(label: 'No. Rekening', value: account?.accountNumber ?? '-'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SimPelCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.local_fire_department_rounded, color: SimPelColors.streakGold, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'STREAK SAAT INI',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: SimPelColors.slate500,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            '${account?.currentStreak ?? 0} minggu',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: SimPelColors.gray800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: SimPelColors.natalSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Rekor ${account?.longestStreak ?? 0} mgg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: SimPelColors.rose700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SimPelCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuTile(
                      icon: Icons.credit_card_rounded,
                      title: 'Kartu Tabungan Saya',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => SavingsCardScreen(profile: profile)),
                      ),
                    ),
                    const Divider(height: 1, color: SimPelColors.slate100),
                    _MenuTile(
                      icon: Icons.palette_rounded,
                      title: 'Theme',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ThemeScreen()),
                      ),
                    ),
                    const Divider(height: 1, color: SimPelColors.slate100),
                    _MenuTile(
                      icon: Icons.info_outline_rounded,
                      title: 'Tentang SimPel',
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('SimPel — Simpanan Pelajar Digital v1.0')),
                      ),
                    ),
                    const Divider(height: 1, color: SimPelColors.slate100),
                    _MenuTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Bantuan',
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Hubungi petugas bank sekolah untuk bantuan akun.')),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _loggingOut ? null : _logout,
                  icon: _loggingOut
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Keluar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SimPelColors.emeraldDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: SimPelColors.slate500)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: SimPelColors.slate800),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 20, color: SimPelColors.emeraldDark),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: SimPelColors.gray800),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: SimPelColors.slate400),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final StudentProfile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _parentName;
  late final TextEditingController _parentPhone;
  late final TextEditingController _address;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _name = TextEditingController(text: p.fullName);
    _phone = TextEditingController(text: p.phone ?? '');
    _parentName = TextEditingController(text: p.parentName ?? '');
    _parentPhone = TextEditingController(text: p.parentPhone ?? '');
    _address = TextEditingController(text: p.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _parentName.dispose();
    _parentPhone.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _clean(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _save() async {
    if (_clean(_name.text) == null) {
      setState(() => _error = 'Nama tidak boleh kosong.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final updated = await ApiClient.instance.updateProfile({
        'full_name': _clean(_name.text),
        'phone': _clean(_phone.text),
        'parent_name': _clean(_parentName.text),
        'parent_phone': _clean(_parentPhone.text),
        'address': _clean(_address.text),
      });
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Edit Profil',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: SimPelColors.slate900),
              ),
            ),
            const SizedBox(height: 16),
            _SheetField(
              controller: _name,
              label: 'Nama Lengkap',
              hint: 'Nama siswa',
              required: true,
            ),
            _SheetField(controller: _phone, label: 'No. HP', hint: 'Nomor HP siswa'),
            _SheetField(controller: _parentName, label: 'Nama Orang Tua', hint: 'Nama wali'),
            _SheetField(controller: _parentPhone, label: 'No. HP Orang Tua', hint: 'Nomor HP wali'),
            _SheetField(controller: _address, label: 'Alamat', hint: 'Alamat rumah'),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SimPelColors.rose700),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SimPelColors.emeraldDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
    this.required = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          hintStyle: const TextStyle(color: SimPelColors.slate400, fontSize: 13),
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SimPelColors.slate600),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          filled: true,
          fillColor: SimPelColors.gray100,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SimPelColors.slate200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SimPelColors.emeraldDark, width: 1.5),
          ),
        ),
        style: const TextStyle(fontSize: 14, color: SimPelColors.slate900),
      ),
    );
  }
}
