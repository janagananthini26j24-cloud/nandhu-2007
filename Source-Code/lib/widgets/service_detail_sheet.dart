import 'package:material_ui/material_ui.dart';

import '../models/document_item.dart';
import '../models/gov_service.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import 'status_badge.dart';

Future<void> showServiceDetailSheet({
  required BuildContext context,
  required GovService service,
  required CivoraController controller,
  required VoidCallback onOpenPlansTab,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return _ServiceDetailSheet(
        service: service,
        controller: controller,
        onOpenPlansTab: onOpenPlansTab,
      );
    },
  );
}

class _ServiceDetailSheet extends StatefulWidget {
  const _ServiceDetailSheet({
    required this.service,
    required this.controller,
    required this.onOpenPlansTab,
  });

  final GovService service;
  final CivoraController controller;
  final VoidCallback onOpenPlansTab;

  @override
  State<_ServiceDetailSheet> createState() => _ServiceDetailSheetState();
}

class _ServiceDetailSheetState extends State<_ServiceDetailSheet> {
  DateTime? _targetDate;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final alreadyPlanned =
            widget.controller.isServicePlanned(widget.service.id);

        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(
                        widget.service.category.icon,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.service.category.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            widget.service.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.service.agency,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(
                      icon: Icons.schedule_outlined,
                      label: widget.service.processingTime,
                    ),
                    _InfoChip(
                      icon: Icons.payments_outlined,
                      label: widget.service.feeEstimate,
                    ),
                    _InfoChip(
                      icon: widget.service.isOnlineAvailable
                          ? Icons.language
                          : Icons.location_city_outlined,
                      label: widget.service.isOnlineAvailable
                          ? 'Online + In-Person'
                          : 'In-Person Required',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.service.summary,
                  style: theme.textTheme.bodyLarge,
                ),
                if (widget.service.tips.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 20,
                          color: scheme.secondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.service.tips,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Required Documents',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...widget.service.requiredDocIds.map((docId) {
                  final doc = widget.controller.docById(docId);
                  if (doc == null) return const SizedBox.shrink();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(doc.name),
                      subtitle: Text(doc.description, maxLines: 2),
                      trailing: StatusBadge.fromDocumentStatus(doc.status),
                      onTap: () {
                        final next = doc.status == DocumentStatus.ready
                            ? DocumentStatus.missing
                            : DocumentStatus.ready;
                        widget.controller.updateDocumentStatus(doc.id, next);
                      },
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Text(
                  'Action Roadmap (${widget.service.steps.length} steps)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < widget.service.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: scheme.primaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(widget.service.steps[i]),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                if (!alreadyPlanned) ...[
                  Text(
                    'Schedule Your Plan (Optional)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _targetDate ??
                                  DateTime.now().add(const Duration(days: 7)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 730)),
                            );
                            if (picked != null) {
                              setState(() => _targetDate = picked);
                            }
                          },
                          icon: const Icon(Icons.event_outlined),
                          label: Text(
                            _targetDate == null
                                ? 'Pick target date'
                                : formatShortDate(_targetDate!),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Office or appointment note',
                      hintText: 'e.g., City Hall Annex, Window 4',
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                FilledButton.icon(
                  onPressed: () async {
                    if (alreadyPlanned) {
                      Navigator.of(context).pop();
                      widget.onOpenPlansTab();
                      return;
                    }
                    await widget.controller.addPlanFromService(
                      widget.service,
                      targetDate: _targetDate,
                      appointmentNote: _noteController.text,
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added "${widget.service.title}" to My Plans'),
                      ),
                    );
                    widget.onOpenPlansTab();
                  },
                  icon: Icon(
                    alreadyPlanned
                        ? Icons.checklist_rtl
                        : Icons.add_task_outlined,
                  ),
                  label: Text(
                    alreadyPlanned
                        ? 'Already in My Plans — View'
                        : 'Add to My Plans',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
