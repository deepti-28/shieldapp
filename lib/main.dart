import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'screens/danger_mode_screen.dart';
import 'screens/fake_call_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/location_screen.dart';
import 'screens/listening_screen.dart';
import 'screens/scanning_screen.dart';
import 'screens/analyzing_screen.dart';
import 'screens/chat_screen.dart'; // ← import ChatScreen
import 'package:runanywhere/runanywhere.dart';
import 'package:runanywhere_llamacpp/runanywhere_llamacpp.dart';
import 'package:runanywhere_onnx/runanywhere_onnx.dart';

// -------------------
// Initialize RunAnyWhere
// -------------------
Future<void> initRunAnywhere() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    await RunAnywhere.initialize(
      apiKey: "sk-zjOI2azbOSc_N-2rdOTiLA",
    );

    await LlamaCpp.register();
    await Onnx.register();

    // ignore: avoid_print
    print("RunAnyWhere SDK initialized");
  } on Exception catch (e) {
    // ignore: avoid_print
    print("RunAnyWhere init failed: $e");
  }
}

// -------------------
// App entry point
// -------------------
Future<void> main() async {
  await initRunAnywhere();
  runApp(const MyApp());
}

// -------------------
// App root widget
// -------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'SHEild AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: 'System',
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/chat': (context) => ChatScreen(),          // ← now exists
          '/danger': (context) => const DangerModeScreen(),
          '/fake-call': (context) => const FakeCallScreen(),
          '/contacts': (context) => const ContactsScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/location': (context) => const LocationScreen(),
          '/listening': (context) => const ListeningScreen(),
          '/scanning': (context) => const ScanningScreen(),
          '/analyzing': (context) => const AnalyzingScreen(),
        },
      ),
    );
  }
}
