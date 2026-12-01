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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDsnKprN107vKBUOFIDcIlMI_Pd7NGjTJ0',
    authDomain: 'smartglycoai.firebaseapp.com',
    projectId: 'smartglycoai',
    storageBucket: 'smartglycoai.firebasestorage.app',
    messagingSenderId: '358595848241',
    appId: '1:358595848241:web:40a050e8b4ab48f1204d10',
  );

  // Mantém a inicialização nativa via google-services.json / GoogleService-Info.plist
  // ou preenche com os valores nativos caso queiras passar opções explícitas.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDsnKprN107vKBUOFIDcIlMI_Pd7NGjTJ0',
    appId: '1:358595848241:web:40a050e8b4ab48f1204d10',
    messagingSenderId: '358595848241',
    projectId: 'smartglycoai',
    storageBucket: 'smartglycoai.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDsnKprN107vKBUOFIDcIlMI_Pd7NGjTJ0',
    appId: '1:358595848241:web:40a050e8b4ab48f1204d10',
    messagingSenderId: '358595848241',
    projectId: 'smartglycoai',
    storageBucket: 'smartglycoai.firebasestorage.app',
  );
}