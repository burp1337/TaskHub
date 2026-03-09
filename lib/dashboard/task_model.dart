/// Represents a task in the Mini TaskHub application.
///
/// Maps directly to the `tasks` table in Supabase:
/// ```sql
/// CREATE TABLE tasks (
///   id         UUID DEFAULT gen_random_uuid() PRIMARY KEY,
///   user_id    UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
///   title      TEXT NOT NULL,
///   is_completed BOOLEAN DEFAULT FALSE NOT NULL,
///   created_at TIMESTAMPTZ DEFAULT now() NOT NULL
/// );
/// ```
class Task {
  const Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.isCompleted,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  /// Deserializes a JSON map from Supabase into a [Task] instance.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Serializes this [Task] to a JSON map suitable for Supabase inserts.
  ///
  /// Omits `id` and `created_at` since the DB generates them.
  Map<String, dynamic> toJson() {
    return {'user_id': userId, 'title': title, 'is_completed': isCompleted};
  }

  /// Creates a copy of this task with optional overrides.
  Task copyWith({
    String? id,
    String? userId,
    String? title,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Task(id: $id, title: $title, isCompleted: $isCompleted)';
}
