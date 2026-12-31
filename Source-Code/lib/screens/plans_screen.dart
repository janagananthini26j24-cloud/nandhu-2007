import 'package:material_ui/material_ui.dart';

import '../data/civic_catalog.dart';
import '../models/gov_service.dart';
import '../models/service_plan.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/status_badge.dart';
import 'add_task_screen.dart';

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
          'Service Planner',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AddTaskScreen(controller: widget.controller),
              ),
            ),
            icon: const Icon(Icons.add_task_outlined),
            label: const Text('Add Task'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreatePlanSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New Plan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Overall Task Progress',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${(widget.controller.overallTaskProgress * 100).round()}% (${widget.controller.completedActiveTaskCount}/${widget.controller.totalActiveTaskCount})',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: widget.controller.overallTaskProgress,
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment<bool>(
                  value: false,
                  label:
                      Text('Active (${widget.controller.activePlans.length})'),
                  icon: const Icon(Icons.pending_actions_outlined),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label: Text(
                      'Archived (${widget.controller.archivedPlans.length})'),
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
                                : 'Tap New Plan to pick a government service or create a custom plan.',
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
                        onEditSchedule: () =>
                            _showEditScheduleDialog(context, plan),
                        onAddStep: () => _showAddStepDialog(context, plan),
                        onEditStep: (step) =>
                            _showEditStepDialog(context, plan, step),
                        onDeleteStep: (step) =>
                            _confirmDeleteStep(context, plan, step),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddStepDialog(
    BuildContext context,
    ServicePlan plan,
  ) async {
    final stepController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Plan Step'),
          content: TextField(
            controller: stepController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Step description',
              hintText: 'e.g., Download acknowledgement receipt',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (stepController.text.trim().isEmpty) return;
                await widget.controller.addStepToPlan(
                  plan.id,
                  stepController.text,
                );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
    stepController.dispose();
  }

  Future<void> _showEditStepDialog(
    BuildContext context,
    ServicePlan plan,
    PlanStep step,
  ) async {
    final editController = TextEditingController(text: step.title);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: TextField(
            controller: editController,
            autofocus: true,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Task name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (editController.text.trim().isEmpty) return;
                await widget.controller.updatePlanStep(
                  plan.id,
                  step.id,
                  editController.text,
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
    editController.dispose();
  }

  Future<void> _confirmDeleteStep(
    BuildContext context,
    ServicePlan plan,
    PlanStep step,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task?'),
          content: Text('Remove "${step.title}" from ${plan.title}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await widget.controller.deletePlanStep(plan.id, step.id);
    }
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

  Future<void> _showCreatePlanSheet(BuildContext context) async {
    var useTemplate = true;
    GovService selectedService = CivicCatalog.services.first;
    DateTime? targetDate;
    final noteController = TextEditingController();
    final titleController = TextEditingController();
    final agencyController = TextEditingController();
    final stepsController = TextEditingController(
      text: 'Gather required IDs\nSubmit application\nConfirm receipt',
    );
    var category = ServiceCategory.identity;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create Service Plan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: true,
                        label: Text('Gov Service'),
                        icon: Icon(Icons.account_balance_outlined),
                      ),
                      ButtonSegment<bool>(
                        value: false,
                        label: Text('Custom Plan'),
                        icon: Icon(Icons.edit_note_outlined),
                      ),
                    ],
                    selected: {useTemplate},
                    onSelectionChanged: (val) {
                      setSheetState(() => useTemplate = val.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (useTemplate) ...[
                    DropdownButtonFormField<GovService>(
                      initialValue: selectedService,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select government service',
                      ),
                      items: CivicCatalog.services
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                s.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedService = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${selectedService.agency} • ${selectedService.steps.length} steps',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ] else ...[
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
                        if (val != null) setSheetState(() => category = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: stepsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Steps (one per line)',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: targetDate ??
                            DateTime.now().add(const Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) {
                        setSheetState(() => targetDate = picked);
                      }
                    },
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      targetDate == null
                          ? 'Pick target date (optional)'
                          : formatShortDate(targetDate!),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Office or appointment note (optional)',
                      hintText: 'e.g., Window 4, bring originals',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () async {
                      if (useTemplate) {
                        await widget.controller.addPlanFromService(
                          selectedService,
                          targetDate: targetDate,
                          appointmentNote: noteController.text,
                        );
                      } else {
                        if (titleController.text.trim().isEmpty) return;
                        await widget.controller.addCustomPlan(
                          title: titleController.text,
                          agency: agencyController.text,
                          category: category,
                          steps: stepsController.text.split('\n'),
                          targetDate: targetDate,
                          appointmentNote: noteController.text,
                        );
                      }
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    icon: const Icon(Icons.add_task_outlined),
                    label: const Text('Create Plan'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    noteController.dispose();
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
    required this.onAddStep,
    required this.onEditStep,
    required this.onDeleteStep,
  });

  final ServicePlan plan;
  final CivoraController controller;
  final VoidCallback onEditSchedule;
  final VoidCallback onAddStep;
  final ValueChanged<PlanStep> onEditStep;
  final ValueChanged<PlanStep> onDeleteStep;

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
                    if (action == 'add_step') onAddStep();
                    if (action == 'archive') controller.toggleArchivePlan(plan.id);
                    if (action == 'delete') controller.deletePlan(plan.id);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'schedule',
                      child: Text('Edit date & note'),
                    ),
                    const PopupMenuItem(
                      value: 'add_step',
                      child: Text('Add step'),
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
                  '${(plan.progress * 100).round()}% (${plan.completedCount}/${plan.steps.length})',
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
              return Row(
                children: [
                  Checkbox(
                    value: step.isCompleted,
                    onChanged: (_) =>
                        controller.togglePlanStep(plan.id, step.id),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.togglePlanStep(plan.id, step.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          step.title,
                          style: TextStyle(
                            decoration: step.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: step.isCompleted
                                ? scheme.onSurfaceVariant
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit task',
                    iconSize: 18,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onEditStep(step),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Delete task',
                    iconSize: 18,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onDeleteStep(step),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              );
            }),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddStep,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add step'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
