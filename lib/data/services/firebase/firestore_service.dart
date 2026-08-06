import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_expections.dart';
import '../../../models/deck/deck_model.dart';
import '../../../models/flashcards/flashcards.dart';

/// Wraps all direct Firestore calls. Only this file imports
/// package:cloud_firestore — repositories only see Deck/Flashcard models.
///
/// Data is scoped per user: users/{uid}/decks/{deckId} and
/// users/{uid}/decks/{deckId}/flashcards/{cardId}, so one user's
/// decks are never visible to another.
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _decksRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('decks');
  }

  CollectionReference<Map<String, dynamic>> _cardsRef(String uid, String deckId) {
    return _decksRef(uid).doc(deckId).collection('flashcards');
  }

  // ----- Save -----

  /// Writes a Deck and all of its flashcards to Firestore in one
  /// batched operation, so a partial failure never leaves the
  /// cloud copy in an inconsistent state.
  Future<void> saveDeckWithCards(String uid, DeckModel deck) async {
    try {
      final batch = _firestore.batch();

      final deckJson = deck.toJson()..remove('flashcards'); // cards stored as subcollection instead
      batch.set(_decksRef(uid).doc(deck.id), deckJson);

      for (final card in deck.flashcards) {
        batch.set(_cardsRef(uid, deck.id).doc(card.id), card.toJson());
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw CloudSyncException(e.message);
    }
  }

  // ----- Read -----

  Future<List<DeckModel>> getAllDecks(String uid) async {
    try {
      final snapshot = await _decksRef(uid).orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) => DeckModel.fromJson(doc.data())).toList();
    } on FirebaseException catch (e) {
      throw CloudSyncException(e.message);
    }
  }

  Future<List<Flashcards>> getCardsForDeck(String uid, String deckId) async {
    try {
      final snapshot = await _cardsRef(uid, deckId).get();
      return snapshot.docs.map((doc) => Flashcards.fromJson(doc.data())).toList();
    } on FirebaseException catch (e) {
      throw CloudSyncException(e.message);
    }
  }

  // ----- Delete -----

  /// Deletes a deck and cascades to its flashcards subcollection.
  Future<void> deleteDeck(String uid, String deckId) async {
    try {
      final cardsSnapshot = await _cardsRef(uid, deckId).get();
      final batch = _firestore.batch();

      for (final doc in cardsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_decksRef(uid).doc(deckId));

      await batch.commit();
    } on FirebaseException catch (e) {
      throw CloudSyncException(e.message);
    }
  }

  // ----- Update -----

  Future<void> markDeckAsExported(String uid, String deckId) async {
    try {
      await _decksRef(uid).doc(deckId).update({'exportedToDropbox': true});
    } on FirebaseException catch (e) {
      throw CloudSyncException(e.message);
    }
  }
}