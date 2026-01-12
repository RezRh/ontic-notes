/// Version History Model for Ontic Notes
/// Tracks previous versions of notes for undo/diff functionality.

class NoteVersion {
  final String id;
  final String noteId;
  final int versionNumber;
  final String title;
  final String content;
  final DateTime timestamp;

  NoteVersion({
    required this.id,
    required this.noteId,
    required this.versionNumber,
    required this.title,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'noteId': noteId,
      'versionNumber': versionNumber,
      'title': title,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory NoteVersion.fromMap(Map<String, dynamic> map) {
    return NoteVersion(
      id: map['id'],
      noteId: map['noteId'],
      versionNumber: map['versionNumber'],
      title: map['title'],
      content: map['content'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
