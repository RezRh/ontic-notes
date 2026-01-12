import 'package:uuid/uuid.dart';

enum NoteType { text, checklist, canvas }

class Note {
  final String id;
  final String title;
  final String content;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isArchived;
  final bool isFavorite;
  final bool isDeleted;
  final bool isEncrypted; // For vault features
  final NoteType type;

  Note({
    String? id,
    this.title = '',
    this.content = '',
    this.tags = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isArchived = false,
    this.isFavorite = false,
    this.isDeleted = false,
    this.isEncrypted = false,
    this.type = NoteType.text,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Note copyWith({
    String? id,
    String? title,
    String? content,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isArchived,
    bool? isFavorite,
    bool? isDeleted,
    bool? isEncrypted,
    NoteType? type,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
      isFavorite: isFavorite ?? this.isFavorite,
      isDeleted: isDeleted ?? this.isDeleted,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isArchived': isArchived ? 1 : 0, // SQLite boolean
      'isFavorite': isFavorite ? 1 : 0,
      'isDeleted': isDeleted ? 1 : 0,
      'isEncrypted': isEncrypted ? 1 : 0,
      'type': type.index,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      tags:
          (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [], // Depending on how we store tags (JSON string or join table)
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isArchived: map['isArchived'] == 1,
      isFavorite: map['isFavorite'] == 1,
      isDeleted: map['isDeleted'] == 1,
      isEncrypted: map['isEncrypted'] == 1,
      type: NoteType.values[map['type'] ?? 0],
    );
  }
}
