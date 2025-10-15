import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:vartalap/component/rounded_button.dart';
import 'package:vartalap/constant.dart';
import 'package:vartalap/screens/chat_screen.dart';
import 'package:vartalap/screens/registration_screen.dart';


class LoginScreen extends StatefulWidget {
  static const String id = 'login_screen';
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool showSpinner = false;
  final _auth = FirebaseAuth.instance;
  String? email;
  String? password;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ModalProgressHUD(
        inAsyncCall: showSpinner,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Hero(
              //   tag: 'logo',
              //   child: Container(
              //     height: 200.0,
              //     child: Image.asset('images/logo.png'),
              //   ),
              // ),
              Center(
                child: AnimatedTextKit(
                  totalRepeatCount: 4,
                  pause: const Duration(milliseconds: 1000),
                  animatedTexts: [
                    TypewriterAnimatedText(
                        'Vartalap',
                        textStyle: TextStyle(
                          fontSize: 45.0,
                          fontWeight: FontWeight.w900,
                        ),
                        speed: const Duration(milliseconds: 200)
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 48.0,
              ),
              TextField(
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) {
                  //Do something with the user input.
                  email = value;
                },
                decoration: kTextFieldDecoration.copyWith(
                    hintText: 'Enter your Email'
                ),
              ),
              SizedBox(
                height: 8.0,
              ),
              TextField(
                obscureText: true,
                onChanged: (value) {
                  //Do something with the user input.
                  password = value;
                },
                decoration: kTextFieldDecoration.copyWith(
                    hintText: 'Enter your password'
                ),
              ),
              SizedBox(
                height: 24.0,
              ),
              RoundedButtom(
                color: Colors.lightBlueAccent,
                name: 'Log In',
                onPressed: () async {
                  // quick validation
                  if (email == null || password == null || email!.trim().isEmpty || password!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter email and password')),
                    );
                    return;
                  }

                  // hide keyboard
                  FocusScope.of(context).unfocus();

                  setState(() {
                    showSpinner = true;
                  });

                  try {
                    // attempt sign-in inside try so exceptions are caught here
                    final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
                      email: email!.trim(),
                      password: password!,
                    );

                    // sign-in succeeded
                    if (userCredential.user != null) {
                      // use pushReplacementNamed so user can't go back to login easily
                      if (!mounted) return;
                      Navigator.pushReplacementNamed(context, ChatScreen.id);
                    } else {
                      // unexpected: credential but no user
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Login failed: no user returned')),
                      );
                    }
                  } on FirebaseAuthException catch (e) {
                    // map common Firebase Auth error codes to friendly messages
                    String msg = 'Login failed';
                    switch (e.code) {
                      case 'invalid-email':
                        msg = 'The email address is badly formatted.';
                        break;
                      case 'user-not-found':
                        msg = 'No user found for this email.';
                        break;
                      case 'wrong-password':
                        msg = 'Wrong password provided for that user.';
                        break;
                      case 'user-disabled':
                        msg = 'This user has been disabled.';
                        break;
                      case 'too-many-requests':
                        msg = 'Too many attempts. Try again later.';
                        break;
                      default:
                        msg = e.message ?? 'Authentication error: ${e.code}';
                    }
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                  } catch (e) {
                    // fallback for any other exceptions
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: ${e.toString()}')),
                    );
                  } finally {
                    // always hide spinner
                    if (mounted) {
                      setState(() {
                        showSpinner = false;
                      });
                    } else {
                      showSpinner = false;
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}