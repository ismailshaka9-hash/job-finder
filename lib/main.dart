import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/theme.dart';
import 'providers/app_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/admin_shell.dart';
import 'screens/user_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Supabase.initialize(
    url: 'https://hpgniidugwjpsgwizmtn.supabase.co',
    publishableKey: 'sb_publishable_Lt9oavgofDGx84IZoZbZ9A_F0HZHWX8',
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const ShaqoHelApp(),
    ),
  );
}

class ShaqoHelApp extends StatelessWidget {
  const ShaqoHelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShaqoHel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/auth': (_) => const AuthScreen(),
        '/jobs': (_) => const UserShell(),
        '/admin': (_) => const AdminShell(),
      },
    );
  }
}
