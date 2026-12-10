import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_12/Home/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart'; 
import '../providers/canteen_provider.dart'; 
import 'package:firebase_messaging/firebase_messaging.dart';

// هذه الدالة تعمل في الخلفية عندما يكون التطبيق مقفولاً
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 تم استلام إشعار في الخلفية: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // التصحيح هنا: استخدام onBackgroundMessage بدون كلمة Handler
FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => CanteenProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'برنامج الكنتين',
        theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
        home: AnimatedSplashScreen(
        duration: 4000,
        splash:Image.asset('images/m555.jpg',fit:BoxFit.cover,),
        nextScreen: const HomeScreen(),
        splashTransition: SplashTransition.fadeTransition,
        splashIconSize:800,
        backgroundColor: Colors.blue, 
      ),
      ),
    );
  }
}