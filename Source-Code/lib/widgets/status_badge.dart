import 'package:material_ui/material_ui.dart';

import '../models/document_item.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory StatusBadge.fromDocumentStatus(DocumentStatus status) {
    switch (status) {
      case DocumentStatus.ready:
        return const StatusBadge(
          label: 'Ready',
          color: Color(0xFF15803D),
          icon: Icons.check_circle_outline,
        );
      case DocumentStatus.expiringSoon:
        return const StatusBadge(
          label: 'Expiring Soon',
          color: Color(0xFFD97706),
          icon: Icons.schedule,
        );
      case DocumentStatus.missing:
        return const StatusBadge(
          label: 'Missing',
          color: Color(0xFFB91C1C),
          icon: Icons.error_outline,
        );
    }
  }

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
