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
    apiKey: 'AIzaSyBr_gxgVA2w1P4yJewGcbZD9sREK_Zrm4Q',
    appId: '1:82244925004:web:4926f8aa459c7a9477e6e9',
    messagingSenderId: '82244925004',
    projectId: 'mulakat2026',
    authDomain: 'mulakat2026.firebaseapp.com',
    storageBucket: 'mulakat2026.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBr_gxgVA2w1P4yJewGcbZD9sREK_Zrm4Q',
    appId: '1:82244925004:android:4926f8aa459c7a9477e6e9',
    messagingSenderId: '82244925004',
    projectId: 'mulakat2026',
    storageBucket: 'mulakat2026.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDez7bFK7ip9ArApeuONIxFBdYU3RLP7m0',
    appId: '1:82244925004:ios:9f9f7aac8701718c77e6e9',
    messagingSenderId: '82244925004',
    projectId: 'mulakat2026',
    storageBucket: 'mulakat2026.firebasestorage.app',
    iosBundleId: 'com.example.mulakat2026Flutter',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDez7bFK7ip9ArApeuONIxFBdYU3RLP7m0',
    appId: '1:82244925004:ios:9f9f7aac8701718c77e6e9',
    messagingSenderId: '82244925004',
    projectId: 'mulakat2026',
    storageBucket: 'mulakat2026.firebasestorage.app',
    iosBundleId: 'com.example.mulakat2026Flutter',
  );
}
