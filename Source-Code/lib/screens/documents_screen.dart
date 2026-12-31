import 'package:material_ui/material_ui.dart';

import '../data/civic_catalog.dart';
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
  bool _byServiceMode = true;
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
          'Document Checklist',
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: true,
                  label: Text('By Service'),
                  icon: Icon(Icons.checklist_rtl_outlined),
                ),
                ButtonSegment<bool>(
                  value: false,
                  label: Text('All Documents'),
                  icon: Icon(Icons.folder_outlined),
                ),
              ],
              selected: {_byServiceMode},
              onSelectionChanged: (val) {
                setState(() => _byServiceMode = val.first);
              },
            ),
          ),
          if (!_byServiceMode) ...[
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
          ],
          Expanded(
            child: _byServiceMode
                ? _buildServiceChecklist(theme, scheme)
                : _buildAllDocumentsList(docs, theme, scheme),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceChecklist(ThemeData theme, ColorScheme scheme) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      itemCount: CivicCatalog.services.length,
      itemBuilder: (context, index) {
        final service = CivicCatalog.services[index];
        final reqDocs = service.requiredDocIds
            .map((id) => widget.controller.docById(id))
            .whereType<DocumentItem>()
            .toList();
        final readyCount =
            reqDocs.where((d) => d.status == DocumentStatus.ready).length;
        final ratio = reqDocs.isEmpty ? 0.0 : readyCount / reqDocs.length;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(
                        service.category.icon,
                        size: 18,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            service.agency,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$readyCount/${reqDocs.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: readyCount == reqDocs.length
                            ? const Color(0xFF15803D)
                            : scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 6),
                ...reqDocs.map((doc) {
                  final isReady = doc.status == DocumentStatus.ready;
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: isReady,
                    onChanged: (checked) {
                      widget.controller.updateDocumentStatus(
                        doc.id,
                        checked == true
                            ? DocumentStatus.ready
                            : DocumentStatus.missing,
                      );
                    },
                    title: Text(
                      doc.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isReady ? scheme.onSurface : null,
                      ),
                    ),
                    secondary: StatusBadge.fromDocumentStatus(doc.status),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllDocumentsList(
    List<DocumentItem> docs,
    ThemeData theme,
    ColorScheme scheme,
  ) {
    return ListView.builder(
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
