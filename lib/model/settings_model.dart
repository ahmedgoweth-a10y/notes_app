import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsModel {
  final String id;
  final String userId;
  final String theme;
  final String language;
  final String pinCode;

  SettingsModel({
    required this.id,
    required this.userId,
    required this.theme,
    required this.language,
    required this.pinCode,
  });

  Map<String, dynamic> toMap({bool includeId = false}) {
    final map = {
      'userId': userId,
      'theme': theme,
      'language': language,
      'pinCode': pinCode,
    };
    if (includeId) map['id'] = id;
    return map;
  }

  factory SettingsModel.fromMap(Map<String, dynamic>? map, {String? docId}) {
    final m = map ?? {};
    return SettingsModel(
      id: docId ?? (m['id']?.toString() ?? ''),
      userId: (m['userId'] ?? '').toString(),
      theme: (m['theme'] ?? 'light').toString(),
      language: (m['language'] ?? 'ar').toString(),
      pinCode: (m['pinCode'] ?? '').toString(),
    );
  }

  factory SettingsModel.fromSnapshot(DocumentSnapshot snap) {
    return SettingsModel.fromMap(snap.data() as Map<String, dynamic>?, docId: snap.id);
  }

  SettingsModel copyWith({
    String? id,
    String? userId,
    String? theme,
    String? language,
    String? pinCode,
  }) {
    return SettingsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      theme: theme ?? this.theme,
      language: language ?? this.language,
      pinCode: pinCode ?? this.pinCode,
    );
  }
}
