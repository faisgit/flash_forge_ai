import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvKeys {
  EnvKeys._();


  // ----- Firebase -----
  static String get firebaseApiKey => _require('FIREBASE_API_KEY');
  static String get firebaseAppId => _require('FIREBASE_APP_ID');
  static String get firebaseMessagingSenderId => _require('FIREBASE_MESSAGING_SENDER_ID');
  static String get firebaseAppBucket => _require('FIREBASE_APP_BUCKET');

  // ----- OpenRouter -----
  static String get openRouterApiKey => _require('OPENROUTER_API_KEY');
  static String get openRouterDefaultModel => dotenv.env['OPENROUTER_DEFAULT_MODEL'] ?? 'anthropic/claude-3-haiku';

  // ----- Dropbox -----
  static String get dropboxAppKey => _require('DROPBOX_APP_KEY');
  static String get dropboxAppSecret => _require('DROPBOX_APP_SECRET');

  static String _require(String key){
    final value = dotenv.env[key];
    if(value == null || value.isEmpty){
      throw StateError(
        'Missing required environment variable: $key'
        'Check that .env exists and is loaded before startup'
      );
    }
    return value;
  }


  static Future<void> load() async {
    await dotenv.load(fileName: ".env");
  }
}