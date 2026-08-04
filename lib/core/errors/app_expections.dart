abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}


class InvalidCredentialException extends AppException {
  const InvalidCredentialException() : super("Incorrect email or password");
}

class UserNotFoundException extends AppException {
  const UserNotFoundException() : super("No account exists with this email address");
}

class PdfTooLargeException extends AppException {
  const PdfTooLargeException(int maxSizeMb) : super("PDF is too large. Maximum size is $maxSizeMb MB.");
}

class PdfExtractionException extends AppException {
  const PdfExtractionException() : super("Failed to extract text from the PDF. Please try another file.");
}

class PdfEmptyException extends AppException {
  const PdfEmptyException() : super("This PDF has no readable text to generate flashcards from.");
}


class GenrationException extends AppException {
  const GenrationException(super.message);
}

class GenrationTimeoutException extends AppException {
  const GenrationTimeoutException() : super("Flashcard generation timed out. Please try again.");
}