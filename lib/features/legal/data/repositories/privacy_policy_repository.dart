import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class PrivacyPolicyRepository {
  final FirebaseFirestore _firestore;

  PrivacyPolicyRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<String?> watchPublishedPolicy() {
    return watchPublishedContent('privacy');
  }

  Stream<String?> watchPublishedContent(String documentId) {
    return _firestore
        .collection('settings')
        .doc(documentId)
        .snapshots()
        .map((snapshot) {
      final content = snapshot.data()?['content'];
      if (content is! String || content.trim().isEmpty) return null;
      return _extractText(content);
    });
  }

  String _extractText(String content) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is List) {
        final text = decoded
            .whereType<Map<String, dynamic>>()
            .map((operation) => operation['insert'])
            .whereType<String>()
            .join();
        if (text.isNotEmpty) return text;
      }
    } on FormatException {
      // The content may already be plain text.
    }
    return content;
  }
}
