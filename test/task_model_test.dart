import 'package:flutter_test/flutter_test.dart';

import 'package:taskmanager/dashboard/task_model.dart';

void main() {
  group('Task model', () {
    final sampleJson = {
      'id': '123e4567-e89b-12d3-a456-426614174000',
      'user_id': 'user-abc-123',
      'title': 'Buy groceries',
      'is_completed': false,
      'created_at': '2026-03-09T10:00:00.000Z',
    };

    test('fromJson correctly parses a valid JSON map', () {
      final task = Task.fromJson(sampleJson);

      expect(task.id, '123e4567-e89b-12d3-a456-426614174000');
      expect(task.userId, 'user-abc-123');
      expect(task.title, 'Buy groceries');
      expect(task.isCompleted, false);
      expect(task.createdAt, DateTime.utc(2026, 3, 9, 10));
    });

    test('fromJson defaults isCompleted to false when null', () {
      final jsonWithNull = Map<String, dynamic>.from(sampleJson)
        ..['is_completed'] = null;

      final task = Task.fromJson(jsonWithNull);
      expect(task.isCompleted, false);
    });

    test('toJson produces correct map for Supabase insert', () {
      final task = Task.fromJson(sampleJson);
      final json = task.toJson();

      expect(json, {
        'user_id': 'user-abc-123',
        'title': 'Buy groceries',
        'is_completed': false,
      });

      // Should NOT contain generated fields
      expect(json.containsKey('id'), false);
      expect(json.containsKey('created_at'), false);
    });

    test('copyWith creates a new instance with overridden fields', () {
      final task = Task.fromJson(sampleJson);
      final completed = task.copyWith(isCompleted: true);

      expect(completed.isCompleted, true);
      expect(completed.title, task.title); // unchanged
      expect(completed.id, task.id); // unchanged

      // Original should be unmodified
      expect(task.isCompleted, false);
    });

    test('copyWith with no arguments returns identical values', () {
      final task = Task.fromJson(sampleJson);
      final copy = task.copyWith();

      expect(copy.id, task.id);
      expect(copy.userId, task.userId);
      expect(copy.title, task.title);
      expect(copy.isCompleted, task.isCompleted);
      expect(copy.createdAt, task.createdAt);
    });

    test('equality is based on id', () {
      final task1 = Task.fromJson(sampleJson);
      final task2 = Task.fromJson(sampleJson);

      expect(task1, equals(task2));
      expect(task1.hashCode, task2.hashCode);
    });

    test('different ids mean inequality', () {
      final task1 = Task.fromJson(sampleJson);
      final differentJson = Map<String, dynamic>.from(sampleJson)
        ..['id'] = 'different-id';
      final task2 = Task.fromJson(differentJson);

      expect(task1, isNot(equals(task2)));
    });

    test('toString returns readable representation', () {
      final task = Task.fromJson(sampleJson);
      expect(
        task.toString(),
        'Task(id: 123e4567-e89b-12d3-a456-426614174000, title: Buy groceries, isCompleted: false)',
      );
    });
  });
}
