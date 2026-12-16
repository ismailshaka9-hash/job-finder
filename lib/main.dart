import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme.dart';
import 'providers/app_provider.dart';
import 'screens/auth_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const SplashScreen(),
    );
  }
}
