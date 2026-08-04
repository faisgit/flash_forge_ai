import 'package:hive/hive.dart';

part 'flashcards.g.dart';

@HiveType(typeId: 0)
class Flashcards extends HiveObject {
  @HiveField(0)
  final String? id;

  @HiveField(1)
  final String? question;

  @HiveField(2)
  final String? answer;

  @HiveField(3)
  final String? deckId;

  @HiveField(4)
  final DateTime? createdAt;

  Flashcards({
    this.id,
    this.question,
    this.answer,
    this.deckId,
    this.createdAt,
  }); 


  factory Flashcards.fromQA({
    required String id,
    required String question,
    required String answer,
    required String deckId,
  }){
    return Flashcards(
      id: id,
      question: question.trim(),
      answer: answer.trim(),
      deckId: deckId,
      createdAt: DateTime.now(),
    );
  }

  Flashcards copyWith({
    String? id,
    String? question,
    String? answer,
    String? deckId,
    DateTime? createdAt,
  }){
    return Flashcards(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      deckId: deckId ?? this.deckId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':id,
    'question':question,
    'answer':answer,
    'deckId':deckId,
    'createdAt':createdAt?.toIso8601String()
  };

  factory Flashcards.fromJson(Map<String, dynamic> json) => Flashcards(
    id: json['id'],
    question: json['question'],
    answer: json['answer'],
    deckId: json['deckId'],
    createdAt: json['createdAt'] != null ? DateTime.fromMillisecondsSinceEpoch(json['createdAt']) : null,
  );

}