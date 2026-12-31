import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/document_item.dart';
import '../models/gov_service.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/status_badge.dart';

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({
    super.key,
    required this.service,
    required this.controller,
    required this.onOpenPlansTab,
  });

  final GovService service;
  final CivoraController controller;
  final VoidCallback onOpenPlansTab;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  DateTime? _targetDate;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _openOfficialWebsite(BuildContext context) async {
    final uri = Uri.parse(widget.service.officialUrl);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open ${widget.service.officialUrl}'),
        ),
      );
    }
  }

  Future<void> _copyOfficialUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.service.officialUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${widget.service.officialUrl}'),
      ),
    );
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

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.service.category.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: scheme.primaryContainer,
                            child: Icon(
                              widget.service.category.icon,
                              color: scheme.onPrimaryContainer,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.service.title,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.service.agency,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                      const SizedBox(height: 14),
                      Text(
                        widget.service.summary,
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (widget.service.tips.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer
                                .withValues(alpha: 0.45),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _DetailSectionHeader(
                icon: Icons.public_rounded,
                title: 'Official Website',
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.service.officialPortalName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.service.officialUrl,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openOfficialWebsite(context),
                              icon: const Icon(Icons.open_in_new, size: 18),
                              label: const Text('Visit Portal'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: 'Copy official URL',
                            onPressed: () => _copyOfficialUrl(context),
                            icon: const Icon(Icons.copy_outlined, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _DetailSectionHeader(
                icon: Icons.verified_user_outlined,
                title: 'Eligibility',
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: widget.service.eligibility.map((criterion) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                criterion,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _DetailSectionHeader(
                icon: Icons.folder_copy_outlined,
                title: 'Required Documents',
                subtitle: 'Tap any document to toggle readiness',
              ),
              const SizedBox(height: 8),
              ...widget.service.requiredDocIds.map((docId) {
                final doc = widget.controller.docById(docId);
                if (doc == null) return const SizedBox.shrink();
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      doc.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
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
              _DetailSectionHeader(
                icon: Icons.format_list_numbered_rounded,
                title: 'Application Procedures',
                subtitle: '${widget.service.steps.length} steps',
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (var i = 0; i < widget.service.steps.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom:
                                i == widget.service.steps.length - 1 ? 0 : 12,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: scheme.primaryContainer,
                                child: Text(
                                  '${i + 1}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    widget.service.steps[i],
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (!alreadyPlanned) ...[
                Text(
                  'Schedule Your Plan (Optional)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _targetDate ??
                          DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 730)),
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
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Office or appointment note',
                    hintText: 'e.g., Seva Kendra Counter 2, 10:30 AM',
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
                      content:
                          Text('Added "${widget.service.title}" to My Plans'),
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
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSectionHeader extends StatelessWidget {
  const _DetailSectionHeader({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  Future<void> _openOfficialWebsite(BuildContext context) async {
    final uri = Uri.parse(widget.service.officialUrl);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open ${widget.service.officialUrl}'),
        ),
      );
    }
  }

  Future<void> _copyOfficialUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.service.officialUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${widget.service.officialUrl}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          const Spacer(),
          Text(
            subtitle!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  Future<void> _openOfficialWebsite(BuildContext context) async {
    final uri = Uri.parse(widget.service.officialUrl);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open ${widget.service.officialUrl}'),
        ),
      );
    }
  }

  Future<void> _copyOfficialUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.service.officialUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${widget.service.officialUrl}'),
      ),
    );
  }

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
