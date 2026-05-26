// Run: dart pub global activate flutterfire_cli && flutterfire configure
// This file will be overwritten with your real Firebase project credentials.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBfBZxDTNv8CxpbJty84ubiiU3qanFrTTg',
    appId: '1:586563884550:web:331534e37f9411a5531587',
    messagingSenderId: '586563884550',
    projectId: 'hostel-management-applic-44d83',
    authDomain: 'hostel-management-applic-44d83.firebaseapp.com',
    storageBucket: 'hostel-management-applic-44d83.firebasestorage.app',
    measurementId: 'G-TK82RXXK6E',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBqT85Cxef4pp49N5oJv-exd519sfLFVSQ',
    appId: '1:586563884550:android:ad9432c2f33663c1531587',
    messagingSenderId: '586563884550',
    projectId: 'hostel-management-applic-44d83',
    storageBucket: 'hostel-management-applic-44d83.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCF5k5xg2_yn-WrHSWiC2R7k5PHjwoCSrI',
    appId: '1:586563884550:ios:282b6b7f1c6ff9c2531587',
    messagingSenderId: '586563884550',
    projectId: 'hostel-management-applic-44d83',
    storageBucket: 'hostel-management-applic-44d83.firebasestorage.app',
    iosBundleId: 'com.example.hostelManagementApplication',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCF5k5xg2_yn-WrHSWiC2R7k5PHjwoCSrI',
    appId: '1:586563884550:ios:282b6b7f1c6ff9c2531587',
    messagingSenderId: '586563884550',
    projectId: 'hostel-management-applic-44d83',
    storageBucket: 'hostel-management-applic-44d83.firebasestorage.app',
    iosBundleId: 'com.example.hostelManagementApplication',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBfBZxDTNv8CxpbJty84ubiiU3qanFrTTg',
    appId: '1:586563884550:web:c273cc5543c69072531587',
    messagingSenderId: '586563884550',
    projectId: 'hostel-management-applic-44d83',
    authDomain: 'hostel-management-applic-44d83.firebaseapp.com',
    storageBucket: 'hostel-management-applic-44d83.firebasestorage.app',
    measurementId: 'G-Z0HX5F7BW0',
  );

}