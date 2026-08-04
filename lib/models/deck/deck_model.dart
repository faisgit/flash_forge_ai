import 'package:hive/hive.dart';

part 'deck_model.g.dart';

@HiveType(typeId: 1)
class DeckModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String topic;

  @HiveField(2)
  final DateTime createdAt;

  @HiveField(3)
  int cardCount; // denormalised count, kept in sync on add/delete

  @HiveField(4)
  DateTime? lastExportedAt; // null until first export


  DeckModel({
    required this.id,
    required this.topic,
    required this.createdAt,
    this.cardCount = 0,
    this.lastExportedAt,
  });

  factory DeckModel.create({required String topic}) {
    return DeckModel(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      topic: topic,
      createdAt: DateTime.now(),
      cardCount: 0,
    );
  }

  Map<String, dynamic> toJson({List<Map<String, dynamic>>? cards}) => {
        'id': id,
        'topic': topic,
        'createdAt': createdAt.toIso8601String(),
        'cardCount': cardCount,
        'lastExportedAt': lastExportedAt?.toIso8601String(),
        if (cards != null) 'cards': cards,
      };

       factory DeckModel.fromJson(Map<String, dynamic> json) {
    return DeckModel(
      id: json['id'] as String,
      topic: json['topic'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      cardCount: json['cardCount'] as int? ?? 0,
      lastExportedAt: json['lastExportedAt'] != null
          ? DateTime.parse(json['lastExportedAt'] as String)
          : null,
    );
  }

}