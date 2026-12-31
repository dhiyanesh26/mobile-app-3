import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/checklist_card.dart';

class SafetyInspectionScreen extends StatelessWidget {
  const SafetyInspectionScreen({
    super.key,
    required this.controller,
    required this.onOpenChecklist,
  });

  final CheckSafeController controller;
  final ValueChanged<SafetyChecklist> onOpenChecklist;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final flaggedLists =
            controller.checklists.where((list) => list.needsAttention).toList();
        final readyLists =
            controller.checklists.where((list) => !list.needsAttention).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Safety Inspection')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Overall inspection readiness summary card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.health_and_safety_rounded,
                          color: colors.primary,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overall Readiness: ${controller.overallScorePercent}%',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${controller.flaggedItemsCount} flagged • ${controller.pendingItemsCount} pending across ${controller.checklists.length} areas',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Priority flagged inspections
              if (flaggedLists.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: AppTheme.warningAmber,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Needs Attention',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final checklist in flaggedLists) ...[
                  ChecklistCard(
                    checklist: checklist,
                    onTap: () => onOpenChecklist(checklist),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
              ],

              // All remaining inspection areas
              Text(
                'Inspection Areas',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final checklist in readyLists) ...[
                ChecklistCard(
                  checklist: checklist,
                  onTap: () => onOpenChecklist(checklist),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}
