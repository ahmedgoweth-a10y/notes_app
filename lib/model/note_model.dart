class Note {
  final String id;
  final String title;
  final String text;
  final String createdAt;
  final bool isHidden;
  final bool isImage; // حقل جديد يميّز الملاحظة كصورة

  Note({
    required this.id,
    required this.title,
    required this.text,
    required this.createdAt,
    this.isHidden = false,
    this.isImage = false,
  });

  Note copyWith({
    String? id,
    String? title,
    String? text,
    String? createdAt,
    bool? isHidden,
    bool? isImage,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      isHidden: isHidden ?? this.isHidden,
      isImage: isImage ?? this.isImage,
    );
  }

  // تحويل من خريطة (من Firestore)
  factory Note.fromMap(String id, Map<String, dynamic> map) {
    return Note(
      id: id,
      title: (map['title'] ?? '').toString(),
      text: (map['body'] ?? map['text'] ?? '').toString(),
      createdAt: (map['createdAt'] is String)
          ? map['createdAt']
          : (map['createdAt'] != null ? (map['createdAt'].toDate().toIso8601String()) : ''),
      isHidden: (map['isHidden'] ?? false) as bool,
      isImage: (map['isImage'] ?? false) as bool,
    );
  }

  // تحويل إلى خريطة لحفظها في Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': text,
      'createdAt': createdAt,
      'isHidden': isHidden,
      'isImage': isImage,
    };
  }
}
