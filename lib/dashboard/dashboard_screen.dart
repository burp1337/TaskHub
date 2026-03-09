import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/colors.dart';
import '../app/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/validators.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import 'task_tile.dart';

/// Main dashboard screen displaying the user's tasks.
///
/// Features:
/// - Greeting header with user name
/// - Task statistics (total, completed, pending)
/// - Scrollable task list with [TaskTile] widgets
/// - FAB to add new tasks via bottom sheet
/// - Pull-to-refresh support
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();

    // Fetch tasks and subscribe to realtime updates after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskProvider = context.read<TaskProvider>();
      taskProvider.fetchTasks();
      taskProvider.subscribeToRealtime();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Log Out',
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<TaskProvider>().clear();
      await context.read<AuthProvider>().signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  void _showAddTaskSheet() {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Handle ──────────────────────────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).hintColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Create New Task',
                  style: Theme.of(
                    ctx,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                AppTextField(
                  controller: controller,
                  hintText: 'What needs to be done?',
                  label: 'Task Title',
                  prefixIcon: Icons.task_outlined,
                  textInputAction: TextInputAction.done,
                  validator: Validators.taskTitle,
                  onFieldSubmitted: (_) {
                    if (formKey.currentState!.validate()) {
                      _addTask(controller.text, ctx);
                    }
                  },
                ),
                const SizedBox(height: 24),

                AppButton(
                  label: 'Add Task',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      _addTask(controller.text, ctx);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditTaskSheet(String taskId, String currentTitle) {
    final controller = TextEditingController(text: currentTitle);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textHint,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Edit Task',
                  style: Theme.of(
                    ctx,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                AppTextField(
                  controller: controller,
                  hintText: 'Task title',
                  label: 'Task Title',
                  prefixIcon: Icons.edit_outlined,
                  textInputAction: TextInputAction.done,
                  validator: Validators.taskTitle,
                  onFieldSubmitted: (_) {
                    if (formKey.currentState!.validate()) {
                      _editTask(taskId, controller.text, ctx);
                    }
                  },
                ),
                const SizedBox(height: 24),

                AppButton(
                  label: 'Save Changes',
                  icon: Icons.check_rounded,
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      _editTask(taskId, controller.text, ctx);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addTask(String title, BuildContext sheetContext) async {
    final navigator = Navigator.of(sheetContext);
    final success = await context.read<TaskProvider>().addTask(title);
    if (success && mounted) {
      navigator.pop();
      _showSnackBar('Task added successfully!');
    }
  }

  Future<void> _editTask(
    String taskId,
    String newTitle,
    BuildContext sheetContext,
  ) async {
    final navigator = Navigator.of(sheetContext);
    final success = await context.read<TaskProvider>().editTask(
      taskId,
      newTitle,
    );
    if (success && mounted) {
      navigator.pop();
      _showSnackBar('Task updated!');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────
              _buildHeader(authProvider),

              // ── Stats ───────────────────────────────────────────────
              _buildStats(),

              // ── Task List ───────────────────────────────────────────
              Expanded(child: _buildTaskList()),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _buildHeader(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 16, 8),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                authProvider.displayName[0].toUpperCase(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Greeting
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
                Text(
                  authProvider.displayName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Theme toggle
          Consumer<ThemeProvider>(
            builder: (_, themeProvider, __) => IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => RotationTransition(
                  turns: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(
                  themeProvider.isDarkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  key: ValueKey(themeProvider.isDarkMode),
                  color: AppColors.accent,
                  size: 22,
                ),
              ),
              onPressed: themeProvider.toggleTheme,
              tooltip: themeProvider.isDarkMode
                  ? 'Switch to light mode'
                  : 'Switch to dark mode',
            ),
          ),

          // Logout
          IconButton(
            icon: Icon(
              Icons.logout_rounded,
              color:
                  Theme.of(context).textTheme.bodySmall?.color ??
                  AppColors.textSecondary,
            ),
            onPressed: _handleLogout,
            tooltip: 'Log out',
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Consumer<TaskProvider>(
      builder: (_, taskProvider, __) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
          child: Row(
            children: [
              _StatCard(
                label: 'Total',
                count: taskProvider.totalTasks,
                color: AppColors.accent,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Completed',
                count: taskProvider.completedTasks,
                color: AppColors.success,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Pending',
                count: taskProvider.pendingTasks,
                color: AppColors.error,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTaskList() {
    return Consumer<TaskProvider>(
      builder: (_, taskProvider, __) {
        if (taskProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          );
        }

        if (taskProvider.tasks.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          color: AppColors.accent,
          backgroundColor: Theme.of(context).colorScheme.surface,
          onRefresh: () => taskProvider.fetchTasks(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
            itemCount: taskProvider.tasks.length,
            itemBuilder: (_, index) {
              final task = taskProvider.tasks[index];
              return TaskTile(
                task: task,
                animationIndex: index,
                onToggle: () => taskProvider.toggleTask(task.id),
                onDelete: () async {
                  final success = await taskProvider.deleteTask(task.id);
                  if (success && mounted) {
                    _showSnackBar('Task deleted');
                  }
                },
                onEdit: () => _showEditTaskSheet(task.id, task.title),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 80,
            color: Theme.of(context).hintColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the button below to add your first task',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small stat card for the dashboard header area.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: count),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => Text(
                '$value',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
