import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hostel_management_application/firebase_options.dart';

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // google_sign_in_web requires a clientId; mobile does not at init time.
  if (!kIsWeb) {
    await GoogleSignIn.instance.initialize();
    await _setupPushNotifications();
  }
}

Future<void> _setupPushNotifications() async {
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();
  FirebaseMessaging.onMessage.listen((message) {
    // In-app handling: extend with local notifications in Phase 2
  });
}
