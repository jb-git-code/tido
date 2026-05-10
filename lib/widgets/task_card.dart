import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../theme/card_styles.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  static const _radius = 28.0;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(task.date);
    final gradient = TaskCardStyles.gradientFor(task.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Slidable(
          key: ValueKey(task.id),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.28,
            dismissible: DismissiblePane(
              onDismissed: onDelete,
              closeOnCancel: true,
            ),
            children: [
              SlidableAction(
                onPressed: (_) => onDelete(),
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(_radius),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(_radius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.07),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: task.isCompleted ? 0.95 : 0.55),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onToggle,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              task.isCompleted ? Icons.check_rounded : Icons.circle_outlined,
                              color: task.isCompleted
                                  ? const Color(0xFF16A34A)
                                  : AppColors.textDark.withValues(alpha: 0.35),
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              task.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                    color: task.isCompleted
                                        ? AppColors.textDark.withValues(alpha: 0.45)
                                        : AppColors.textDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            if (task.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                task.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textDark.withValues(alpha: 0.55),
                                      height: 1.3,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        dateStr,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.textDark.withValues(alpha: 0.5),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
