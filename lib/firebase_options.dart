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
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase options are configured for web only.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB-uEwdoJYcVl4gpyY7Hxt3tMkPBokLyDQ',
    appId: '1:792124577317:android:7cbb11e9115a8162d711cc',
    messagingSenderId: '792124577317',
    projectId: 'yin-myo-nyein-e9f94',
    storageBucket: 'yin-myo-nyein-e9f94.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAEIc7hjpQ1irK_32yyw3m_HtE_xKYGk08',
    appId: '1:792124577317:web:92e548a4c496d70ed711cc',
    messagingSenderId: '792124577317',
    projectId: 'yin-myo-nyein-e9f94',
    authDomain: 'yin-myo-nyein-e9f94.firebaseapp.com',
    storageBucket: 'yin-myo-nyein-e9f94.firebasestorage.app',
    measurementId: 'G-XYC7HK3PX6',
  );
}
