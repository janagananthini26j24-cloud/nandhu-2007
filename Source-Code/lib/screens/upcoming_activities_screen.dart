import 'package:material_ui/material_ui.dart';

import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/status_badge.dart';
import 'add_task_screen.dart';

class UpcomingActivitiesScreen extends StatelessWidget {
  const UpcomingActivitiesScreen({
    super.key,
    required this.controller,
  });

  final CivoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final tasks = controller.upcomingTasksSorted;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Upcoming Activities',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AddTaskScreen(controller: controller),
              ),
            ),
            icon: const Icon(Icons.add_task_outlined),
            label: const Text('Add Task'),
          ),
          body: tasks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.task_alt_rounded,
                          size: 48,
                          color: scheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'All caught up!',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You have no upcoming tasks. Tap Add Task to schedule one.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final entry = tasks[index];
                    final due = entry.plan.targetDate;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        leading: Checkbox(
                          value: entry.step.isCompleted,
                          onChanged: (_) => controller.togglePlanStep(
                            entry.plan.id,
                            entry.step.id,
                          ),
                        ),
                        title: Text(
                          entry.step.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.plan.title,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              if (due != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Due ${formatShortDate(due)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        trailing: _dueBadge(due, scheme),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _dueBadge(DateTime? due, ColorScheme scheme) {
    if (due == null) {
      return StatusBadge(
        label: 'No date',
        color: scheme.onSurfaceVariant,
      );
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(due.year, due.month, due.day);
    final diff = target.difference(today).inDays;

    if (diff < 0) {
      return const StatusBadge(
        label: 'Overdue',
        color: Color(0xFFB91C1C),
        icon: Icons.warning_amber_rounded,
      );
    }
    if (diff <= 2) {
      return StatusBadge(
        label: formatRelativeDays(due),
        color: const Color(0xFFD97706),
        icon: Icons.schedule,
      );
    }
    return StatusBadge(
      label: formatRelativeDays(due),
      color: const Color(0xFF0F4C81),
      icon: Icons.event_outlined,
    );
  }
}
