import 'package:flutter/material.dart';
import 'core/mock_db.dart';
import 'core/supabase_service.dart';
import 'core/theme.dart';
import 'core/wokwi_mqtt_service.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  await MockDB.loadAllFromSupabase();
  WokwiMqttService.loadLatestTelemetryFromSupabase();
  runApp(const SynercartApp());
}

class SynercartApp extends StatelessWidget {
  const SynercartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Synercart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const LoginScreen(),
    );
  }
}
