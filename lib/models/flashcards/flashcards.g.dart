// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flashcards.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FlashcardsAdapter extends TypeAdapter<Flashcards> {
  @override
  final int typeId = 0;

  @override
  Flashcards read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Flashcards(
      id: fields[0] as String?,
      question: fields[1] as String?,
      answer: fields[2] as String?,
      deckId: fields[3] as String?,
      createdAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Flashcards obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.question)
      ..writeByte(2)
      ..write(obj.answer)
      ..writeByte(3)
      ..write(obj.deckId)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlashcardsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
