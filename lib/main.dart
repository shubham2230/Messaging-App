import 'package:flutter/material.dart';
import 'package:vartalap/screens/chat_screen.dart';
import 'package:vartalap/screens/login_screen.dart';
import 'package:vartalap/screens/registration_screen.dart';
import 'package:vartalap/screens/welcome_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:vartalap/screens/circleAvater_screen.dart';
import 'package:adaptive_theme/adaptive_theme.dart';



void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Debug: print currentUser immediately after init
  debugPrint('After initializeApp, currentUser: ${FirebaseAuth.instance.currentUser?.uid ?? 'null'}');

  // Debug: listen to authStateChanges to see what Firebase emits on startup
  FirebaseAuth.instance.authStateChanges().listen((user) {
    debugPrint('authStateChanges emitted: ${user?.uid ?? 'null'}');
  });

  runApp(vartalap());
}






class vartalap extends StatelessWidget {
  const vartalap({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveTheme(
      light: ThemeData.light(useMaterial3: true),
      dark: ThemeData.dark(useMaterial3: true),
      initial: AdaptiveThemeMode.light,
      builder: (theme, darkTheme)=> MaterialApp(
        title: 'Adaptive Theme Demo',
        theme: theme,
        darkTheme: darkTheme,

        home: AuthGate(),
        //initialRoute: WelcomeScreen.id,
        routes:{
          WelcomeScreen.id :(context)=> WelcomeScreen(),
          LoginScreen.id: (context)=> LoginScreen(),
          RegistrationScreen.id: (context)=> RegistrationScreen(),
          ChatScreen.id: (context)=> ChatScreen(),
          CircleavaterScreen.id: (context)=> CircleavaterScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot){
        //still waiting for Firebase to init and read presisted state
        if (snapshot.connectionState == ConnectionState.waiting){
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(),),
          );
        }
        //user is signed in
        if(snapshot.hasData&&snapshot.data != null){
          return  ChatScreen();
        }
        //not signed in
        return WelcomeScreen();
      }
    );
  }
}
