import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthService() {
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
      print("Firebase initialized");
    }
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Add a default user document in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': email,
        'name': 'New User',
        'username': 'newuser_${userCredential.user!.uid.substring(0, 5)}',
        'program': 'Not specified',
        'semester': 'Not specified',
        'contact': 'Not specified',
        'createdAt': FieldValue.serverTimestamp(),
      });

      Fluttertoast.showToast(
          msg: "Sign-up successful!", toastLength: Toast.LENGTH_SHORT);
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(
          msg: _getFirebaseErrorMessage(e), toastLength: Toast.LENGTH_LONG);
    } catch (e) {
      Fluttertoast.showToast(
          msg: "An unexpected error occurred.", toastLength: Toast.LENGTH_LONG);
    }
  }

  Future<void> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Retrieve the user's document from Firestore
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      // If the user's profile is missing, create it with default values
      if (!userDoc.exists) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': userCredential.user!.email,
          'name': 'Unknown User',
          'username': 'unknown_${userCredential.user!.uid.substring(0, 5)}',
          'program': 'Not specified',
          'semester': 'Not specified',
          'contact': 'Not specified',
          'createdAt': FieldValue.serverTimestamp(),
        });

        print(
            "User profile was missing. Default profile created for UID: ${userCredential.user!.uid}");
      }

      Fluttertoast.showToast(
          msg: "Login successful!", toastLength: Toast.LENGTH_SHORT);
    } on FirebaseAuthException catch (e) {
      print("FirebaseAuthException: ${e.code} - ${e.message}");
      Fluttertoast.showToast(
          msg: _getFirebaseErrorMessage(e), toastLength: Toast.LENGTH_LONG);
    } catch (e) {
      print("Unexpected error during login: $e");
      Fluttertoast.showToast(
          msg: "An unexpected error occurred.", toastLength: Toast.LENGTH_LONG);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      Fluttertoast.showToast(
          msg: "Signed out successfully.", toastLength: Toast.LENGTH_SHORT);
    } catch (e) {
      Fluttertoast.showToast(
          msg: "Failed to sign out: $e", toastLength: Toast.LENGTH_LONG);
    }
  }

  Future<String?> addQuestion({
    required String subject,
    required String questionText,
    String? notes, // Add notes as an optional parameter
    String? base64Image,
    String? localImagePath,
  }) async {
    try {
      if (currentUser  == null) {
        throw Exception("User  is not authenticated.");
      }

    // Add the question to Firestore and get the document reference
    DocumentReference questionRef = await _firestore.collection('questions').add({
      'subject': subject,
      'question': questionText,
      'notes': notes ?? '', // Store notes if provided, else empty string
      'userId': currentUser !.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'base64image': base64Image,
      'localImagePath': localImagePath,
    });

    Fluttertoast.showToast(
        msg: "Question posted successfully!", toastLength: Toast.LENGTH_SHORT);

    // Return the question ID
    return questionRef.id;
  } catch (e) {
    Fluttertoast.showToast(
        msg: "Failed to post question: $e", toastLength: Toast.LENGTH_LONG);
    return null; // Return null in case of an error
  }
}

  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return "Invalid email format.";
      case 'user-not-found':
        return "No user found with this email.";
      case 'wrong-password':
        return "Incorrect password.";
      case 'email-already-in-use':
        return "This email is already in use.";
      case 'weak-password':
        return "The password is too weak.";
      default:
        return "An error occurred: ${e.message}";
    }
  }
}
