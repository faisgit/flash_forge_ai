import 'package:flash_forge_ai/core/errors/app_expections.dart';
import 'package:flash_forge_ai/data/services/ai/open_router_service.dart';
import 'package:flash_forge_ai/models/deck/deck_model.dart';
import 'package:flash_forge_ai/models/flashcards/flashcards.dart';
import 'package:uuid/uuid.dart';

class GenrationRepository {
  final OpenRouterService _openRouter;
  final _uuid = const Uuid();

  GenrationRepository(this._openRouter);

  Future<DeckModel> generateDeckFromTopic(String topic) async {
    if(topic.trim().isEmpty){
      throw const GenerationException("Please enter a topic");
    }

    final rawQA = await _openRouter.genrateFlashCardFromTopic(topic.trim());
    final deckId = _uuid.v4();
    final flashcards = _parseQAIntoFlashCards(rawQA, deckId);

    if(flashcards.isEmpty){
      throw const GenerationApiException("No flashCards could be genrated for this topci");
    }

    return DeckModel(
      id: deckId, 
      name: topic.trim(), 
      topic: topic.trim(), 
      cardCount: flashcards.length, 
      createdAt: DateTime.now(), 
      flashcards: flashcards);
  }

  List<Flashcards> _parseQAIntoFlashCards(String rawQA, String deckId){
    final cards = <Flashcards>[];
    final lines =  rawQA.split("\n");

    String? pendingQuestions;
    for(final line in lines) {
      final trimmed = line.trim();
      if(trimmed.startsWith('Q:')){
        pendingQuestions = trimmed.substring(2).trim();
      }else if(trimmed.startsWith("A:") && pendingQuestions != null){
        cards.add(
          Flashcards(
            id: _uuid.v4(), 
            deckId: deckId, 
            question: pendingQuestions, 
            answer: trimmed.substring(2).trim(),
            createdAt: DateTime.now()));
        pendingQuestions = null;
      }
    }
    return cards;
  }
}