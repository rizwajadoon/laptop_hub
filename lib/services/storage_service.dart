import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads image bytes to Firebase Storage and returns the download URL.
  static Future<String?> uploadLaptopImage(Uint8List imageBytes, String fileName) async {
    try {
      final ref = _storage.ref().child('laptop_images/$fileName.jpg');
      final uploadTask = ref.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading image to Firebase Storage: $e');
      rethrow;
    }
  }
}
