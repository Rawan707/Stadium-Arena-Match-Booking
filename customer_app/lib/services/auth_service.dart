import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  // Get the current authenticated customer
  User? get currentUser => _auth.currentUser;

  // Get the current customer's UID
  String? get currentUserId => _auth.currentUser?.uid;

  // Listen to authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register a new customer
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    // Step 1: Create the account in Firebase Authentication
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // Step 2: Get the newly registered user
    final user = credential.user;

    // Step 3: Save user data in Firestore
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return credential;
  }

  // Login an existing customer
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Logout the current customer
  Future<void> logout() async {
    await _auth.signOut();
  }
}
