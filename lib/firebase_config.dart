import 'package:firebase_core/firebase_core.dart';

/// Fill these 4 values from your Firebase google-services.json file:
///   fbApiKey     = "current_key"
///   fbAppId      = "mobilesdk_app_id"
///   fbSenderId   = "project_number"
///   fbProjectId  = "project_id"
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
