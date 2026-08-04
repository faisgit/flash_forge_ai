class AppConstants{
  AppConstants._();

  // ----- App info -----
  static const String appName = "FlashForge AI";
  static const String appVersion = "1.0.0";

  // ----- OpenRouter / AI -----
  static const String openRouterBaseUrl = "https://openrouter.ai/api/v1";
  static const String openRouterDefaultModel = "openai/gpt-4o-mini";
  static const int maxTokenRequest = 4096;

  // ---- PDF Handling ----
  static const int maxPdfSizeMb =  20;
  static const int maxPdfPages = 100;
  // How many chara characters of extracted text to send per AI chunk.
  // Keeps requests within the model's context window.
  static const int pdfChunkCharLimit = 12000;
  static const List<String> allowedExtensions = ["pdf"];

  // ---- Flashcard genration ----
  static const int minCardsPerDeck = 5;
  static const int maxCardsPerDecks = 50;
  static const int generationTimeOutSeconds = 15;
  

  // ----- Hive box names -----
  // One constant per box so a type dosen't siliently open a new empty box
  static const String deckBoxName = "decks";
  static const String flashCardBoxName = "flashcards";
  static const String userPrefsBoxName = "user+prefs";


  // ---- Dropbox export ----
  static const String dropBoxApiBaseUrl = "https://api.dropbox.com/2";
  static const String dropBoxContentUrl = "https://content.dropboxapi.com/2";
  static const String exportFileExtension = ".json";
  // Used to build filename like flashforge_deck_2025-01-01.json
  static const String exportFileNamePrefix = "flashforge_deck";

  // ----- Routes (used with app_router.dart) -----
  static const String routeLogin = "/login";
  static const String routeRegister = "/register";
  static const String routePasswordReste = "/password-reset";
  static const String routeHome = "/home";
  static const String routeGenrate = "/genrate";
  static const String routeDeckList = "/decks";
  static const String routeDeckDetail ="/decks/detail";
  static const String routeSettings = "/settings";


  // ----- UI timing -----
  static const Duration flipAnimationDuration = Duration(milliseconds: 400);
  static const Duration snackbarDuration = Duration(milliseconds: 3000);
  static const Duration debounceDuration = Duration(milliseconds: 500);

  // ----- Validation -----
  static const int minPasswordLength = 8;

}