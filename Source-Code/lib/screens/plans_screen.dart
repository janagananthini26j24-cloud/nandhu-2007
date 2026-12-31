import 'package:material_ui/material_ui.dart';

import '../models/gov_service.dart';
import '../models/service_plan.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/status_badge.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key, required this.controller});

  final CivoraController controller;

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plans = _showArchived
        ? widget.controller.archivedPlans
        : widget.controller.activePlans;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Service Plans',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateCustomPlanDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Custom Plan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment<bool>(
                  value: false,
                  label: Text('Active (${widget.controller.activePlans.length})'),
                  icon: const Icon(Icons.pending_actions_outlined),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label:
                      Text('Archived (${widget.controller.archivedPlans.length})'),
                  icon: const Icon(Icons.inventory_2_outlined),
                ),
              ],
              selected: {_showArchived},
              onSelectionChanged: (values) {
                setState(() => _showArchived = values.first);
              },
            ),
          ),
          Expanded(
            child: plans.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showArchived
                                ? Icons.inventory_2_outlined
                                : Icons.assignment_outlined,
                            size: 44,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _showArchived
                                ? 'No archived plans'
                                : 'No active service plans',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _showArchived
                                ? 'Completed or archived plans will appear here.'
                                : 'Add a service from the Services tab or tap Custom Plan.',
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: plans.length,
                    itemBuilder: (context, index) {
                      final plan = plans[index];
                      return _PlanCard(
                        plan: plan,
                        controller: widget.controller,
                        onEditSchedule: () => _showEditScheduleDialog(context, plan),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditScheduleDialog(
    BuildContext context,
    ServicePlan plan,
  ) async {
    DateTime? selectedDate = plan.targetDate;
    final noteController = TextEditingController(text: plan.appointmentNote);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Schedule & Note'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate ??
                                  DateTime.now().add(const Duration(days: 7)),
                              firstDate: DateTime(2024),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 1095)),
                            );
                            if (picked != null) {
                              setDialogState(() => selectedDate = picked);
                            }
                          },
                          icon: const Icon(Icons.event_outlined),
                          label: Text(
                            selectedDate == null
                                ? 'Set target date'
                                : formatShortDate(selectedDate!),
                          ),
                        ),
                      ),
                      if (selectedDate != null)
                        IconButton(
                          tooltip: 'Clear date',
                          onPressed: () =>
                              setDialogState(() => selectedDate = null),
                          icon: const Icon(Icons.clear),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Appointment / Office Note',
                      hintText: 'e.g., Bring two signed copies',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    await widget.controller.updatePlanDetails(
                      plan.id,
                      targetDate: selectedDate,
                      clearTargetDate: selectedDate == null,
                      appointmentNote: noteController.text.trim(),
                    );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    noteController.dispose();
  }

  Future<void> _showCreateCustomPlanDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final agencyController = TextEditingController();
    final stepsController = TextEditingController(
      text: 'Gather required IDs\nSubmit application\nConfirm receipt',
    );
    var category = ServiceCategory.identity;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create Custom Service Plan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Service title',
                        hintText: 'e.g., Municipal Parking Permit',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: agencyController,
                      decoration: const InputDecoration(
                        labelText: 'Department / Agency',
                        hintText: 'e.g., City Transportation Office',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ServiceCategory>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ServiceCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => category = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: stepsController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Steps (one per line)',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty) return;
                    final lines = stepsController.text.split('\n');
                    await widget.controller.addCustomPlan(
                      title: titleController.text,
                      agency: agencyController.text,
                      category: category,
                      steps: lines,
                    );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    agencyController.dispose();
    stepsController.dispose();
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.controller,
    required this.onEditSchedule,
  });

  final ServicePlan plan;
  final CivoraController controller;
  final VoidCallback onEditSchedule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    plan.category.icon,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        plan.agency,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'schedule') onEditSchedule();
                    if (action == 'archive') controller.toggleArchivePlan(plan.id);
                    if (action == 'delete') controller.deletePlan(plan.id);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'schedule',
                      child: Text('Edit date & note'),
                    ),
                    PopupMenuItem(
                      value: 'archive',
                      child: Text(plan.isArchived ? 'Restore plan' : 'Archive plan'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete plan'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: plan.progress,
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${plan.completedCount}/${plan.steps.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (plan.targetDate != null || plan.appointmentNote.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (plan.targetDate != null)
                      Row(
                        children: [
                          Icon(Icons.event, size: 15, color: scheme.primary),
                          const SizedBox(width: 6),
                          Text(
                            '${formatShortDate(plan.targetDate!)} (${formatRelativeDays(plan.targetDate!)})',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    if (plan.appointmentNote.isNotEmpty) ...[
                      if (plan.targetDate != null) const SizedBox(height: 4),
                      Text(
                        plan.appointmentNote,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (plan.requiredDocIds.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: plan.requiredDocIds.map((docId) {
                  final doc = controller.docById(docId);
                  if (doc == null) return const SizedBox.shrink();
                  return StatusBadge(
                    label: doc.name,
                    color: doc.status.name == 'ready'
                        ? const Color(0xFF15803D)
                        : doc.status.name == 'expiringSoon'
                            ? const Color(0xFFD97706)
                            : const Color(0xFFB91C1C),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 8),
            ...plan.steps.map((step) {
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: step.isCompleted,
                onChanged: (_) => controller.togglePlanStep(plan.id, step.id),
                title: Text(
                  step.title,
                  style: TextStyle(
                    decoration:
                        step.isCompleted ? TextDecoration.lineThrough : null,
                    color: step.isCompleted ? scheme.onSurfaceVariant : null,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
