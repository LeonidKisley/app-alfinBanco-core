import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:alfinbancoapp/features/auth/splashscreen.dart';


Future<void> main() async {
  // 1. Inicialización de Flutter y Supabase
  WidgetsFlutterBinding.ensureInitialized();
  

  await Supabase.initialize(
  url: 'https://ktzqtgtbpzimlmosksws.supabase.co',
  anonKey: 'sb_publishable_fP6lXh2URP_aLq5j03PL2Q_SKEr03Hl', // Pégala aquí
);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alfin Banco App',
      debugShowCheckedModeBanner: false,
      
      // 2. Aquí mantenemos TODA tu configuración de colores y estilos
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6600), // Naranja Alfin
          primary: const Color.fromARGB(255, 255, 60, 0),
          secondary: const Color(0xFF9D00FF), // Púrpura Alfin
          surface: Colors.white,
        ),
        
        // Estilo global para los botones que definiste
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B2BB3),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        
        scaffoldBackgroundColor: Colors.white,
      ),
      
      // 3. Tu punto de entrada sigue siendo el Login
      home: const SplashScreen(),
    );
  }
}

// He borrado MyHomePage y el contador para que tu proyecto esté limpio.