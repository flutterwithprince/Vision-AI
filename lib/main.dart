import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pyvision_ai/analysis_provider.dart';
import 'package:pyvision_ai/code_editor_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AnalysisProvider()),
      ],
      child: MaterialApp(
        title: 'PyVision AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF000000),
          colorScheme: ColorScheme.dark(
            background: const Color(0xFF000000),
            surface: const Color(0xFF0A0A0A),
            primary: const Color(0xFF00FF88),
            secondary: const Color(0xFF00FF88).withOpacity(0.7),
            tertiary: const Color(0xFF1A1A2E),
          ),
          textTheme: GoogleFonts.spaceGroteskTextTheme(
            ThemeData(brightness: Brightness.dark).textTheme,
          ).copyWith(
            displayLarge: GoogleFonts.spaceGrotesk(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            displayMedium: GoogleFonts.spaceGrotesk(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            headlineMedium: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            bodyLarge: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: const Color(0xFF000000),
            elevation: 0,
            centerTitle: true,
            titleTextStyle: GoogleFonts.spaceGrotesk(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        home: const CodeEditorScreen(),
      ),
    );
  }
}
