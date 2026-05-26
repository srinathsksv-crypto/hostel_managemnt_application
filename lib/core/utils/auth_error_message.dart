import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'Incorrect email or password. If you signed up with Google, use Continue with Google.';
    case 'email-already-in-use':
      return 'An account already exists with this email.';
    case 'weak-password':
      return 'Password must be at least 6 characters.';
    case 'operation-not-allowed':
      return 'Email/password sign-in is disabled. Enable it in Firebase Console → Authentication → Sign-in method.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a few minutes and try again.';
    case 'network-request-failed':
      return 'Network error. Check your internet connection.';
    case 'invalid-api-key':
      return 'Invalid Firebase API key for web. Re-run flutterfire configure or check firebase_options.dart.';
    default:
      return e.message ?? 'Authentication failed (${e.code}).';
  }
}
