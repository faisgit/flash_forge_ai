import 'dart:convert';

import 'package:flash_forge_ai/core/constants/app_constants.dart';
import 'package:flash_forge_ai/core/utils/date_formatter.dart';
import 'package:flash_forge_ai/data/repository/flash_card_repository.dart';
import 'package:flash_forge_ai/data/services/export/dropbox_service.dart';
import 'package:flash_forge_ai/models/deck/deck_model.dart';

class ExportRepository {
    final DropboxService _dropboxService;
    final FlashCardRepository _flashCardRepository;



  ExportRepository(this._dropboxService, this._flashCardRepository);



  Future<bool> isDropboxConnected(){
    return _dropboxService.isConnected();
  }

  Future<void> connectDropBox() async{
    return _dropboxService.connect();
  }


  Future<void> disConnectDropbox() async {
    return _dropboxService.disconnect();
  }

    Future<void> exportDeck(String uid, DeckModel deck) async{
        final cards = _flashCardRepository.getCardsForDeck(deck.id);
        final deckWithCards = deck..flashcards = cards;

        final jsonContent = jsonEncode(deckWithCards.toJson());
        final timestamp = DateFormatter.exportTimestamp(DateTime.now());
         final filename =
        '${AppConstants.exportFileNamePrefix}${deck.id}_$timestamp${AppConstants.exportFileExtension}';

        await _dropboxService.uploadJson(filename: filename, jsonContent: jsonContent); 
        await _flashCardRepository.markDeckAsExported(uid, deck.id);
    }


}