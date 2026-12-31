import 'package:material_ui/material_ui.dart';

import '../models/document_item.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/status_badge.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key, required this.controller});

  final CivoraController controller;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  DocumentStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final docs = widget.controller.documents.where((doc) {
      if (_filterStatus == null) return true;
      return doc.status == _filterStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Document Vault',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDocumentDialog(context),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('Add Document'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _VaultStat(
                      label: 'Ready',
                      count: widget.controller.readyDocCount,
                      color: const Color(0xFF15803D),
                    ),
                    _VaultStat(
                      label: 'Expiring',
                      count: widget.controller.expiringDocCount,
                      color: const Color(0xFFD97706),
                    ),
                    _VaultStat(
                      label: 'Missing',
                      count: widget.controller.missingDocCount,
                      color: const Color(0xFFB91C1C),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _filterStatus == null,
                    onSelected: (_) => setState(() => _filterStatus = null),
                  ),
                ),
                ...DocumentStatus.values.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _filterStatus == status,
                      onSelected: (_) => setState(() {
                        _filterStatus =
                            _filterStatus == status ? null : status;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      doc.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          doc.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (doc.expiryDate != null || doc.note.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            [
                              if (doc.expiryDate != null)
                                'Expires ${formatShortDate(doc.expiryDate!)}',
                              if (doc.note.isNotEmpty) doc.note,
                            ].join(' • '),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: StatusBadge.fromDocumentStatus(doc.status),
                    onTap: () => _showEditDocumentSheet(context, doc),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditDocumentSheet(
    BuildContext context,
    DocumentItem doc,
  ) async {
    var status = doc.status;
    DateTime? expiryDate = doc.expiryDate;
    final noteController = TextEditingController(text: doc.note);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(doc.description),
                  const SizedBox(height: 16),
                  Text(
                    'Document Status',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<DocumentStatus>(
                    segments: DocumentStatus.values
                        .map(
                          (s) => ButtonSegment(
                            value: s,
                            label: Text(s.label),
                          ),
                        )
                        .toList(),
                    selected: {status},
                    onSelectionChanged: (val) {
                      setSheetState(() => status = val.first);
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: expiryDate ??
                                  DateTime.now().add(const Duration(days: 180)),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 3650)),
                            );
                            if (picked != null) {
                              setSheetState(() => expiryDate = picked);
                            }
                          },
                          icon: const Icon(Icons.event_outlined),
                          label: Text(
                            expiryDate == null
                                ? 'Add expiry date (optional)'
                                : 'Expires ${formatShortDate(expiryDate!)}',
                          ),
                        ),
                      ),
                      if (expiryDate != null)
                        IconButton(
                          onPressed: () =>
                              setSheetState(() => expiryDate = null),
                          icon: const Icon(Icons.clear),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Personal location / reference note',
                      hintText: 'e.g., Blue folder in study desk',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      await widget.controller.updateDocumentStatus(
                        doc.id,
                        status,
                        expiryDate: expiryDate,
                        clearExpiryDate: expiryDate == null,
                        note: noteController.text.trim(),
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Save Document'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    noteController.dispose();
  }

  Future<void> _showAddDocumentDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final categoryController = TextEditingController(text: 'General');
    final descController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Custom Document'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Document name',
                  hintText: 'e.g., Immunization Record',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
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
                if (nameController.text.trim().isEmpty) return;
                await widget.controller.addCustomDocument(
                  name: nameController.text,
                  category: categoryController.text,
                  description: descController.text,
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
    nameController.dispose();
    categoryController.dispose();
    descController.dispose();
  }
}

class _VaultStat extends StatelessWidget {
  const _VaultStat({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$count',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
