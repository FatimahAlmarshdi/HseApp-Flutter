import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/create_report_screen.dart';
import 'screens/my_reports_screen.dart';
import 'screens/inspector_view_report_screen.dart';
import 'screens/inspector_incoming_reports_screen.dart';
import 'screens/supervisor_incoming_reports_screen.dart'; // New
import 'screens/recipient_incoming_screen.dart'; // New
import 'screens/supervisor_screens.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';

import 'screens/register_screen.dart'; // New

import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HSE System',
      debugShowCheckedModeBanner: false,

      // Localization Support
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'), // English
        Locale('ar', 'AE'), // Arabic
      ],
      locale: const Locale('en', 'US'),

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily:
            GoogleFonts.cairo().fontFamily, // Cairo supports Arabic & English
        textTheme: GoogleFonts.cairoTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: Colors.white, displayColor: Colors.white),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7F00FF), // kColorAccentPurple
          brightness: Brightness.dark,
          primary: const Color(0xFF7F00FF),
          secondary: const Color(0xFFE100FF),
        ),
        scaffoldBackgroundColor: Colors.transparent,
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/create_report': (context) => const CreateReportScreen(),
        '/my_reports': (context) => const MyReportsScreen(),
        // '/view_report': (context) => const InspectorViewReportScreen(), // Moved to direct navigation
        '/incoming_reports': (context) =>
            const InspectorIncomingReportsScreen(),
        '/supervisor_incoming': (context) =>
            const SupervisorIncomingReportsScreen(), // New
        '/recipient_incoming': (context) =>
            const RecipientIncomingScreen(), // New
        '/review_reports': (context) => const SupervisorReviewReportsScreen(),
        '/final_reports': (context) => const FinalReportsScreen(),
        '/send_awareness': (context) => const SendAwarenessScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
