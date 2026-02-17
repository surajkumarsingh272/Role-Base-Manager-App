import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<String> register(
      String name, String email, String password, String role) async {

    UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);

    await _firestore.collection("users").doc(cred.user!.uid).set({
      "uid": cred.user!.uid,
      "name": name,
      "email": email,
      "role": role,
    });

    return role;
  }

  Future<String> login(String email, String password) async {

    await _auth.signInWithEmailAndPassword(
        email: email, password: password);

    var doc = await _firestore
        .collection("users")
        .doc(_auth.currentUser!.uid)
        .get();

    return doc["role"];
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
