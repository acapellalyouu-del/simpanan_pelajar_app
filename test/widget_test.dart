import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:simpanan_pelajar_app/features/auth/login_screen.dart';

void main() {
  testWidgets('halaman login tampil', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Simpanan Pelajar Digital • SimPel'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
  });
}
