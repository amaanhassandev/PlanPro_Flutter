import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:plan_pro/screens/onboarding_screen/splash_screen.dart';

import 'firebase_options.dart';
import 'general_bindings/general_bindings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Plan Pro',
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      home: SplashScreen(),
    );
  }
}
