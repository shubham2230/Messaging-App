import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:vartalap/screens/login_screen.dart';
import 'package:vartalap/screens/registration_screen.dart';
import 'package:vartalap/component/rounded_button.dart';

class WelcomeScreen extends StatefulWidget {
  static const id = 'welcome_screen';

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}



class _WelcomeScreenState extends State<WelcomeScreen> {

  @override

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Hero(
                //     tag: 'Logo',
                //     child: Container(
                //       child: Image.asset('images/logo.jpg'),
                //       height: 60,
                //     ),
                // ),
                AnimatedTextKit(
                  totalRepeatCount: 4,
                    pause: const Duration(milliseconds: 1000),
                    animatedTexts: [
                      TypewriterAnimatedText(
                          'Vartalap',
                        textStyle: TextStyle(
                          fontSize: 45.0,
                          fontWeight: FontWeight.w900,
                        ),
                        speed: const Duration(milliseconds: 200),
                      ),
                    ],
                ),
              ],
            ),
            SizedBox(
              height: 20,
            ),
            RoundedButtom(
                color: Colors.blueAccent,
                name: 'Login',
                onPressed: (){
                  Navigator.pushNamed(context, LoginScreen.id);
                }
            ),
            RoundedButtom(
                color: Colors.blueAccent,
                name: 'Register',
                onPressed: (){
                  Navigator.pushNamed(context, RegistrationScreen.id);
                }
            ),
          ],
        ),
      ),
    );
  }
}

