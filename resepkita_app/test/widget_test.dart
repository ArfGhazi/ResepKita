import 'package:flutter_test/flutter_test.dart';
import 'package:resepkita_app/main.dart';

void main() {
  testWidgets('ResepKita menampilkan halaman login', (tester) async {
    await tester.pumpWidget(const ResepKitaApp());

    expect(find.text('ResepKita'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar sekarang'), findsOneWidget);
  });
}
