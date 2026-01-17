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
    apiKey: 'AIzaSyCn2EVx2Ajjw80pYMLSGbps6yVghBqhUXo',
    appId: '1:865076234348:web:e702e9bc89ab5ddedbf049',
    messagingSenderId: '865076234348',
    projectId: 'hospital-e4d15',
    authDomain: 'hospital-e4d15.firebaseapp.com',
    storageBucket: 'hospital-e4d15.firebasestorage.app',
    measurementId: 'G-GRNMB44DGF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCW27jlzdc-q5D953YswBzkRGJV3qDkCaw',
    appId: '1:865076234348:android:f5afcecc6f678936dbf049',
    messagingSenderId: '865076234348',
    projectId: 'hospital-e4d15',
    storageBucket: 'hospital-e4d15.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'your-ios-api-key',
    appId: 'your-ios-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'your-project-id',
    storageBucket: 'your-project-id.appspot.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'your-macos-api-key',
    appId: 'your-macos-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'your-project-id',
    storageBucket: 'your-project-id.appspot.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCn2EVx2Ajjw80pYMLSGbps6yVghBqhUXo',
    appId: '1:865076234348:web:95b9bfa537c6d56bdbf049',
    messagingSenderId: '865076234348',
    projectId: 'hospital-e4d15',
    authDomain: 'hospital-e4d15.firebaseapp.com',
    storageBucket: 'hospital-e4d15.firebasestorage.app',
    measurementId: 'G-S0PPLFGVMN',
  );

}