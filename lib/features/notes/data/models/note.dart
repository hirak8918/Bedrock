import 'package:uuid/uuid.dart';

/// Note model for the Bedrock application
///
/// Represents a user's note with title, content, and metadata.
class Note {
  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a new note with generated UUID and timestamps
  factory Note.create({
    required String title,
    required String content,
    bool isPinned = false,
  }) {
    final now = DateTime.now();
    return Note(
      id: const Uuid().v4(),
      title: title,
      content: content,
      isPinned: isPinned,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Create an empty note for new note creation
  factory Note.empty() {
    final now = DateTime.now();
    return Note(
      id: const Uuid().v4(),
      title: '',
      content: '',
      isPinned: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Create a copy with updated fields
  Note copyWith({
    String? id,
    String? title,
    String? content,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'is_pinned': isPinned ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create from database map
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      isPinned: (map['is_pinned'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Check if the note is empty (no meaningful content)
  bool get isEmpty => title.trim().isEmpty && content.trim().isEmpty;

  /// Check if the note has content
  bool get isNotEmpty => !isEmpty;

  /// Get a preview of the content for display in lists
  String get contentPreview {
    if (content.isEmpty) return '';
    final preview = content.replaceAll('\n', ' ').trim();
    if (preview.length <= 150) return preview;
    return '${preview.substring(0, 147)}...';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Note &&
        other.id == id &&
        other.title == title &&
        other.content == content &&
        other.isPinned == isPinned;
  }

  @override
  int get hashCode => Object.hash(id, title, content, isPinned);

  @override
  String toString() {
    return 'Note(id: $id, title: $title, isPinned: $isPinned)';
  }
}
