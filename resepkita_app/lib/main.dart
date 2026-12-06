import 'package:material_ui/material_ui.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:resepkita_app/firebase_options.dart';
import 'package:resepkita_app/app/core/theme/app_theme.dart';
import 'package:resepkita_app/app/modules/auth/views/auth_gate.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ResepKitaApp());
}

class ResepKitaApp extends StatelessWidget {
  const ResepKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ResepKita',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
      onGenerateRoute: AppPages.onGenerateRoute,
    );
  }
}
