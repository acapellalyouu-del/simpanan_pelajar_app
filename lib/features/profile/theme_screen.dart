import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';
import '../../core/config.dart';
import '../../core/models.dart';
import '../../core/retry_view.dart';

/// Tema aktif SimPel (GET /theme).
class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  late Future<ThemeInfo> _theme;

  @override
  void initState() {
    super.initState();
    _theme = _fetch();
  }

  Future<ThemeInfo> _fetch() async {
    final theme = await ApiClient.instance.theme();
    AppTheme.active.value = theme;
    return theme;
  }

  Future<void> _reload() async {
    setState(() => _theme = _fetch());
    try {
      await _theme;
    } catch (_) {
      // Error sudah tampil lewat FutureBuilder.
    }
  }

  String _resolveImage(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    final base = Config.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');
    return '$base$url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Theme',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: SimPelColors.slate900),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<ThemeInfo>(
        future: _theme,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return RetryView(message: '${snapshot.error}', onRetry: _reload);
          }
          final theme = snapshot.data!;
          final imageUrl = _resolveImage(theme.imageUrl);

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (imageUrl.isNotEmpty) ...[
                  SimPelCard(
                    padding: const EdgeInsets.all(10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrl,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(
                          height: 160,
                          color: SimPelColors.slate100,
                          alignment: Alignment.center,
                          child: const Icon(Icons.image_not_supported_outlined, color: SimPelColors.slate400, size: 32),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                SimPelCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CardLabel(text: 'TEMA AKTIF'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: theme.isDefault ? SimPelColors.babyblueSoft : SimPelColors.natalSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              theme.isDefault ? Icons.style_rounded : Icons.celebration_rounded,
                              size: 22,
                              color: theme.isDefault ? SimPelColors.emeraldDark : SimPelColors.rose700,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  theme.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: SimPelColors.slate900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  theme.isDefault ? 'Tema bawaan SimPel' : 'Tema event "${theme.code}"',
                                  style: const TextStyle(fontSize: 12, color: SimPelColors.slate500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (theme.description != null && theme.description!.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          theme.description!,
                          style: const TextStyle(fontSize: 13, height: 1.5, color: SimPelColors.slate700),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
