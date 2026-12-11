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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyDcwqmkwmF-JDUysBR2XErDUCQ6bsUiY6s',
    appId: '1:493854603640:web:3d336c3a39ead24303b08d',
    messagingSenderId: '493854603640',
    projectId: 'finalproject-mtech',
    authDomain: 'finalproject-mtech.firebaseapp.com',
    storageBucket: 'finalproject-mtech.firebasestorage.app',
    measurementId: 'G-KVLRN4MNML',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCD6ViSgPtx9UlJgeet8Uqn5wi7L3EJO0c',
    appId: '1:493854603640:android:ea784871804d915803b08d',
    messagingSenderId: '493854603640',
    projectId: 'finalproject-mtech',
    storageBucket: 'finalproject-mtech.firebasestorage.app',
  );
}
