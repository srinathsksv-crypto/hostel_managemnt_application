import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hostel_management_application/models/user_model.dart';
import 'package:hostel_management_application/services/user_repository.dart';

class AuthService {
  AuthService({UserRepository? userRepository})
      : _userRepository = userRepository ?? UserRepository();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final UserRepository _userRepository;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (credential.user == null) return null;
    return _userRepository.getUser(credential.user!.uid);
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
    String? studentId,
    String? phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // Ensure Firestore receives a valid auth token before the profile write.
    await credential.user!.getIdToken(true);
    final uid = credential.user!.uid;
    final user = UserModel(
      id: uid,
      email: email.trim(),
      fullName: fullName.trim(),
      role: role,
      createdAt: DateTime.now(),
      studentId: studentId?.trim(),
      phone: phone?.trim(),
    );
    await _userRepository.createUser(user);
    return user;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Sign in with Google. Creates a Firestore user profile on first sign-in.
  Future<UserModel?> signInWithGoogle() async {
    try {
      final UserCredential userCredential = kIsWeb
          ? await _auth.signInWithPopup(GoogleAuthProvider())
          : await _signInWithGoogleMobile();
      return _ensureUserProfile(
        firebaseUser: userCredential.user,
        email: userCredential.user?.email,
        displayName: userCredential.user?.displayName,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user') return null;
      rethrow;
    }
  }

  Future<UserCredential> _signInWithGoogleMobile() async {
    GoogleSignInAccount googleUser;
    try {
      googleUser = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw FirebaseAuthException(
          code: 'canceled',
          message: 'Sign-in canceled',
        );
      }
      rethrow;
    }

    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<UserModel?> _ensureUserProfile({
    required User? firebaseUser,
    String? email,
    String? displayName,
  }) async {
    if (firebaseUser == null) return null;

    await firebaseUser.getIdToken(true);
    var profile = await _userRepository.getUser(firebaseUser.uid);
    if (profile == null) {
      profile = UserModel(
        id: firebaseUser.uid,
        email: email ?? firebaseUser.email ?? '',
        fullName: displayName ?? firebaseUser.displayName ?? 'User',
        role: UserRole.student,
        createdAt: DateTime.now(),
      );
      await _userRepository.createUser(profile);
    }
    return profile;
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }
}
