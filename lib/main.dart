import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:my_app/sign_up.dart';
import 'Home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyBsgElxFsrXuqv7eqr3cgIES1VLw2Ghw8Q",
      appId: "YOUR-APP-ID",
      messagingSenderId: "YOUR-MESSAGING-SENDER-ID",
      projectId: "YOUR-PROJECT-ID",
    ),
  );
  runApp(MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      home: SignUpPage(),
    );
  }
}
