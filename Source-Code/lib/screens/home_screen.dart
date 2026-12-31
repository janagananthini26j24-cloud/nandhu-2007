import 'package:material_ui/material_ui.dart';

import '../data/civic_catalog.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import 'add_task_screen.dart';
import 'completed_tasks_screen.dart';
import 'help_screen.dart';
import 'profile_screen.dart';
import 'service_detail_screen.dart';
import 'upcoming_activities_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final CivoraController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final readinessPercent = (controller.readinessRatio * 100).round();
    final taskPercent = (controller.overallTaskProgress * 100).round();
    final activePlans = controller.activePlans;
    final upcomingTasks = controller.upcomingTasks;
    final completedTasks = controller.completedTasks;
    final greetingName = controller.userName?.trim();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.account_balance_outlined,
                color: scheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Civora',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Help & Guidance (English / தமிழ்)',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HelpScreen(),
              ),
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            tooltip: 'Task Reminders',
            onPressed: () => _showRemindersSheet(context),
            icon: Badge(
              isLabelVisible:
                  controller.remindersEnabled && controller.upcomingPlans.isNotEmpty,
              label: Text('${controller.upcomingPlans.length}'),
              child: Icon(
                controller.remindersEnabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Profile & Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(controller: controller),
              ),
            ),
            icon: const Icon(Icons.person_outline_rounded),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Appearance',
            icon: Icon(
              controller.themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : controller.themeMode == ThemeMode.light
                      ? Icons.light_mode_outlined
                      : Icons.brightness_auto_outlined,
            ),
            onSelected: controller.setThemeMode,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text('System theme'),
              ),
              PopupMenuItem(
                value: ThemeMode.light,
                child: Text('Light theme'),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: Text('Dark theme'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greetingName != null && greetingName.isNotEmpty
                      ? 'Welcome back, $greetingName'
                      : 'Civic Services Planner',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Stay ahead of paperwork, permits & renewals',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _HeroMetric(
                        label: 'Active Plans',
                        value: '${activePlans.length}',
                        onPrimary: scheme.onPrimary,
                      ),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Upcoming',
                        value: '${upcomingTasks.length}',
                        onPrimary: scheme.onPrimary,
                      ),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Completed',
                        value: '${completedTasks.length}',
                        onPrimary: scheme.onPrimary,
                      ),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Doc Ready',
                        value: '$readinessPercent%',
                        onPrimary: scheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Task Completion',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$taskPercent% (${controller.completedActiveTaskCount}/${controller.totalActiveTaskCount})',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: controller.overallTaskProgress,
                    minHeight: 8,
                    backgroundColor: scheme.onPrimary.withValues(alpha: 0.22),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => onNavigateTab(1),
                        icon: const Icon(Icons.explore_outlined),
                        label: const Text('Browse Services'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onNavigateTab(4),
                        icon: Icon(Icons.folder_outlined, color: scheme.onPrimary),
                        label: Text(
                          'Doc Vault',
                          style: TextStyle(color: scheme.onPrimary),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: scheme.onPrimary.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionHeader(
            title: 'Government Services',
            actionLabel: 'See all',
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 4 : 2;
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.5,
                children: CivicCatalog.services.take(4).map((service) {
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ServiceDetailScreen(
                            service: service,
                            controller: controller,
                            onOpenPlansTab: () => onNavigateTab(2),
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    service.category.icon,
                                    color: scheme.primary,
                                    size: 18,
                                  ),
                                ),
                                Text(
                                  service.processingTime.split(' ').first,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              service.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                'Upcoming Tasks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        UpcomingActivitiesScreen(controller: controller),
                  ),
                ),
                child: const Text('View All'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AddTaskScreen(controller: controller),
                  ),
                ),
                child: const Text('+ Add Task'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (upcomingTasks.isEmpty)
            const _EmptyDashboardCard(
              icon: Icons.task_alt_outlined,
              title: 'All upcoming tasks complete',
              subtitle: 'Add a government service or custom plan to track new tasks.',
            )
          else
            Card(
              child: Column(
                children: upcomingTasks.take(4).map((entry) {
                  final dateLabel = entry.plan.targetDate != null
                      ? ' • ${formatRelativeDays(entry.plan.targetDate!)}'
                      : '';
                  return CheckboxListTile(
                    value: entry.step.isCompleted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) => controller.togglePlanStep(
                      entry.plan.id,
                      entry.step.id,
                    ),
                    title: Text(
                      entry.step.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${entry.plan.title}$dateLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 22),
          _SectionHeader(
            title: 'Completed Tasks',
            actionLabel: 'View All',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CompletedTasksScreen(controller: controller),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (completedTasks.isEmpty)
            const _EmptyDashboardCard(
              icon: Icons.check_circle_outline,
              title: 'No completed tasks yet',
              subtitle: 'Check off steps as you complete applications and errands.',
            )
          else
            Card(
              child: Column(
                children: completedTasks.take(4).map((entry) {
                  return CheckboxListTile(
                    value: entry.step.isCompleted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) => controller.togglePlanStep(
                      entry.plan.id,
                      entry.step.id,
                    ),
                    title: Text(
                      entry.step.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Text(
                      entry.plan.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showRemindersSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            final upcoming = controller.upcomingPlans;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Task Reminders',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Local task notifications'),
                    subtitle: const Text(
                      'Remind me before upcoming government service due dates',
                    ),
                    value: controller.remindersEnabled,
                    onChanged: controller.setRemindersEnabled,
                  ),
                  if (controller.remindersEnabled) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Remind me',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment<int>(value: 0, label: Text('Due day')),
                        ButtonSegment<int>(value: 1, label: Text('1 day prior')),
                        ButtonSegment<int>(value: 3, label: Text('3 days prior')),
                      ],
                      selected: {controller.reminderLeadDays},
                      onSelectionChanged: (val) =>
                          controller.setReminderLeadDays(val.first),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Scheduled Reminders (${upcoming.length})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (upcoming.isEmpty)
                      Text(
                        'Add a target date to any plan or task to schedule a local reminder.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...upcoming.take(3).map(
                            (plan) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              leading: Icon(
                                plan.category.icon,
                                color: scheme.primary,
                              ),
                              title: Text(plan.title),
                              subtitle: Text(
                                '${formatShortDate(plan.targetDate!)} (${formatRelativeDays(plan.targetDate!)})',
                              ),
                            ),
                          ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await controller.sendTestReminder();
                        if (!context.mounted) return;
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Test reminder notification sent'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Send Test Notification'),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _EmptyDashboardCard extends StatelessWidget {
  const _EmptyDashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(icon, size: 32, color: scheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.onPrimary,
  });

  final String label;
  final String value;
  final Color onPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: onPrimary.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}
