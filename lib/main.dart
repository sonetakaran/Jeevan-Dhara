import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:jeevan_dhara_2/screens/view_alerts_screen.dart';
import 'package:jeevan_dhara_2/screens/view_reports_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safe, modern initialization using Supabase
  await Supabase.initialize(
    url: 'https://wvkophgkcuafjhjaubty.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Ind2a29waGdrY3VhZmpoamF1YnR5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU5Mjg5OTEsImV4cCI6MjA5MTUwNDk5MX0.djqX7v5rMuIz0PP5Blh2Cx-V8GqVY-1JeVhXa0Dk0_0',
  );

  runApp(const JeevanDharaApp());
}

class JeevanDharaApp extends StatelessWidget {
  const JeevanDharaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jeevan Dhara 2.0',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),
      home: const AuthWrapper(),
      routes: {
        '/home': (context) => const Dashboard(userRegion: "Guwahati"),
        '/reports': (context) => const ViewReportsScreen(),
        '/alerts': (context) => const ViewAlertsScreen(),
      },
    );
  }
}