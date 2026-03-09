import 'package:flutter/material.dart';

import '../app/colors.dart';
import '../dashboard/task_model.dart';

/// A reusable card widget representing a single task.
///
/// Features:
/// - Animated checkbox toggle for completion status
/// - Swipe-to-delete via [Dismissible]
/// - Edit callback for inline title editing
/// - Subtle slide-in animation when first built
class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.onToggle,
    required this.onDelete,
    this.onEdit,
    this.animationIndex = 0,
    super.key,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

  /// Index used to stagger the slide-in animation.
  final int animationIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hintColor = theme.hintColor;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (animationIndex * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Dismissible(
        key: ValueKey(task.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(),
        background: _buildDismissBackground(),
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onEdit,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // ── Checkbox ────────────────────────────────────────
                  _AnimatedCheckbox(
                    isChecked: task.isCompleted,
                    onTap: onToggle,
                  ),
                  const SizedBox(width: 14),

                  // ── Title ───────────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: task.isCompleted
                                ? hintColor
                                : theme.colorScheme.onSurface,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: hintColor,
                            fontWeight: FontWeight.w500,
                          ),
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task.isCompleted ? 'Completed' : 'Pending',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: task.isCompleted
                                ? AppColors.success
                                : AppColors.accent,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Delete Button ──────────────────────────────────
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: hintColor,
                      size: 20,
                    ),
                    onPressed: onDelete,
                    tooltip: 'Delete task',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Icon(Icons.delete_rounded, color: AppColors.error, size: 28),
    );
  }
}

/// An animated circular checkbox with scale + color transition.
class _AnimatedCheckbox extends StatelessWidget {
  const _AnimatedCheckbox({required this.isChecked, required this.onTap});

  final bool isChecked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hintColor = Theme.of(context).hintColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: isChecked ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isChecked ? AppColors.accent : hintColor,
            width: 2,
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isChecked
              ? Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.onPrimary,
                  key: const ValueKey('checked'),
                )
              : const SizedBox.shrink(key: ValueKey('unchecked')),
        ),
      ),
    );
  }
}
