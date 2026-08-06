import 'package:hive/hive.dart';
import 'package:flash_forge_ai/models/flashcards/flashcards.dart';
part 'deck_model.g.dart';

/// A collection of flashcards generated from a typed topic.
@HiveType(typeId: 1)
class DeckModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String topic; // the topic the user typed in, e.g. "World War II"

  @HiveField(3)
  final int cardCount;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final bool exportedToDropbox;

  /// NOT persisted by Hive — this is deliberately unannotated (no @HiveField).
  /// It exists only to carry freshly-generated cards from GenerationRepository to
  /// FlashcardRepository.saveDeck(), which writes Deck and its Flashcards
  /// to their own separate Hive boxes in one atomic operation.
  /// After saving, always read cards back via FlashcardRepository.getCardsForDeck(id),
  /// never rely on this field still being populated.
  List<Flashcards> flashcards = [];

  DeckModel({
    required this.id,
    required this.name,
    required this.topic,
    required this.cardCount,
    required this.createdAt,
    this.exportedToDropbox = false,
    List<Flashcards>? flashcards,
  }) : flashcards = flashcards ?? [];

  DeckModel copyWith({
    String? name,
    int? cardCount,
    bool? exportedToDropbox,
  }) {
    return DeckModel(
      id: id,
      name: name ?? this.name,
      topic: topic,
      cardCount: cardCount ?? this.cardCount,
      createdAt: createdAt,
      exportedToDropbox: exportedToDropbox ?? this.exportedToDropbox,
    );
  }

  /// Used for Dropbox export — includes the actual cards, since the
  /// exported JSON file needs to be a complete, restorable deck.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'topic': topic,
        'cardCount': cardCount,
        'createdAt': createdAt.toIso8601String(),
        'exportedToDropbox': exportedToDropbox,
        'flashcards': flashcards.map((c) => c.toJson()).toList(),
      };

  factory DeckModel.fromJson(Map<String, dynamic> json) => DeckModel(
        id: json['id'] as String,
        name: json['name'] as String,
        topic: json['topic'] as String,
        cardCount: json['cardCount'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        exportedToDropbox: json['exportedToDropbox'] as bool? ?? false,
        flashcards: (json['flashcards'] as List<dynamic>?)
                ?.map((c) => Flashcards.fromJson(c as Map<String, dynamic>))
                .toList() ??
            [],
      );
}