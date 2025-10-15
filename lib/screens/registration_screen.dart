import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:vartalap/component/rounded_button.dart';
import 'package:vartalap/constant.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:vartalap/screens/chat_screen.dart';
import 'package:vartalap/screens/login_screen.dart';
import 'package:vartalap/service/auth_service.dart';
import 'package:vartalap/service/database_service.dart';
import 'package:vartalap/widgets/widget.dart';

class RegistrationScreen extends StatefulWidget {
  static const String id = 'registration_screen';
  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {

  final _auth = FirebaseAuth.instance;
  bool showSpinner = false;
  String? email;
  String? password;
  String? fullName;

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
              // Flexible(
              //   child: Hero(
              //     tag: 'logo',
              //     child: Container(
              //       height: 200.0,
              //       child: Image.asset('images/logo.png'),
              //     ),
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
                height: 10,
              ),
              TextField(
                keyboardType: TextInputType.name,
                onChanged: (value) {
                  //Do something with the user input.
                  fullName = value;
                },
                decoration: kTextFieldDecoration.copyWith(
                    hintText: 'FullName'
                ),
              ),
              SizedBox(
                height: 8.0,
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
                height: 10.0,
              ),
              RoundedButtom(
                  color: Colors.blueAccent,
                  name: 'Register',
                  onPressed: () async {
                    if(email == null || password == null || fullName == null){
                      // simple local validation
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }
                    setState(() {
                      showSpinner = true;
                    });
                    try {
                      final userCredential = await _auth
                          .createUserWithEmailAndPassword
                        (
                          email: email!.trim(),
                          password: password!.trim()
                      );
                      final user = userCredential.user;

                      if (user != null) {
                        //write to firebase
                        final db = DatabaseService(uid: user.uid);
                        await db.updateUsersData(
                            fullName!.trim(), email!.trim());
                        // optional: update displayName in auth profile
                        await user.updateDisplayName(fullName!.trim());

                        Navigator.pushNamed(context, ChatScreen.id);
                      }
                    } on FirebaseAuthException catch (e){
                      //handle firebase auth errors nicely
                      String msg = 'Registration failed';
                      if(e.code == 'Weak-password') msg = 'The password is too weak';
                      else if (e.code == 'email-already-in-use') msg = 'An account already exists for that email.';
                      else if (e.message != null) msg = e.message!;
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                      );
                    } catch(e){
                      //generic error
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: ${e.toString()}')),
                      );
                    }finally{
                      if(mounted) setState(() => showSpinner = false);
                    }
                  }
              ),
            ],
          ),
        ),
      ),
    );
  }
}
