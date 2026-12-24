import 'package:firebase_core/firebase_core.dart';

/// Fill these 4 values from your Firebase google-services.json file:
///   fbApiKey     = "AIzaSyATByj59JhHVjt19RRNTC9wukFdjGWy0IE"
///   fbAppId      = "1:648589988484:android:1117b433ee36c14f40a8d1"
///   fbSenderId   = "648589988484"
///   fbProjectId  = "louder-16e18"
/// Keep them empty to run without push notifications.
const String fbApiKey = '';
const String fbAppId = '';
const String fbSenderId = '';
const String fbProjectId = '';

bool get firebaseReady => fbApiKey.isNotEmpty && fbAppId.isNotEmpty && fbSenderId.isNotEmpty && fbProjectId.isNotEmpty;

FirebaseOptions get firebaseOptions => const FirebaseOptions(
      apiKey: fbApiKey,
      appId: fbAppId,
      messagingSenderId: fbSenderId,
      projectId: fbProjectId,
    );
