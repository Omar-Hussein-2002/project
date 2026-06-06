import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Manual configuration for Android only.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Platform not supported.');
    }
  }

  static FirebaseOptions get android => const FirebaseOptions(
    apiKey: 'AIzaSyDExM6t9xLlDZUx-3pxQU1yHgmN6G_nDSE',
    appId: '1:321170538503:android:8791f545bac56a85946aa2',
    messagingSenderId: '321170538503',
    projectId: 'aou-project-79d7f',
    storageBucket: 'aou-project-79d7f.firebasestorage.app',
  );
}