/// Base class for all app-specific exceptions.
/// Lets ViewModels catch on AppException and always get a
/// user-friendly message, regardless of which layer threw it.
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

// ----- Auth -----

class AuthException extends AppException {
  const AuthException(super.message);
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException() : super('Incorrect email or password.');
}

class UserNotFoundException extends AuthException {
  const UserNotFoundException() : super('No account found with this email.');
}

// ----- PDF -----

class PdfException extends AppException {
  const PdfException(super.message);
}

class PdfTooLargeException extends PdfException {
  final int maxSizeMb;
  PdfTooLargeException(this.maxSizeMb)
      : super('This PDF is larger than the $maxSizeMb MB limit.');
}

class PdfExtractionException extends PdfException {
  const PdfExtractionException()
      : super('Could not extract text from this PDF. It may be scanned or image-only.');
}

class PdfEmptyException extends PdfException {
  const PdfEmptyException()
      : super('This PDF has no readable text to generate flashcards from.');
}

// ----- AI / generation -----

class GenerationException extends AppException {
  const GenerationException(super.message);
}

class GenerationTimeoutException extends GenerationException {
  const GenerationTimeoutException()
      : super('Flashcard generation is taking longer than expected. Please try again.');
}

class GenerationApiException extends GenerationException {
  const GenerationApiException([String? detail])
      : super('AI generation failed. ${detail ?? 'Please try again.'}');
}

// ----- Storage (Hive) -----

class StorageException extends AppException {
  const StorageException(super.message);
}

class DeckNotFoundException extends StorageException {
  const DeckNotFoundException() : super('This deck could not be found. It may have been deleted.');
}

// ----- Export (Dropbox) -----

class ExportException extends AppException {
  const ExportException(super.message);
}

class DropboxAuthException extends ExportException {
  const DropboxAuthException()
      : super('Could not connect to Dropbox. Please try connecting again.');
}

class DropboxUploadException extends ExportException {
  const DropboxUploadException([String? detail])
      : super('Export to Dropbox failed. ${detail ?? 'Please try again.'}');
}

// ----- Network (generic fallback) -----

class NetworkException extends AppException {
  const NetworkException() : super('No internet connection. Please check your network and try again.');
}

// ----- Cloud Sync (Firestore) -----

class CloudSyncException extends AppException {
  const CloudSyncException([String? message]) : super(message ?? 'Failed to sync data with cloud storage.');
}