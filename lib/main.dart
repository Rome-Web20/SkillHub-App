import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillhub_app/screens/login_screen.dart';
import 'package:skillhub_app/screens/home_screen.dart';

void main() async {
  // Siguraduhing handa na ang Flutter engine bago mag-check ng SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  
  // Basahin ang memory ng cellphone kung may nakasave na token
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString('access_token');
  String? userName = prefs.getString('user_name');

  // Gumawa muna ng variable para sigurado tayong Widget ang maipapasa at hindi mag-nu-null
  Widget targetScreen;

  if (token != null && userName != null) {
    // 🚀 TARGET LOCK NAITAMA NA PRE: Ipinapasa na natin ang userName at userToken para sa auto-login!
    targetScreen = HomeScreen(
      userName: userName,
      userToken: token,
    ); 
  } else {
    targetScreen = const LoginScreen(); // Kung wala, Login muna.
  }

  runApp(SkillHubApp(initialScreen: targetScreen));
}

class SkillHubApp extends StatelessWidget {
  final Widget initialScreen;

  const SkillHubApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: initialScreen, // Dito magpapasya ang app kung saan lalanding!
    );
  }
}