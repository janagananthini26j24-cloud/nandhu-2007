import 'package:material_ui/material_ui.dart';

import '../models/document_item.dart';
import '../models/service_plan.dart';
import '../providers/civora_controller.dart';
import '../utils/date_utils.dart';
import 'add_task_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.controller,
    required this.onOpenPlansTab,
  });

  final CivoraController controller;
  final VoidCallback onOpenPlansTab;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _weekdayLabels = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<ServicePlan> _plansForDay(DateTime day) {
    final target = _normalize(day);
    return widget.controller.activePlans
        .where((p) => p.targetDate != null && _isSameDay(p.targetDate!, target))
        .toList();
  }

  List<DocumentItem> _expiriesForDay(DateTime day) {
    final target = _normalize(day);
    return widget.controller.documents
        .where((d) => d.expiryDate != null && _isSameDay(d.expiryDate!, target))
        .toList();
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = _normalize(DateTime.now());

    final firstOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final startOffset = firstOfMonth.weekday % 7;
    final totalCells = ((startOffset + daysInMonth + 6) ~/ 7) * 7;

    final selectedPlans = _plansForDay(_selectedDay);
    final selectedExpiries = _expiriesForDay(_selectedDay);
    final upcomingPlans = widget.controller.upcomingPlans;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Calendar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                _focusedMonth = DateTime(today.year, today.month);
                _selectedDay = today;
              });
            },
            icon: const Icon(Icons.today_outlined, size: 18),
            label: const Text('Today'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AddTaskScreen(controller: widget.controller),
          ),
        ),
        icon: const Icon(Icons.add_task_outlined),
        label: const Text('Add Task'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Text(
                        '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: _weekdayLabels.map((label) {
                      return Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: totalCells,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemBuilder: (context, index) {
                      final dayNumber = index - startOffset + 1;
                      if (dayNumber < 1 || dayNumber > daysInMonth) {
                        return const SizedBox.shrink();
                      }
                      final cellDate = DateTime(
                        _focusedMonth.year,
                        _focusedMonth.month,
                        dayNumber,
                      );
                      final isSelected = _isSameDay(cellDate, _selectedDay);
                      final isToday = _isSameDay(cellDate, today);
                      final hasPlans = _plansForDay(cellDate).isNotEmpty;
                      final hasExpiry = _expiriesForDay(cellDate).isNotEmpty;

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _selectedDay = cellDate),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? scheme.primary
                                : isToday
                                    ? scheme.primaryContainer
                                        .withValues(alpha: 0.6)
                                    : null,
                            borderRadius: BorderRadius.circular(12),
                            border: isToday && !isSelected
                                ? Border.all(color: scheme.primary, width: 1.2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isSelected
                                      ? scheme.onPrimary
                                      : isToday
                                          ? scheme.primary
                                          : null,
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              if (hasPlans || hasExpiry) ...[
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (hasPlans)
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? scheme.onPrimary
                                              : scheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    if (hasPlans && hasExpiry)
                                      const SizedBox(width: 3),
                                    if (hasExpiry)
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? scheme.onPrimary
                                              : scheme.tertiary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Schedule for ${formatShortDate(_selectedDay)}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (selectedPlans.isEmpty && selectedExpiries.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No tasks or document deadlines on this date.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            ...selectedPlans.map((plan) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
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
                  subtitle: Text(
                    plan.appointmentNote.isNotEmpty
                        ? plan.appointmentNote
                        : '${plan.completedCount}/${plan.steps.length} steps complete',
                  ),
                  trailing: Text(
                    '${plan.completedCount}/${plan.steps.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: widget.onOpenPlansTab,
                ),
              );
            }),
            ...selectedExpiries.map((doc) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        scheme.tertiaryContainer.withValues(alpha: 0.7),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: scheme.tertiary,
                    ),
                  ),
                  title: Text(
                    '${doc.name} Expiry',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(doc.description, maxLines: 1),
                ),
              );
            }),
          ],
          const SizedBox(height: 18),
          Text(
            'All Important Dates (${upcomingPlans.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (upcomingPlans.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Add a due date to any service plan or task to see it on your calendar.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...upcomingPlans.map((plan) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(plan.category.icon, color: scheme.primary),
                  title: Text(
                    plan.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${formatShortDate(plan.targetDate!)} • ${formatRelativeDays(plan.targetDate!)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    setState(() {
                      _focusedMonth = DateTime(
                        plan.targetDate!.year,
                        plan.targetDate!.month,
                      );
                      _selectedDay = _normalize(plan.targetDate!);
                    });
                  },
                ),
              );
            }),
        ],
      ),
    );
  }
}
