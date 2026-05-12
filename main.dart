import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // यहाँ Supabase को आपके प्रोजेक्ट से लिंक किया जा रहा है
  await Supabase.initialize(
    url: 'https://YOUR_SUPABASE_URL.supabase.co', // अपना असली URL बाद में डालेंगे
    anonKey: 'YOUR_SUPABASE_ANON_KEY',           // अपनी असली Key बाद में डालेंगे
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Faiz Medical Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green, // मेडिकल स्टोर के लिए ग्रीन थीम बेस्ट है
      ),
      home: const LoginScreen(), // सबसे पहले लॉगिन स्क्रीन खुलेगी
    );
  }
}
