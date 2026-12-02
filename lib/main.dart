import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/activity_repository.dart';
import 'data/agenda_store.dart';
import 'ui/agenda_home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    AgendaApp(store: AgendaStore(PreferencesActivityRepository())..load()),
  );
}

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key, required this.store});
  final AgendaStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Agenda académica',
    debugShowCheckedModeBanner: false,
    locale: const Locale('es', 'PE'),
    supportedLocales: const [Locale('es', 'PE')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1754D1),
        primary: const Color(0xFF1754D1),
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF4F6FA),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDFE5EF)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    ),
    home: AgendaHome(store: store),
  );
}
