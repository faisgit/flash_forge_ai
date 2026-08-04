import 'dart:math';

/// Formats raw byte counts into human-readable file sizes.
/// Used in pdf_file_preview_card.dart to show the selected PDF's size.
class FileSizeFormatter {
  FileSizeFormatter._();

  static const List<String> _units = ['B', 'KB', 'MB', 'GB'];

  /// e.g. 1536000 -> "1.5 MB"
  static String format(int bytes) {
    if (bytes <= 0) return '0 B';

    final unitIndex = (log(bytes) / log(1024)).floor().clamp(0, _units.length - 1);
    final size = bytes / pow(1024, unitIndex);

    // Whole numbers show no decimal (e.g. "2 MB"), others show 1 decimal (e.g. "1.5 MB")
    final formatted = size == size.roundToDouble()
        ? size.toStringAsFixed(0)
        : size.toStringAsFixed(1);

    return '$formatted ${_units[unitIndex]}';
  }

  /// Checks a file size against the app's max upload limit.
  /// Used before starting PDF text extraction.
  static bool exceedsLimit(int bytes, int maxMb) {
    final maxBytes = maxMb * 1024 * 1024;
    return bytes > maxBytes;
  }
}