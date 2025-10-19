import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'pages/splash_screen.dart';
import 'pages/notes_home_page.dart';
import 'l10n/app_localizations.dart';
import 'services/locale_service.dart';

// Conditional import for web-only package
import 'utils/url_strategy_stub.dart'
    if (dart.library.js) 'utils/url_strategy_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
    setUrlStrategy(const PathUrlStrategy());
  }
  
  bool initError = false;
  String errorMessage = '';
  
  try {
    await Hive.initFlutter();
    
    // Check if the notes box exists and try to recover if corrupted
    final boxExists = await Hive.boxExists('notes');
    if (boxExists) {
      try {
        await Hive.openBox('notes');
      } catch (e) {
        print('Error opening existing box: $e');
        // Box might be corrupted, try to delete and recreate
        await Hive.deleteBoxFromDisk('notes');
        await Hive.openBox('notes');
      }
    } else {
      await Hive.openBox('notes');
    }
    
    // Initialize SharedPreferences
    await SharedPreferences.getInstance();
  } catch (e) {
    print('Error initializing app: $e');
    errorMessage = e.toString();
    try {
      // Final attempt to recover
      await Hive.deleteBoxFromDisk('notes');
      await Hive.openBox('notes');
      // If recovery succeeded, clear the error
      initError = false;
      errorMessage = '';
    } catch (e) {
      print('Fatal error, could not recover: $e');
      initError = true;
      errorMessage = 'Failed to initialize the database: $e';
    }
  }
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => LocaleService(),
      child: MyApp(initError: initError, errorMessage: errorMessage),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool initError;
  final String errorMessage;
  
  const MyApp({super.key, this.initError = false, this.errorMessage = ''});

  @override
  Widget build(BuildContext context) {
    final localeService = Provider.of<LocaleService>(context);
    
    return MaterialApp(
      title: 'Noteifey',
      debugShowCheckedModeBanner: false,
      locale: localeService.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('ar', ''),
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: Colors.white,
        scaffoldBackgroundColor: const Color(0xFF2C3333),
        colorScheme: const ColorScheme.dark().copyWith(
          primary: Colors.white,
          secondary: Colors.white,
          onSurface: Colors.white,
        ),
      ),
      builder: (context, child) {
        // Force RTL for Arabic
        if (localeService.locale.languageCode == 'ar') {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        }
        return child!;
      },
      home: Builder(
        builder: (context) {
          try {
            return initError 
              ? ErrorScreen(errorMessage: errorMessage) 
              : const SplashScreen();
          } catch (e) {
            print('Error loading main screen: $e');
            return const FallbackHomeScreen();
          }
        }
      ),
    );
  }
}

class FallbackHomeScreen extends StatelessWidget {
  const FallbackHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: const Text('Daily Notes'),
        backgroundColor: const Color(0xFF4A3B8A),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.note_alt_outlined,
              size: 100,
              color: Colors.white70,
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome to Daily Notes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'We encountered an issue loading your notes. Tap the button below to try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context, 
                  MaterialPageRoute(builder: (context) => const NotesHomePage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Let\'s Start'),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final String errorMessage;
  
  const ErrorScreen({super.key, required this.errorMessage});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 80),
              const SizedBox(height: 16),
              const Text(
                'Error Loading App',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'There was an error initializing the app: ${errorMessage.isNotEmpty ? errorMessage : "Unknown error"}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await Hive.deleteBoxFromDisk('notes');
                    await Hive.openBox('notes');
                    if (context.mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const NotesHomePage()),
                      );
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Still having issues: $e')),
                    );
                  }
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
