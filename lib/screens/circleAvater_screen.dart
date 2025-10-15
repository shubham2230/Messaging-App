import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:vartalap/component/rounded_button.dart';
import 'package:vartalap/screens/welcome_screen.dart';

class CircleavaterScreen extends StatefulWidget {
  static const id = 'circleAvater_screen';

  @override
  State<CircleavaterScreen> createState() => _CircleavaterScreenState();
}


class _CircleavaterScreenState extends State<CircleavaterScreen> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? fullName;
  String? email;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getUserDetails();
  }

  Future<void> getUserDetails() async{
    try{
      User? user = _auth.currentUser;

      if(user != null){
        //Get user email
        email = user.email;

        //Fetch full name from Firestore(assuming collection 'users' and doc id = usermid)
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        if(doc.exists){
          setState(() {
            fullName = doc['fullName'];
          });
        }else{
          setState(() {
            fullName = 'No name found';
          });
        }
      }
    }catch(e){
      print("Error fetching user details: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue.shade100,
                child: Icon(
                  Icons.person,
                  size: 45,
                  color: Colors.blue.shade700,
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Text(
                fullName != null
                    ? 'Name : $fullName'
                    : 'Loading full name...',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Text(
                email != null
                ? 'Email : $email'
                : 'Loding email...',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              RoundedButtom(
                  color: Colors.red,
                  name: 'Log Out',
                  onPressed: () async {
                  try{
                    //sign out from firebase
                    await FirebaseAuth.instance.signOut();

                    //Remove all routes and go to WelcomeScreen
                    if(!mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                        context,
                        WelcomeScreen.id,
                        (Route<dynamic>route) => false,
                    );
                  }catch(e){
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error signing out: ${e.toString()}'),),
                    );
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
