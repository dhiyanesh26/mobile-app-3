import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.controller});

  final CheckSafeController controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  InspectionResultStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(InspectionResultStatus status) {
    switch (status) {
      case InspectionResultStatus.safe:
        return AppTheme.safeGreen;
      case InspectionResultStatus.needsAttention:
        return AppTheme.warningAmber;
      case InspectionResultStatus.critical:
        return AppTheme.criticalRed;
    }
  }

  Future<void> _deleteEntry(BuildContext context, CheckLogEntry entry) async {
    final removed = await widget.controller.deleteLog(entry.id);
    if (removed != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Removed "${removed.checklistTitle}"'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => widget.controller.restoreLog(removed),
            ),
          ),
        );
    }
  }

  void _showInspectionDetails(BuildContext context, CheckLogEntry entry) {
    final status = entry.resultStatus;
    final accent = _statusColor(status);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(entry.category.icon, color: accent, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.checklistTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        FormatUtils.shortDateTime(entry.completedAt),
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _InfoPill(label: status.label, color: accent),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _DetailStat(
                    label: 'Score',
                    value: '${entry.scorePercent}%',
                    color: accent,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DetailStat(
                    label: 'Passed',
                    value: '${entry.passedCount}/${entry.totalCount}',
                    color: AppTheme.safeGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DetailStat(
                    label: 'Flagged',
                    value: '${entry.flaggedCount}',
                    color: AppTheme.criticalRed,
                  ),
                ),
              ],
            ),
            if (entry.summary.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Inspection Summary',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                entry.summary,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final allLogs = widget.controller.logs;

    final filteredLogs = allLogs.where((entry) {
      if (_statusFilter != null && entry.resultStatus != _statusFilter) {
        return false;
      }
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return entry.checklistTitle.toLowerCase().contains(q) ||
          entry.summary.toLowerCase().contains(q);
    }).toList();

    final safeCount = allLogs
        .where((e) => e.resultStatus == InspectionResultStatus.safe)
        .length;
    final attentionCount = allLogs
        .where((e) => e.resultStatus == InspectionResultStatus.needsAttention)
        .length;
    final criticalCount = allLogs
        .where((e) => e.resultStatus == InspectionResultStatus.critical)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Inspection History')),
      body: allLogs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 52,
                      color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No completed inspections yet',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Complete a workplace inspection or checklist to view it here.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Summary counts strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DetailStat(
                          label: 'Safe',
                          value: '$safeCount',
                          color: AppTheme.safeGreen,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DetailStat(
                          label: 'Attention',
                          value: '$attentionCount',
                          color: AppTheme.warningAmber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DetailStat(
                          label: 'Critical',
                          value: '$criticalCount',
                          color: AppTheme.criticalRed,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search past inspections...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _statusFilter == null,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _statusFilter = null),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      for (final status in InspectionResultStatus.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status.label),
                            selected: _statusFilter == status,
                            showCheckmark: false,
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: filteredLogs.isEmpty
                      ? Center(
                          child: Text(
                            'No matching inspections',
                            style: textTheme.titleSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                          itemCount: filteredLogs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final entry = filteredLogs[index];
                            final status = entry.resultStatus;
                            final accent = _statusColor(status);

                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () =>
                                    _showInspectionDetails(context, entry),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: accent.withValues(
                                                alpha: 0.14,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(13),
                                            ),
                                            child: Icon(
                                              entry.category.icon,
                                              color: accent,
                                              size: 21,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  entry.checklistTitle,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  FormatUtils.shortDateTime(
                                                    entry.completedAt,
                                                  ),
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                    color:
                                                        colors.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Delete log',
                                            onPressed: () =>
                                                _deleteEntry(context, entry),
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              color: colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (entry.summary.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          entry.summary,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          _InfoPill(
                                            label: status.label,
                                            color: accent,
                                          ),
                                          const SizedBox(width: 8),
                                          _InfoPill(
                                            label:
                                                '${entry.passedCount}/${entry.totalCount} passed',
                                            color: colors.primary,
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${entry.scorePercent}%',
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                              color: accent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
