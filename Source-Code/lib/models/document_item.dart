enum DocumentStatus {
  missing('Missing'),
  expiringSoon('Expiring Soon'),
  ready('Ready');

  const DocumentStatus(this.label);
  final String label;
}

class DocumentItem {
  const DocumentItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.status = DocumentStatus.missing,
    this.expiryDate,
    this.note = '',
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final DocumentStatus status;
  final DateTime? expiryDate;
  final String note;

  DocumentItem copyWith({
    String? name,
    String? category,
    String? description,
    DocumentStatus? status,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? note,
  }) {
    return DocumentItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      status: status ?? this.status,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'status': status.name,
        'expiryDate': expiryDate?.toIso8601String(),
        'note': note,
      };

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'missing';
    final status = DocumentStatus.values.firstWhere(
      (e) => e.name == statusName,
      orElse: () => DocumentStatus.missing,
    );
    final rawExpiry = json['expiryDate'] as String?;
    return DocumentItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'General',
      description: json['description'] as String? ?? '',
      status: status,
      expiryDate: rawExpiry != null ? DateTime.tryParse(rawExpiry) : null,
      note: json['note'] as String? ?? '',
    );
  }
}
