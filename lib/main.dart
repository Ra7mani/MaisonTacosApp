import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/order_provider.dart';
import 'repositories/app_database.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final database = AppDatabase.instance;
    runApp(ChangeNotifierProvider(
      create: (_) => OrderProvider(database),
      child: const MaisonTacosApp(),
    ));
  } catch (error, stackTrace) {
    FlutterError.reportError(FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'MaisonTacos',
      context: ErrorDescription('Erreur pendant l’initialisation de l’application'),
    ));
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Service indisponible temporairement.\nVeuillez réessayer ultérieurement.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ));
  }
}

class MaisonTacosApp extends StatelessWidget {
  const MaisonTacosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maison Tacos Gabes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
