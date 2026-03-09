import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../dashboard/task_model.dart';
import '../services/supabase_service.dart';

/// Manages the task list state, CRUD operations, and realtime subscription.
///
/// All database operations go through [SupabaseService] and the provider
/// notifies listeners so that the UI stays in sync with the data.
/// Subscribes to Supabase Realtime for live updates across devices.
class TaskProvider extends ChangeNotifier {
  final _supabase = SupabaseService.instance;

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  RealtimeChannel? _realtimeChannel;

  // ── Getters ───────────────────────────────────────────────────────────────

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => totalTasks - completedTasks;

  // ── Realtime ──────────────────────────────────────────────────────────────

  /// Subscribes to realtime changes on the `tasks` table for the current user.
  void subscribeToRealtime() {
    final userId = _supabase.currentUser?.id;
    if (userId == null) return;

    _realtimeChannel?.unsubscribe();

    _realtimeChannel = _supabase.client
        .channel('tasks_realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'tasks',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) => _handleRealtimeEvent(payload),
        )
        .subscribe();
  }

  /// Handles incoming realtime events and updates the local task list.
  void _handleRealtimeEvent(PostgresChangePayload payload) {
    final newRecord = payload.newRecord;
    final oldRecord = payload.oldRecord;

    switch (payload.eventType) {
      case PostgresChangeEvent.insert:
        if (newRecord.isNotEmpty) {
          final task = Task.fromJson(newRecord);
          // Avoid duplicates if we already added it optimistically.
          if (!_tasks.any((t) => t.id == task.id)) {
            _tasks.insert(0, task);
            notifyListeners();
          }
        }
        break;

      case PostgresChangeEvent.update:
        if (newRecord.isNotEmpty) {
          final updated = Task.fromJson(newRecord);
          final index = _tasks.indexWhere((t) => t.id == updated.id);
          if (index != -1) {
            _tasks[index] = updated;
            notifyListeners();
          }
        }
        break;

      case PostgresChangeEvent.delete:
        if (oldRecord.isNotEmpty) {
          final deletedId = oldRecord['id'] as String?;
          if (deletedId != null) {
            _tasks.removeWhere((t) => t.id == deletedId);
            notifyListeners();
          }
        }
        break;

      default:
        break;
    }
  }

  /// Unsubscribes from realtime updates.
  void unsubscribeFromRealtime() {
    _realtimeChannel?.unsubscribe();
    _realtimeChannel = null;
  }

  // ── Fetch ─────────────────────────────────────────────────────────────────

  /// Fetches all tasks for the currently authenticated user.
  Future<void> fetchTasks() async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) return;

    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _supabase.tasksTable
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      _tasks = (response as List)
          .map((json) => Task.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _errorMessage = 'Failed to load tasks. Please try again.';
    }

    _setLoading(false);
  }

  // ── Add ───────────────────────────────────────────────────────────────────

  /// Creates a new task with the given [title].
  Future<bool> addTask(String title) async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) return false;

    _errorMessage = null;

    try {
      final response = await _supabase.tasksTable
          .insert({
            'user_id': userId,
            'title': title.trim(),
            'is_completed': false,
          })
          .select()
          .single();

      final newTask = Task.fromJson(response);
      _tasks.insert(0, newTask);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add task. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  /// Deletes the task with the given [taskId].
  Future<bool> deleteTask(String taskId) async {
    _errorMessage = null;

    try {
      await _supabase.tasksTable.delete().eq('id', taskId);
      _tasks.removeWhere((t) => t.id == taskId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete task. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // ── Toggle ────────────────────────────────────────────────────────────────

  /// Toggles the completion status of the task with the given [taskId].
  Future<void> toggleTask(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);

    // Optimistic update
    _tasks[index] = updatedTask;
    notifyListeners();

    try {
      await _supabase.tasksTable
          .update({'is_completed': updatedTask.isCompleted})
          .eq('id', taskId);
    } catch (e) {
      // Revert on failure
      _tasks[index] = task;
      _errorMessage = 'Failed to update task.';
      notifyListeners();
    }
  }

  // ── Edit ──────────────────────────────────────────────────────────────────

  /// Updates the title of the task with the given [taskId].
  Future<bool> editTask(String taskId, String newTitle) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return false;

    _errorMessage = null;

    try {
      await _supabase.tasksTable
          .update({'title': newTitle.trim()})
          .eq('id', taskId);

      _tasks[index] = _tasks[index].copyWith(title: newTitle.trim());
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to edit task.';
      notifyListeners();
      return false;
    }
  }

  /// Clears all state and unsubscribes from realtime (used on logout).
  void clear() {
    unsubscribeFromRealtime();
    _tasks = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    unsubscribeFromRealtime();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
