import 'package:firebase_auth/firebase_auth.dart';
import 'database_service.dart';


class AuthService{

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  //login


  //register
Future registerUserWithEmailandPasswod(
    String fullName, String email, String password
    ) async {
  try {
    User user = (await firebaseAuth.createUserWithEmailAndPassword
      (
        email: email,
        password: password
    ))
    //assigning these value to user
    .user!;


    if (user != null)  {
      //call our database service to update the user data before returning true
      await DatabaseService(uid: user.uid).updateUsersData(fullName, email);
      return true;
    }
  } on FirebaseAuthException catch (e) {
    return e.message;
  }
}
}