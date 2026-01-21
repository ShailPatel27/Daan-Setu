import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCqaYgrlX9D9Fx-AUG-jnqCHTY0JPgiS40',
    appId: '1:285159849872:web:eb6d651f1b002454983d15',
    messagingSenderId: '285159849872',
    projectId: 'daan-setu-7bf34',
    authDomain: 'daan-setu-7bf34.firebaseapp.com',
    storageBucket: 'daan-setu-7bf34.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC96Ry25EZXHNztmDovfxZYqWC3CdyO8YM',
    appId: '1:285159849872:android:a1f7048761a5a138983d15',
    messagingSenderId: '285159849872',
    projectId: 'daan-setu-7bf34',
    storageBucket: 'daan-setu-7bf34.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDhddH5hhfCS0tE2TpAZUfLQfqoty5GZ9E',
    appId: '1:285159849872:ios:83454489a61bb867983d15',
    messagingSenderId: '285159849872',
    projectId: 'daan-setu-7bf34',
    storageBucket: 'daan-setu-7bf34.firebasestorage.app',
    iosBundleId: 'com.example.tempProj',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDhddH5hhfCS0tE2TpAZUfLQfqoty5GZ9E',
    appId: '1:285159849872:ios:83454489a61bb867983d15',
    messagingSenderId: '285159849872',
    projectId: 'daan-setu-7bf34',
    storageBucket: 'daan-setu-7bf34.firebasestorage.app',
    iosBundleId: 'com.example.tempProj',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCqaYgrlX9D9Fx-AUG-jnqCHTY0JPgiS40',
    appId: '1:285159849872:web:e958be54dede3718983d15',
    messagingSenderId: '285159849872',
    projectId: 'daan-setu-7bf34',
    authDomain: 'daan-setu-7bf34.firebaseapp.com',
    storageBucket: 'daan-setu-7bf34.firebasestorage.app',
  );
}
