enum CompressionLevel {
  high,
  balanced,
  small;

  int get targetDpi {
    return switch (this) {
      CompressionLevel.high => 300,
      CompressionLevel.balanced => 150,
      CompressionLevel.small => 72,
    };
  }

  String get label {
    return switch (this) {
      CompressionLevel.high => 'High Quality',
      CompressionLevel.balanced => 'Balanced',
      CompressionLevel.small => 'Smallest Size',
    };
  }
}
