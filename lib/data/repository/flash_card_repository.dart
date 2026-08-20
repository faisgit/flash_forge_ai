import 'package:flash_forge_ai/core/errors/app_expections.dart';
import 'package:flash_forge_ai/data/services/firebase/firestore_service.dart';
import 'package:flash_forge_ai/data/services/storage/hive_services.dart';
import 'package:flash_forge_ai/models/deck/deck_model.dart';
import 'package:flash_forge_ai/models/flashcards/flashcards.dart';

class FlashCardRepository {
  final HiveServices _hiveService;
  final FirestoreService _firestoreService;
  FlashCardRepository(this._hiveService, this._firestoreService);

  Future<void> saveDeck(String uid, DeckModel deck) async {
    await _hiveService.saveDeckWithCards(deck);

    try {
      await _firestoreService.saveDeckWithCards(uid, deck);
    } catch (_) {}
  }

  List<DeckModel> getAllDecks() {
    return _hiveService.getAllDecks();
  }

  DeckModel? getDeck(String deckId) {
    return _hiveService.getDeck(deckId);
  }

  List<Flashcards> getCardsForDeck(String deckId) {
    return _hiveService.getCardsForDeck(deckId);
  }

  Future<void> deleteDeck(String uid, String deckId) async {
    await _hiveService.deleteDeck(deckId);
    try {
      await _firestoreService.deleteDeck(uid, deckId);
    } catch (_) {}
  }

  Future<void> deleteFlashcard(String cardId) {
    return _hiveService.deleteFlashcard(cardId);
  }

  Future<void> markDeckAsExported(String uid, String deckId) async {
    final deck = _hiveService.getDeck(deckId);
    if (deck == null) {
      return;
    }
    final updated = deck.copyWith(exportedToDropbox: true);
    await _hiveService.saveDeck(deck);

    try {
      await _firestoreService.markDeckAsExported(uid, deckId);
    } catch (_) {}
  }

  Future<void> syncFromCloud(String uid) async {
    final cloudDecks = await _firestoreService.getAllDecks(uid);
    final localDeckIds = _hiveService.getAllDecks().map((d) => d.id).toSet();

    for (final deck in cloudDecks) {
      if (!localDeckIds.contains(deck.id)) {
        final cards = await _firestoreService.getCardsForDeck(uid, deck.id);
        await _hiveService.saveDeckWithCards(deck..flashcards = cards);
      }
    }
  }
}
