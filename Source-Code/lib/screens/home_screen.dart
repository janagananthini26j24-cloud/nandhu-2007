import 'package:material_ui/material_ui.dart';

import '../data/civic_catalog.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/service_detail_sheet.dart';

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
    final activePlans = controller.activePlans;
    final upcoming = controller.upcomingPlans;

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
          if (controller.isLoggedIn)
            IconButton(
              tooltip: 'Sign out (${controller.userEmail})',
              onPressed: controller.signOut,
              icon: const Icon(Icons.logout_rounded),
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
                  'Civic Services Planner',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.85),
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
                        label: 'Doc Readiness',
                        value: '$readinessPercent%',
                        onPrimary: scheme.onPrimary,
                      ),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Missing Docs',
                        value: '${controller.missingDocCount}',
                        onPrimary: scheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: controller.readinessRatio,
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
                        onPressed: () => onNavigateTab(3),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quick Life Events',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: CivicCatalog.services.take(4).map((service) {
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => showServiceDetailSheet(
                    context: context,
                    service: service,
                    controller: controller,
                    onOpenPlansTab: () => onNavigateTab(2),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          service.category.icon,
                          color: scheme.primary,
                          size: 22,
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
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Upcoming Deadlines',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (activePlans.isNotEmpty)
                TextButton(
                  onPressed: () => onNavigateTab(2),
                  child: const Text('My Plans'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 32,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No scheduled deadlines yet',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pick a government service or add a target date in My Plans.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...upcoming.take(3).map((plan) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      plan.category.icon,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    plan.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${formatRelativeDays(plan.targetDate!)} • ${formatShortDate(plan.targetDate!)}',
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: plan.progress,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ],
                  ),
                  trailing: Text(
                    '${plan.completedCount}/${plan.steps.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => onNavigateTab(2),
                ),
              );
            }),
        ],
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
          style: theme.textTheme.headlineSmall?.copyWith(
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
