import 'dart:typed_data';

/// Stub implementation of ImagePickerWeb for non-web platforms
class ImagePickerWeb {
  /// Returns null when called on non-web platforms
  static Future<Uint8List?> getImageAsBytes() async {
    return null;
  }
} 