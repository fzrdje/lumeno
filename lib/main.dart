import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lumeno/firebase_options.dart';
import 'package:lumeno/screens/auth/auth_gate.dart';
import 'package:lumeno/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const LumenoApp());
}

class LumenoApp extends StatelessWidget {
  const LumenoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Lumeno',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const AuthGate(),
      ),
    );
  }
}