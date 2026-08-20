import 'package:flash_forge_ai/core/constants/app_constants.dart';
import 'package:flash_forge_ai/core/errors/app_expections.dart';
import 'package:flash_forge_ai/models/flashcards/flashcards.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../models/deck/deck_model.dart';

class HiveServices {
  late Box<DeckModel> _deckBox;
  late Box<Flashcards> _flashcardBox;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FlashcardsAdapter());
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DeckModelAdapter());
    }

    _deckBox = await Hive.openBox<DeckModel>(AppConstants.deckBoxName);
    _flashcardBox = await Hive.openBox<Flashcards>(
      AppConstants.flashCardBoxName,
    );
  }

  //  ----- Deck -----

  Future<void> saveDeck(DeckModel deck) async {
    await _deckBox.put(deck.id, deck);
  }

  DeckModel? getDeck(String deckId) {
    return _deckBox.get(deckId);
  }

  List<DeckModel> getAllDecks() {
    return _deckBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> deleteDeck(String deckId) async {
    if(!_deckBox.containsKey(deckId)){
      throw DeckNotFoundException();
    }
    await _deckBox.delete(deckId);

    final orphanKeys = _flashcardBox.values
      .where((card) => card.deckId == deckId)
      .map((card) => card.id)
      .toList();

    await _flashcardBox.deleteAll(orphanKeys);
  }

  //  ----- FlashCards -----

  Future<void> saveFlashCards(List<Flashcards> cards) async{
    final entries = {for (final c in cards) c.id: c};
    await _flashcardBox.putAll(entries);
  }


  List<Flashcards> getCardsForDeck(String deckId){
    return _flashcardBox.values.where((c) => c.deckId == deckId).toList();
  }

  Future<void> deleteFlashcard(String cardId) async{
    await _flashcardBox.delete(cardId);
  }

  Future<void> saveDeckWithCards(DeckModel deck) async
{
  await saveDeck(deck);
  await saveFlashCards(deck.flashcards);
}

  
}
